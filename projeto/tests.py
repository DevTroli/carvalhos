from unittest.mock import patch

from django.db import OperationalError
from django.test import TestCase, override_settings
from django.urls import reverse


class SaudeTests(TestCase):
    def test_banco_disponivel(self):
        response = self.client.get(reverse("saude"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), {"status": "ok"})
        self.assertIn("no-store", response["Cache-Control"])

    def test_falha_sem_expor_conexao(self):
        with patch("projeto.health.connection.cursor", side_effect=OperationalError("segredo")):
            response = self.client.get(reverse("saude"))
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.json(), {"status": "indisponivel"})
        self.assertNotIn(b"segredo", response.content)

    @override_settings(SECURE_SSL_REDIRECT=True)
    def test_sonda_http_e_https_obrigatorio_no_site(self):
        self.assertEqual(self.client.get(reverse("saude")).status_code, 200)
        self.assertEqual(self.client.get("/").status_code, 301)

    def test_head_e_post(self):
        self.assertEqual(self.client.head(reverse("saude")).status_code, 200)
        self.assertEqual(self.client.post(reverse("saude")).status_code, 405)
