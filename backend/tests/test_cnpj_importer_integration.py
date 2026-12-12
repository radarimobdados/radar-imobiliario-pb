import csv
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from radar_worker import cnpj_importer


class Result:
    def __init__(self, data=None):
        self.data = data or []


class FakeQuery:
    def __init__(self, db, table):
        self.db = db
        self.table_name = table
        self.action = "select"
        self.payload = None
        self.filters = {}

    def select(self, *_args):
        self.action = "select"
        return self

    def in_(self, key, values):
        self.filters[key] = set(values)
        return self

    def eq(self, key, value):
        self.filters[key] = value
        return self

    def limit(self, _value):
        return self

    def upsert(self, payload, on_conflict=None, ignore_duplicates=False):
        self.action = "upsert"
        self.payload = payload
        self.ignore_duplicates = ignore_duplicates
        return self

    def insert(self, payload):
        self.action = "insert"
        self.payload = payload
        return self

    def update(self, payload):
        self.action = "update"
        self.payload = payload
        return self

    def delete(self):
        self.action = "delete"
        return self

    def execute(self):
        rows = self.db.rows.setdefault(self.table_name, [])
        if self.action == "select":
            result = rows
            for key, value in self.filters.items():
                if isinstance(value, set):
                    result = [r for r in result if r.get(key) in value]
                else:
                    result = [r for r in result if r.get(key) == value]
            return Result([dict(r) for r in result])

        payloads = self.payload if isinstance(self.payload, list) else [self.payload]
        returned = []
        if self.action == "insert":
            for item in payloads:
                row = dict(item)
                row.setdefault("id", f"{self.table_name}-{len(rows)+1}")
                rows.append(row)
                returned.append(dict(row))
        elif self.action == "upsert":
            for item in payloads:
                row = dict(item)
                key_field = {
                    "companies": "cnpj",
                    "raw_records": None,
                    "company_source_records": None,
                    "sources": "code",
                    "connector_registry": "code",
                }.get(self.table_name)
                existing = None
                if self.table_name == "raw_records":
                    existing = next((r for r in rows if all(r.get(k) == row.get(k) for k in (
                        "source_id", "external_id", "record_type", "payload_hash"
                    ))), None)
                elif self.table_name == "company_source_records":
                    existing = next((r for r in rows if r.get("company_id") == row.get("company_id")
                                     and r.get("raw_record_id") == row.get("raw_record_id")), None)
                elif key_field:
                    existing = next((r for r in rows if r.get(key_field) == row.get(key_field)), None)
                if existing:
                    if not getattr(self, "ignore_duplicates", False):
                        existing.update(row)
                        returned.append(dict(existing))
                else:
                    row.setdefault("id", f"{self.table_name}-{len(rows)+1}")
                    rows.append(row)
                    returned.append(dict(row))
        elif self.action == "update":
            for row in rows:
                if all(
                    row.get(k) in v if isinstance(v, set) else row.get(k) == v
                    for k, v in self.filters.items()
                ):
                    row.update(self.payload)
                    returned.append(dict(row))
        elif self.action == "delete":
            kept = []
            for row in rows:
                matches = all(
                    row.get(k) in v if isinstance(v, set) else row.get(k) == v
                    for k, v in self.filters.items()
                )
                if not matches:
                    kept.append(row)
            self.db.rows[self.table_name] = kept
        return Result(returned)


class FakeSupabase:
    def __init__(self):
        self.rows = {
            "municipalities": [{"id": "mun-jp", "ibge_code": "2507507"}],
            "companies": [],
            "company_cnaes": [],
            "sources": [],
            "connector_registry": [],
            "collection_runs": [],
            "raw_records": [],
            "company_source_records": [],
            "source_endpoints": [{"id": "endpoint-rfb", "source_id": "sources-1", "code": "public_webdav_metadata"}],
        }

    def table(self, name):
        return FakeQuery(self, name)


class ImporterIntegrationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.directory = Path(self.temp.name)
        establishment = [
            "12345678", "0001", "99", "1", "FANTASIA", "02",
            "20240101", "00", "", "", "20200101", "4110700",
            "4120400,6810201", "RUA", "DAS FLORES", "10", "SALA 2",
            "CENTRO", "58000000", "PB", "2051", "83", "33334444",
            "", "", "", "CONTATO@EXEMPLO.COM", "", "",
        ]
        company = ["12345678", "EMPRESA TESTE LTDA", "2062", "x", "x", "05"]
        with (self.directory / "Estabelecimentos0.csv").open("w", encoding="latin-1", newline="") as f:
            csv.writer(f, delimiter=";").writerow(establishment)
        with (self.directory / "Empresas0.csv").open("w", encoding="latin-1", newline="") as f:
            csv.writer(f, delimiter=";").writerow(company)
        self.db = FakeSupabase()

    def tearDown(self):
        self.temp.cleanup()

    def test_two_imports_are_idempotent_and_preserve_manual_review_data(self):
        with patch.object(cnpj_importer, "supabase_client", return_value=self.db):
            first = cnpj_importer.run_import(
                self.directory, apply=True, competence="2026-11", trigger_type="scheduled"
            )
            self.assertEqual(first["new"], 1)
            company = self.db.rows["companies"][0]
            company["discovery_status"] = "verified"
            company["company_roles"] = ["developer"]
            company["notes"] = "Revisado manualmente"
            self.db.rows["company_cnaes"].append({
                "id": "manual-cnae",
                "company_id": company["id"],
                "cnae_code": "9999999",
                "is_primary": False,
                "source_id": "manual",
            })

            second = cnpj_importer.run_import(
                self.directory, apply=True, competence="2026-11", trigger_type="scheduled"
            )

        self.assertEqual(second["new"], 0)
        self.assertEqual(second["changed"], 0)
        self.assertEqual(second["unchanged"], 1)
        self.assertEqual(len(self.db.rows["companies"]), 1)
        self.assertEqual(len(self.db.rows["raw_records"]), 1)
        self.assertEqual(len(self.db.rows["company_source_records"]), 1)
        self.assertEqual(company["discovery_status"], "verified")
        self.assertEqual(company["company_roles"], ["developer"])
        self.assertEqual(company["notes"], "Revisado manualmente")
        self.assertTrue(any(r["id"] == "manual-cnae" for r in self.db.rows["company_cnaes"]))
        self.assertEqual(self.db.rows["raw_records"][0]["payload"]["rfb_competence"], "2026-11")


    def test_new_competence_keeps_a_new_raw_snapshot(self):
        with patch.object(cnpj_importer, "supabase_client", return_value=self.db):
            cnpj_importer.run_import(
                self.directory, apply=True, competence="2026-10", trigger_type="scheduled"
            )
            second = cnpj_importer.run_import(
                self.directory, apply=True, competence="2026-11", trigger_type="scheduled"
            )

        self.assertEqual(second["new"], 0)
        self.assertEqual(second["unchanged"], 1)
        self.assertEqual(len(self.db.rows["companies"]), 1)
        self.assertEqual(len(self.db.rows["raw_records"]), 2)
        self.assertEqual(len(self.db.rows["company_source_records"]), 2)
        competences = {
            row["payload"]["rfb_competence"] for row in self.db.rows["raw_records"]
        }
        self.assertEqual(competences, {"2026-10", "2026-11"})


if __name__ == "__main__":
    unittest.main()
