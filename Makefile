# Swaiy Backend Makefile
# Common commands for development and deployment

.PHONY: help setup install dev test lint format clean docker-build docker-up docker-down migrate migrate-create db-upgrade db-downgrade

# Default target
help:
	@echo "Swaiy Backend - Available Commands:"
	@echo ""
	@echo "Setup & Installation:"
	@echo "  make setup          - Initial setup (create venv, install deps)"
	@echo "  make install        - Install dependencies"
	@echo ""
	@echo "Development:"
	@echo "  make dev            - Run development server"
	@echo "  make test           - Run tests with coverage"
	@echo "  make lint           - Run linters (flake8, mypy)"
	@echo "  make format         - Format code (black, isort)"
	@echo ""
	@echo "Database:"
	@echo "  make migrate        - Create new migration"
	@echo "  make db-upgrade     - Apply migrations"
	@echo "  make db-downgrade   - Rollback last migration"
	@echo ""
	@echo "Docker:"
	@echo "  make docker-build   - Build Docker images"
	@echo "  make docker-up      - Start all services"
	@echo "  make docker-down    - Stop all services"
	@echo "  make docker-logs    - View logs"
	@echo ""
	@echo "Cleanup:"
	@echo "  make clean          - Remove cache and temporary files"

# ============================================================================
# SETUP & INSTALLATION
# ============================================================================

setup:
	@echo "Setting up Swaiy Backend..."
	python -m venv venv
	@echo "Virtual environment created. Activate with:"
	@echo "  Windows: venv\\Scripts\\activate"
	@echo "  Linux/Mac: source venv/bin/activate"
	@echo "Then run: make install"

install:
	@echo "Installing dependencies..."
	pip install --upgrade pip
	pip install -r requirements.txt
	@echo "Dependencies installed!"

# ============================================================================
# DEVELOPMENT
# ============================================================================

dev:
	@echo "Starting development server..."
	uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

test:
	@echo "Running tests with coverage..."
	pytest --cov=app --cov-report=html --cov-report=term-missing tests/
	@echo "Coverage report generated in htmlcov/index.html"

test-watch:
	@echo "Running tests in watch mode..."
	pytest-watch

lint:
	@echo "Running linters..."
	flake8 app tests --max-line-length=100 --exclude=__pycache__,*.pyc,alembic
	mypy app --ignore-missing-imports

format:
	@echo "Formatting code..."
	black app tests --line-length=100
	isort app tests --profile black

format-check:
	@echo "Checking code format..."
	black app tests --check --line-length=100
	isort app tests --check-only --profile black

# ============================================================================
# DATABASE
# ============================================================================

migrate:
	@echo "Creating new migration..."
	@read -p "Enter migration message: " MSG; \
	alembic revision --autogenerate -m "$$MSG"

db-upgrade:
	@echo "Applying migrations..."
	alembic upgrade head

db-downgrade:
	@echo "Rolling back last migration..."
	alembic downgrade -1

db-reset:
	@echo "Resetting database (WARNING: This will delete all data)..."
	alembic downgrade base
	alembic upgrade head

# ============================================================================
# DOCKER
# ============================================================================

docker-build:
	@echo "Building Docker images..."
	docker-compose build

docker-up:
	@echo "Starting Docker services..."
	docker-compose up -d
	@echo "Services started! API: http://localhost:8000"
	@echo "View logs with: make docker-logs"

docker-down:
	@echo "Stopping Docker services..."
	docker-compose down

docker-logs:
	@echo "Viewing logs (Ctrl+C to exit)..."
	docker-compose logs -f

docker-restart:
	@echo "Restarting services..."
	docker-compose restart

docker-clean:
	@echo "Removing all containers, volumes, and images..."
	docker-compose down -v --rmi all

# ============================================================================
# CELERY WORKER
# ============================================================================

worker:
	@echo "Starting Celery worker..."
	celery -A app.workers.celery_app worker --loglevel=info --concurrency=2

worker-dev:
	@echo "Starting Celery worker with auto-reload..."
	watchmedo auto-restart --directory=./app --pattern=*.py --recursive -- celery -A app.workers.celery_app worker --loglevel=info

# ============================================================================
# UTILITIES
# ============================================================================

clean:
	@echo "Cleaning up..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2>/dev/null || true
	rm -rf htmlcov .coverage
	@echo "Cleanup complete!"

shell:
	@echo "Starting Python shell with app context..."
	python -i -c "from app.main import app; from app.db.session import AsyncSessionLocal"

check-env:
	@echo "Checking environment configuration..."
	python -c "from app.core.config import settings; print(f'Environment: {settings.ENVIRONMENT}'); print(f'Database: {settings.POSTGRES_DB}'); print(f'Debug: {settings.DEBUG}')"

# ============================================================================
# PRODUCTION
# ============================================================================

prod:
	@echo "Starting production server..."
	uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4

deploy-check:
	@echo "Running pre-deployment checks..."
	make format-check
	make lint
	make test
	@echo "All checks passed!"
