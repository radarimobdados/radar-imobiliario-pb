"""Descoberta e processamento automatizado da distribuição pública de CNPJ.

Modo conservador: baixa arquivos compactados para armazenamento temporário do runner,
filtra estabelecimentos em streaming e só então consulta o arquivo Empresas para as
raízes CNPJ selecionadas. Não grava arquivos nacionais no Supabase.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
import re
import tempfile
import urllib.request
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import urljoin, urlparse
from html.parser import HTMLParser

from radar_worker.cnpj_importer import (
    DEFAULT_RFB_MUNICIPALITIES, RELEVANT_CNAES, digits, alphanumeric, normalize_cnae,
    parse_date, build_establishment, Establishment, supabase_client, SOURCE_CODE
)

INDEX_URLS = [
    "https://dadosabertos.rfb.gov.br/CNPJ/",
    "https://arquivos.receitafederal.gov.br/index.php/s/YggdBLfdninEJX9",
]
WEBDAV_ROOT = "https://arquivos.receitafederal.gov.br/public.php/dav/files/YggdBLfdninEJX9/Dados/Cadastros/CNPJ/"
USER_AGENT = "RadarImobiliarioPB/1.0 (public-data research; contact: project operator)"


class LinkParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
    def handle_starttag(self, tag, attrs):
        if tag.lower() == "a":
            href = dict(attrs).get("href")
            if href:
                self.links.append(href)


def fetch(url: str, timeout: int = 45) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=timeout) as response:
        return response.read()


def discover_links(index_url: str) -> list[str]:
    body = fetch(index_url).decode("utf-8", errors="replace")
    parser = LinkParser()
    parser.feed(body)
    links = []
    for href in parser.links:
        absolute = urljoin(index_url, href)
        name = Path(urlparse(absolute).path).name.lower()
        if name.endswith(".zip") and (
            name.startswith("estabelecimentos") or name.startswith("empresas")
        ):
            links.append(absolute)
    return sorted(set(links))


def propfind(url: str) -> bytes:
    body = b"<?xml version='1.0'?><d:propfind xmlns:d='DAV:'><d:prop><d:resourcetype/></d:prop></d:propfind>"
    req = urllib.request.Request(
        url, data=body, method="PROPFIND",
        headers={"User-Agent": USER_AGENT, "Depth": "1", "Content-Type": "application/xml"},
    )
    with urllib.request.urlopen(req, timeout=45) as response:
        return response.read()


def _webdav_hrefs(xml_body: bytes) -> list[str]:
    root = ET.fromstring(xml_body)
    return [
        node.text.strip()
        for node in root.findall(".//{DAV:}href")
        if node.text and node.text.strip()
    ]


def discover_webdav_source() -> tuple[str, list[str]]:
    month_hrefs = _webdav_hrefs(propfind(WEBDAV_ROOT))
    months = []
    for href in month_hrefs:
        path = urlparse(href).path.rstrip("/")
        month = path.rsplit("/", 1)[-1]
        if re.fullmatch(r"20\d{2}-(0[1-9]|1[0-2])", month):
            months.append((month, href))
    if not months:
        raise RuntimeError("A listagem WebDAV não retornou pastas de competência AAAA-MM.")
    month, href = sorted(months)[-1]
    month_url = href if href.startswith("http") else urljoin(WEBDAV_ROOT, href)
    if not month_url.endswith("/"):
        month_url += "/"
    files = _webdav_hrefs(propfind(month_url))
    links = []
    for file_href in files:
        absolute = file_href if file_href.startswith("http") else urljoin(month_url, file_href)
        name = Path(urlparse(absolute).path).name.lower()
        if name.endswith(".zip") and (name.startswith("estabelecimentos") or name.startswith("empresas")):
            links.append(absolute)
    if not links:
        raise RuntimeError(f"Nenhum ZIP de Empresas/Estabelecimentos encontrado na competência {month}.")
    return month_url, sorted(set(links))


def discover_source() -> tuple[str, list[str]]:
    errors = []
    try:
        return discover_webdav_source()
    except Exception as exc:
        errors.append(f"WebDAV: {type(exc).__name__}: {exc}")
    for index in INDEX_URLS:
        try:
            links = discover_links(index)
            if links:
                return index, links
        except Exception as exc:
            errors.append(f"{index}: {type(exc).__name__}: {exc}")
    raise RuntimeError("Não foi possível descobrir arquivos ZIP nas fontes públicas configuradas. " + " | ".join(errors))


def download_to(url: str, target: Path) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=90) as response, target.open("wb") as out:
        while True:
            chunk = response.read(1024 * 1024)
            if not chunk:
                break
            out.write(chunk)


def iter_csv_from_zip(zip_path: Path):
    with zipfile.ZipFile(zip_path) as archive:
        members = [n for n in archive.namelist() if not n.endswith("/") and not Path(n).name.startswith(".")]
        for member in members:
            with archive.open(member) as raw:
                import io
                wrapper = io.TextIOWrapper(raw, encoding="latin-1", newline="")
                yield from csv.reader(wrapper, delimiter=";", quotechar='"')


def municipality_map() -> dict[str, str]:
    raw = os.getenv("RFB_MUNICIPALITY_CODES")
    if not raw:
        return DEFAULT_RFB_MUNICIPALITIES.copy()
    value = json.loads(raw)
    return {digits(str(k)).zfill(4): digits(str(v)).zfill(7) for k, v in value.items()}


def scan_zip_to_jsonl(
    zip_path: Path,
    rfb_map: dict[str, str],
    output_path: Path,
    max_rows: int | None = None,
):
    """Filtra em streaming e grava apenas linhas elegíveis em arquivo temporário."""
    roots: set[str] = set()
    scanned = 0
    selected_count = 0
    with output_path.open("w", encoding="utf-8") as output:
        for row in iter_csv_from_zip(zip_path):
            scanned += 1
            if len(row) < 27:
                continue
            ibge = rfb_map.get(digits(row[20]).zfill(4))
            if not ibge:
                continue
            primary = normalize_cnae(row[11])
            secondary = [normalize_cnae(x) for x in (row[12] or "").split(",")]
            if primary not in RELEVANT_CNAES and not any(x in RELEVANT_CNAES for x in secondary):
                continue
            output.write(json.dumps({"row": row, "ibge": ibge}, ensure_ascii=False) + "\\n")
            roots.add(alphanumeric(row[0]).zfill(8))
            selected_count += 1
            if max_rows and selected_count >= max_rows:
                break
    return scanned, selected_count, roots


def append_zip_to_jsonl(
    zip_path: Path,
    rfb_map: dict[str, str],
    output_path: Path,
    max_rows: int | None = None,
):
    """Acrescenta uma parte ZIP ao spool temporário, sem acumular linhas em RAM."""
    roots: set[str] = set()
    scanned = 0
    selected_count = 0
    with output_path.open("a", encoding="utf-8") as output:
        for row in iter_csv_from_zip(zip_path):
            scanned += 1
            if len(row) < 27:
                continue
            ibge = rfb_map.get(digits(row[20]).zfill(4))
            if not ibge:
                continue
            primary = normalize_cnae(row[11])
            secondary = [normalize_cnae(x) for x in (row[12] or "").split(",")]
            if primary not in RELEVANT_CNAES and not any(x in RELEVANT_CNAES for x in secondary):
                continue
            output.write(json.dumps({"row": row, "ibge": ibge}, ensure_ascii=False) + "\\n")
            roots.add(alphanumeric(row[0]).zfill(8))
            selected_count += 1
            if max_rows and selected_count >= max_rows:
                break
    return scanned, selected_count, roots


def iter_selected_jsonl(path: Path):
    """Lê as linhas filtradas sem carregar o conjunto inteiro na memória."""
    with path.open("r", encoding="utf-8") as source:
        for line in source:
            if line.strip():
                item = json.loads(line)
                yield item["row"], item["ibge"]


def run(allow_write: bool, max_selected: int | None = None):
    index, links = discover_source()
    establishment_links = [u for u in links if Path(urlparse(u).path).name.lower().startswith("estabelecimentos")]
    company_links = [u for u in links if Path(urlparse(u).path).name.lower().startswith("empresas")]
    if not establishment_links or not company_links:
        raise RuntimeError(f"Índice encontrado em {index}, mas não foram identificados ZIPs Empresas/Estabelecimentos. Links encontrados: {len(links)}")

    rfb_map = municipality_map()
    roots = set()
    scanned = 0
    selected_count = 0
    downloaded = []
    # Apenas registros elegíveis são mantidos em disco temporário; o ZIP é removido
    # após cada parte. Isso reduz o pico de memória durante a varredura nacional.
    with tempfile.TemporaryDirectory(prefix="radar-rfb-") as temp:
        tempdir = Path(temp)
        selected_path = tempdir / "estabelecimentos_elegiveis.jsonl"
        selected_path.touch()
        for i, url in enumerate(establishment_links, 1):
            local = tempdir / f"estabelecimentos_{i}.zip"
            download_to(url, local)
            downloaded.append(url)
            remaining = None if max_selected is None else max(1, max_selected - selected_count)
            n, count, found_roots = append_zip_to_jsonl(
                local, rfb_map, selected_path, remaining
            )
            scanned += n
            selected_count += count
            roots.update(found_roots)
            local.unlink(missing_ok=True)
            if max_selected and selected_count >= max_selected:
                break

        # Busca somente os arquivos Empresas quando há raízes selecionadas.
        master = {}
        if roots:
            for i, url in enumerate(company_links, 1):
                local = tempdir / f"empresas_{i}.zip"
                download_to(url, local)
                downloaded.append(url)
                wanted = roots - master.keys()
                for row in iter_csv_from_zip(local):
                    if len(row) >= 6:
                        root = alphanumeric(row[0]).zfill(8)
                        if root in wanted:
                            master[root] = {
                                "legal_name": row[1].strip(),
                                "legal_nature": row[2].strip() or None,
                                "company_size": row[5].strip() or None,
                            }
                local.unlink(missing_ok=True)
                if not (roots - master.keys()):
                    break

        entities = [
            entity
            for row, ibge in iter_selected_jsonl(selected_path)
            if (entity := build_establishment(row, ibge, master))
        ]
        print(f"Índice: {index}")
        print(f"ZIPs de estabelecimentos processados: {len([u for u in downloaded if 'estabelecimentos' in Path(urlparse(u).path).name.lower()])}")
        print(f"Linhas lidas: {scanned}; estabelecimentos elegíveis: {selected_count}")
        print(f"Raízes CNPJ selecionadas: {len(roots)}; registros completos: {len(entities)}")
        print(f"Municípios encontrados: {sorted({e.municipality_ibge for e in entities})}")
        if not allow_write:
            print("SIMULAÇÃO: nenhum dado gravado no Supabase.")
            return
        if not entities:
            raise RuntimeError("Nenhum registro elegível completo; gravação cancelada.")
        # Reutiliza a rotina de importação V003 através de CSVs temporários compatíveis
        # não é seguro improvisar o mapeamento de gravação. A V004 só ativa escrita após
        # validar as permissões e os conflitos de esquema no banco de destino.
        raise RuntimeError("Modo de gravação automática ainda bloqueado por segurança. Execute primeiro a simulação e valide permissões/schema; nenhuma gravação foi feita.")


def main():
    parser = argparse.ArgumentParser(description="Radar PB — coleta seletiva automatizada da RFB")
    parser.add_argument("--apply", action="store_true", help="Solicita gravação (bloqueada nesta versão até validação do schema)")
    parser.add_argument("--limit", type=int, help="Limita estabelecimentos selecionados para teste")
    args = parser.parse_args()
    run(args.apply, args.limit)

if __name__ == "__main__":
    main()
