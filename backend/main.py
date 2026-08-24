from __future__ import annotations

import base64
import os
import secrets
import time
from datetime import datetime, timezone
from functools import lru_cache
from pathlib import Path
from threading import Lock

import cv2
import numpy as np
from fastapi import FastAPI, File, Form, Header, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv
from pydantic import BaseModel
from starlette.concurrency import run_in_threadpool
from ultralytics import YOLO

try:
    from .email_service import EmailService
    from .pallet_type_classifier import (
        analyze_pallet_types,
        get_ocr_reader,
        ocr_models_available,
    )
    from .persistence import Persistence
except ImportError:
    from email_service import EmailService
    from pallet_type_classifier import (
        analyze_pallet_types,
        get_ocr_reader,
        ocr_models_available,
    )
    from persistence import Persistence


BACKEND_DIR = Path(__file__).resolve().parent
load_dotenv(BACKEND_DIR / ".env")
DEFAULT_MODEL_PATH = BACKEND_DIR / "models" / "pallet_detector_hf.pt"
DEFAULT_DAMAGE_MODEL_PATH = BACKEND_DIR / "models" / "pallet_damage_detector.pt"
MODEL_PATH = Path(os.getenv("PALLETSORT_MODEL_PATH", DEFAULT_MODEL_PATH)).resolve()
DAMAGE_MODEL_PATH = Path(
    os.getenv("PALLETSORT_DAMAGE_MODEL_PATH", DEFAULT_DAMAGE_MODEL_PATH)
).resolve()
MAX_UPLOAD_BYTES = 15 * 1024 * 1024
MODEL_LOCK = Lock()

app = FastAPI(title="PalletSort API", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST", "PUT", "DELETE"],
    allow_headers=["*"],
)


class LoginRequest(BaseModel):
    id_operador: str
    senha: str


class Verify2FARequest(BaseModel):
    id_operador: str
    codigo_2fa: str


class ProfileUpdateRequest(BaseModel):
    nome: str
    email: str
    telefone: str
    setor: str
    idioma: str
    notificacoes_ativas: bool


class OperatorRequest(BaseModel):
    nome: str
    matricula: str
    cd_id: str
    setor: str
    nivel_acesso: str = "piso"
    ativo: bool = True
    email: str = ""
    senha_inicial: str | None = None


class DistributionCenterRequest(BaseModel):
    nome: str
    codigo: str
    cidade: str
    uf: str
    endereco: str = ""
    capacidade_paletes: int = 0
    ativo: bool = True


class OperationRequest(BaseModel):
    cd_id: str
    prioridade: int = 1
    notificar_operador: bool = True
    tipo: str = "Triagem de paletes"
    descricao: str = "Operação criada pelo aplicativo"


user_profiles: dict[str, dict[str, object]] = {
    "OP-0024": {
        "nome": "Marcos Oliveira",
        "email": "marcos.oliveira@palletsort.com.br",
        "telefone": "+55 11 98842-4492",
        "setor": "Triagem automática",
        "centro_distribuicao": "CD São Paulo",
        "cargo": "Operador logístico",
        "turno": "Turno A · 06:00–14:20",
        "status": "Ativo",
        "idioma": "Português (BR)",
        "notificacoes_ativas": True,
        "dois_fatores_ativo": True,
    },
    "ADM-001": {
        "nome": "Ana Carvalho",
        "email": "adriane.delfino124@gmail.com",
        "telefone": "+55 11 97710-0101",
        "setor": "Gestão de operações",
        "centro_distribuicao": "Matriz PalletSort",
        "cargo": "Administradora geral",
        "turno": "Administrativo · 08:00–17:00",
        "status": "Ativo",
        "idioma": "Português (BR)",
        "notificacoes_ativas": True,
        "dois_fatores_ativo": True,
    },
}

user_access_history: dict[str, list[dict[str, str]]] = {
    "OP-0024": [
        {
            "data_hora": "Hoje, 07:42",
            "dispositivo": "Android · Coletor PS-04",
            "local": "CD São Paulo",
        },
        {
            "data_hora": "Ontem, 14:18",
            "dispositivo": "Chrome · Windows",
            "local": "CD São Paulo",
        },
    ],
    "ADM-001": [
        {
            "data_hora": "Hoje, 08:03",
            "dispositivo": "Chrome · Windows",
            "local": "Matriz PalletSort",
        },
        {
            "data_hora": "05 ago, 17:26",
            "dispositivo": "Safari · iPhone",
            "local": "São Paulo",
        },
    ],
}

distribution_centers: dict[str, dict[str, object]] = {
    "1": {
        "id": "1",
        "nome": "CD São Paulo",
        "codigo": "SP-S-001",
        "cidade": "São Paulo",
        "uf": "SP",
        "endereco": "Av. das Nações, 1200 · Vila Leopoldina",
        "capacidade_paletes": 18000,
        "ativo": True,
    },
    "2": {
        "id": "2",
        "nome": "CD Rio de Janeiro",
        "codigo": "RJ-D-002",
        "cidade": "Rio de Janeiro",
        "uf": "RJ",
        "endereco": "Rod. Washington Luís, 4500 · Duque de Caxias",
        "capacidade_paletes": 12400,
        "ativo": True,
    },
    "3": {
        "id": "3",
        "nome": "CD Belo Horizonte",
        "codigo": "MG-BH-003",
        "cidade": "Belo Horizonte",
        "uf": "MG",
        "endereco": "BR-381, km 480 · Contagem",
        "capacidade_paletes": 9600,
        "ativo": False,
    },
}

