# Modelos de visão

O backend usa `pallet_detector_hf.pt` para localizar e contar paletes. O arquivo é
ignorado pelo Git; instale uma cópia validada executando:

```powershell
powershell -ExecutionPolicy Bypass -File backend/download_model.ps1
```

O peso padrão é o `whole_pallet_n_640.pt` do projeto
`EFFGRP/yolov11n-warehouse-pallets-640`, distribuído sob Apache-2.0. Ele reconhece
somente a classe `pallet` e não classifica o tipo ou o estado do palete.

## PBR e descartável

A classificação de tipo usa OCR e a regra operacional definida para o projeto:

- madeira com a marca oficial `PBR` visível: `pbr`;
- madeira sem marca PBR detectável: `descartavel`;
- material não confirmado como madeira: `indeterminado`.

Depois de instalar `backend/requirements.txt`, baixe os modelos do OCR com:

```powershell
backend/.venv/Scripts/python.exe backend/download_ocr_models.py
```

Os arquivos são salvos em `backend/models/easyocr/` e ignorados pelo Git. A ausência
da marca é uma regra de negócio, não uma prova visual; por isso resultados
descartáveis são sinalizados para revisão.

Quando o detector de caixas não reconhece um palete vazio, o backend analisa a área
inteira enquadrada pelo scanner. Esse fallback é identificado no JSON por
`pallet_detection_fallback_used: true`.

## Avarias

Um segundo peso opcional pode ser colocado em
`backend/models/pallet_damage_detector.pt`. Enquanto ele não existir, a API retorna
`damage_analysis_available: false` e o aplicativo exibe “Não analisado”, em vez de
um falso resultado de zero avarias.

Para usar caminhos diferentes, defina `PALLETSORT_MODEL_PATH`,
`PALLETSORT_DAMAGE_MODEL_PATH` e `PALLETSORT_OCR_MODEL_DIR` antes de iniciar a API.
