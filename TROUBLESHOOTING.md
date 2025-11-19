# Troubleshooting Guide

## Common Issues and Solutions

### 1. Docker Issues

#### Problem: "Cannot connect to Docker daemon"
```powershell
# Solution: Start Docker Desktop
# Check Docker status:
docker --version
docker ps
```

#### Problem: "Port 8000 already in use"
```powershell
# Solution: Stop the process using the port
netstat -ano | findstr :8000
# Kill the process (replace PID):
taskkill /PID <PID> /F

# Or change the port in .env:
PORT=8001
```

#### Problem: "Container exits immediately"
```powershell
# Solution: Check logs
docker-compose logs api

# Restart with rebuild
docker-compose down
docker-compose up --build -d
```

### 2. Database Issues

#### Problem: "Connection to database failed"
```powershell
# Solution 1: Check PostgreSQL is running
docker-compose ps postgres

# Solution 2: Verify credentials in .env
POSTGRES_SERVER=localhost  # or 'postgres' for Docker
POSTGRES_USER=swaiy
POSTGRES_PASSWORD=your_password
POSTGRES_DB=swaiy_db

# Solution 3: Reset database
docker-compose down -v
docker-compose up -d
```

#### Problem: "Table doesn't exist"
```powershell
# Solution: Run migrations
docker-compose exec api alembic upgrade head

# Or locally:
alembic upgrade head
```

### 3. Redis Issues

#### Problem: "Redis connection refused"
```powershell
# Solution: Check Redis is running
docker-compose ps redis

# Test Redis connection:
docker-compose exec redis redis-cli ping
# Should return: PONG
```

### 4. Python/Virtual Environment Issues

#### Problem: "Module not found"
```powershell
# Solution: Ensure venv is activated
.\venv\Scripts\Activate.ps1

# Reinstall dependencies
pip install -r requirements.txt

# Check Python version (needs 3.11+)
python --version
```

#### Problem: "Cannot activate virtual environment"
```powershell
# Solution: PowerShell execution policy
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Then try again:
.\venv\Scripts\Activate.ps1
```

### 5. Migration Issues

#### Problem: "Alembic can't detect models"
```python
# Solution: Import models in alembic/env.py
# Already configured, but ensure models are imported in:
# app/db/base.py -> import_models()
```

#### Problem: "Migration conflict"
```powershell
# Solution: Check migration history
alembic history

# Downgrade if needed
alembic downgrade -1

# Or reset (WARNING: loses data)
alembic downgrade base
alembic upgrade head
```

### 6. Testing Issues

#### Problem: "Tests fail with database error"
```powershell
# Solution: Ensure test database exists
# Tests use: {POSTGRES_DB}_test

# Create it manually or let tests create it
pytest tests/
```

#### Problem: "Async test errors"
```python
# Solution: Ensure pytest-asyncio is installed
pip install pytest-asyncio

# Check setup.cfg has:
# [tool:pytest]
# asyncio_mode = auto
```

### 7. CORS Issues

#### Problem: "CORS error in browser"
```python
# Solution: Add your frontend URL to .env
CORS_ORIGINS=http://localhost:3000,http://localhost:8000

# Restart the server
```

### 8. Rate Limiting Issues

#### Problem: "Getting 429 Too Many Requests"
```python
# Solution: Adjust rate limits in .env
RATE_LIMIT_PER_MINUTE=100
RATE_LIMIT_AUTH_PER_MINUTE=10

# Or disable temporarily for development:
RATE_LIMIT_ENABLED=false
```

### 9. Import Errors

#### Problem: "ImportError: cannot import name..."
```powershell
# Solution: Check circular imports
# Ensure proper import order

# Restart Python/FastAPI
# Clear __pycache__:
Get-ChildItem -Recurse -Filter __pycache__ | Remove-Item -Recurse -Force
```

### 10. Docker Compose Issues