operators: dict[str, dict[str, object]] = {
    "1": {
        "id": "1",
        "nome": "Marcos Oliveira",
        "matricula": "OP-0024",
        "cd_id": "1",
        "setor": "Triagem automática",
        "nivel_acesso": "piso",
        "ativo": True,
        "email": "marcos.oliveira@palletsort.com.br",
    },
    "2": {
        "id": "2",
        "nome": "Maria Oliveira",
        "matricula": "OP-0041",
        "cd_id": "1",
        "setor": "Expedição express",
        "nivel_acesso": "piso",
        "ativo": True,
        "email": "maria.oliveira@palletsort.com.br",
    },
    "3": {
        "id": "3",
        "nome": "Carlos Souza",
        "matricula": "OP-0065",
        "cd_id": "2",
        "setor": "Carga pesada",
        "nivel_acesso": "piso",
        "ativo": True,
        "email": "carlos.souza@palletsort.com.br",
    },
    "4": {
        "id": "4",
        "nome": "Ana Carvalho",
        "matricula": "ADM-001",
        "cd_id": "1",
        "setor": "Gestão de operações",
        "nivel_acesso": "admin",
        "ativo": True,
        "email": "ana.carvalho@palletsort.com.br",
    },
}

operations: dict[str, dict[str, object]] = {
    "1": {
        "id": "1",
        "tipo": "Recebimento",
        "descricao": "Recebimento e inspeção de paletes do fornecedor A",
        "data_hora": "2026-08-10T08:30:00-03:00",
        "status": "concluida",
        "operador_id": "1",
        "cd_id": "1",
        "paletes": 128,
        "caixas": 640,
        "prioridade": 2,
        "notificar_operador": True,
        "doca": "04",
        "tipo_palete": "PBR",
        "avarias": 3,
        "confianca_ia": 0.984,
        "revisao_necessaria": False,
    },
    "2": {
        "id": "2",
        "tipo": "Separação",
        "descricao": "Separação de lote para expedição express",
        "data_hora": "2026-08-10T10:00:00-03:00",
        "status": "em_andamento",
        "operador_id": "2",
        "cd_id": "1",
        "paletes": 74,
        "caixas": 370,
        "prioridade": 4,
        "notificar_operador": True,
        "doca": "07",
        "tipo_palete": "Descartável",
        "avarias": 6,
        "confianca_ia": 0.936,
        "revisao_necessaria": True,
    },
    "3": {
        "id": "3",
        "tipo": "Expedição",
        "descricao": "Expedição de carga para a rota Sul",
        "data_hora": "2026-08-09T14:15:00-03:00",
        "status": "pendente",
        "operador_id": "3",
        "cd_id": "2",
        "paletes": 96,
        "caixas": 480,
        "prioridade": 3,
        "notificar_operador": True,
        "doca": "02",
        "tipo_palete": "PBR",
        "avarias": 1,
        "confianca_ia": 0.972,
        "revisao_necessaria": False,
    },
    "4": {
        "id": "4",
        "tipo": "Inventário",
        "descricao": "Inventário mensal do setor B",
        "data_hora": "2026-08-08T09:00:00-03:00",
        "status": "cancelada",
        "operador_id": "4",
        "cd_id": "3",
        "paletes": 42,
        "caixas": 210,
        "prioridade": 1,
        "notificar_operador": False,
        "doca": "01",
        "tipo_palete": "Descartável",
        "avarias": 4,
        "confianca_ia": 0.918,
        "revisao_necessaria": True,
    },
}

storage = Persistence(
    Path(
        os.getenv(
            "PALLETSORT_DB_PATH",
            str(BACKEND_DIR / "data" / "palletsort.db"),
        )
    )
)
storage.seed_documents(
    {
        "profiles": user_profiles,
        "access_history": {
            operator_id: {"items": entries}
            for operator_id, entries in user_access_history.items()
        },
        "operators": operators,
        "distribution_centers": distribution_centers,
        "operations": operations,
    }
)
user_profiles = storage.load_collection("profiles")
user_access_history = {
    operator_id: list(document.get("items", []))
    for operator_id, document in storage.load_collection(
        "access_history"
    ).items()
}
operators = storage.load_collection("operators")
distribution_centers = storage.load_collection("distribution_centers")
operations = storage.load_collection("operations")

seed_password = os.getenv("PALLETSORT_SEED_PASSWORD", "Pallet@123")
for seeded_operator_id in user_profiles:
    storage.ensure_user(seeded_operator_id, seed_password)

email_service = EmailService()
storage.sync_pending(limit=100)


