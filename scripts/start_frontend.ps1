# Start Frontend Server Script

Write-Host "🎨 Starting AI Memory Agent Frontend..." -ForegroundColor Cyan

# Navigate to frontend directory
Set-Location -Path "$PSScriptRoot\..\frontend"

# Check if node_modules exists
if (-not (Test-Path "node_modules")) {
    Write-Host "`n📦 Installing dependencies..." -ForegroundColor Yellow
    npm install
}

# Start frontend server
Write-Host "`n🚀 Starting Vite development server..." -ForegroundColor Cyan
Write-Host "Frontend will be available at http://localhost:3000" -ForegroundColor Green
Write-Host "`nPress Ctrl+C to stop the server`n" -ForegroundColor Yellow

npm run dev
