param(
    [switch]$ForceInstall
)

$ErrorActionPreference = "Stop"

$backendDir = Join-Path $PSScriptRoot "backend"

if (-not (Test-Path $backendDir)) {
    Write-Error "Backend directory not found at: $backendDir"
    exit 1
}

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Error "Node.js is not installed or not in PATH."
    exit 1
}

if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    Write-Error "npm is not installed or not in PATH."
    exit 1
}

Push-Location $backendDir
try {
    if ($ForceInstall -or -not (Test-Path "node_modules")) {
        Write-Host "Installing backend dependencies..."
        npm install
        if ($LASTEXITCODE -ne 0) {
            Write-Error "npm install failed with exit code $LASTEXITCODE"
            exit $LASTEXITCODE
        }
    } else {
        Write-Host "Dependencies already installed. Skipping npm install (use -ForceInstall to reinstall)."
    }

    $port = 3000
    $existingConnections = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
    if ($existingConnections) {
        $pidsToStop = $existingConnections | Select-Object -ExpandProperty OwningProcess -Unique
        foreach ($procId in $pidsToStop) {
            Write-Host "Stopping existing process on port $port (PID: $procId)..."
            Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
        }
        Start-Sleep -Milliseconds 500
    }

    Write-Host "Starting backend server..."
    npm start
}
finally {
    Pop-Location
}
