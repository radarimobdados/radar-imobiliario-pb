import unittest
from radar_worker.cnpj_importer import normalize_cnae, parse_date, build_establishment

class CnpjImporterTests(unittest.TestCase):
    def test_normalize_cnae(self):
        self.assertEqual(normalize_cnae("41.10-7/00"), "4110700")

    def test_parse_date(self):
        self.assertEqual(parse_date("20240131"), "2024-01-31")
        self.assertIsNone(parse_date("00000000"))
        self.assertIsNone(parse_date("20240231"))

    def test_build_establishment(self):
        row = ["12345678", "0001", "99", "1", "NOME FANTASIA", "02", "20240101", "00", "", "", "20200101", "4110700", "4120400,6810201", "RUA", "DAS FLORES", "10", "SALA 2", "CENTRO", "58000000", "PB", "2051", "83", "33334444", "", "", "", "CONTATO@EXEMPLO.COM", "", ""]
        item = build_establishment(row, "2507507", {"12345678": {"legal_name": "EMPRESA TESTE LTDA", "legal_nature": "2062", "company_size": "05"}})
        self.assertEqual(item.cnpj, "12345678000199")
        self.assertEqual(item.municipality_ibge, "2507507")
        self.assertEqual(item.primary_cnae, "4110700")
        self.assertEqual(item.email, "contato@exemplo.com")

if __name__ == "__main__":
    unittest.main()
