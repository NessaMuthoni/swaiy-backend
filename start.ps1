# Swaiy Backend - Quick Start Script for Windows PowerShell

Write-Host "🚀 Swaiy Backend - Quick Start" -ForegroundColor Cyan
Write-Host "================================`n" -ForegroundColor Cyan

# Check if .env exists
if (-not (Test-Path ".env")) {
    Write-Host "⚠️  .env file not found. Creating from .env.example..." -ForegroundColor Yellow
    Copy-Item ".env.example" ".env"
    Write-Host "✅ .env file created. Please edit it with your configuration.`n" -ForegroundColor Green
    Write-Host "Press any key to continue after editing .env file..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

# Check Docker installation
Write-Host "🔍 Checking Docker installation..." -ForegroundColor Cyan
try {
    $dockerVersion = docker --version
    Write-Host "✅ Docker found: $dockerVersion" -ForegroundColor Green
    
    # Ask user which mode to run
    Write-Host "`nSelect startup mode:" -ForegroundColor Cyan
    Write-Host "1. Docker (Recommended - All services in containers)" -ForegroundColor White
    Write-Host "2. Local (Python + External PostgreSQL/Redis)" -ForegroundColor White
    $mode = Read-Host "`nEnter choice (1 or 2)"
    
    if ($mode -eq "1") {
        Write-Host "`n🐳 Starting with Docker..." -ForegroundColor Cyan
        
        # Check if containers are already running
        $running = docker-compose ps --services --filter "status=running"
        if ($running) {
            Write-Host "⚠️  Services already running. Restarting..." -ForegroundColor Yellow
            docker-compose restart
        } else {
            Write-Host "📦 Building and starting services..." -ForegroundColor Cyan
            docker-compose up -d --build
        }
        
        Write-Host "`n⏳ Waiting for services to be healthy..." -ForegroundColor Cyan
        Start-Sleep -Seconds 10
        
        # Check service status
        Write-Host "`n📊 Service Status:" -ForegroundColor Cyan
        docker-compose ps
        
        Write-Host "`n✅ Services started!" -ForegroundColor Green
        Write-Host "`n🌐 Access points:" -ForegroundColor Cyan
        Write-Host "  • API: http://localhost:8000" -ForegroundColor White
        Write-Host "  • Docs: http://localhost:8000/docs" -ForegroundColor White
        Write-Host "  • Health: http://localhost:8000/health" -ForegroundColor White
        Write-Host "`n📋 Useful commands:" -ForegroundColor Cyan
        Write-Host "  • View logs: docker-compose logs -f api" -ForegroundColor White
        Write-Host "  • Stop services: docker-compose down" -ForegroundColor White
        Write-Host "  • Restart: docker-compose restart" -ForegroundColor White
        
        # Test health endpoint
        Write-Host "`n🔍 Testing health endpoint..." -ForegroundColor Cyan
        Start-Sleep -Seconds 5
        try {
            $response = Invoke-RestMethod -Uri "http://localhost:8000/health" -Method Get
            Write-Host "✅ Health check passed!" -ForegroundColor Green
            Write-Host "Status: $($response.status)" -ForegroundColor White
        } catch {
            Write-Host "⚠️  Health check failed. Services might still be starting..." -ForegroundColor Yellow
            Write-Host "Please wait a moment and try: http://localhost:8000/health" -ForegroundColor Yellow
        }
        
    } elseif ($mode -eq "2") {
        Write-Host "`n🐍 Starting with Local Python..." -ForegroundColor Cyan
        
        # Check if venv exists
        if (-not (Test-Path "venv")) {
            Write-Host "📦 Creating virtual environment..." -ForegroundColor Cyan
            python -m venv venv
            Write-Host "✅ Virtual environment created" -ForegroundColor Green
        }
        
        # Activate venv
        Write-Host "🔄 Activating virtual environment..." -ForegroundColor Cyan
        & ".\venv\Scripts\Activate.ps1"
        
        # Install dependencies
        Write-Host "📦 Installing dependencies..." -ForegroundColor Cyan
        pip install --upgrade pip --quiet
        pip install -r requirements.txt --quiet
        
        Write-Host "✅ Dependencies installed" -ForegroundColor Green
        
        # Check database connection
        Write-Host "`n🔍 Make sure PostgreSQL and Redis are running!" -ForegroundColor Yellow
        Write-Host "Press any key when ready..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        
        # Run migrations
        Write-Host "`n🗄️  Running database migrations..." -ForegroundColor Cyan
        alembic upgrade head
        
        Write-Host "`n🚀 Starting development server..." -ForegroundColor Cyan
        Write-Host "Press Ctrl+C to stop`n" -ForegroundColor Yellow
        
        uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
    } else {
        Write-Host "❌ Invalid choice. Exiting." -ForegroundColor Red
        exit 1
    }
    
} catch {
    Write-Host "❌ Docker not found or not running." -ForegroundColor Red
    Write-Host "Please install Docker Desktop or run in Local mode.`n" -ForegroundColor Yellow
    
    Write-Host "Falling back to Local mode..." -ForegroundColor Cyan
    
    # Check Python
    try {
        $pythonVersion = python --version
        Write-Host "✅ Python found: $pythonVersion" -ForegroundColor Green
        
        # Check if venv exists
        if (-not (Test-Path "venv")) {
            Write-Host "📦 Creating virtual environment..." -ForegroundColor Cyan
            python -m venv venv
        }
        
        Write-Host "`n🔄 To continue:" -ForegroundColor Cyan
        Write-Host "1. Activate virtual environment: .\venv\Scripts\Activate.ps1" -ForegroundColor White
        Write-Host "2. Install dependencies: pip install -r requirements.txt" -ForegroundColor White
        Write-Host "3. Configure .env file" -ForegroundColor White
        Write-Host "4. Run migrations: alembic upgrade head" -ForegroundColor White
        Write-Host "5. Start server: uvicorn app.main:app --reload`n" -ForegroundColor White
        
    } catch {
        Write-Host "❌ Python not found. Please install Python 3.11+" -ForegroundColor Red
        exit 1
    }
}

Write-Host "`n✨ Happy coding! ✨`n" -ForegroundColor Cyan
