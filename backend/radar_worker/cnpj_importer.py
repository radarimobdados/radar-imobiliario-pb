"""Importador da base aberta de CNPJ da Receita Federal (arquivos CSV oficiais)."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
import re
import sys
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Iterable, Iterator


# Códigos de município usados nos arquivos da RFB (não são códigos IBGE).
# Podem ser sobrescritos por RFB_MUNICIPALITY_CODES no ambiente, em JSON.
DEFAULT_RFB_MUNICIPALITIES = {
    "2051": "2507507",  # João Pessoa
    "1981": "2504009",  # Campina Grande
    "2175": "2513703",  # Santa Rita
    "2117": "2510808",  # Patos
    "1937": "2501807",  # Bayeux
}

# CNAEs que justificam descoberta/candidatura, não confirmação comercial.
RELEVANT_CNAES = {
    "4110700", "4120400", "6810201", "6821801", "6822600",
    "4299599", "4213800",
}
SOURCE_CODE = "RFB_CNPJ_PUBLICO"
BATCH_SIZE = 200


@dataclass
class Establishment:
    cnpj: str
    cnpj_root: str
    legal_name: str
    trade_name: str | None
    company_status: str
    primary_cnae: str
    secondary_cnaes: list[str]
    address: dict
    municipality_ibge: str
    phone: str | None
    email: str | None
    opening_date: str | None
    legal_nature: str | None
    branch_type: str


def digits(value: str) -> str:
    return re.sub(r"\D", "", value or "")


def normalize_cnae(value: str) -> str:
    return digits(value).zfill(7) if digits(value) else ""


def parse_date(value: str) -> str | None:
    value = digits(value)
    if len(value) != 8 or value == "00000000":
        return None
    try:
        return datetime.strptime(value, "%Y%m%d").date().isoformat()
    except ValueError:
        return None


def read_semicolon_csv(path: Path) -> Iterator[list[str]]:
    # Os arquivos públicos de CNPJ são disponibilizados em formato texto delimitado por ';'.
    with path.open("r", encoding="latin-1", newline="") as handle:
        yield from csv.reader(handle, delimiter=";", quotechar='"')


def find_csv(directory: Path, prefix: str) -> list[Path]:
    return sorted(p for p in directory.rglob("*.csv") if p.name.lower().startswith(prefix.lower()))


def load_rfb_codes() -> dict[str, str]:
    raw = os.getenv("RFB_MUNICIPALITY_CODES")
    if not raw:
        return DEFAULT_RFB_MUNICIPALITIES.copy()
    parsed = json.loads(raw)
    if not isinstance(parsed, dict):
        raise ValueError("RFB_MUNICIPALITY_CODES deve ser um objeto JSON {codigo_RFB: codigo_IBGE}.")
    return {digits(str(k)).zfill(4): digits(str(v)).zfill(7) for k, v in parsed.items()}


def load_company_master(files: list[Path], wanted_roots: set[str]) -> dict[str, dict]:
    found: dict[str, dict] = {}
    for path in files:
        for row in read_semicolon_csv(path):
            if len(row) < 6:
                continue
            root = digits(row[0]).zfill(8)
            if root not in wanted_roots:
                continue
            found[root] = {
                "legal_name": row[1].strip(),
                "legal_nature": row[2].strip() or None,
                "company_size": row[5].strip() or None,
            }
    return found


def scan_establishments(files: list[Path], rfb_codes: dict[str, str], limit: int | None = None):
    """Retorna estabelecimentos dos municípios-alvo que tenham CNAE relevante."""
    target_ibge = set(rfb_codes.values())
    roots: set[str] = set()
    selected: list[tuple[list[str], str]] = []
    seen = 0
    for path in files:
        for row in read_semicolon_csv(path):
            if len(row) < 27:
                continue
            rfb_municipality = digits(row[20]).zfill(4)
            ibge = rfb_codes.get(rfb_municipality)
            if not ibge or ibge not in target_ibge:
                continue
            primary = normalize_cnae(row[11])
            secondary = [normalize_cnae(x) for x in (row[12] or "").split(",")]
            relevant = primary in RELEVANT_CNAES or any(x in RELEVANT_CNAES for x in secondary)
            if not relevant:
                continue
            selected.append((row, ibge))
            roots.add(digits(row[0]).zfill(8))
            seen += 1
            if limit and seen >= limit:
                return selected, roots
    return selected, roots


def build_establishment(row: list[str], ibge: str, master: dict[str, dict]) -> Establishment | None:
    root = digits(row[0]).zfill(8)
    order = digits(row[1]).zfill(4)
    dv = digits(row[2]).zfill(2)
    cnpj = root + order + dv
    company = master.get(root)
    if not company or not company.get("legal_name"):
        return None
    primary = normalize_cnae(row[11])
    secondary = sorted({normalize_cnae(x) for x in (row[12] or "").split(",") if normalize_cnae(x)})
    ddd = digits(row[21])
    phone_number = digits(row[22])
    phone = f"({ddd}) {phone_number}" if ddd and phone_number else None
    address = {
        "street_type": row[13].strip() or None,
        "street": row[14].strip() or None,
        "number": row[15].strip() or None,
        "complement": row[16].strip() or None,
        "neighborhood": row[17].strip() or None,
        "postal_code": digits(row[18]) or None,
        "state": row[19].strip() or None,
        "rfb_municipality_code": digits(row[20]).zfill(4),
    }
    return Establishment(
        cnpj=cnpj, cnpj_root=root, legal_name=company["legal_name"],
        trade_name=row[4].strip() or None, company_status=row[5].strip(),
        primary_cnae=primary, secondary_cnaes=secondary, address=address,
        municipality_ibge=ibge, phone=phone, email=row[26].strip().lower() or None,
        opening_date=parse_date(row[10]), legal_nature=company.get("legal_nature"),
        branch_type=row[3].strip(),
    )


def chunks(items: list, size: int = BATCH_SIZE):
    for index in range(0, len(items), size):
        yield items[index:index + size]


def supabase_client():
    from dotenv import load_dotenv
    from supabase import create_client
    load_dotenv()
    url = os.getenv("SUPABASE_URL")
    key = os.getenv("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise RuntimeError("Configure SUPABASE_URL e SUPABASE_SERVICE_ROLE_KEY no .env do backend. Nunca use essa chave no Flutter.")
    return create_client(url, key)


def run_import(directory: Path, apply: bool, limit: int | None = None):
    establishment_files = find_csv(directory, "Estabelecimentos")
    company_files = find_csv(directory, "Empresas")
    if not establishment_files or not company_files:
        raise FileNotFoundError("Não encontrei CSVs oficiais com prefixos 'Estabelecimentos' e 'Empresas'. Extraia os ZIPs da Receita Federal antes de executar.")

    rfb_codes = load_rfb_codes()
    selected, roots = scan_establishments(establishment_files, rfb_codes, limit)
    master = load_company_master(company_files, roots)
    entities = [entity for row, ibge in selected if (entity := build_establishment(row, ibge, master))]

    print(f"Arquivos de estabelecimentos: {len(establishment_files)} | arquivos de empresas: {len(company_files)}")
    print(f"Estabelecimentos elegíveis: {len(selected)} | raízes CNPJ encontradas: {len(roots)} | registros completos: {len(entities)}")
    print("Municípios IBGE:", ", ".join(sorted({e.municipality_ibge for e in entities})))
    if not apply:
        print("SIMULAÇÃO: nenhum dado foi gravado. Use --apply para importar.")
        return

    sb = supabase_client()
    municipality_rows = sb.table("municipalities").select("id,ibge_code").execute().data
    municipality_ids = {r["ibge_code"]: r["id"] for r in municipality_rows}
    missing = sorted({e.municipality_ibge for e in entities} - municipality_ids.keys())
    if missing:
        raise RuntimeError(f"Municípios ausentes no Supabase: {missing}. Nenhum registro foi importado.")

    source = sb.table("sources").upsert({
        "code": SOURCE_CODE, "name": "Receita Federal — Dados Abertos do CNPJ",
        "category": "government_registry", "base_url": "https://dadosabertos.rfb.gov.br/CNPJ/",
        "access_method": "bulk_download", "permission_status": "public_allowed",
        "reliability_level": 5, "default_frequency": "monthly",
        "notes": "Dados cadastrais públicos. CNAE indica atividade declarada, não comprova incorporação, estoque ou venda de imóveis novos."
    }, on_conflict="code").execute().data[0]
    sb.table("connector_registry").upsert({
        "code": "rfb_cnpj_bulk", "name": "Importador de arquivos públicos CNPJ",
        "source_id": source["id"], "connector_type": "bulk_download",
        "implementation_key": "radar_worker.cnpj_importer", "status": "ready",
        "configuration": {"municipalities": sorted(municipality_ids), "cnae_filter": sorted(RELEVANT_CNAES), "mode": "manual_file_import"}
    }, on_conflict="code").execute()

    started = datetime.now(timezone.utc).isoformat()
    run = sb.table("collection_runs").insert({
        "source_id": source["id"], "trigger_type": "manual_import",
        "status": "running", "started_at": started,
        "metadata": {"connector": "rfb_cnpj_bulk", "input_directory": directory.name, "eligible_establishments": len(entities)}
    }).execute().data[0]

    totals = {"new": 0, "changed": 0, "cnaes": 0, "raw": 0}
    try:
        for batch in chunks(entities):
            company_rows = []
            for e in batch:
                company_rows.append({
                    "cnpj": e.cnpj, "cnpj_root": e.cnpj_root, "legal_name": e.legal_name,
                    "trade_name": e.trade_name, "company_status": e.company_status,
                    "primary_cnae": e.primary_cnae, "secondary_cnaes": e.secondary_cnaes,
                    "address": e.address, "municipality_id": municipality_ids[e.municipality_ibge],
                    "phone": e.phone, "email": e.email, "legal_nature": e.legal_nature,
                    "opening_date": e.opening_date, "registration_source": SOURCE_CODE,
                    "discovery_status": "candidate", "company_roles": ["cnae_candidate"],
                    "data_quality_score": 40,
                })
            upserted = sb.table("companies").upsert(company_rows, on_conflict="cnpj").execute().data
            cnae_rows, raw_rows = [], []
            for e, company in zip(batch, upserted):
                all_codes = [(e.primary_cnae, True)] + [(code, False) for code in e.secondary_cnaes]
                for code, primary in all_codes:
                    if code:
                        cnae_rows.append({"company_id": company["id"], "cnae_code": code, "is_primary": primary, "source_id": source["id"]})
                payload = {
                    "cnpj": e.cnpj, "cnpj_root": e.cnpj_root, "legal_name": e.legal_name,
                    "trade_name": e.trade_name, "company_status": e.company_status,
                    "primary_cnae": e.primary_cnae, "secondary_cnaes": e.secondary_cnaes,
                    "address": e.address, "municipality_ibge": e.municipality_ibge,
                    "opening_date": e.opening_date, "legal_nature": e.legal_nature,
                }
                raw_rows.append({
                    "source_id": source["id"], "collection_run_id": run["id"],
                    "external_id": e.cnpj, "record_type": "cnpj_establishment",
                    "source_url": "https://dadosabertos.rfb.gov.br/CNPJ/",
                    "payload": payload,
                    "payload_hash": hashlib.sha256(json.dumps(payload, sort_keys=True, ensure_ascii=False).encode()).hexdigest(),
                })
            if cnae_rows:
                sb.table("company_cnaes").upsert(cnae_rows, on_conflict="company_id,cnae_code").execute()
            raw_inserted = sb.table("raw_records").insert(raw_rows).execute().data
            source_links = []
            for company, raw_record in zip(upserted, raw_inserted):
                source_links.append({
                    "company_id": company["id"],
                    "raw_record_id": raw_record["id"],
                    "source_id": source["id"],
                    "source_url": "https://dadosabertos.rfb.gov.br/CNPJ/",
                    "evidence_note": "Registro cadastral importado da base pública CNPJ; atividade declarada não comprova atuação imobiliária comercial."
                })
            if source_links:
                sb.table("company_source_records").insert(source_links).execute()
            totals["cnaes"] += len(cnae_rows)
            totals["raw"] += len(raw_inserted)
            totals["changed"] += len(upserted)

        sb.table("collection_runs").update({
            "status": "success", "finished_at": datetime.now(timezone.utc).isoformat(),
            "records_seen": len(selected), "records_new": totals["new"],
            "records_changed": totals["changed"],
            "metadata": {"connector": "rfb_cnpj_bulk", "companies_upserted": totals["changed"], "cnae_rows": totals["cnaes"], "raw_records": totals["raw"]}
        }).eq("id", run["id"]).execute()
    except Exception as exc:
        sb.table("collection_runs").update({
            "status": "failed", "finished_at": datetime.now(timezone.utc).isoformat(),
            "error_message": str(exc)[:2000],
        }).eq("id", run["id"]).execute()
        raise
    print(f"Importação concluída. Empresas/estabelecimentos processados: {totals['changed']}; CNAEs: {totals['cnaes']}; registros brutos: {totals['raw']}.")
    print("Atenção: todos permanecem como candidate; a importação não verifica atuação comercial nem empreendimentos.")


def main():
    parser = argparse.ArgumentParser(description="Radar Imobiliário PB — importador da base aberta CNPJ/RFB")
    parser.add_argument("--directory", required=True, help="Pasta contendo CSVs extraídos da Receita Federal")
    parser.add_argument("--apply", action="store_true", help="Grava no Supabase; sem esta opção roda apenas simulação")
    parser.add_argument("--limit", type=int, default=None, help="Limita registros para teste controlado")
    args = parser.parse_args()
    if args.limit is not None and args.limit < 1:
        parser.error("--limit deve ser maior que zero")
    run_import(Path(args.directory), args.apply, args.limit)


if __name__ == "__main__":
    main()