def authenticated_operator(authorization: str | None) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Sessão não autenticada")

    token = authorization.removeprefix("Bearer ").strip()
    operator_id = storage.find_session(token)
    if not operator_id:
        raise HTTPException(status_code=401, detail="Sessão expirada")
    return operator_id


def authenticated_role(authorization: str | None) -> tuple[str, str]:
    operator_id = authenticated_operator(authorization)
    role = "admin" if operator_id.startswith("ADM") else "operador"
    return operator_id, role


def require_admin(authorization: str | None) -> str:
    operator_id, role = authenticated_role(authorization)
    if role != "admin":
        raise HTTPException(status_code=403, detail="Acesso restrito a administradores")
    return operator_id


def operator_for_login(operator_login: str) -> dict[str, object] | None:
    return next(
        (
            item
            for item in operators.values()
            if item["matricula"] == operator_login
        ),
        None,
    )


def next_id(items: dict[str, object]) -> str:
    numeric_ids = [int(key) for key in items if key.isdigit()]
    return str(max(numeric_ids, default=0) + 1)


def serialize_center(center: dict[str, object]) -> dict[str, object]:
    center_id = str(center["id"])
    return {
        **center,
        "operadores_count": sum(
            1 for operator in operators.values() if operator["cd_id"] == center_id
        ),
    }


def serialize_operator(operator: dict[str, object]) -> dict[str, object]:
    center = distribution_centers.get(str(operator["cd_id"]))
    return {
        **operator,
        "cd_nome": center["nome"] if center else "Centro não encontrado",
    }


def serialize_operation(operation: dict[str, object]) -> dict[str, object]:
    operator = operators.get(str(operation["operador_id"]))
    center = distribution_centers.get(str(operation["cd_id"]))
    return {
        **operation,
        "operador_nome": operator["nome"] if operator else "Não atribuído",
        "cd_nome": center["nome"] if center else "Centro não encontrado",
    }


def serialize_profile(operator_id: str) -> dict[str, object]:
    profile = user_profiles[operator_id]
    return {
        "id_operador": operator_id,
        "role": "admin" if operator_id.startswith("ADM") else "operador",
        **profile,
        "ultimo_acesso": datetime.now(timezone.utc).isoformat(),
        "historico_acessos": user_access_history.get(operator_id, []),
    }


def masked_email(email: str) -> str:
    local, separator, domain = email.partition("@")
    if not separator:
        return "e-mail cadastrado"
    visible = local[:2]
    return f"{visible}{'*' * max(len(local) - 2, 3)}@{domain}"


@lru_cache(maxsize=1)
def get_model() -> YOLO:
    if not MODEL_PATH.is_file():
        raise FileNotFoundError(
            f"Modelo não encontrado em {MODEL_PATH}. "
            "Execute backend/download_model.ps1 para instalar o detector."
        )
    return YOLO(str(MODEL_PATH))


@lru_cache(maxsize=1)
def get_damage_model() -> YOLO | None:
    if not DAMAGE_MODEL_PATH.is_file():
        return None
    return YOLO(str(DAMAGE_MODEL_PATH))


def class_name(names: dict[int, str] | list[str], class_id: int) -> str:
    if isinstance(names, dict):
        return str(names.get(class_id, class_id))
    if 0 <= class_id < len(names):
        return str(names[class_id])
    return str(class_id)


def is_damage_class(name: str) -> bool:
    normalized = name.casefold()
    if "normal" in normalized or "nomal" in normalized:
        return False
    return any(
        marker in normalized
        for marker in (
            "damage",
            "damaged",
            "demage",
            "avaria",
            "defeito",
            "broken",
            "crack",
        )
    )


def serialize_boxes(result: object) -> list[dict[str, object]]:
    detections: list[dict[str, object]] = []
    boxes = getattr(result, "boxes", None)
    names = getattr(result, "names", {})
    if boxes is None:
        return detections

    for box in boxes:
        class_id = int(box.cls.item())
        name = class_name(names, class_id)
        confidence = float(box.conf.item())
        x1, y1, x2, y2 = [round(float(value), 2) for value in box.xyxy[0].tolist()]
        detections.append(
            {
                "class_id": class_id,
                "class_name": name,
                "confidence": round(confidence, 4),
                "box": [x1, y1, x2, y2],
            }
        )
    return detections


def draw_damage_detections(
    annotated: np.ndarray, detections: list[dict[str, object]]
) -> None:
    for detection in detections:
        if not is_damage_class(str(detection["class_name"])):
            continue
        x1, y1, x2, y2 = [int(value) for value in detection["box"]]
        label = f"avaria {float(detection['confidence']) * 100:.0f}%"
        cv2.rectangle(annotated, (x1, y1), (x2, y2), (0, 128, 255), 3)
        cv2.putText(
            annotated,
            label,
            (x1, max(24, y1 - 8)),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.65,
            (0, 128, 255),
            2,
            cv2.LINE_AA,
        )


