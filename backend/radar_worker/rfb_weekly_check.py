"""Weekly read-only RFB CNPJ source check with durable Supabase run history.

This job detects a new monthly competence. It does not download national ZIPs
or import company data; importing is a separate guarded step.
"""
from __future__ import annotations

import json
import os
from datetime import datetime, timezone

from radar_worker.rfb_discovery import discover
from radar_worker.cnpj_importer import supabase_client, SOURCE_CODE


def run() -> dict:
    competence, items = discover()
    sb = supabase_client()

    source_rows = (
        sb.table("sources")
        .select("id")
        .eq("code", SOURCE_CODE)
        .limit(1)
        .execute()
        .data
        or []
    )
    if not source_rows:
        raise RuntimeError("Fonte RFB_CNPJ_PUBLICO não cadastrada no Supabase.")
    source_id = source_rows[0]["id"]

    history = (
        sb.table("collection_runs")
        .select("id,metadata,status,created_at")
        .eq("source_id", source_id)
        .eq("status", "success")
        .order("created_at", desc=True)
        .limit(100)
        .execute()
        .data
        or []
    )

    imported_competences = {
        str(row.get("metadata", {}).get("rfb_competence"))
        for row in history
        if row.get("metadata", {}).get("data_imported") is True
        and row.get("metadata", {}).get("rfb_competence")
    }
    already_imported = competence in imported_competences

    started = datetime.now(timezone.utc).isoformat()
    run_row = (
        sb.table("collection_runs")
        .insert({
            "source_id": source_id,
            "trigger_type": "scheduled",
            "status": "running",
            "started_at": started,
            "metadata": {
                "connector": "rfb_weekly_check",
                "rfb_competence": competence,
                "data_imported": False,
                "discovery_only": True,
            },
        })
        .execute()
        .data[0]
    )

    file_summary = [
        {
            "name": item.name,
            "size_bytes": item.size_bytes,
            "modified": item.modified,
        }
        for item in items
    ]
    metadata = {
        "connector": "rfb_weekly_check",
        "rfb_competence": competence,
        "data_imported": False,
        "discovery_only": True,
        "import_required": not already_imported,
        "already_imported": already_imported,
        "zip_count": len(items),
        "compressed_bytes_listed": sum(
            item.size_bytes or 0 for item in items
        ),
        "files": file_summary,
        "checked_at": datetime.now(timezone.utc).isoformat(),
    }

    sb.table("collection_runs").update({
        "status": "success",
        "finished_at": datetime.now(timezone.utc).isoformat(),
        "records_seen": len(items),
        "metadata": metadata,
    }).eq("id", run_row["id"]).execute()

    sb.table("source_endpoints").update({
        "last_checked_at": datetime.now(timezone.utc).isoformat(),
    }).eq("source_id", source_id).execute()

    sb.table("connector_registry").update({
        "last_success_at": datetime.now(timezone.utc).isoformat(),
        "last_error": None,
    }).eq("code", "rfb_cnpj_bulk").execute()

    print(json.dumps(metadata, ensure_ascii=False, indent=2))
    if not already_imported:
        print(
            "NOVA COMPETÊNCIA DETECTADA: a importação ainda não foi executada. "
            "O monitor semanal não baixa ZIPs nem altera empresas."
        )
    else:
        print("Competência já importada; nenhuma reimportação necessária.")
    return metadata


if __name__ == "__main__":
    run()
