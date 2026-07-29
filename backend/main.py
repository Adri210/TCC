from fastapi import FastAPI, HTTPException, status
from pydantic import BaseModel
import pyotp
import firebase_admin
from firebase_admin import credentials, auth

# Inicialize o Firebase com suas credenciais
# cred = credentials.Certificate("caminho/para/seu/firebase-adminsdk.json")
# firebase_admin.initialize_app(cred)

app = FastAPI()

# Modelos de Dados (Pydantic)
class LoginRequest(BaseModel):
    id_operador: str
    senha: str

class Verify2FARequest(BaseModel):
    id_operador: str
    codigo_2fa: str

# Banco de dados simulado para guardar o segredo 2FA de cada usuário
# Na vida real, salve isso no Firestore associado ao ID do usuário.
user_2fa_secrets = {
    "OP-0024": pyotp.random_base32(),
    "ADM-001": pyotp.random_base32()
}

@app.post("/api/login")
def login(request: LoginRequest):
    # 1. Aqui você validaria a senha no Firebase Auth
    # Exemplo (conceitual): auth.get_user_by_email(request.id_operador + "@palletsort.com")
    
    # Simulando a validação para o exemplo
    if request.id_operador not in user_2fa_secrets:
        raise HTTPException(status_code=401, detail="Credenciais inválidas")
    
    # 2. Se a senha estiver correta, avisa o app que precisa de 2FA
    return {
        "status": "success",
        "message": "Credenciais validadas, código 2FA necessário.",
        "requires_2fa": True,
        # Apenas para testes, vamos mostrar o código no terminal:
        "debug_code": pyotp.TOTP(user_2fa_secrets[request.id_operador]).now()
    }

@app.post("/api/verify-2fa")
def verify_2fa(request: Verify2FARequest):
    secret = user_2fa_secrets.get(request.id_operador)
    if not secret:
        raise HTTPException(status_code=404, detail="Usuário não encontrado")
    
    totp = pyotp.TOTP(secret)
    if totp.verify(request.codigo_2fa):
        # 2FA validado! Aqui você geraria e retornaria um Token JWT ou Firebase Custom Token
        # custom_token = auth.create_custom_token(request.id_operador)
        return {
            "status": "success", 
            "token": "seu_token_jwt_seguro_aqui",
            "role": "admin" if request.id_operador.startswith("ADM") else "operador"
        }
    else:
        raise HTTPException(status_code=401, detail="Código 2FA inválido")