
"""Read-only discovery of public RFB CNPJ archive metadata via WebDAV PROPFIND.

This module lists the latest competence and relevant ZIP metadata only. It does
not download ZIPs, import records, or connect to Supabase.
"""
from __future__ import annotations

import argparse
import base64
import os
import re
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from urllib.parse import unquote, urljoin, urlparse

BASE_URL = "https://arquivos.receitafederal.gov.br"

# Identificador alternativo do compartilhamento público.
# Pode ser sobrescrito pela variável de ambiente RFB_SHARE_TOKEN.

ROOT_PATH = "/public.php/webdav/Dados/Cadastros/CNPJ/"
USER_AGENT = "RadarImobiliarioPB/1.0 (read-only public dataset discovery)"

MAX_XML_BYTES = 2 * 1024 * 1024
TIMEOUT_SECONDS = 20

DAV_NS = {"d": "DAV:"}
MONTH_RE = re.compile(r"^\d{4}-\d{2}$")
ZIP_RE = re.compile(
    r"^(Estabelecimentos|Empresas)\d+\.zip$",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class RemoteItem:
    name: str
    href: str
    is_collection: bool
    size_bytes: int | None
    modified: str | None


def _safe_href(href: str, base: str) -> str:
    absolute = urljoin(base, href)
    parsed = urlparse(absolute)

    if (
        parsed.scheme != "https"
        or parsed.hostname != "arquivos.receitafederal.gov.br"
    ):
        raise ValueError(
            "Resposta DAV contém endereço fora do host permitido."
        )

    return absolute


def _propfind(url: str, share_token: str) -> bytes:
    token = (share_token or "").strip()

    if not token or any(ch.isspace() for ch in token):
        raise ValueError(
            "Token público inválido. Configure RFB_SHARE_TOKEN."
        )

    auth = base64.b64encode(
        f"{token}:".encode("utf-8")
    ).decode("ascii")

    body = (
        b'<?xml version="1.0"?>'
        b'<d:propfind xmlns:d="DAV:">'
        b'<d:prop>'
        b'<d:resourcetype/>'
        b'<d:getcontentlength/>'
        b'<d:getlastmodified/>'
        b'</d:prop>'
        b'</d:propfind>'
    )

    request = urllib.request.Request(
        url,
        data=body,
        headers={
            "User-Agent": USER_AGENT,
            "Authorization": f"Basic {auth}",
            "Depth": "1",
            "Content-Type": "application/xml; charset=utf-8",
        },
        method="PROPFIND",
    )

    try:
        with urllib.request.urlopen(
            request,
            timeout=TIMEOUT_SECONDS,
        ) as response:

            if response.status not in (200, 207):
                raise RuntimeError(
                    f"Servidor respondeu HTTP {response.status}."
                )

            data = response.read(MAX_XML_BYTES + 1)

    except urllib.error.HTTPError as exc:
        raise RuntimeError(
            f"PROPFIND recusado: HTTP {exc.code}."
        ) from exc

    except urllib.error.URLError as exc:
        raise RuntimeError(
            f"Falha de conexão com o repositório: {exc.reason}."
        ) from exc

    if len(data) > MAX_XML_BYTES:
        raise RuntimeError(
            "Resposta de listagem excedeu 2 MiB; operação interrompida."
        )

    return data


def _parse_items(
    xml_data: bytes,
    request_url: str,
) -> list[RemoteItem]:

    try:
        root = ET.fromstring(xml_data)

    except ET.ParseError as exc:
        raise RuntimeError(
            "Servidor não retornou XML WebDAV válido."
        ) from exc

    items: list[RemoteItem] = []

    for response in root.findall("d:response", DAV_NS):

        href_el = response.find("d:href", DAV_NS)

        if href_el is None or not href_el.text:
            continue

        href = _safe_href(href_el.text, request_url)

        prop = response.find(".//d:prop", DAV_NS)

        if prop is None:
            continue

        resource_type = prop.find(
            "d:resourcetype",
            DAV_NS,
        )

        is_collection = (
            resource_type is not None
            and resource_type.find(
                "d:collection",
                DAV_NS,
            ) is not None
        )

        name = unquote(
            urlparse(href).path.rstrip("/").split("/")[-1]
        )

        if not name:
            continue

        size_el = prop.find(
            "d:getcontentlength",
            DAV_NS,
        )

        size = (
            int(size_el.text)
            if size_el is not None
            and (size_el.text or "").isdigit()
            else None
        )

        modified_el = prop.find(
            "d:getlastmodified",
            DAV_NS,
        )

        modified = (
            modified_el.text.strip()
            if modified_el is not None and modified_el.text
            else None
        )

        items.append(
            RemoteItem(
                name=name,
                href=href,
                is_collection=is_collection,
                size_bytes=size,
                modified=modified,
            )
        )

    return items


def discover(
    share_token: str | None = None,
) -> tuple[str, list[RemoteItem]]:
    """Return latest competence and metadata for relevant ZIPs; no downloads."""

    token = share_token or os.getenv("RFB_SHARE_TOKEN")
    if not token:
        raise RuntimeError("Configure RFB_SHARE_TOKEN como secret do GitHub Actions.")

    root_url = BASE_URL + ROOT_PATH

    root_items = _parse_items(
        _propfind(root_url, token),
        root_url,
    )

    months = sorted(
        item.name
        for item in root_items
        if (
            item.is_collection
            and MONTH_RE.fullmatch(item.name)
            and 1 <= int(item.name[5:7]) <= 12
        )
    )

    if not months:
        raise RuntimeError(
            "Nenhuma competência AAAA-MM foi encontrada "
            "na listagem WebDAV."
        )

    latest = months[-1]

    month_url = urljoin(
        root_url,
        latest + "/",
    )

    month_items = _parse_items(
        _propfind(month_url, token),
        month_url,
    )

    zips = [
        item
        for item in month_items
        if (
            not item.is_collection
            and ZIP_RE.fullmatch(item.name)
        )
    ]

    if not zips:
        raise RuntimeError(
            f"Competência {latest} encontrada, mas sem "
            "ZIPs Empresas/Estabelecimentos listados."
        )

    return latest, sorted(
        zips,
        key=lambda item: item.name.lower(),
    )


def main() -> int:

    parser = argparse.ArgumentParser(
        description="Lista metadados CNPJ sem baixar arquivos."
    )

    parser.add_argument(
        "--share-token",
        default=None,
        help="Token do compartilhamento público (opcional).",
    )

    args = parser.parse_args()

    competence, items = discover(args.share_token)

    print(f"Competência mais recente: {competence}")
    print(f"Arquivos ZIP relevantes: {len(items)}")

    total = 0

    for item in items:

        size = (
            f"{item.size_bytes:,} bytes"
            if item.size_bytes is not None
            else "tamanho não informado"
        )

        print(
            f"- {item.name} | {size} | "
            f"modificado: {item.modified or 'não informado'}"
        )

        if item.size_bytes is not None:
            total += item.size_bytes

    if total:
        print(
            f"Tamanho compactado total listado: {total:,} bytes"
        )

    print(
        "SOMENTE LEITURA: nenhum ZIP baixado; "
        "nenhum dado gravado; Supabase não acessado."
    )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
