"""Selective monthly CNPJ import for the five Radar PB municipalities."""
from __future__ import annotations

import base64
import csv
import io
import json
import os
import shutil
import tempfile
import time
import urllib.error
import urllib.request
import zipfile
from pathlib import Path
from urllib.parse import urlparse

from radar_worker.rfb_discovery import discover
from radar_worker.rfb_automation import (
    append_zip_to_jsonl,
    iter_selected_jsonl,
    municipality_map,
)
from radar_worker.cnpj_importer import alphanumeric, run_import

MAX_COMPRESSED_BYTES = 9 * 1024 * 1024 * 1024
DISK_RESERVE_BYTES = 1024 * 1024 * 1024
MAX_UNCOMPRESSED_BYTES = 30 * 1024 * 1024 * 1024
ALLOWED_HOST = "arquivos.receitafederal.gov.br"


def _download(item, target: Path, token: str, *, stage: str = "download", total_bytes: int | None = None, completed_before: int = 0) -> int:
    """Baixa um ZIP com retry e imprime progresso real em bytes, percentual e MB/s."""
    parsed = urlparse(item.href)
    if parsed.scheme != "https" or parsed.hostname != ALLOWED_HOST:
        raise RuntimeError(f"Host não permitido para download: {item.href}")
    auth = base64.b64encode(f"{token}:".encode("utf-8")).decode("ascii")
    part = target.with_suffix(target.suffix + ".part")
    last_error = None
    expected_total = item.size_bytes or 0
    print(f"[RFB][INICIO] {stage}: {item.name} | tamanho esperado={expected_total:,} bytes", flush=True)
    for attempt in range(1, 6):
        part.unlink(missing_ok=True)
        request = urllib.request.Request(
            item.href,
            headers={
                "User-Agent": "RadarImobiliarioPB/1.0 (public CNPJ data)",
                "Authorization": f"Basic {auth}",
            },
        )
        try:
            with urllib.request.urlopen(request, timeout=180) as response, part.open("wb") as output:
                expected_header = response.headers.get("Content-Length")
                expected = int(expected_header) if expected_header and expected_header.isdigit() else item.size_bytes
                started = time.monotonic()
                last_report = started
                received = 0
                while True:
                    chunk = response.read(1024 * 1024)
                    if not chunk:
                        break
                    output.write(chunk)
                    received += len(chunk)
                    now = time.monotonic()
                    if received and (received % (16 * 1024 * 1024) < len(chunk) or now - last_report >= 10):
                        elapsed = max(now - started, 0.001)
                        speed = received / elapsed / (1024 * 1024)
                        file_pct = (received / expected * 100) if expected else 0
                        overall_pct = ((completed_before + received) / total_bytes * 100) if total_bytes else 0
                        print(f"[RFB][DOWNLOAD] {item.name}: {received:,}/{expected or 0:,} bytes ({file_pct:.1f}% arquivo) | {speed:.2f} MB/s | total competência {overall_pct:.1f}%", flush=True)
                        last_report = now
            actual = part.stat().st_size
            if expected is not None and actual != expected:
                raise RuntimeError(f"Download incompleto de {item.name}: esperado {expected} bytes, recebido {actual}.")
            if item.size_bytes is not None and actual != item.size_bytes:
                raise RuntimeError(f"Tamanho divergente para {item.name}: catálogo {item.size_bytes}, download {actual}.")
            part.replace(target)
            elapsed = max(time.monotonic() - started, 0.001)
            speed = actual / elapsed / (1024 * 1024)
            overall_pct = ((completed_before + actual) / total_bytes * 100) if total_bytes else 0
            print(f"[RFB][DOWNLOAD OK] {item.name}: {actual:,} bytes em {elapsed:.1f}s | média {speed:.2f} MB/s | total competência {overall_pct:.1f}%", flush=True)
            return actual
        except (urllib.error.URLError, TimeoutError, OSError, RuntimeError) as exc:
            last_error = exc
            part.unlink(missing_ok=True)
            if attempt < 5:
                time.sleep(min(60, 2 ** attempt))
    raise RuntimeError(f"Falha após 5 tentativas ao baixar {item.name}: {last_error}") from last_error


