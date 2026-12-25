# Loads .env, then runs dbt from the project venv. Usage: .\scripts\dbt.ps1 build
$root = Split-Path $PSScriptRoot -Parent
$envFile = Join-Path $root '.env'
if (-not (Test-Path $envFile)) { throw "Missing $envFile. Copy .env.example to .env and fill it in." }
foreach ($line in Get-Content $envFile) {
    if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=(.*)$') {
        [Environment]::SetEnvironmentVariable($Matches[1], $Matches[2].Trim(), 'Process')
    }
}
Push-Location $root
try { & (Join-Path $root '.venv\Scripts\dbt.exe') @args } finally { Pop-Location }
exit $LASTEXITCODE