def draw_pallet_type_detections(
    annotated: np.ndarray, classifications: list[dict[str, object]]
) -> None:
    colors = {
        "pbr": (46, 160, 67),
        "descartavel": (0, 128, 255),
        "indeterminado": (140, 140, 140),
    }
    labels = {
        "pbr": "PBR",
        "descartavel": "DESCARTAVEL",
        "indeterminado": "TIPO INDETERMINADO",
    }
    for classification in classifications:
        pallet_type = str(classification["type"])
        confidence = float(classification["confidence"])
        x1, y1, x2, y2 = [int(value) for value in classification["box"]]
        color = colors.get(pallet_type, colors["indeterminado"])
        label = f"{labels.get(pallet_type, pallet_type.upper())} {confidence * 100:.0f}%"
        label_y = max(24, y2 - 10)
        cv2.rectangle(annotated, (x1, y1), (x2, y2), color, 3)
        cv2.putText(
            annotated,
            label,
            (x1 + 6, label_y),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.65,
            color,
            2,
            cv2.LINE_AA,
        )


def detect_pallets(image: np.ndarray) -> dict[str, object]:
    started = time.perf_counter()
    model = get_model()
    damage_model = get_damage_model()
    ocr_reader = get_ocr_reader()
    with MODEL_LOCK:
        result = model.predict(
            source=image,
            conf=0.25,
            iou=0.55,
            imgsz=640,
            max_det=500,
            verbose=False,
        )[0]
        damage_result = (
            damage_model.predict(
                source=image,
                conf=0.35,
                iou=0.5,
                imgsz=640,
                max_det=100,
                verbose=False,
            )[0]
            if damage_model is not None
            else None
        )
    detections = serialize_boxes(result)
    pallet_count = sum(
        1
        for detection in detections
        if "pallet" in str(detection["class_name"]).casefold()
        or "palete" in str(detection["class_name"]).casefold()
        or (len(result.names) == 1 and int(detection["class_id"]) == 0)
    )

    damage_detections = (
        serialize_boxes(damage_result) if damage_result is not None else []
    )
    damage_analysis_available = damage_result is not None
    damage_count = (
        sum(
            1
            for detection in damage_detections
            if is_damage_class(str(detection["class_name"]))
        )
        if damage_analysis_available
        else None
    )

    pallet_type_analysis_available = ocr_reader is not None
    pallet_detection_fallback_used = False
    classification_detections = detections
    if pallet_type_analysis_available and not classification_detections:
        classification_detections = [
            {
                "class_id": 0,
                "class_name": "pallet_scan_frame",
                "confidence": 0.0,
                "box": [
                    0.0,
                    0.0,
                    float(image.shape[1]),
                    float(image.shape[0]),
                ],
                "source": "scan_frame_fallback",
            }
        ]
    if pallet_type_analysis_available:
        with MODEL_LOCK:
            pallet_types, pbr_marks = analyze_pallet_types(
                image,
                classification_detections,
                ocr_reader,
            )
    else:
        pallet_types, pbr_marks = [], []

    if not detections and pallet_types:
        fallback_type = str(pallet_types[0]["type"])
        if fallback_type in {"pbr", "descartavel"}:
            pallet_detection_fallback_used = True
            pallet_count = 1
            classification_detections[0]["confidence"] = pallet_types[0][
                "confidence"
            ]
            detections = classification_detections
            pallet_types[0]["review_required"] = True
            pallet_types[0]["reason"] = (
                f"{pallet_types[0]['reason']} Palete assumido pela área de scan."
            )
        else:
            pallet_types = []

    pbr_count = sum(
        1 for classification in pallet_types if classification["type"] == "pbr"
    )
    disposable_count = sum(
        1
        for classification in pallet_types
        if classification["type"] == "descartavel"
    )
    unclassified_type_count = sum(
        1
        for classification in pallet_types
        if classification["type"] == "indeterminado"
    )
    type_review_required_count = sum(
        1 for classification in pallet_types if classification["review_required"]
    )
    inference_ms = round((time.perf_counter() - started) * 1000)

    annotated = result.plot(labels=True, conf=True, line_width=2)
    if damage_analysis_available:
        draw_damage_detections(annotated, damage_detections)
    if pallet_type_analysis_available:
        draw_pallet_type_detections(annotated, pallet_types)
    encoded_ok, encoded = cv2.imencode(".jpg", annotated)
    if not encoded_ok:
        raise RuntimeError("Não foi possível gerar a imagem anotada.")

    return {
        "pallet_count": pallet_count,
        "damage_count": damage_count,
        "damage_analysis_available": damage_analysis_available,
        "detections": detections,
        "pallet_detection_fallback_used": pallet_detection_fallback_used,
        "damage_detections": damage_detections,
        "annotated_image_base64": base64.b64encode(encoded.tobytes()).decode("ascii"),
        "model": MODEL_PATH.name,
        "damage_model": DAMAGE_MODEL_PATH.name if damage_analysis_available else None,
        "pallet_type_analysis_available": pallet_type_analysis_available,
        "pallet_type_classifier": (
            "pbr-mark-ocr+wood-rule-v1" if pallet_type_analysis_available else None
        ),
        "pallet_types": pallet_types,
        "pbr_marks": pbr_marks,
        "pbr_count": pbr_count if pallet_type_analysis_available else None,
        "disposable_count": (
            disposable_count if pallet_type_analysis_available else None
        ),
        "unclassified_type_count": (
            unclassified_type_count if pallet_type_analysis_available else None
        ),
        "type_review_required_count": (
            type_review_required_count if pallet_type_analysis_available else None
        ),
        "inference_ms": inference_ms,
        "image_width": int(image.shape[1]),
        "image_height": int(image.shape[0]),
    }