def _check_zip_size(path: Path) -> None:
    with zipfile.ZipFile(path) as archive:
        bad_member = archive.testzip()
        if bad_member:
            raise RuntimeError(f"ZIP corrompido: {path.name}, membro {bad_member}.")
        expanded = sum(info.file_size for info in archive.infolist() if not info.is_dir())
    if expanded > MAX_UNCOMPRESSED_BYTES:
        raise RuntimeError("ZIP excede o limite operacional de expansão.")


def _write_selected_establishments(spool: Path, target: Path) -> int:
    count = 0
    with target.open("w", encoding="latin-1", newline="") as output:
        writer = csv.writer(output, delimiter=";", quotechar='"', lineterminator="\n")
        for row, _ibge in iter_selected_jsonl(spool):
            writer.writerow(row)
            count += 1
    return count


def _write_selected_companies(items, roots: set[str], tempdir: Path, token: str) -> int:
    target = tempdir / "Empresas0.csv"
    found: set[str] = set()
    with target.open("w", encoding="latin-1", newline="") as output:
        writer = csv.writer(output, delimiter=";", quotechar='"', lineterminator="\n")
        for index, item in enumerate(items, 1):
            local = tempdir / f"empresas_{index}.zip"
            print(f"[RFB][ETAPA] Empresas {index}/{len(items)}: procurando raízes selecionadas ({len(roots):,})", flush=True)
            _download(item, local, token, stage=f"Empresas {index}/{len(items)}", total_bytes=None, completed_before=0)
            print(f"[RFB][VALIDACAO] Verificando integridade de {item.name}", flush=True)
            _check_zip_size(local)
            rows_scanned = 0
            with zipfile.ZipFile(local) as archive:
                for member in archive.namelist():
                    if member.endswith("/") or Path(member).name.startswith("."):
                        continue
                    with archive.open(member) as raw:
                        for row in csv.reader(io.TextIOWrapper(raw, encoding="latin-1", newline=""), delimiter=";", quotechar='"'):
                            rows_scanned += 1
                            if rows_scanned % 500000 == 0:
                                print(f"[RFB][EMPRESAS] {item.name}: {rows_scanned:,} linhas examinadas | raízes encontradas={len(found):,}/{len(roots):,}", flush=True)
                            if len(row) < 6:
                                continue
                            root = alphanumeric(row[0]).zfill(8)
                            if root in roots and root not in found:
                                writer.writerow(row)
                                found.add(root)
            print(f"[RFB][EMPRESAS OK] {item.name}: {rows_scanned:,} linhas examinadas | raízes encontradas={len(found):,}/{len(roots):,}", flush=True)
            local.unlink(missing_ok=True)
            if found >= roots:
                break
    missing = roots - found
    if missing:
        raise RuntimeError(
            f"Arquivo Empresas não trouxe {len(missing)} raízes CNPJ selecionadas; "
            "importação cancelada para evitar cadastro incompleto."
        )
    return len(found)


