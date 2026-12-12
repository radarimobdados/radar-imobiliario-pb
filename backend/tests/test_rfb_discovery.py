import unittest
import os
from unittest.mock import patch
from radar_worker.rfb_discovery import _parse_items, discover, BASE_URL, ROOT_PATH


class RfbDiscoveryTests(unittest.TestCase):
    def test_parse_webdav_directory(self):
        xml = b'''<d:multistatus xmlns:d="DAV:"><d:response><d:href>/public.php/webdav/Dados/Cadastros/CNPJ/2026-11/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response></d:multistatus>'''
        items = _parse_items(xml, BASE_URL + ROOT_PATH)
        self.assertEqual(items[0].name, "2026-11")
        self.assertTrue(items[0].is_collection)

    @patch("radar_worker.rfb_discovery._propfind")
    def test_discover_latest_and_relevant_zip_files_only(self, mocked):
        root = b'''<d:multistatus xmlns:d="DAV:"><d:response><d:href>/public.php/webdav/Dados/Cadastros/CNPJ/2026-09/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response><d:response><d:href>/public.php/webdav/Dados/Cadastros/CNPJ/2026-10/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response></d:multistatus>'''
        month = b'''<d:multistatus xmlns:d="DAV:"><d:response><d:href>/public.php/webdav/Dados/Cadastros/CNPJ/2026-10/Empresas0.zip</d:href><d:propstat><d:prop><d:resourcetype/><d:getcontentlength>123</d:getcontentlength></d:prop></d:propstat></d:response><d:response><d:href>/public.php/webdav/Dados/Cadastros/CNPJ/2026-10/Estabelecimentos1.zip</d:href><d:propstat><d:prop><d:resourcetype/><d:getcontentlength>456</d:getcontentlength></d:prop></d:propstat></d:response><d:response><d:href>/public.php/webdav/Dados/Cadastros/CNPJ/2026-10/Socios0.zip</d:href><d:propstat><d:prop><d:resourcetype/><d:getcontentlength>999</d:getcontentlength></d:prop></d:propstat></d:response></d:multistatus>'''
        mocked.side_effect = [root, month]
        competence, files = discover("test-token")
        self.assertEqual(competence, "2026-10")
        self.assertEqual([f.name for f in files], ["Empresas0.zip", "Estabelecimentos1.zip"])
        self.assertEqual(mocked.call_count, 2)

    def test_rejects_external_href(self):
        xml = b'''<d:multistatus xmlns:d="DAV:"><d:response><d:href>https://example.com/file.zip</d:href><d:propstat><d:prop><d:resourcetype/></d:prop></d:propstat></d:response></d:multistatus>'''
        with self.assertRaises(ValueError):
            _parse_items(xml, BASE_URL + ROOT_PATH)

    def test_requires_share_token_from_environment_or_argument(self):
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaisesRegex(RuntimeError, "RFB_SHARE_TOKEN"):
                discover()


if __name__ == "__main__":
    unittest.main()