@app.get("/api/health")
def health() -> dict[str, object]:
    return {
        "status": "ok",
        "model_path": str(MODEL_PATH),
        "model_available": MODEL_PATH.is_file(),
        "model_loaded": get_model.cache_info().currsize > 0,
        "damage_model_path": str(DAMAGE_MODEL_PATH),
        "damage_model_available": DAMAGE_MODEL_PATH.is_file(),
        "ocr_model_available": ocr_models_available(),
        "ocr_model_loaded": get_ocr_reader.cache_info().currsize > 0,
        "capabilities": {
            "pallet_detection": MODEL_PATH.is_file(),
            "damage_detection": DAMAGE_MODEL_PATH.is_file(),
            "pbr_disposable_classification": ocr_models_available(),
        },
        "persistence": {
            "sqlite": {"state": "connected"},
            "firebase": {
                "state": storage.firebase.status()["state"],
                "pending_writes": storage.pending_sync_count(),
            },
        },
        "email_2fa": {
            "configured": email_service.configured,
            "debug_fallback": email_service.allow_debug,
        },
    }


@app.get("/api/system/storage")
def storage_status(
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    require_admin(authorization)
    return {
        **storage.status(),
        "email_2fa": email_service.status(),
    }


@app.post("/api/system/sync")
def synchronize_firebase(
    authorization: str | None = Header(default=None),
) -> dict[str, int]:
    require_admin(authorization)
    return storage.sync_pending(limit=500)


@app.post("/api/scan")
async def scan(
    file: UploadFile = File(...),
    operation_id: str | None = Form(default=None),
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    operator_login, role = authenticated_role(authorization)
    if file.content_type and not file.content_type.startswith("image/"):
        raise HTTPException(status_code=415, detail="Envie um arquivo de imagem.")

    contents = await file.read(MAX_UPLOAD_BYTES + 1)
    if not contents:
        raise HTTPException(status_code=400, detail="A imagem está vazia.")
    if len(contents) > MAX_UPLOAD_BYTES:
        raise HTTPException(status_code=413, detail="A imagem excede o limite de 15 MB.")

    image = cv2.imdecode(np.frombuffer(contents, dtype=np.uint8), cv2.IMREAD_COLOR)
    if image is None:
        raise HTTPException(status_code=400, detail="A imagem não pôde ser decodificada.")

    try:
        result = await run_in_threadpool(detect_pallets, image)
        if operation_id is not None:
            operation = operations.get(operation_id)
            if operation is None:
                raise HTTPException(status_code=404, detail="Operação não encontrada")
            current_operator = operator_for_login(operator_login)
            if role != "admin" and current_operator is None:
                raise HTTPException(status_code=403, detail="Operador não cadastrado")
            if (
                role != "admin"
                and current_operator is not None
                and operation["operador_id"] != current_operator["id"]
            ):
                raise HTTPException(status_code=403, detail="Operação de outro operador")

            pbr_count = int(result.get("pbr_count") or 0)
            disposable_count = int(result.get("disposable_count") or 0)
            if pbr_count and disposable_count:
                pallet_type = "Misto"
            elif pbr_count:
                pallet_type = "PBR"
            elif disposable_count:
                pallet_type = "Descartável"
            else:
                pallet_type = "Não classificado"

            detections = result.get("detections") or []
            confidences = [
                float(item.get("confidence", 0))
                for item in detections
                if isinstance(item, dict)
            ]
            operation.update(
                {
                    "status": "concluida",
                    "paletes": int(result.get("pallet_count") or 0),
                    "avarias": int(result.get("damage_count") or 0),
                    "tipo_palete": pallet_type,
                    "confianca_ia": (
                        sum(confidences) / len(confidences) if confidences else 0.0
                    ),
                    "revisao_necessaria": bool(
                        result.get("type_review_required_count")
                    ),
                }
            )
            storage.upsert_document("operations", operation_id, operation)
            result["operation_id"] = operation_id
        return result
    except FileNotFoundError as error:
        raise HTTPException(status_code=503, detail=str(error)) from error
    except HTTPException:
        raise
    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=f"Falha durante a detecção: {error}",
        ) from error


@app.post("/api/login")
def login(request: LoginRequest) -> dict[str, object]:
    operator_id = request.id_operador.strip().upper()
    if not storage.verify_password(operator_id, request.senha):
        raise HTTPException(status_code=401, detail="Credenciais inválidas")
    profile = user_profiles.get(operator_id)
    if profile is None:
        raise HTTPException(status_code=401, detail="Credenciais inválidas")
    operator = operator_for_login(operator_id)
    if operator is None or not bool(operator.get("ativo")):
        raise HTTPException(status_code=403, detail="Usuário inativo")

    code = f"{secrets.randbelow(1_000_000):06d}"
    try:
        storage.issue_otp(
            operator_id,
            code,
            ttl_seconds=300,
            minimum_interval_seconds=30,
        )
    except ValueError as error:
        raise HTTPException(status_code=429, detail=str(error)) from error

    try:
        delivery = email_service.deliver_otp(str(profile["email"]), code)
    except Exception as error:
        storage.delete_otp(operator_id)
        raise HTTPException(
            status_code=503,
            detail=f"Não foi possível enviar o código 2FA: {error}",
        ) from error

    response: dict[str, object] = {
        "status": "success",
        "message": (
            "Código enviado por e-mail."
            if delivery.method == "email"
            else "Código gerado no modo local de desenvolvimento."
        ),
        "requires_2fa": True,
        "delivery_method": delivery.method,
        "delivery_destination": masked_email(delivery.destination),
        "expires_in_seconds": 300,
    }
    if delivery.debug_code is not None:
        response["debug_code"] = delivery.debug_code
    return response


@app.post("/api/verify-2fa")
def verify_2fa(request: Verify2FARequest) -> dict[str, str]:
    operator_id = request.id_operador.strip().upper()
    if operator_id not in user_profiles:
        raise HTTPException(status_code=404, detail="Usuário não encontrado")

    if storage.verify_otp(operator_id, request.codigo_2fa.strip()):
        token = secrets.token_urlsafe(32)
        storage.save_session(token, operator_id)
        access_entries = user_access_history.setdefault(operator_id, [])
        access_entries.insert(
            0,
            {
                "data_hora": datetime.now().strftime("%d/%m/%Y %H:%M"),
                "dispositivo": "Aplicativo PalletSort",
                "local": str(
                    user_profiles[operator_id].get(
                        "centro_distribuicao",
                        "Não informado",
                    )
                ),
            },
        )
        del access_entries[10:]
        storage.upsert_document(
            "access_history",
            operator_id,
            {"items": access_entries},
        )
        return {
            "status": "success",
            "token": token,
            "role": "admin" if operator_id.startswith("ADM") else "operador",
        }
    raise HTTPException(
        status_code=401,
        detail="Código 2FA inválido, expirado ou bloqueado",
    )


@app.get("/api/profile")
def get_profile(
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    operator_id = authenticated_operator(authorization)
    return serialize_profile(operator_id)


@app.put("/api/profile")
def update_profile(
    request: ProfileUpdateRequest,
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    operator_id = authenticated_operator(authorization)
    profile = user_profiles[operator_id]
    profile.update(
        {
            "nome": request.nome.strip(),
            "email": request.email.strip(),
            "telefone": request.telefone.strip(),
            "setor": request.setor.strip(),
            "idioma": request.idioma.strip(),
            "notificacoes_ativas": request.notificacoes_ativas,
        }
    )
    if not profile["nome"] or not profile["email"]:
        raise HTTPException(status_code=422, detail="Nome e e-mail são obrigatórios")
    storage.upsert_document("profiles", operator_id, profile)
    operator = operator_for_login(operator_id)
    if operator is not None:
        operator.update(
            {
                "nome": profile["nome"],
                "email": profile["email"],
                "setor": profile["setor"],
            }
        )
        storage.upsert_document("operators", str(operator["id"]), operator)
    return serialize_profile(operator_id)


@app.post("/api/logout")
def logout(authorization: str | None = Header(default=None)) -> dict[str, str]:
    operator_id = authenticated_operator(authorization)
    token = authorization.removeprefix("Bearer ").strip() if authorization else ""
    storage.delete_session(token)
    return {"status": "success", "id_operador": operator_id}


@app.get("/api/operators")
def list_operators(
    authorization: str | None = Header(default=None),
) -> list[dict[str, object]]:
    require_admin(authorization)
    return [serialize_operator(item) for item in operators.values()]


@app.post("/api/operators", status_code=201)
def create_operator(
    request: OperatorRequest,
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    require_admin(authorization)
    if request.cd_id not in distribution_centers:
        raise HTTPException(status_code=422, detail="Centro de distribuição inválido")
    if not request.nome.strip() or "@" not in request.email:
        raise HTTPException(status_code=422, detail="Nome e e-mail são obrigatórios")
    if any(item["matricula"] == request.matricula for item in operators.values()):
        raise HTTPException(status_code=409, detail="Matrícula já cadastrada")

    operator_id = next_id(operators)
    operator_data = request.model_dump(exclude={"senha_inicial"})
    operator = {"id": operator_id, **operator_data}
    center = distribution_centers[request.cd_id]
    profile = {
        "nome": request.nome,
        "email": request.email,
        "telefone": "",
        "setor": request.setor,
        "centro_distribuicao": center["nome"],
        "cargo": (
            "Administrador"
            if request.nivel_acesso == "admin"
            else "Operador logístico"
        ),
        "turno": "Não informado",
        "status": "Ativo" if request.ativo else "Inativo",
        "idioma": "Português (BR)",
        "notificacoes_ativas": True,
        "dois_fatores_ativo": True,
    }
    initial_password = request.senha_inicial or seed_password
    if len(initial_password) < 8:
        raise HTTPException(
            status_code=422,
            detail="A senha inicial deve ter pelo menos 8 caracteres",
        )
    storage.ensure_user(request.matricula, initial_password)
    storage.upsert_document("operators", operator_id, operator)
    storage.upsert_document("profiles", request.matricula, profile)
    storage.upsert_document(
        "access_history",
        request.matricula,
        {"items": []},
    )
    operators[operator_id] = operator
    user_profiles[request.matricula] = profile
    user_access_history[request.matricula] = []
    return serialize_operator(operator)


@app.put("/api/operators/{operator_id}")
def update_operator(
    operator_id: str,
    request: OperatorRequest,
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    require_admin(authorization)
    if operator_id not in operators:
        raise HTTPException(status_code=404, detail="Operador não encontrado")
    current_login = str(operators[operator_id]["matricula"])
    if request.matricula != current_login:
        raise HTTPException(
            status_code=422,
            detail="A matrícula de acesso não pode ser alterada",
        )
    if request.cd_id not in distribution_centers:
        raise HTTPException(status_code=422, detail="Centro de distribuição inválido")
    if not request.nome.strip() or "@" not in request.email:
        raise HTTPException(status_code=422, detail="Nome e e-mail são obrigatórios")
    if any(
        item["matricula"] == request.matricula and item["id"] != operator_id
        for item in operators.values()
    ):
        raise HTTPException(status_code=409, detail="Matrícula já cadastrada")
    operator_data = request.model_dump(exclude={"senha_inicial"})
    updated_operator = {"id": operator_id, **operator_data}
    storage.upsert_document("operators", operator_id, updated_operator)
    operators[operator_id] = updated_operator
    profile = user_profiles.get(current_login)
    if profile is not None:
        profile.update(
            {
                "nome": request.nome,
                "email": request.email,
                "setor": request.setor,
                "centro_distribuicao": distribution_centers[request.cd_id][
                    "nome"
                ],
                "status": "Ativo" if request.ativo else "Inativo",
            }
        )
        storage.upsert_document("profiles", current_login, profile)
    return serialize_operator(operators[operator_id])


@app.delete("/api/operators/{operator_id}")
def delete_operator(
    operator_id: str,
    authorization: str | None = Header(default=None),
) -> dict[str, str]:
    admin_login = require_admin(authorization)
    if operator_id not in operators:
        raise HTTPException(status_code=404, detail="Operador não encontrado")
    if operators[operator_id]["matricula"] == admin_login:
        raise HTTPException(status_code=409, detail="Não é possível excluir sua própria conta")
    if any(item["operador_id"] == operator_id for item in operations.values()):
        raise HTTPException(
            status_code=409,
            detail="O operador possui operações vinculadas",
        )
    operator_login = str(operators[operator_id]["matricula"])
    storage.delete_document("operators", operator_id)
    storage.delete_document("profiles", operator_login)
    storage.delete_document("access_history", operator_login)
    storage.delete_user(operator_login)
    operators.pop(operator_id)
    user_profiles.pop(operator_login, None)
    user_access_history.pop(operator_login, None)
    return {"status": "success", "id": operator_id}


@app.get("/api/distribution-centers")
def list_distribution_centers(
    authorization: str | None = Header(default=None),
) -> list[dict[str, object]]:
    authenticated_operator(authorization)
    return [serialize_center(item) for item in distribution_centers.values()]


@app.post("/api/distribution-centers", status_code=201)
def create_distribution_center(
    request: DistributionCenterRequest,
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    require_admin(authorization)
    if not request.nome.strip() or not request.codigo.strip():
        raise HTTPException(status_code=422, detail="Nome e código são obrigatórios")
    if request.capacidade_paletes < 0:
        raise HTTPException(status_code=422, detail="Capacidade inválida")
    if any(item["codigo"] == request.codigo for item in distribution_centers.values()):
        raise HTTPException(status_code=409, detail="Código de CD já cadastrado")
    center_id = next_id(distribution_centers)
    center = {"id": center_id, **request.model_dump()}
    storage.upsert_document("distribution_centers", center_id, center)
    distribution_centers[center_id] = center
    return serialize_center(center)


@app.put("/api/distribution-centers/{center_id}")
def update_distribution_center(
    center_id: str,
    request: DistributionCenterRequest,
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    require_admin(authorization)
    if center_id not in distribution_centers:
        raise HTTPException(status_code=404, detail="Centro não encontrado")
    if not request.nome.strip() or not request.codigo.strip():
        raise HTTPException(status_code=422, detail="Nome e código são obrigatórios")
    if request.capacidade_paletes < 0:
        raise HTTPException(status_code=422, detail="Capacidade inválida")
    if any(
        item["codigo"] == request.codigo and item["id"] != center_id
        for item in distribution_centers.values()
    ):
        raise HTTPException(status_code=409, detail="Código de CD já cadastrado")
    updated_center = {"id": center_id, **request.model_dump()}
    storage.upsert_document("distribution_centers", center_id, updated_center)
    distribution_centers[center_id] = updated_center
    return serialize_center(distribution_centers[center_id])


@app.delete("/api/distribution-centers/{center_id}")
def delete_distribution_center(
    center_id: str,
    authorization: str | None = Header(default=None),
) -> dict[str, str]:
    require_admin(authorization)
    if center_id not in distribution_centers:
        raise HTTPException(status_code=404, detail="Centro não encontrado")
    if any(item["cd_id"] == center_id for item in operators.values()):
        raise HTTPException(
            status_code=409,
            detail="Transfira os operadores antes de excluir este centro",
        )
    storage.delete_document("distribution_centers", center_id)
    distribution_centers.pop(center_id)
    return {"status": "success", "id": center_id}


@app.get("/api/operations")
def list_operations(
    authorization: str | None = Header(default=None),
) -> list[dict[str, object]]:
    operator_login, role = authenticated_role(authorization)
    current_operator = operator_for_login(operator_login)
    visible_operations = operations.values()
    if role != "admin":
        visible_operations = (
            (
                item
                for item in visible_operations
                if current_operator is not None
                and item["operador_id"] == current_operator["id"]
            )
        )
    ordered = sorted(
        visible_operations, key=lambda item: str(item["data_hora"]), reverse=True
    )
    return [serialize_operation(item) for item in ordered]


@app.get("/api/operations/{operation_id}")
def get_operation(
    operation_id: str,
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    operator_login, role = authenticated_role(authorization)
    operation = operations.get(operation_id)
    if not operation:
        raise HTTPException(status_code=404, detail="Operação não encontrada")
    current_operator = operator_for_login(operator_login)
    if role != "admin" and current_operator is None:
        raise HTTPException(status_code=403, detail="Operador não cadastrado")
    if (
        role != "admin"
        and current_operator is not None
        and operation["operador_id"] != current_operator["id"]
    ):
        raise HTTPException(status_code=403, detail="Operação de outro operador")
    return serialize_operation(operation)


@app.post("/api/operations", status_code=201)
def create_operation(
    request: OperationRequest,
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    operator_login = authenticated_operator(authorization)
    if request.cd_id not in distribution_centers:
        raise HTTPException(status_code=422, detail="Centro de distribuição inválido")
    operator = operator_for_login(operator_login)
    if operator is None:
        raise HTTPException(status_code=403, detail="Operador não cadastrado")
    operation_id = next_id(operations)
    operation = {
        "id": operation_id,
        "tipo": request.tipo,
        "descricao": request.descricao,
        "data_hora": datetime.now(timezone.utc).isoformat(),
        "status": "em_andamento",
        "operador_id": operator["id"],
        "cd_id": request.cd_id,
        "paletes": 0,
        "caixas": 0,
        "prioridade": request.prioridade,
        "notificar_operador": request.notificar_operador,
        "doca": "A definir",
        "tipo_palete": "Aguardando leitura",
        "avarias": 0,
        "confianca_ia": 0.0,
        "revisao_necessaria": False,
    }
    operations[operation_id] = operation
    storage.upsert_document("operations", operation_id, operation)
    return serialize_operation(operation)


@app.get("/api/dashboard")
def dashboard(
    scope: str = "operador",
    authorization: str | None = Header(default=None),
) -> dict[str, object]:
    operator_login, role = authenticated_role(authorization)
    if scope in {"admin", "analise"} and role != "admin":
        raise HTTPException(status_code=403, detail="Dashboard restrito ao administrador")

    current_operator = operator_for_login(operator_login)
    operation_items = list(operations.values())
    if scope == "operador" and role != "admin":
        operation_items = [
            item
            for item in operation_items
            if current_operator is not None
            and item["operador_id"] == current_operator["id"]
        ]
    total_processed = sum(int(item["paletes"]) for item in operation_items)
    completed = sum(item["status"] == "concluida" for item in operation_items)
    in_progress = sum(item["status"] == "em_andamento" for item in operation_items)
    active_centers = sum(bool(item["ativo"]) for item in distribution_centers.values())
    pbr_total = sum(
        int(item["paletes"]) for item in operation_items if item["tipo_palete"] == "PBR"
    )
    disposable_total = max(total_processed - pbr_total, 0)
    damage_total = sum(int(item["avarias"]) for item in operation_items)
    pbr_share = pbr_total / total_processed if total_processed else 0.0

    return {
        "scope": scope,
        "total_operadores": len(operators),
        "centros_ativos": active_centers,
        "operacoes_hoje": sum(
            str(item["data_hora"]).startswith(
                datetime.now().date().isoformat()
            )
            for item in operation_items
        ),
        "eficiencia_geral": 0.92,
        "operacoes_concluidas": completed,
        "operacoes_em_andamento": in_progress,
        "tempo_medio_minutos": 24,
        "total_processado": total_processed,
        "tempo_medio_scan_segundos": 1.2,
        "variacao_semanal": 0.124,
        "melhoria_scan_segundos": -0.3,
        "volume_semanal": [45, 65, 85, 55, 100, 35, 25],
        "pbr_percentual": pbr_share,
        "descartavel_percentual": 1.0 - pbr_share,
        "qualidade_pbr": 0.942,
        "rejeicoes_detectadas": damage_total,
    }
