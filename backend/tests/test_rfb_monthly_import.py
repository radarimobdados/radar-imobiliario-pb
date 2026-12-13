import csv
import os
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

from radar_worker import rfb_monthly_import


class MonthlyImportTests(unittest.TestCase):
    @staticmethod
    def establishment_row():
        row = [""] * 30
        row[0] = "12345678"
        row[1] = "0001"
        row[2] = "99"
        row[3] = "1"
        row[4] = "FANTASIA"
        row[5] = "02"
        row[10] = "20200101"
        row[11] = "4110700"
        row[12] = "4120400"
        row[13] = "RUA"
        row[14] = "DAS FLORES"
        row[15] = "10"
        row[17] = "CENTRO"
        row[18] = "58000000"
        row[19] = "PB"
        row[20] = "2051"
        row[21] = "83"
        row[22] = "33334444"
        row[26] = "CONTATO@EXEMPLO.COM"
        return row

    @staticmethod
    def company_row():
        return ["12345678", "EMPRESA TESTE LTDA", "2062", "x", "x", "05"]

    def test_weekly_pipeline_filters_establishments_and_company_roots(self):
        items = [
            type("RemoteItem", (), {"name": "Estabelecimentos0.zip", "href": "https://example.test/e", "size_bytes": 100, "modified": None})(),
            type("RemoteItem", (), {"name": "Empresas0.zip", "href": "https://example.test/c", "size_bytes": 100, "modified": None})(),
        ]

        def fake_download(item, target, token, **kwargs):
            with zipfile.ZipFile(target, "w") as archive:
                if item.name.startswith("Estabelecimentos"):
                    archive.writestr("ESTABELE", ";".join(self.establishment_row()) + "\\n")
                else:
                    archive.writestr("EMPRECSV", ";".join(self.company_row()) + "\\n")
            return target.stat().st_size

        captured = {}

        def fake_run_import(directory, apply, competence, trigger_type):
            captured["apply"] = apply
            captured["competence"] = competence
            captured["trigger_type"] = trigger_type
            with (directory / "Estabelecimentos0.csv").open(encoding="latin-1", newline="") as source:
                captured["establishments"] = list(csv.reader(source, delimiter=";"))
            with (directory / "Empresas0.csv").open(encoding="latin-1", newline="") as source:
                captured["companies"] = list(csv.reader(source, delimiter=";"))
            return {"new": 1, "changed": 0, "unchanged": 0}

        with patch.dict(os.environ, {"RFB_SHARE_TOKEN": "test-token"}), \
             patch.object(rfb_monthly_import, "discover", return_value=("2026-11", items)), \
             patch.object(rfb_monthly_import, "_download", side_effect=fake_download), \
             patch.object(rfb_monthly_import, "run_import", side_effect=fake_run_import):
            result = rfb_monthly_import.run()

        self.assertEqual(result["rfb_competence"], "2026-11")
        self.assertEqual(result["establishments_imported"], 1)
        self.assertEqual(result["company_roots_resolved"], 1)
        self.assertTrue(captured["apply"])
        self.assertEqual(captured["competence"], "2026-11")
        self.assertEqual(captured["trigger_type"], "scheduled")
        self.assertEqual(len(captured["establishments"]), 1)
        self.assertEqual(captured["companies"][0][0], "12345678")


    def test_download_retries_after_transient_network_error(self):
        from unittest.mock import MagicMock
        import urllib.error

        item = type("RemoteItem", (), {
            "name": "Empresas0.zip",
            "href": "https://arquivos.receitafederal.gov.br/public.php/webdav/2026-11/Empresas0.zip",
            "size_bytes": 4,
            "modified": None,
        })()
        response = MagicMock()
        response.headers = {"Content-Length": "4"}
        response.read = MagicMock(side_effect=[b"data", b""])
        response.__enter__.return_value = response
        response.__exit__.return_value = False

        with patch.object(rfb_monthly_import.urllib.request, "urlopen",
                          side_effect=[urllib.error.URLError("temporário"), response]), \
             patch.object(rfb_monthly_import.time, "sleep"):
            target = Path("download_retry_test.zip")
            try:
                rfb_monthly_import._download(item, target, "token")
                self.assertEqual(target.read_bytes(), b"data")
            finally:
                target.unlink(missing_ok=True)

    def test_zip_validation_rejects_corrupt_archive(self):
        target = Path("corrupt_test.zip")
        try:
            target.write_bytes(b"not a zip")
            with self.assertRaises(Exception):
                rfb_monthly_import._check_zip_size(target)
        finally:
            target.unlink(missing_ok=True)

    def test_cancels_when_zip_size_is_unknown(self):
        items = [
            type("RemoteItem", (), {"name": "Estabelecimentos0.zip", "href": "https://example.test/e", "size_bytes": None, "modified": None})(),
            type("RemoteItem", (), {"name": "Empresas0.zip", "href": "https://example.test/c", "size_bytes": 100, "modified": None})(),
        ]
        with patch.object(rfb_monthly_import, "discover", return_value=("2026-11", items)):
            with self.assertRaisesRegex(RuntimeError, "Tamanho de ZIP não informado"):
                rfb_monthly_import.run()


if __name__ == "__main__":
    unittest.main()
