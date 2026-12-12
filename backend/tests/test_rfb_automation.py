import unittest
from radar_worker.rfb_automation import municipality_map
from radar_worker.cnpj_importer import DEFAULT_RFB_MUNICIPALITIES

class RfbAutomationTests(unittest.TestCase):
    def test_default_municipalities_are_five(self):
        self.assertEqual(municipality_map(), DEFAULT_RFB_MUNICIPALITIES)
        self.assertEqual(len(municipality_map()), 5)

if __name__ == "__main__":
    unittest.main()
