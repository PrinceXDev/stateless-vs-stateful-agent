# Start Backend Server Script

Write-Host "🚀 Starting AI Memory Agent Backend..." -ForegroundColor Cyan

# Check if Docker is running
Write-Host "`n📦 Checking Docker..." -ForegroundColor Yellow
$dockerRunning = docker ps 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker is not running. Please start Docker Desktop." -ForegroundColor Red
    exit 1
}

# Check if Oracle container exists and is running
Write-Host "`n🔍 Checking Oracle Database..." -ForegroundColor Yellow
$oracleContainer = docker ps --filter "name=oracle-26ai" --format "{{.Names}}"
if ($oracleContainer -ne "oracle-26ai") {
    Write-Host "❌ Oracle container 'oracle-26ai' is not running." -ForegroundColor Red
    Write-Host "Starting Oracle container..." -ForegroundColor Yellow
    docker start oracle-26ai
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Failed to start Oracle container. Please run setup first." -ForegroundColor Red
        exit 1
    }
    Write-Host "⏳ Waiting for Oracle to be ready (this may take 2-3 minutes)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 30
}

Write-Host "✅ Oracle Database is running" -ForegroundColor Green

# Navigate to backend directory
Set-Location -Path "$PSScriptRoot\..\backend"

# Check if .env file exists
if (-not (Test-Path ".env")) {
    Write-Host "`n⚠️  .env file not found. Creating from .env.example..." -ForegroundColor Yellow
    Copy-Item ".env.example" ".env"
    Write-Host "❗ Please edit backend\.env and add your OPENAI_API_KEY" -ForegroundColor Red
    exit 1
}

# Check if virtual environment exists
if (-not (Test-Path "venv")) {
    Write-Host "`n📦 Creating virtual environment..." -ForegroundColor Yellow
    python -m venv venv
}

# Activate virtual environment
Write-Host "`n🔧 Activating virtual environment..." -ForegroundColor Yellow
& ".\venv\Scripts\Activate.ps1"

# Install dependencies
Write-Host "`n📦 Installing dependencies..." -ForegroundColor Yellow
pip install -r requirements.txt

# Start backend server
Write-Host "`n🚀 Starting FastAPI server..." -ForegroundColor Cyan
Write-Host "Backend will be available at http://localhost:8000" -ForegroundColor Green
Write-Host "API docs at http://localhost:8000/docs" -ForegroundColor Green
Write-Host "`nPress Ctrl+C to stop the server`n" -ForegroundColor Yellow

python main.py
