import unittest
from unittest.mock import patch

from radar_worker import rfb_weekly_check


class FakeResponse:
    def __init__(self, data):
        self.data = data


class FakeTable:
    def __init__(self, client, name):
        self.client = client
        self.name = name
        self.action = "select"
        self.payload = None
        self.filters = {}

    def select(self, *_args):
        self.action = "select"
        return self

    def eq(self, key, value):
        self.filters[key] = value
        return self

    def limit(self, _value):
        return self

    def order(self, *_args, **_kwargs):
        return self

    def insert(self, payload):
        self.action = "insert"
        self.payload = payload
        return self

    def update(self, payload):
        self.action = "update"
        self.payload = payload
        return self

    def execute(self):
        self.client.calls.append((self.name, self.action, self.payload, self.filters))
        if self.name == "sources" and self.action == "select":
            return FakeResponse([{"id": "source-1"}])
        if self.name == "source_endpoints" and self.action == "select":\n            return FakeResponse([{"id": "endpoint-rfb"}])\n        if self.name == "collection_runs" and self.action == "select":
            return FakeResponse(self.client.history)
        if self.name == "collection_runs" and self.action == "insert":
            return FakeResponse([{"id": "run-1"}])
        return FakeResponse([])


class FakeSupabase:
    def __init__(self, history=None):
        self.history = history or []
        self.calls = []

    def table(self, name):
        return FakeTable(self, name)


class WeeklyCheckTests(unittest.TestCase):
    def setUp(self):
        self.items = [
            type("RemoteItem", (), {
                "name": "Estabelecimentos0.zip",
                "size_bytes": 1234,
                "modified": "Sat, 12 Dec 2026 00:00:00 GMT",
            })()
        ]

    def test_new_competence_triggers_import(self):
        client = FakeSupabase()
        with patch.object(rfb_weekly_check, "discover", return_value=("2026-11", self.items)), \
             patch.object(rfb_weekly_check, "supabase_client", return_value=client), \
             patch("radar_worker.rfb_monthly_import.run", return_value={"new": 2}) as importer:
            result = rfb_weekly_check.run()

        self.assertTrue(result["import_required"])
        self.assertTrue(result["data_imported"])
        self.assertEqual(result["rfb_competence"], "2026-11")
        importer.assert_called_once_with("2026-11", self.items)
        self.assertTrue(any(c[0] == "collection_runs" and c[1] == "insert" for c in client.calls))

    def test_already_imported_competence_does_not_request_reimport(self):
        client = FakeSupabase(history=[{
            "id": "old-run",
            "status": "success",
            "metadata": {"rfb_competence": "2026-11", "data_imported": True},
        }])
        with patch.object(rfb_weekly_check, "discover", return_value=("2026-11", self.items)), \
             patch.object(rfb_weekly_check, "supabase_client", return_value=client), \
             patch("radar_worker.rfb_monthly_import.run") as importer:
            result = rfb_weekly_check.run()

        self.assertFalse(result["import_required"])
        self.assertTrue(result["already_imported"])
        self.assertFalse(result["data_imported"])
        importer.assert_not_called()


if __name__ == "__main__":
    unittest.main()
