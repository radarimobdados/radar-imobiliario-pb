import unittest
from radar_worker.cnpj_importer import (
    normalize_cnae, parse_date, build_establishment,
    _company_payload, _raw_payload, _changed_fields, _plan_cnae_reconciliation, RELEVANT_CNAES,
)


class CnpjImporterTests(unittest.TestCase):
    def setUp(self):
        row = [
            "12345678", "0001", "99", "1", "NOME FANTASIA", "02",
            "20240101", "00", "", "", "20200101", "4110700",
            "4120400,6810201", "RUA", "DAS FLORES", "10", "SALA 2",
            "CENTRO", "58000000", "PB", "2051", "83", "33334444",
            "", "", "", "CONTATO@EXEMPLO.COM", "", "",
        ]
        self.entity = build_establishment(
            row, "2507507",
            {"12345678": {"legal_name": "EMPRESA TESTE LTDA", "legal_nature": "2062", "company_size": "05"}},
        )

    def test_cnae_filter_includes_land_subdivision_and_excludes_rental(self):
        self.assertIn("6810203", RELEVANT_CNAES)
        self.assertIn("6810201", RELEVANT_CNAES)
        self.assertNotIn("6810202", RELEVANT_CNAES)
        self.assertNotIn("6821802", RELEVANT_CNAES)

    def test_normalize_cnae(self):
        self.assertEqual(normalize_cnae("41.10-7/00"), "4110700")

    def test_parse_date(self):
        self.assertEqual(parse_date("20240131"), "2024-01-31")
        self.assertIsNone(parse_date("00000000"))
        self.assertIsNone(parse_date("20240231"))

    def test_build_establishment(self):
        self.assertEqual(self.entity.cnpj, "12345678000199")
        self.assertEqual(self.entity.municipality_ibge, "2507507")
        self.assertEqual(self.entity.primary_cnae, "4110700")
        self.assertNotIn("4110700", self.entity.secondary_cnaes)
        self.assertEqual(self.entity.email, "contato@exemplo.com")

    def test_build_establishment_supports_alphanumeric_cnpj(self):
        row = [
            "AB345678", "000A", "08", "1", "NOME FANTASIA", "02",
            "20240101", "00", "", "", "20200101", "4110700",
            "4120400", "RUA", "DAS FLORES", "10", "SALA 2",
            "CENTRO", "58000000", "PB", "2051", "83", "33334444",
            "", "", "", "CONTATO@EXEMPLO.COM", "", "",
        ]
        entity = build_establishment(
            row, "2507507",
            {"AB345678": {"legal_name": "EMPRESA ALFANUMERICA LTDA", "legal_nature": "2062", "company_size": "05"}},
        )
        self.assertEqual(entity.cnpj, "AB345678000A08")
        self.assertEqual(entity.cnpj_root, "AB345678")

    def test_company_payload_does_not_contain_manual_review_fields(self):
        payload = _company_payload(self.entity, "municipality-uuid")
        self.assertNotIn("discovery_status", payload)
        self.assertNotIn("company_roles", payload)
        self.assertNotIn("notes", payload)

    def test_change_detection_counts_only_real_differences(self):
        payload = _company_payload(self.entity, "municipality-uuid")
        self.assertEqual(_changed_fields(payload, payload), {})
        changed = dict(payload, phone="(83) 99999-0000")
        self.assertEqual(_changed_fields(payload, changed), {"phone": "(83) 99999-0000"})


    def test_cnae_reconciliation_changes_primary_and_removes_stale_codes(self):
        existing = [
            {"id": "old-primary", "company_id": "company-1", "cnae_code": "4110700",
             "is_primary": True, "source_id": "source-1"},
            {"id": "stale", "company_id": "company-1", "cnae_code": "6810201",
             "is_primary": False, "source_id": "source-1"},
        ]
        desired = [
            {"company_id": "company-1", "cnae_code": "4110700",
             "is_primary": False, "source_id": "source-1"},
            {"company_id": "company-1", "cnae_code": "4120400",
             "is_primary": True, "source_id": "source-1"},
        ]
        plan = _plan_cnae_reconciliation(existing, desired, "source-1")
        self.assertEqual(plan["update"], [{"id": "old-primary", "is_primary": False}])
        self.assertEqual(plan["delete_ids"], ["stale"])
        self.assertEqual(plan["insert"], [desired[1]])

    def test_cnae_reconciliation_is_empty_when_unchanged(self):
        rows = [{"id": "row-1", "company_id": "company-1", "cnae_code": "4110700",
                 "is_primary": True, "source_id": "source-1"}]
        plan = _plan_cnae_reconciliation(rows, [
            {"company_id": "company-1", "cnae_code": "4110700",
             "is_primary": True, "source_id": "source-1"}
        ], "source-1")
        self.assertEqual(plan, {"insert": [], "update": [], "delete_ids": []})


    def test_cnae_reconciliation_preserves_manual_rows(self):
        existing = [
            {"id": "manual", "company_id": "company-1", "cnae_code": "4110700",
             "is_primary": True, "source_id": "manual-review"},
            {"id": "rfb", "company_id": "company-1", "cnae_code": "6810201",
             "is_primary": False, "source_id": "source-1"},
        ]
        desired = [
            {"company_id": "company-1", "cnae_code": "4110700",
             "is_primary": True, "source_id": "source-1"},
            {"company_id": "company-1", "cnae_code": "4120400",
             "is_primary": True, "source_id": "source-1"},
        ]
        plan = _plan_cnae_reconciliation(existing, desired, "source-1")
        self.assertEqual(plan["delete_ids"], ["rfb"])
        self.assertEqual(plan["insert"], [desired[1]])
        self.assertEqual(plan["update"], [])

    def test_raw_payload_is_stable_and_has_source_identity(self):
        payload = _raw_payload(self.entity)
        self.assertEqual(payload["cnpj"], "12345678000199")
        self.assertEqual(payload["municipality_ibge"], "2507507")\n        versioned = _raw_payload(self.entity, "2026-11")\n        self.assertEqual(versioned["rfb_competence"], "2026-11")


if __name__ == "__main__":
    unittest.main()
