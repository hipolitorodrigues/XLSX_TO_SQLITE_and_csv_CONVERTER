# Script de Automação em 1 Clique: Criação de Ambiente Python 100% Portátil com Tkinter e Pip
param (
    [string]$TargetDir = "env01"
)

$ErrorActionPreference = "Stop"
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host " Criando Ambiente Python Portatil com Tkinter e Pip: $TargetDir" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan

# 1. URLs Oficiais do Python.org e PyPA
$pythonEmbedUrl = "https://www.python.org/ftp/python/3.13.2/python-3.13.2-embed-amd64.zip"
$tcltkMsiUrl    = "https://www.python.org/ftp/python/3.13.2/amd64/tcltk.msi"
$getPipUrl      = "https://bootstrap.pypa.io/get-pip.py"

$zipFile = "$PWD\tmp_python_embed.zip"
$msiFile = "$PWD\tmp_tcltk.msi"
$pipInstaller = "$PWD\tmp_get_pip.py"
$tmpExtractMsi = "$PWD\tmp_tcltk_extracted"

try {
    # 2. Download dos Pacotes
    Write-Host "[1/7] Baixando Python Embeddable do FTP..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri $pythonEmbedUrl -OutFile $zipFile

    Write-Host "[2/7] Baixando Componente Tkinter (tcltk.msi)..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri $tcltkMsiUrl -OutFile $msiFile

    Write-Host "[3/7] Baixando Instalador Oficial do Pip (get-pip.py)..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri $getPipUrl -OutFile $pipInstaller

    # 3. Extrair Python Embeddable na pasta destino
    Write-Host "[4/7] Extraindo Python Embeddable em '$TargetDir'..." -ForegroundColor Yellow
    if (Test-Path $TargetDir) { Remove-Item $TargetDir -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
    Expand-Archive -Path $zipFile -DestinationPath $TargetDir -Force

    # 4. Extrair tcltk.msi via msiexec
    Write-Host "[5/7] Extraindo arquivos do Tkinter..." -ForegroundColor Yellow
    if (Test-Path $tmpExtractMsi) { Remove-Item $tmpExtractMsi -Recurse -Force }
    $process = Start-Process -FilePath "msiexec.exe" -ArgumentList "/a `"$msiFile`" /qb TARGETDIR=`"$tmpExtractMsi`"" -Wait -PassThru
    
    # 5. Organizar DLLs e Bibliotecas Tkinter na pasta destino
    Write-Host "[6/7] Organizando DLLs e Bibliotecas Tkinter..." -ForegroundColor Yellow
    
    # DLLs
    $targetDlls = Join-Path $TargetDir "DLLs"
    New-Item -ItemType Directory -Force -Path $targetDlls | Out-Null
    
    $dllSource = if (Test-Path "$tmpExtractMsi\DLLs") { "$tmpExtractMsi\DLLs" } else { $tmpExtractMsi }
    Get-ChildItem -Path $dllSource -Filter "*.dll" -Recurse | Copy-Item -Destination $targetDlls -Force
    Get-ChildItem -Path $dllSource -Filter "*.pyd" -Recurse | Where-Object { $_.Name -like "*tkinter*" } | Copy-Item -Destination $targetDlls -Force

    # Libs (tkinter, tcl8.6, tk8.6)
    $targetLib = Join-Path $TargetDir "Lib"
    New-Item -ItemType Directory -Force -Path $targetLib | Out-Null
    
    $tkinterSrc = Get-ChildItem -Path $tmpExtractMsi -Filter "tkinter" -Recurse -Directory | Select-Object -First 1
    if ($tkinterSrc) { Copy-Item $tkinterSrc.FullName -Destination $targetLib -Recurse -Force }

    $tclSrc = Get-ChildItem -Path $tmpExtractMsi -Filter "tcl8.6" -Recurse -Directory | Select-Object -First 1
    if ($tclSrc) { Copy-Item $tclSrc.FullName -Destination $targetLib -Recurse -Force }

    $tkSrc = Get-ChildItem -Path $tmpExtractMsi -Filter "tk8.6" -Recurse -Directory | Select-Object -First 1
    if ($tkSrc) { Copy-Item $tkSrc.FullName -Destination $targetLib -Recurse -Force }

    # 6. Configurar python313._pth sem BOM
    $pthPath = Join-Path $TargetDir "python313._pth"
    $pthContent = "python313.zip`r`n.`r`nDLLs`r`nLib`r`nLib/site-packages`r`nimport site`r`n"
    [System.IO.File]::WriteAllText($pthPath, $pthContent, [System.Text.Encoding]::ASCII)

    # 6.5. Criar sitecustomize.py para isolamento completo de pacotes do usuário
    Write-Host "[6.5] Criando sitecustomize.py para garantir isolamento..." -ForegroundColor Yellow
    $siteCustomizePath = Join-Path $targetLib "sitecustomize.py"
    $siteCustomizeContent = @"
import sys
import site
import os

# Disable user site-packages loading
site.ENABLE_USER_SITE = False

# Remove any user-site directories already added to sys.path
user_base = site.getuserbase()
if user_base:
    user_base_abs = os.path.abspath(user_base).lower()
    sys.path = [p for p in sys.path if not os.path.abspath(p).lower().startswith(user_base_abs)]
"@
    [System.IO.File]::WriteAllText($siteCustomizePath, $siteCustomizeContent, [System.Text.Encoding]::UTF8)

    # 7. Instalar o Pip nativamente no ambiente
    Write-Host "[7/7] Instalação Nativa do Pip no ambiente '$TargetDir'..." -ForegroundColor Yellow
    $pythonExe = Join-Path $TargetDir "python.exe"
    & $pythonExe $pipInstaller --no-warn-script-location | Out-Null

    Write-Host "======================================================================" -ForegroundColor Green
    Write-Host " SUCESSO: Ambiente Python Portatil '$TargetDir' (com Tkinter e Pip) criado!" -ForegroundColor Green
    Write-Host "======================================================================" -ForegroundColor Green
}
finally {
    # Limpeza de temporarios
    Write-Host "Limpando arquivos temporarios de download..." -ForegroundColor Gray
    if (Test-Path $zipFile) { Remove-Item $zipFile -Force }
    if (Test-Path $msiFile) { Remove-Item $msiFile -Force }
    if (Test-Path $pipInstaller) { Remove-Item $pipInstaller -Force }
    if (Test-Path $tmpExtractMsi) { Remove-Item $tmpExtractMsi -Recurse -Force }
}
