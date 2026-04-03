# Verify Setup Script
# Checks if all components are properly configured

Write-Host "🔍 Verifying AI Memory Agent Setup..." -ForegroundColor Cyan
Write-Host ""

$allGood = $true

# Check 1: Docker
Write-Host "1. Checking Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Docker installed: $dockerVersion" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Docker not found" -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "   ❌ Docker not found" -ForegroundColor Red
    $allGood = $false
}

# Check 2: Docker Running
Write-Host "2. Checking if Docker is running..." -ForegroundColor Yellow
try {
    $dockerPs = docker ps 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Docker is running" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Docker is not running. Please start Docker Desktop." -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "   ❌ Docker is not running" -ForegroundColor Red
    $allGood = $false
}

# Check 3: Oracle Container
Write-Host "3. Checking Oracle container..." -ForegroundColor Yellow
$oracleContainer = docker ps --filter "name=oracle-26ai" --format "{{.Names}}" 2>$null
if ($oracleContainer -eq "oracle-26ai") {
    Write-Host "   ✅ Oracle container 'oracle-26ai' is running" -ForegroundColor Green
} else {
    $oracleContainerStopped = docker ps -a --filter "name=oracle-26ai" --format "{{.Names}}" 2>$null
    if ($oracleContainerStopped -eq "oracle-26ai") {
        Write-Host "   ⚠️  Oracle container exists but is stopped" -ForegroundColor Yellow
        Write-Host "   Run: docker start oracle-26ai" -ForegroundColor Gray
    } else {
        Write-Host "   ❌ Oracle container not found" -ForegroundColor Red
        Write-Host "   Run: .\scripts\setup_oracle.ps1" -ForegroundColor Gray
        $allGood = $false
    }
}

# Check 4: Python
Write-Host "4. Checking Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Python installed: $pythonVersion" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Python not found" -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "   ❌ Python not found" -ForegroundColor Red
    $allGood = $false
}

# Check 5: Node.js
Write-Host "5. Checking Node.js..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Node.js installed: $nodeVersion" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Node.js not found" -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "   ❌ Node.js not found" -ForegroundColor Red
    $allGood = $false
}

# Check 6: Backend .env file
Write-Host "6. Checking backend configuration..." -ForegroundColor Yellow
if (Test-Path "$PSScriptRoot\..\backend\.env") {
    Write-Host "   ✅ .env file exists" -ForegroundColor Green
    
    $envContent = Get-Content "$PSScriptRoot\..\backend\.env" -Raw
    if ($envContent -match "OPENAI_API_KEY=sk-") {
        Write-Host "   ✅ OpenAI API key configured" -ForegroundColor Green
    } elseif ($envContent -match "OPENAI_API_KEY=your_") {
        Write-Host "   ⚠️  OpenAI API key not set (still using placeholder)" -ForegroundColor Yellow
        Write-Host "   Edit backend\.env and add your actual API key" -ForegroundColor Gray
        $allGood = $false
    } else {
        Write-Host "   ⚠️  OpenAI API key format unclear" -ForegroundColor Yellow
        $allGood = $false
    }
} else {
    Write-Host "   ❌ .env file not found" -ForegroundColor Red
    Write-Host "   Copy backend\.env.example to backend\.env" -ForegroundColor Gray
    $allGood = $false
}

# Check 7: Backend dependencies
Write-Host "7. Checking backend dependencies..." -ForegroundColor Yellow
if (Test-Path "$PSScriptRoot\..\backend\venv") {
    Write-Host "   ✅ Virtual environment exists" -ForegroundColor Green
} else {
    Write-Host "   ⚠️  Virtual environment not found" -ForegroundColor Yellow
    Write-Host "   Will be created when you run start_backend.ps1" -ForegroundColor Gray
}

# Check 8: Frontend dependencies
Write-Host "8. Checking frontend dependencies..." -ForegroundColor Yellow
if (Test-Path "$PSScriptRoot\..\frontend\node_modules") {
    Write-Host "   ✅ Node modules installed" -ForegroundColor Green
} else {
    Write-Host "   ⚠️  Node modules not installed" -ForegroundColor Yellow
    Write-Host "   Will be installed when you run start_frontend.ps1" -ForegroundColor Gray
}

# Check 9: Backend server
Write-Host "9. Checking if backend is running..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8000/health" -TimeoutSec 2 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        Write-Host "   ✅ Backend is running on http://localhost:8000" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  Backend not responding" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ⚠️  Backend not running" -ForegroundColor Yellow
    Write-Host "   Run: .\scripts\start_backend.ps1" -ForegroundColor Gray
}

# Check 10: Frontend server
Write-Host "10. Checking if frontend is running..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000" -TimeoutSec 2 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        Write-Host "   ✅ Frontend is running on http://localhost:3000" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  Frontend not responding" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ⚠️  Frontend not running" -ForegroundColor Yellow
    Write-Host "   Run: .\scripts\start_frontend.ps1" -ForegroundColor Gray
}

# Summary
Write-Host ""
Write-Host "=" * 60 -ForegroundColor Gray
if ($allGood) {
    Write-Host "✅ All critical checks passed!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Start backend:  .\scripts\start_backend.ps1" -ForegroundColor White
    Write-Host "2. Start frontend: .\scripts\start_frontend.ps1" -ForegroundColor White
    Write-Host "3. Open browser:   http://localhost:3000" -ForegroundColor White
} else {
    Write-Host "⚠️  Some issues found. Please fix them before proceeding." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Quick fixes:" -ForegroundColor Cyan
    Write-Host "- Install Docker Desktop: https://www.docker.com/products/docker-desktop" -ForegroundColor White
    Write-Host "- Install Python 3.10+: https://www.python.org/downloads/" -ForegroundColor White
    Write-Host "- Install Node.js 18+: https://nodejs.org/" -ForegroundColor White
    Write-Host "- Setup Oracle: .\scripts\setup_oracle.ps1" -ForegroundColor White
    Write-Host "- Configure API key: Edit backend\.env" -ForegroundColor White
}
Write-Host "=" * 60 -ForegroundColor Gray
Write-Host ""
