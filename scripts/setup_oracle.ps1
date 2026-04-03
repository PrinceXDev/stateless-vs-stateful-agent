# Setup Oracle AI Database 26ai Script

Write-Host "🐳 Setting up Oracle AI Database 26ai..." -ForegroundColor Cyan

# Check if Docker is running
Write-Host "`n📦 Checking Docker..." -ForegroundColor Yellow
$dockerRunning = docker ps 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker is not running. Please start Docker Desktop." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Docker is running" -ForegroundColor Green

# Check if container already exists
$existingContainer = docker ps -a --filter "name=oracle-26ai" --format "{{.Names}}"
if ($existingContainer -eq "oracle-26ai") {
    Write-Host "`n⚠️  Container 'oracle-26ai' already exists." -ForegroundColor Yellow
    $response = Read-Host "Do you want to remove and recreate it? (y/n)"
    if ($response -eq "y") {
        Write-Host "Removing existing container..." -ForegroundColor Yellow
        docker rm -f oracle-26ai
    } else {
        Write-Host "Starting existing container..." -ForegroundColor Yellow
        docker start oracle-26ai
        Write-Host "✅ Oracle Database is starting" -ForegroundColor Green
        exit 0
    }
}

# Pull Oracle Database Free image
Write-Host "`n📥 Pulling Oracle Database Free image..." -ForegroundColor Yellow
Write-Host "This may take several minutes..." -ForegroundColor Gray
docker pull container-registry.oracle.com/database/free:latest

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to pull Oracle image" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Image pulled successfully" -ForegroundColor Green

# Run Oracle container
Write-Host "`n🚀 Starting Oracle Database container..." -ForegroundColor Yellow
docker run -d `
  --name oracle-26ai `
  -p 1521:1521 `
  -e ORACLE_PWD=Learn123 `
  container-registry.oracle.com/database/free:latest

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to start Oracle container" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Oracle container started" -ForegroundColor Green
Write-Host "`n⏳ Waiting for database to be ready..." -ForegroundColor Yellow
Write-Host "This will take 2-3 minutes. Watching logs..." -ForegroundColor Gray
Write-Host "(Press Ctrl+C once you see 'DATABASE IS READY TO USE!')`n" -ForegroundColor Yellow

# Follow logs
docker logs -f oracle-26ai
