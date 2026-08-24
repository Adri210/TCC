$ErrorActionPreference = 'Stop'
$backendRoot = $PSScriptRoot
$pythonExe = Join-Path $backendRoot '.venv\Scripts\python.exe'

if (-not (Test-Path -LiteralPath $pythonExe)) {
    throw 'Ambiente não encontrado. Execute primeiro: python -m venv backend/.venv'
}

Set-Location -LiteralPath $backendRoot
& $pythonExe -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
