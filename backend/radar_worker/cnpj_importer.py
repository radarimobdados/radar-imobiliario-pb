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
# Núcleo de incorporadores/loteadores e sinais complementares.
# Aluguel (6810202/6821802) é excluído do Radar, que trabalha somente com venda.
RELEVANT_CNAES = {
    "4110700",  # Incorporação de empreendimentos imobiliários
    "4120400",  # Construção de edifícios
    "6810201",  # Compra e venda de imóveis próprios
    "6810203",  # Loteamento de imóveis próprios
    "6821801",  # Corretagem na compra e venda e avaliação de imóveis
    "6822600",  # Gestão e administração da propriedade imobiliária
    "4299599",  # Obras de engenharia civil não especificadas / loteamento com benfeitorias
    "4213800",  # Obras de urbanização - ruas, praças e calçadas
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


def alphanumeric(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9]", "", value or "").upper()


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
            root = alphanumeric(row[0]).zfill(8)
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
            roots.add(alphanumeric(row[0]).zfill(8))
            seen += 1
            if limit and seen >= limit:
                return selected, roots
    return selected, roots


def build_establishment(row: list[str], ibge: str, master: dict[str, dict]) -> Establishment | None:
    root = alphanumeric(row[0]).zfill(8)
    order = alphanumeric(row[1]).zfill(4)
    dv = digits(row[2]).zfill(2)
    cnpj = root + order + dv
    company = master.get(root)
    if not company or not company.get("legal_name"):
        return None
    primary = normalize_cnae(row[11])
    secondary = sorted({normalize_cnae(x) for x in (row[12] or "").split(",") if normalize_cnae(x)} - {primary})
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
    key = os.getenv("SUPABASE_SECRET_KEY") or os.getenv("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise RuntimeError("Configure SUPABASE_URL e SUPABASE_SECRET_KEY no ambiente do backend. Nunca use essa chave no Flutter.")
    return create_client(url, key)


def _company_payload(e: Establishment, municipality_id: str) -> dict:
    return {
        "cnpj": e.cnpj, "cnpj_root": e.cnpj_root, "legal_name": e.legal_name,
        "trade_name": e.trade_name, "company_status": e.company_status,
        "primary_cnae": e.primary_cnae, "secondary_cnaes": e.secondary_cnaes,
        "address": e.address, "municipality_id": municipality_id,
        "phone": e.phone, "email": e.email, "legal_nature": e.legal_nature,
        "opening_date": e.opening_date, "registration_source": SOURCE_CODE,
    }


def _raw_payload(e: Establishment, competence: str | None = None) -> dict:
    return {
        "cnpj": e.cnpj, "cnpj_root": e.cnpj_root, "legal_name": e.legal_name,
        "trade_name": e.trade_name, "company_status": e.company_status,
        "primary_cnae": e.primary_cnae, "secondary_cnaes": e.secondary_cnaes,
        "address": e.address, "municipality_ibge": e.municipality_ibge,
        "opening_date": e.opening_date, "legal_nature": e.legal_nature,
        **({"rfb_competence": competence} if competence else {}),
    }


def _changed_fields(existing: dict, incoming: dict) -> dict:
    return {key: value for key, value in incoming.items() if existing.get(key) != value}



def _plan_cnae_reconciliation(
    existing_rows: list[dict], desired_rows: list[dict], source_id: str
) -> dict:
    """Reconcilia apenas CNAEs gerenciados por esta fonte, preservando dados manuais."""
    existing_all = {(r["company_id"], r["cnae_code"]): r for r in existing_rows}
    managed = {
        key: row for key, row in existing_all.items()
        if row.get("source_id") == source_id
    }
    desired = {(r["company_id"], r["cnae_code"]): r for r in desired_rows}
    inserts = [
        row for key, row in desired.items()
        if key not in existing_all
    ]
    updates = []
    deletes = []
    for key, row in managed.items():
        wanted = desired.get(key)
        if wanted is None:
            if row.get("id"):
                deletes.append(row["id"])
            continue
        changes = {}
        if row.get("is_primary") != wanted.get("is_primary"):
            changes["is_primary"] = wanted.get("is_primary")
        if changes and row.get("id"):
            updates.append({"id": row["id"], **changes})
    return {"insert": inserts, "update": updates, "delete_ids": deletes}


def run_import(directory: Path, apply: bool, limit: int | None = None, competence: str | None = None, trigger_type: str = "manual_import"):
    establishment_files = find_csv(directory, "Estabelecimentos")
    company_files = find_csv(directory, "Empresas")
    if not establishment_files or not company_files:
        raise FileNotFoundError("Não encontrei CSVs oficiais com prefixos 'Estabelecimentos' e 'Empresas'.")

    rfb_codes = load_rfb_codes()
    selected, roots = scan_establishments(establishment_files, rfb_codes, limit)
    master = load_company_master(company_files, roots)
    entities = [entity for row, ibge in selected if (entity := build_establishment(row, ibge, master))]
    # Um CNPJ pode aparecer mais de uma vez no arquivo; manter a última linha determinística.
    entities_by_cnpj = {entity.cnpj: entity for entity in entities}
    entities = [entities_by_cnpj[key] for key in sorted(entities_by_cnpj)]

    print(f"Arquivos de estabelecimentos: {len(establishment_files)} | arquivos de empresas: {len(company_files)}")
    print(f"Estabelecimentos elegíveis: {len(selected)} | CNPJs únicos completos: {len(entities)}")
    print("Municípios IBGE:", ", ".join(sorted({e.municipality_ibge for e in entities})))
    if not apply:
        print("SIMULAÇÃO: nenhum dado foi gravado. Use --apply para importar.")
        return {"new": 0, "changed": 0, "unchanged": 0, "cnaes": 0, "raw": 0}
    if not entities:
        print("Nenhum CNPJ elegível; nenhuma gravação realizada.")
        return {"new": 0, "changed": 0, "unchanged": 0, "cnaes": 0, "raw": 0}

    sb = supabase_client()
    municipality_rows = sb.table("municipalities").select("id,ibge_code").execute().data
    municipality_ids = {r["ibge_code"]: r["id"] for r in municipality_rows}
    missing = sorted({e.municipality_ibge for e in entities} - municipality_ids.keys())
    if missing:
        raise RuntimeError(f"Municípios ausentes no Supabase: {missing}. Nenhum registro foi importado.")

    source = sb.table("sources").upsert({
        "code": SOURCE_CODE, "name": "Receita Federal — Dados Abertos do CNPJ",
        "category": "government_registry", "base_url": "https://arquivos.receitafederal.gov.br/public.php/webdav/Dados/Cadastros/CNPJ/",
        "access_method": "bulk_download", "permission_status": "public_allowed",
        "reliability_level": 5, "default_frequency": "monthly",
        "notes": "Dados cadastrais públicos. CNAE indica atividade declarada, não comprova incorporação, estoque ou venda de imóveis novos."
    }, on_conflict="code").execute().data[0]

    endpoint_rows = sb.table("source_endpoints").select("id").eq(
        "source_id", source["id"]
    ).eq("code", "public_webdav_metadata").limit(1).execute().data or []
    if not endpoint_rows:
        raise RuntimeError("Endpoint público WebDAV da RFB não cadastrado; importação cancelada.")
    endpoint_id = endpoint_rows[0]["id"]

    sb.table("connector_registry").upsert({
        "code": "rfb_cnpj_bulk", "name": "Importador de arquivos públicos CNPJ",
        "source_id": source["id"], "connector_type": "bulk_download",
        "implementation_key": "radar_worker.cnpj_importer", "status": "ready",
        "configuration": {"municipalities": sorted(municipality_ids), "cnae_filter": sorted(RELEVANT_CNAES), "mode": "weekly_auto_if_new_competence", "schedule": "weekly_metadata_check", "import_policy": "only_on_new_monthly_competence", "automatic_company_import": True}
    }, on_conflict="code").execute()

    run = sb.table("collection_runs").insert({
        "source_id": source["id"], "endpoint_id": endpoint_id, "trigger_type": trigger_type,
        "status": "running", "started_at": datetime.now(timezone.utc).isoformat(),
        "metadata": {"connector": "rfb_cnpj_bulk", "input_directory": directory.name, "eligible_establishments": len(entities), "rfb_competence": competence, "data_imported": False}
    }).execute().data[0]

    totals = {"new": 0, "changed": 0, "unchanged": 0, "cnaes": 0, "raw": 0}
    try:
        for batch in chunks(entities):
            cnpjs = [e.cnpj for e in batch]
            existing_rows = sb.table("companies").select("*").in_("cnpj", cnpjs).execute().data
            existing_by_cnpj = {row["cnpj"]: row for row in existing_rows}
            company_ids: dict[str, str] = {}

            # Atualiza somente campos provenientes da Receita. Nunca altera discovery_status,
            # company_roles, notes, CRECI, website ou classificação/revisão humana.
            for entity in batch:
                incoming = _company_payload(entity, municipality_ids[entity.municipality_ibge])
                existing = existing_by_cnpj.get(entity.cnpj)
                if existing:
                    changes = _changed_fields(existing, incoming)
                    if changes:
                        changes["updated_at"] = datetime.now(timezone.utc).isoformat()
                        sb.table("companies").update(changes).eq("id", existing["id"]).execute()
                        totals["changed"] += 1
                    else:
                        totals["unchanged"] += 1
                    company_ids[entity.cnpj] = existing["id"]
                else:
                    new_row = {
                        **incoming,
                        "discovery_status": "candidate",
                        "company_roles": ["cnae_candidate"],
                        "data_quality_score": 40,
                    }
                    inserted = sb.table("companies").upsert(
                        new_row, on_conflict="cnpj", ignore_duplicates=True
                    ).execute().data or []
                    if inserted:
                        company_ids[entity.cnpj] = inserted[0]["id"]
                        totals["new"] += 1
                    else:
                        # Outra execução pode ter criado o CNPJ entre a leitura e a gravação.
                        reread = sb.table("companies").select("id").eq("cnpj", entity.cnpj).execute().data
                        if not reread:
                            raise RuntimeError(f"Não foi possível confirmar a empresa {entity.cnpj} após upsert.")
                        company_ids[entity.cnpj] = reread[0]["id"]
                        totals["unchanged"] += 1

            cnae_rows = []
            raw_rows = []
            for entity in batch:
                company_id = company_ids[entity.cnpj]
                all_codes = [(entity.primary_cnae, True)] + [(code, False) for code in entity.secondary_cnaes if code != entity.primary_cnae]
                for code, primary in all_codes:
                    if code:
                        cnae_rows.append({
                            "company_id": company_id, "cnae_code": code,
                            "is_primary": primary, "source_id": source["id"],
                        })
                payload = _raw_payload(entity, competence)
                payload_hash = hashlib.sha256(
                    json.dumps(payload, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
                ).hexdigest()
                raw_rows.append({
                    "source_id": source["id"], "collection_run_id": run["id"],
                    "external_id": entity.cnpj, "record_type": "cnpj_establishment",
                    "source_url": "https://arquivos.receitafederal.gov.br/public.php/webdav/Dados/Cadastros/CNPJ/",
                    "payload": payload, "payload_hash": payload_hash,
                })

            if cnae_rows or company_ids:
                existing_cnaes = sb.table("company_cnaes").select(
                    "id,company_id,cnae_code,is_primary,source_id"
                ).in_("company_id", list(company_ids.values())).execute().data or []
                cnae_plan = _plan_cnae_reconciliation(existing_cnaes, cnae_rows, source["id"])
                if cnae_plan["delete_ids"]:
                    sb.table("company_cnaes").delete().in_("id", cnae_plan["delete_ids"]).execute()
                for change in cnae_plan["update"]:
                    row_id = change.pop("id")
                    sb.table("company_cnaes").update(change).eq("id", row_id).execute()
                if cnae_plan["insert"]:
                    sb.table("company_cnaes").insert(cnae_plan["insert"]).execute()
            raw_result = sb.table("raw_records").upsert(
                raw_rows,
                on_conflict="source_id,external_id,record_type,payload_hash",
                ignore_duplicates=True,
            ).execute().data or []
            # Reconsulta o conjunto, pois ignore_duplicates pode não devolver linhas existentes.
            hashes = [row["payload_hash"] for row in raw_rows]
            raw_existing = sb.table("raw_records").select("id,external_id,payload_hash").eq(
                "source_id", source["id"]
            ).eq("record_type", "cnpj_establishment").in_("external_id", cnpjs).in_(
                "payload_hash", hashes
            ).execute().data
            raw_by_key = {(r["external_id"], r["payload_hash"]): r["id"] for r in raw_existing}
            link_rows = []
            for entity, raw in zip(batch, raw_rows):
                raw_id = raw_by_key.get((entity.cnpj, raw["payload_hash"]))
                if raw_id:
                    link_rows.append({
                        "company_id": company_ids[entity.cnpj], "raw_record_id": raw_id,
                        "source_id": source["id"],
                        "source_url": "https://arquivos.receitafederal.gov.br/public.php/webdav/Dados/Cadastros/CNPJ/",
                        "evidence_note": "Registro cadastral importado da base pública CNPJ; CNAE não comprova atuação imobiliária comercial.",
                    })
            if link_rows:
                sb.table("company_source_records").upsert(
                    link_rows, on_conflict="company_id,raw_record_id", ignore_duplicates=True
                ).execute()
            totals["cnaes"] += len(cnae_rows)
            totals["raw"] += len(raw_result)

        sb.table("collection_runs").update({
            "status": "success", "finished_at": datetime.now(timezone.utc).isoformat(),
            "records_seen": len(selected), "records_new": totals["new"],
            "records_changed": totals["changed"],
            "metadata": {
                "connector": "rfb_cnpj_bulk", "rfb_competence": competence, "data_imported": True, "companies_new": totals["new"],
                "companies_changed": totals["changed"], "companies_unchanged": totals["unchanged"],
                "cnae_rows_seen": totals["cnaes"], "raw_records_new": totals["raw"],
                "idempotency": "cnpj + source/external_id/record_type/payload_hash",
            }
        }).eq("id", run["id"]).execute()
    except Exception as exc:
        sb.table("collection_runs").update({
            "status": "failed", "finished_at": datetime.now(timezone.utc).isoformat(),
            "error_message": str(exc)[:2000],
        }).eq("id", run["id"]).execute()
        raise

    print(
        f"Importação concluída. Novas: {totals['new']}; alteradas: {totals['changed']}; "
        f"inalteradas: {totals['unchanged']}; novos registros brutos: {totals['raw']}."
    )
    print("Atenção: todos permanecem como candidate; CNAE não comprova atuação comercial nem empreendimentos.")
    return totals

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