def run(competence: str | None = None, items=None) -> dict:
    if competence is None or items is None:
        competence, items = discover()
    establishment_items = [
        item for item in items if item.name.lower().startswith("estabelecimentos")
    ]
    company_items = [
        item for item in items if item.name.lower().startswith("empresas")
    ]
    if not establishment_items or not company_items:
        raise RuntimeError("Competência sem ZIPs de Empresas e Estabelecimentos.")
    if any(item.size_bytes is None for item in items):
        raise RuntimeError("Tamanho de ZIP não informado; download automático cancelado.")
    compressed = sum(item.size_bytes or 0 for item in items)
    if compressed > MAX_COMPRESSED_BYTES:
        raise RuntimeError(f"Conjunto compactado excede o limite operacional: {compressed} bytes.")
    # Os ZIPs são processados um por vez e removidos após cada parte.
    # Exigir a soma de todos os ZIPs simultaneamente bloqueava runners com disco menor
    # que o conjunto completo, embora o pico real seja um ZIP + spool + reserva.
    largest_zip = max((item.size_bytes or 0 for item in items), default=0)
    free = shutil.disk_usage(tempfile.gettempdir()).free
    if free < largest_zip + DISK_RESERVE_BYTES:
        raise RuntimeError(
            f"Espaço temporário insuficiente: disponível {free}, "
            f"necessário ao menos {largest_zip + DISK_RESERVE_BYTES} bytes."
        )

    token = os.getenv("RFB_SHARE_TOKEN")
    if not token:
        raise RuntimeError("Configure RFB_SHARE_TOKEN como secret do GitHub Actions.")
    with tempfile.TemporaryDirectory(prefix="radar-rfb-monthly-") as temporary:
        tempdir = Path(temporary)
        spool = tempdir / "estabelecimentos.jsonl"
        spool.touch()
        roots: set[str] = set()
        scanned = 0
        selected = 0

        downloaded_bytes = 0
        print(f"[RFB][PLANO] competência={competence} | ZIPs={len(items)} | total compactado={compressed:,} bytes | estabelecimentos={len(establishment_items)} | empresas={len(company_items)}", flush=True)
        for index, item in enumerate(establishment_items, 1):
            local = tempdir / f"estabelecimentos_{index}.zip"
            print(f"[RFB][ETAPA] Estabelecimentos {index}/{len(establishment_items)}: validação e leitura após download", flush=True)
            downloaded_bytes += _download(item, local, token, stage=f"Estabelecimentos {index}/{len(establishment_items)}", total_bytes=compressed, completed_before=downloaded_bytes)
            print(f"[RFB][VALIDACAO] Verificando integridade de {item.name}", flush=True)
            _check_zip_size(local)
            print(f"[RFB][LEITURA] Filtrando municípios e CNAEs em {item.name}", flush=True)
            n, count, found_roots = append_zip_to_jsonl(
                local, municipality_map(), spool
            )
            print(f"[RFB][LEITURA OK] {item.name}: {n:,} linhas lidas | {count:,} selecionadas | {len(found_roots):,} raízes CNPJ | acumulado={scanned + n:,} linhas", flush=True)
            scanned += n
            selected += count
            roots.update(found_roots)
            local.unlink(missing_ok=True)

        if not roots:
            raise RuntimeError("Nenhum estabelecimento elegível; importação cancelada.")
        print(f"[RFB][RESUMO ESTABELECIMENTOS] linhas lidas={scanned:,} | selecionadas={selected:,} | raízes CNPJ={len(roots):,}", flush=True)
        print("[RFB][ETAPA] Preparando CSV seletivo de estabelecimentos", flush=True)
        establishments_count = _write_selected_establishments(
            spool, tempdir / "Estabelecimentos0.csv"
        )
        print(f"[RFB][ETAPA OK] CSV seletivo preparado: {establishments_count:,} registros", flush=True)
        companies_count = _write_selected_companies(
            company_items, roots, tempdir, token
        )
        print("[RFB][ETAPA] Gravando registros selecionados no Supabase", flush=True)
        result = run_import(tempdir, apply=True, competence=competence, trigger_type="scheduled")
        print("[RFB][ETAPA OK] Gravação no Supabase concluída", flush=True)
        result.update({
            "rfb_competence": competence,
            "establishments_scanned": scanned,
            "establishments_selected": selected,
            "establishments_imported": establishments_count,
            "company_roots_resolved": companies_count,
            "compressed_bytes": compressed,
        })
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return result


if __name__ == "__main__":
    run()
