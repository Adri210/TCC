$ErrorActionPreference = 'Stop'

$modelUri = 'https://huggingface.co/EFFGRP/yolov11n-warehouse-pallets-640/resolve/main/whole_pallet_n_640.pt'
$expectedSha256 = 'CF92EA1FB5D478693A5D22B9A48BDEDE0A812BB266C8CEEC45C9EA58940FC2F4'
$modelsDirectory = Join-Path $PSScriptRoot 'models'
$target = Join-Path $modelsDirectory 'pallet_detector_hf.pt'
$temporaryTarget = Join-Path $modelsDirectory 'pallet_detector_hf.download'

New-Item -ItemType Directory -Force -Path $modelsDirectory | Out-Null

if (Test-Path -LiteralPath $target) {
    $currentHash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
    if ($currentHash -eq $expectedSha256) {
        Write-Host 'Detector de paletes já está instalado e validado.'
        exit 0
    }
    throw "Já existe um modelo diferente em $target. O arquivo não foi sobrescrito."
}

if (Test-Path -LiteralPath $temporaryTarget) {
    throw "Remova o download incompleto antes de tentar novamente: $temporaryTarget"
}

Invoke-WebRequest -Uri $modelUri -OutFile $temporaryTarget
$downloadHash = (Get-FileHash -LiteralPath $temporaryTarget -Algorithm SHA256).Hash
if ($downloadHash -ne $expectedSha256) {
    throw 'O modelo baixado falhou na verificação SHA-256.'
}

Move-Item -LiteralPath $temporaryTarget -Destination $target
Write-Host "Detector instalado em $target"
