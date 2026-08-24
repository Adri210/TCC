from __future__ import annotations

import asyncio
import copy
import os
import tempfile
import unittest
from io import BytesIO
from unittest.mock import patch

import cv2
import numpy as np
from fastapi import HTTPException
from starlette.datastructures import Headers, UploadFile

_TEST_DATA = tempfile.TemporaryDirectory()
os.environ["PALLETSORT_DB_PATH"] = os.path.join(_TEST_DATA.name, "test.db")
os.environ["PALLETSORT_SEED_PASSWORD"] = "Pallet@123"
os.environ["PALLETSORT_ALLOW_DEBUG_OTP"] = "true"
os.environ["PALLETSORT_FIREBASE_ENABLED"] = "false"

from backend.main import (
    DistributionCenterRequest,
    LoginRequest,
    OperationRequest,
    OperatorRequest,
    Verify2FARequest,
    create_distribution_center,
    create_operation,
    create_operator,
    dashboard,
    delete_distribution_center,
    delete_operator,
    distribution_centers,
    get_operation,
    list_distribution_centers,
    list_operations,
    list_operators,
    operations,
    operators,
    scan,
    storage,
    update_operator,
    verify_2fa,
    login,
)


class OperationalApiTests(unittest.TestCase):
    def setUp(self) -> None:
        self.original_operators = copy.deepcopy(operators)
        self.original_centers = copy.deepcopy(distribution_centers)
        self.original_operations = copy.deepcopy(operations)
        storage.clear_security_state()

    def tearDown(self) -> None:
        operators.clear()
        operators.update(self.original_operators)
        distribution_centers.clear()
        distribution_centers.update(self.original_centers)
        operations.clear()
        operations.update(self.original_operations)
        storage.clear_security_state()

    def authenticate(self, operator_id: str) -> str:
        challenge = login(
            LoginRequest(id_operador=operator_id, senha="Pallet@123")
        )
        result = verify_2fa(
            Verify2FARequest(
                id_operador=operator_id,
                codigo_2fa=str(challenge["debug_code"]),
            )
        )
        return f"Bearer {result['token']}"

    def test_admin_manages_operators_and_distribution_centers(self) -> None:
        authorization = self.authenticate("ADM-001")
        center = create_distribution_center(
            DistributionCenterRequest(
                nome="CD Teste",
                codigo="TS-001",
                cidade="Campinas",
                uf="SP",
                endereco="Rodovia de teste, 100",
                capacidade_paletes=5000,
                ativo=True,
            ),
            authorization,
        )
        operator = create_operator(
            OperatorRequest(
                nome="Operador Teste",
                matricula="OP-TESTE",
                cd_id=str(center["id"]),
                setor="Triagem",
                nivel_acesso="piso",
                ativo=True,
                email="operador.teste@palletsort.com.br",
            ),
            authorization,
        )

        self.assertEqual(list_operators(authorization)[-1]["cd_nome"], "CD Teste")
        self.assertEqual(list_distribution_centers(authorization)[-1]["operadores_count"], 1)

        updated = update_operator(
            str(operator["id"]),
            OperatorRequest(
                nome="Operador Teste",
                matricula="OP-TESTE",
                cd_id=str(center["id"]),
                setor="Qualidade",
                nivel_acesso="piso",
                ativo=False,
                email="operador.teste@palletsort.com.br",
            ),
            authorization,
        )
        self.assertFalse(updated["ativo"])
        self.assertEqual(updated["setor"], "Qualidade")

        delete_operator(str(operator["id"]), authorization)
        delete_distribution_center(str(center["id"]), authorization)
        self.assertNotIn(str(operator["id"]), operators)
        self.assertNotIn(str(center["id"]), distribution_centers)

    def test_operation_flow_and_dashboards_use_live_data(self) -> None:
        authorization = self.authenticate("OP-0024")
        operation = create_operation(
            OperationRequest(cd_id="1", prioridade=5, notificar_operador=True),
            authorization,
        )

        loaded = get_operation(str(operation["id"]), authorization)
        self.assertEqual(loaded["status"], "em_andamento")
        self.assertEqual(loaded["operador_nome"], "Marcos Oliveira")
        self.assertEqual(list_operations(authorization)[0]["id"], operation["id"])

        snapshot = dashboard("operador", authorization)
        self.assertEqual(snapshot["total_operadores"], len(operators))
        self.assertGreaterEqual(snapshot["operacoes_em_andamento"], 1)

    def test_operator_cannot_access_admin_resources(self) -> None:
        authorization = self.authenticate("OP-0024")

        with self.assertRaises(HTTPException) as context:
            list_operators(authorization)
        self.assertEqual(context.exception.status_code, 403)

        with self.assertRaises(HTTPException) as context:
            dashboard("admin", authorization)
        self.assertEqual(context.exception.status_code, 403)

    def test_scan_result_updates_the_created_operation(self) -> None:
        authorization = self.authenticate("OP-0024")
        operation = create_operation(
            OperationRequest(cd_id="1", prioridade=3, notificar_operador=True),
            authorization,
        )
        encoded, image = cv2.imencode(
            ".jpg",
            np.zeros((16, 16, 3), dtype=np.uint8),
        )
        self.assertTrue(encoded)
        upload = UploadFile(
            BytesIO(image.tobytes()),
            filename="pallet.jpg",
            headers=Headers({"content-type": "image/jpeg"}),
        )
        detection_result = {
            "pallet_count": 2,
            "damage_count": 1,
            "pbr_count": 2,
            "disposable_count": 0,
            "type_review_required_count": 1,
            "detections": [{"confidence": 0.96}, {"confidence": 0.92}],
        }

        with patch("backend.main.detect_pallets", return_value=detection_result):
            result = asyncio.run(
                scan(upload, str(operation["id"]), authorization)
            )

        updated = get_operation(str(operation["id"]), authorization)
        self.assertEqual(result["operation_id"], operation["id"])
        self.assertEqual(updated["status"], "concluida")
        self.assertEqual(updated["paletes"], 2)
        self.assertEqual(updated["avarias"], 1)
        self.assertEqual(updated["tipo_palete"], "PBR")
        self.assertAlmostEqual(updated["confianca_ia"], 0.94)
        self.assertTrue(updated["revisao_necessaria"])


if __name__ == "__main__":
    unittest.main()