#### Problem: "Services won't start"
```powershell
# Solution: Full reset
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d

# Check logs for each service:
docker-compose logs postgres
docker-compose logs redis
docker-compose logs api
docker-compose logs worker
```

## Health Check Commands

```powershell
# 1. Check all Docker containers
docker-compose ps

# 2. Test API health
curl http://localhost:8000/health

# 3. Test database connection
docker-compose exec postgres psql -U swaiy -d swaiy_db -c "\dt"

# 4. Test Redis
docker-compose exec redis redis-cli ping

# 5. View API logs
docker-compose logs -f api

# 6. Check environment variables
docker-compose exec api env | grep POSTGRES
```

## Quick Fixes

### Reset Everything
```powershell
# Complete reset (WARNING: loses all data)
docker-compose down -v
Remove-Item -Recurse -Force venv
Remove-Item .env

# Start fresh
Copy-Item .env.example .env
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
docker-compose up -d
```

### Clean Python Cache
```powershell
# Remove all cache files
Get-ChildItem -Recurse -Filter __pycache__ | Remove-Item -Recurse -Force
Get-ChildItem -Recurse -Filter *.pyc | Remove-Item -Force
Get-ChildItem -Recurse -Filter .pytest_cache | Remove-Item -Recurse -Force
```

### Rebuild Docker Images
```powershell
# Force rebuild without cache
docker-compose build --no-cache

# Or rebuild specific service
docker-compose build --no-cache api
```

## Debugging Tips

### 1. Enable Debug Logging
```env
# In .env file:
LOG_LEVEL=DEBUG
DB_ECHO=true
```

### 2. Interactive Python Shell
```powershell
# Access Python shell with app context
docker-compose exec api python

# Then:
from app.core.config import settings
from app.db.session import AsyncSessionLocal
print(settings.DATABASE_URL)
```

### 3. Direct Database Access
```powershell
# PostgreSQL shell
docker-compose exec postgres psql -U swaiy -d swaiy_db

# Useful SQL commands:
\dt              # List tables
\d users         # Describe users table
SELECT * FROM users LIMIT 5;
```

### 4. Redis CLI
```powershell
# Redis CLI
docker-compose exec redis redis-cli

# Useful commands:
PING             # Test connection
KEYS *           # List all keys
GET key_name     # Get value
FLUSHALL         # Clear all data (careful!)
```

## Getting Help

1. **Check logs first**: `docker-compose logs -f api`
2. **Verify environment**: `make check-env`
3. **Test health**: `curl http://localhost:8000/health`
4. **Check GitHub Issues**: Search for similar problems
5. **Review documentation**: README.md, PHASE1_COMPLETE.md

## Performance Issues

### API is slow
```powershell
# 1. Check database connection pool
# Increase in .env:
DB_POOL_SIZE=30
DB_MAX_OVERFLOW=20

# 2. Enable Redis caching (Phase 2+)
# 3. Check slow query logs
# 4. Review middleware stack
```

### Database queries slow
```sql
-- Check for missing indexes
EXPLAIN ANALYZE SELECT * FROM users WHERE email = 'test@example.com';

-- Look for "Seq Scan" - means no index
-- Add indexes for frequently queried columns
```

## Security Checklist

If you encounter security warnings:

- [ ] `SECRET_KEY` is unique and strong (32+ characters)
- [ ] Database password is not default
- [ ] `DEBUG=false` in production
- [ ] CORS origins are specific (not `*`)
- [ ] Rate limiting is enabled
- [ ] HTTPS is configured (production)
- [ ] `.env` file is in `.gitignore`
- [ ] No secrets in code or logs

## Contact & Resources

- **FastAPI Docs**: https://fastapi.tiangolo.com/
- **SQLAlchemy Docs**: https://docs.sqlalchemy.org/
- **Alembic Docs**: https://alembic.sqlalchemy.org/
- **Docker Docs**: https://docs.docker.com/
- **PostgreSQL Docs**: https://www.postgresql.org/docs/

---

**Pro Tip**: Keep this file handy during development! 🛠️
