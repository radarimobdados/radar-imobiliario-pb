"""Baixa seletiva e importa a nova competência mensal de CNPJ da RFB.

A rotina só baixa ZIPs de Empresas/Estabelecimentos da competência atual,
filtra os cinco municípios e CNAEs do Radar em streaming, e chama o importador
idempotente. Arquivos ZIP e CSV temporários são removidos ao final.
"""
from __future__ import annotations

import base64
import csv
import json
import os
import shutil
import tempfile
import urllib.request
import zipfile
from pathlib import Path
from urllib.parse import urlparse

from radar_worker.rfb_discovery import discover
from radar_worker.rfb_automation import (
    append_zip_to_jsonl,
    iter_selected_jsonl,
)
from radar_worker.cnpj_importer import (
    alphanumeric,
    run_import,
    supabase_client,
    SOURCE_CODE,
)

MAX_COMPRESSED_BYTES = 9 * 1024 * 1024 * 1024
DISK_RESERVE_BYTES = 1024 * 1024 * 1024
MAX_UNCOMPRESSED_BYTES = 30 * 1024 * 1024 * 1024
ALLOWED_HOST = "arquivos.receitafederal.gov.br"


def _download(item, target: Path, token: str) -> None:
    parsed = urlparse(item.href)
    if parsed.scheme != "https" or parsed.hostname != ALLOWED_HOST:
        raise RuntimeError(f"Host não permitido para download: {item.href}")
    auth = base64.b64encode(f"{token}:".encode("utf-8")).decode("ascii")
    request = urllib.request.Request(
        item.href,
        headers={
            "User-Agent": "RadarImobiliarioPB/1.0 (public CNPJ data)",
            "Authorization": f"Basic {auth}",
        },
    )
    with urllib.request.urlopen(request, timeout=120) as response, target.open("wb") as output:
        while True:
            chunk = response.read(1024 * 1024)
            if not chunk:
                break
            output.write(chunk)


def _check_zip_size(path: Path) -> None:
    with zipfile.ZipFile(path) as archive:
        expanded = sum(info.file_size for info in archive.infolist() if not info.is_dir())
    if expanded > MAX_UNCOMPRESSED_BYTES:
        raise RuntimeError(
            f"ZIP excede o limite de expansão de {MAX_UNCOMPRESSED_BYTES} bytes."
        )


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
            _download(item, local, token)
            _check_zip_size(local)
            with zipfile.ZipFile(local) as archive:
                for member in archive.namelist():
                    if member.endswith("/") or Path(member).name.startswith("."):
                        continue
                    with archive.open(member) as raw:
                        import io
                        text = io.TextIOWrapper(raw, encoding="latin-1", newline="")
                        for row in csv.reader(text, delimiter=";", quotechar='"'):
                            if len(row) < 6:
                                continue
                            root = alphanumeric(row[0]).zfill(8)
                            if root in roots and root not in found:
                                writer.writerow(row)
                                found.add(root)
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


def run() -> dict:
    competence, items = discover()
    establishment_items = [
        item for item in items if item.name.lower().startswith("estabelecimentos")
    ]
    company_items = [
        item for item in items if item.name.lower().startswith("empresas")
    ]
    if not establishment_items or not company_items:
        raise RuntimeError("Competência sem todos os ZIPs necessários de Empresas e Estabelecimentos.")

    if any(item.size_bytes is None for item in items):
        raise RuntimeError("Tamanho de ZIP não informado pelo WebDAV; download automático cancelado.")
    compressed = sum(item.size_bytes or 0 for item in items)
    if compressed > MAX_COMPRESSED_BYTES:
        raise RuntimeError(
            f"Conjunto compactado de {compressed} bytes excede o limite operacional."
        )
    free = shutil.disk_usage(tempfile.gettempdir()).free
    if free < compressed + DISK_RESERVE_BYTES:
        raise RuntimeError(
            f"Espaço temporário insuficiente: {free} bytes livres para {compressed} bytes "
            "compactados mais reserva operacional."
        )

    token = os.getenv("RFB_SHARE_TOKEN") or "gn672Ad4CF8N6TK"
    with tempfile.TemporaryDirectory(prefix="radar-rfb-monthly-") as temporary:
        tempdir = Path(temporary)
        spool = tempdir / "estabelecimentos.jsonl"
        spool.touch()
        roots: set[str] = set()
        scanned = 0
        selected = 0

        for index, item in enumerate(establishment_items, 1):
            local = tempdir / f"estabelecimentos_{index}.zip"
            _download(item, local, token)
            _check_zip_size(local)
            n, count, found_roots = append_zip_to_jsonl(
                local, __import__("radar_worker.rfb_automation", fromlist=["municipality_map"]).municipality_map(), spool
            )
            scanned += n
            selected += count
            roots.update(found_roots)
            local.unlink(missing_ok=True)

        if not roots:
            raise RuntimeError("Nenhum estabelecimento elegível encontrado; nenhuma importação executada.")

        establishments_count = _write_selected_establishments(
            spool, tempdir / "Estabelecimentos0.csv"
        )
        companies_count = _write_selected_companies(
            company_items, roots, tempdir, token
        )
        result = run_import(
            tempdir,
            apply=True,
            competence=competence,
        )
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
