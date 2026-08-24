# PalletSort

Aplicativo Flutter para operação logística com captura pela câmera e detecção de
paletes em um backend FastAPI + Ultralytics YOLO.

## O que funciona agora

- o botão **Scanear paletes** abre a câmera, captura uma foto e envia para a API;
- a API identifica e conta paletes, desenha as caixas e devolve a imagem ao app;
- o perfil autenticado consulta e atualiza dados profissionais e preferências na API;
- dashboards, histórico e detalhes de operações carregam dados operacionais da API;
- operadores e centros de distribuição podem ser cadastrados, atualizados e excluídos pelo administrador;
- uma nova operação é criada antes do scanner e recebe automaticamente as contagens, avarias e a classificação PBR/descartável;
- autenticação valida senha protegida por PBKDF2 e envia um código 2FA de uso único por e-mail;
- o logout invalida o token de sessão persistido após a confirmação do código 2FA;
- SQLite preserva os dados localmente e uma fila transacional sincroniza perfis, operadores, CDs e operações com o Firestore;
- Android, iOS, web e desktop usam o endereço da API configurado no build;
- a tela informa claramente quando o modelo opcional de avarias não está instalado.

O detector padrão reconhece a classe `pallet`. A classificação PBR/descartável usa
a marca PBR oficial e a regra operacional: se a região for de madeira e a marca não
for encontrada, o palete é considerado descartável. A análise de danos continua
dependendo de um modelo próprio e dados representativos do ambiente real.

## Preparar o backend

Crie o ambiente e instale as dependências:

```powershell
python -m venv backend/.venv
backend/.venv/Scripts/python.exe -m pip install -r backend/requirements.txt
```

Baixe o detector de paletes validado por SHA-256:

```powershell
powershell -ExecutionPolicy Bypass -File backend/download_model.ps1
backend/.venv/Scripts/python.exe backend/download_ocr_models.py
```

Inicie a API:

```powershell
powershell -ExecutionPolicy Bypass -File backend/start.ps1
```

A documentação fica em `http://127.0.0.1:8000/docs` e o estado dos modelos em
`http://127.0.0.1:8000/api/health`.

## SQLite, Firebase e 2FA por e-mail

O arquivo local é criado automaticamente em `backend/data/palletsort.db`. As
senhas, sessões e tentativas 2FA permanecem somente no SQLite. Os demais dados são
gravados primeiro no SQLite e colocados em uma fila persistente para o Firestore,
evitando perda quando a internet estiver indisponível.

Copie `backend/.env.example` para `backend/.env`. Para conectar o Firebase:

1. crie um projeto e um banco Cloud Firestore;
2. baixe a chave JSON de uma conta de serviço e salve-a como
   `backend/firebase-service-account.json`;
3. defina `PALLETSORT_FIREBASE_ENABLED=true` e aponte
   `GOOGLE_APPLICATION_CREDENTIALS` para o arquivo.

A configuração oficial do Admin SDK está em
<https://firebase.google.com/docs/admin/setup>. O estado completo e a quantidade
de escritas pendentes ficam em `GET /api/system/storage`; administradores podem
tentar novamente com `POST /api/system/sync`.

Para enviar o código pelo Gmail, ative a verificação em duas etapas da conta,
crie uma senha de app e informe-a somente em
`PALLETSORT_SMTP_APP_PASSWORD` dentro de `backend/.env`. Não use a senha normal da
conta e nunca versione esse arquivo. O Gmail documenta as senhas de app em
<https://support.google.com/mail/answer/185833>.

Enquanto a senha de app não estiver configurada,
`PALLETSORT_ALLOW_DEBUG_OTP=true` mantém o código visível no aplicativo apenas para
desenvolvimento. Em produção, use `false`.

## Executar o aplicativo

No emulador Android, `10.0.2.2` já aponta para o computador:

```powershell
flutter run
```

Em um celular físico, mantenha o aparelho e o computador na mesma rede e informe o
IPv4 do computador:

```powershell
flutter run --dart-define=PALLETSORT_API_URL=http://192.168.0.10:8000
```

Troque `192.168.0.10` pelo endereço correto e mantenha a API ligada.

## Arquitetura do aplicativo

O código Flutter segue MVVM:

- `lib/views/`: telas e navegação;
- `lib/view_models/`: estado e regras de apresentação;
- `lib/data/models/`: modelos de domínio e respostas da API;
- `lib/data/repositories/`: acesso à API e às fontes de dados;
- `lib/data/mock/`: dados locais usados durante o desenvolvimento;
- `lib/core/`: rotas, tema, configuração e injeção de dependências;
- `lib/widgets/`: componentes visuais reutilizáveis.

As Views não fazem chamadas HTTP nem acessam dados simulados diretamente. Os
repositórios podem ser injetados nos ViewModels, o que permite substituir os mocks
por uma fonte real e testar cada camada isoladamente.

Para acessar a demonstração, use `OP-0024` (operador) ou `ADM-001`
(administrador), com a senha local `Pallet@123`. Troque
`PALLETSORT_SEED_PASSWORD` antes do primeiro uso em outro ambiente. Os tokens
expiram em oito horas e os códigos 2FA expiram em cinco minutos, aceitam no máximo
cinco tentativas e deixam de funcionar após o primeiro uso.

## Modelos

O detector padrão é o `whole_pallet_n_640.pt`, do projeto público
`EFFGRP/yolov11n-warehouse-pallets-640` (Apache-2.0). O modelo foi treinado para
paletes carregados em primeiro plano. Paletes vazios, distantes ou em outro domínio
podem exigir ajuste fino com fotos próprias.

O pipeline em `ml/` prepara e valida um dataset local com 11.471 imagens e 276.118
caixas de palete. Um treinamento completo deve ser executado em GPU; a tentativa em
CPU foi interrompida após duas épocas porque levaria vários dias e ainda apresentava
métricas insuficientes.

### Avarias

O backend procura opcionalmente
`backend/models/pallet_damage_detector.pt`. Quando esse arquivo existe, a mesma
requisição executa o segundo modelo e destaca classes como `damage`, `demage`,
`avaria`, `broken` ou `crack`. Sem esse peso, a API retorna
`damage_analysis_available: false`; o app mostra **Não analisado**, e não um falso
“0 avarias”.

Foram localizados datasets públicos de danos, mas eles têm somente 51 ou 114 imagens
originais e o download exige autenticação do provedor. Use-os apenas como ponto de
partida e valide as anotações com alguém que conheça o critério operacional.

### PBR versus descartável

A API procura a marca `PBR` por OCR dentro de cada palete detectado e estima se a
região inferior tem aparência de madeira. Madeira com marca PBR é classificada como
`pbr`; madeira sem marca visível é `descartavel`; quando a madeira não pode ser
confirmada, retorna `indeterminado`. Como a marca pode ficar oculta conforme o
ângulo, resultados descartáveis incluem `review_required: true`.

Se o detector principal não localizar um palete vazio, a área inteira enquadrada no
scanner é usada como fallback. Esse caminho só confirma o palete quando encontra a
marca PBR ou aparência de madeira e sempre solicita revisão.

Para evoluir essa regra para um classificador visual treinado, fotografe cada classe
em diferentes ângulos, iluminações, distâncias e estados de conservação, evitando
que fotos do mesmo palete apareçam simultaneamente no treino e na validação.

Consulte [ml/README.md](ml/README.md) e
[ml/ANNOTATION_GUIDE.md](ml/ANNOTATION_GUIDE.md) para preparação, treino e critérios
de anotação.
