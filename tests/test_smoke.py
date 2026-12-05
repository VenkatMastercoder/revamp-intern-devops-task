"""Integration smoke tests for the three Express microservices behind Nginx."""
import json
import os
import unittest
import urllib.error
import urllib.request

BASE_URL = os.environ.get("BASE_URL", "http://127.0.0.1:8080").rstrip("/")


def get(path):
    url = f"{BASE_URL}{path}"
    try:
        with urllib.request.urlopen(url, timeout=10) as resp:
            raw = resp.read().decode("utf-8")
            try:
                return resp.status, json.loads(raw)
            except json.JSONDecodeError:
                return resp.status, raw
    except urllib.error.HTTPError as err:
        return err.code, err.read().decode("utf-8")


class RevampMicroservicesTest(unittest.TestCase):
    def test_01_nginx_health(self):
        status, body = get("/health")
        self.assertEqual(status, 200)
        self.assertEqual(body["status"], "ok")

    def test_02_users_endpoint(self):
        status, data = get("/api/users")
        self.assertEqual(status, 200)
        self.assertTrue(isinstance(data, list) and len(data) >= 2)
        self.assertEqual(data[0]["name"], "Asha")

    def test_03_products_endpoint(self):
        status, data = get("/api/products")
        self.assertEqual(status, 200)
        self.assertTrue(isinstance(data, list) and len(data) >= 2)
        self.assertEqual(data[0]["name"], "Keyboard")

    def test_04_orders_endpoint(self):
        status, data = get("/api/orders")
        self.assertEqual(status, 200)
        self.assertTrue(isinstance(data, list) and len(data) >= 2)
        self.assertEqual(data[0]["productId"], 2)

    def test_05_unknown_returns_404(self):
        status, _ = get("/unknown")
        self.assertEqual(status, 404)


if __name__ == "__main__":
    unittest.main()
