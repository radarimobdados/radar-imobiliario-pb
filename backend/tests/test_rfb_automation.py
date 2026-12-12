import unittest
import tempfile
import zipfile
from pathlib import Path
from unittest.mock import patch
from radar_worker import rfb_automation
from radar_worker.rfb_automation import municipality_map
from radar_worker.cnpj_importer import DEFAULT_RFB_MUNICIPALITIES

class RfbAutomationTests(unittest.TestCase):
    def test_reads_extensionless_member_inside_zip(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "Empresas0.zip"
            with zipfile.ZipFile(path, "w") as archive:
                archive.writestr("K3241.K03200Y0.D60711.EMPRECSV", "12345678;EMPRESA TESTE;2062;x;x;05\\n")
            rows = list(rfb_automation.iter_csv_from_zip(path))
        self.assertEqual(rows[0][0], "12345678")
        self.assertEqual(rows[0][1], "EMPRESA TESTE")

    def test_discovers_latest_month_from_public_webdav(self):
        root_xml = b"""<?xml version="1.0"?><d:multistatus xmlns:d="DAV:">
          <d:response><d:href>/public.php/dav/files/token/CNPJ/</d:href></d:response>
          <d:response><d:href>/public.php/dav/files/token/CNPJ/2026-10/</d:href></d:response>
          <d:response><d:href>/public.php/dav/files/token/CNPJ/2026-11/</d:href></d:response>
        </d:multistatus>"""
        month_xml = b"""<?xml version="1.0"?><d:multistatus xmlns:d="DAV:">
          <d:response><d:href>/public.php/dav/files/token/CNPJ/2026-11/</d:href></d:response>
          <d:response><d:href>/public.php/dav/files/token/CNPJ/2026-11/Estabelecimentos0.zip</d:href></d:response>
          <d:response><d:href>/public.php/dav/files/token/CNPJ/2026-11/Empresas0.zip</d:href></d:response>
          <d:response><d:href>/public.php/dav/files/token/CNPJ/2026-11/Socios0.zip</d:href></d:response>
        </d:multistatus>"""
        with patch.object(rfb_automation, "WEBDAV_ROOT", "https://example.test/CNPJ/"):
            with patch.object(rfb_automation, "propfind", side_effect=[root_xml, month_xml]):
                month, links = rfb_automation.discover_webdav_source()
        self.assertIn("2026-11", month)
        self.assertEqual(len(links), 2)
        self.assertTrue(any("Estabelecimentos0.zip" in link for link in links))
        self.assertTrue(any("Empresas0.zip" in link for link in links))

    def test_default_municipalities_are_five(self):
        self.assertEqual(municipality_map(), DEFAULT_RFB_MUNICIPALITIES)
        self.assertEqual(len(municipality_map()), 5)

if __name__ == "__main__":
    unittest.main()
