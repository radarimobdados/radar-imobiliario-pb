"""Weekly RFB competence check and guarded monthly import."""
from __future__ import annotations

import json
from datetime import datetime, timezone

from radar_worker.rfb_discovery import discover
from radar_worker.cnpj_importer import supabase_client, SOURCE_CODE


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


def run() -> dict:
    competence, items = discover()
    sb = supabase_client()
    source_rows = (
        sb.table("sources").select("id").eq("code", SOURCE_CODE)
        .limit(1).execute().data or []
    )
    if not source_rows:
        raise RuntimeError("Fonte RFB_CNPJ_PUBLICO não cadastrada no Supabase.")
    source_id = source_rows[0]["id"]

    endpoint_rows = (
        sb.table("source_endpoints").select("id")
        .eq("source_id", source_id).eq("code", "public_webdav_metadata")
        .limit(1).execute().data or []
    )
    if not endpoint_rows:
        raise RuntimeError("Endpoint WebDAV público da RFB não cadastrado.")
    endpoint_id = endpoint_rows[0]["id"]

    history = (
        sb.table("collection_runs")
        .select("id,metadata,status,created_at")
        .eq("source_id", source_id).eq("status", "success")
        .order("created_at", desc=True).limit(200).execute().data or []
    )
    imported = {
        str(row.get("metadata", {}).get("rfb_competence"))
        for row in history
        if row.get("metadata", {}).get("data_imported") is True
        and row.get("metadata", {}).get("rfb_competence")
    }
    already_imported = competence in imported

    started_at = _now()
    run_row = sb.table("collection_runs").insert({
        "source_id": source_id,
        "endpoint_id": endpoint_id,
        "trigger_type": "scheduled",
        "status": "running",
        "started_at": started_at,
        "metadata": {
            "connector": "rfb_weekly_check",
            "rfb_competence": competence,
            "data_imported": False,
            "discovery_only": True,
            "import_required": not already_imported,
        },
    }).execute().data[0]

    metadata = {
        "connector": "rfb_weekly_check",
        "rfb_competence": competence,
        "data_imported": False,
        "discovery_only": True,
        "import_required": not already_imported,
        "already_imported": already_imported,
        "zip_count": len(items),
        "compressed_bytes_listed": sum(item.size_bytes or 0 for item in items),
        "files": [
            {"name": item.name, "size_bytes": item.size_bytes, "modified": item.modified}
            for item in items
        ],
        "checked_at": started_at,
    }

    try:
        imported_result = None
        if not already_imported:
            print("Nova competência detectada; iniciando importação seletiva.")
            from radar_worker.rfb_monthly_import import run as import_monthly
            imported_result = import_monthly(competence, items)
            metadata["data_imported"] = True
            metadata["discovery_only"] = False
            metadata["import_result"] = imported_result
        else:
            print("Competência já importada; nenhuma reimportação necessária.")

        finished_at = _now()
        metadata["finished_at"] = finished_at
        sb.table("collection_runs").update({
            "status": "success",
            "finished_at": finished_at,
            "records_seen": (
                imported_result.get("establishments_imported", 0)
                if imported_result else 0
            ),
            "records_new": imported_result.get("new", 0) if imported_result else 0,
            "records_changed": imported_result.get("changed", 0) if imported_result else 0,
            "metadata": metadata,
        }).eq("id", run_row["id"]).execute()

        sb.table("source_endpoints").update({
            "last_checked_at": finished_at,
        }).eq("id", endpoint_id).execute()
        sb.table("connector_registry").update({
            "last_success_at": finished_at,
            "last_error_at": None,
            "last_error": None,
        }).eq("code", "rfb_cnpj_bulk").execute()

        print(json.dumps(metadata, ensure_ascii=False, indent=2))
        return metadata

    except Exception as exc:
        failed_at = _now()
        metadata["data_imported"] = False
        metadata["import_failed"] = True
        metadata["error"] = str(exc)[:2000]
        sb.table("collection_runs").update({
            "status": "failed",
            "finished_at": failed_at,
            "error_message": str(exc)[:2000],
            "metadata": metadata,
        }).eq("id", run_row["id"]).execute()
        sb.table("connector_registry").update({
            "last_error_at": failed_at,
            "last_error": str(exc)[:2000],
        }).eq("code", "rfb_cnpj_bulk").execute()
        raise


if __name__ == "__main__":
    run()
