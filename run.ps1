Param(
    [string]$PythonPath = ".\.venv\Scripts\python.exe",
    [string]$ScriptPath = ".\main.py"
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Split-Path -Parent $MyInvocation.MyCommand.Path)

if (!(Test-Path $PythonPath)) {
    Write-Host "Venv não encontrado. Tentando usar 'python' do sistema..."
    $PythonPath = "python"
}

# Garante que o Chromium do Playwright existe (ignora erros)
try {
    & $PythonPath -m playwright install chromium | Out-Null
} catch {}

& $PythonPath $ScriptPath
