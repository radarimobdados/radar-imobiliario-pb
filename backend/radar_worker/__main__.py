import os
import sys
from datetime import datetime, timezone
from dotenv import load_dotenv
from supabase import create_client

load_dotenv()

def client():
    url = os.getenv("SUPABASE_URL")
    key = os.getenv("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise RuntimeError("Configure SUPABASE_URL e SUPABASE_SERVICE_ROLE_KEY no .env do backend.")
    return create_client(url, key)

def health():
    sb = client()
    rows = sb.table("municipalities").select("ibge_code,name").order("name").execute()
    print(f"Conexão OK. Municípios cadastrados: {len(rows.data)}")
    for row in rows.data:
        print(f"- {row['name']} ({row['ibge_code']})")

def register_run():
    sb = client()
    result = sb.table("collection_runs").insert({
        "trigger_type": "manual_test",
        "status": "success",
        "started_at": datetime.now(timezone.utc).isoformat(),
        "finished_at": datetime.now(timezone.utc).isoformat(),
        "metadata": {"message": "Execução de teste do worker; nenhum coletor de fonte executado."}
    }).execute()
    print("Execução de teste registrada:", result.data[0]["id"])

if __name__ == "__main__":
    command = sys.argv[1] if len(sys.argv) > 1 else "health"
    if command == "health":
        health()
    elif command == "register-test-run":
        register_run()
    else:
        raise SystemExit("Comandos: health | register-test-run")
