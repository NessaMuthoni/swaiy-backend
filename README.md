# Swaiy Backend

A modular monolithic FastAPI backend for a delivery platform with real-time tracking, chat, and payments integration (M-Pesa).

## 🚀 Features

- **Authentication & Authorization**: JWT-based auth with secure password hashing
- **Order Management**: Full CRUD operations with status tracking
- **Real-time Tracking**: WebSocket-based location updates
- **Chat System**: Real-time messaging between customers and riders
- **Payment Integration**: M-Pesa STK Push integration (sandbox/production)
- **Admin Dashboard**: Comprehensive admin endpoints
- **Performance**: Redis caching, connection pooling, rate limiting
- **Security**: Input validation, SQL injection prevention, CORS, rate limiting
- **Monitoring**: Structured logging, Sentry integration, health checks

## 🏗️ Tech Stack

- **Framework**: FastAPI 0.104+
- **Database**: PostgreSQL with SQLAlchemy (async)
- **Cache**: Redis
- **Task Queue**: Celery
- **Migration**: Alembic
- **WebSocket**: Native FastAPI WebSocket support
- **Authentication**: JWT (python-jose)
- **Deployment**: Docker & Docker Compose

## 📋 Prerequisites

- Python 3.11+
- PostgreSQL 15+
- Redis 7+
- Docker & Docker Compose (optional)

## 🛠️ Setup

### Option 1: Local Development

1. **Clone and setup**
   ```bash
   # Copy environment file
   cp .env.example .env
   # Edit .env with your configuration
   ```

2. **Install dependencies**
   ```bash
   # Create virtual environment
   python -m venv venv
   
   # Activate virtual environment
   # Windows:
   venv\Scripts\activate
   # Linux/Mac:
   source venv/bin/activate
   
   # Install dependencies
   pip install -r requirements.txt
   ```

3. **Setup database**
   ```bash
   # Run migrations
   alembic upgrade head
   ```

4. **Run development server**
   ```bash
   uvicorn app.main:app --reload
   ```

### Option 2: Docker Development

1. **Setup environment**
   ```bash
   cp .env.example .env
   # Edit .env if needed
   ```

2. **Start all services**
   ```bash
   docker-compose up -d
   ```

3. **View logs**
   ```bash
   docker-compose logs -f api
   ```

## 📚 API Documentation

Once running, visit:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
- **Health Check**: http://localhost:8000/health

## 🧪 Testing

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=app --cov-report=html

# Run specific test file
pytest tests/test_auth.py
```

## 🔧 Available Commands

```bash
# Development
make dev              # Run development server
make test             # Run tests with coverage
make lint             # Run linters
make format           # Format code

# Database
make db-upgrade       # Apply migrations
make db-downgrade     # Rollback migration
make migrate          # Create new migration

# Docker
make docker-up        # Start all services
make docker-down      # Stop all services
make docker-logs      # View logs

# Utilities
make clean            # Clean cache files
make check-env        # Check environment config
```

## 📁 Project Structure

```
app/
├── api/
│   └── v1/              # API routes
├── core/                # Core utilities (config, security, logging)
├── db/
│   ├── models/          # SQLAlchemy models
│   ├── base.py          # Base model classes
│   └── session.py       # Database session
├── modules/             # Feature modules
│   ├── auth/
│   ├── orders/
│   ├── riders/
│   ├── payments/
│   ├── tracking/
│   └── chat/
├── schemas/             # Pydantic schemas
├── services/            # Business logic
├── workers/             # Celery tasks
└── main.py              # Application entry point
```

## 🔐 Security Features

- ✅ JWT authentication with refresh tokens
- ✅ Password hashing with bcrypt
- ✅ SQL injection prevention (SQLAlchemy ORM)
- ✅ Input validation (Pydantic)
- ✅ Rate limiting on all endpoints
- ✅ CORS configuration
- ✅ Secure password requirements
- ✅ Request ID tracking
- ✅ Error handling & logging

## ⚡ Performance Optimizations

- ✅ Database connection pooling
- ✅ Redis caching for frequent queries
- ✅ Database indexes on common queries
- ✅ Async SQLAlchemy operations
- ✅ GZip compression middleware
- ✅ Response time monitoring

## 🚢 Deployment

### Environment Variables

See `.env.example` for all required environment variables. Key variables:

- `SECRET_KEY`: JWT secret (generate with `openssl rand -hex 32`)
- `DATABASE_URL`: PostgreSQL connection string
- `REDIS_URL`: Redis connection string
- `MPESA_*`: M-Pesa credentials
- `SENTRY_DSN`: Error tracking (optional)

### Production Checklist

- [ ] Set `ENVIRONMENT=production`
- [ ] Set `DEBUG=false`
- [ ] Use strong `SECRET_KEY`
- [ ] Configure proper `CORS_ORIGINS`
- [ ] Set up SSL/TLS
- [ ] Enable Sentry error tracking
- [ ] Use production M-Pesa credentials
- [ ] Set up database backups
- [ ] Configure log aggregation
- [ ] Set up monitoring/alerts
- [ ] Use managed PostgreSQL & Redis

## 📊 Monitoring

- **Health Check**: `/health` endpoint
- **Logs**: Structured JSON logging
- **Errors**: Sentry integration
- **Metrics**: Request timing in headers

## 🤝 Contributing

1. Follow the existing code style
2. Write tests for new features
3. Run linters before committing: `make lint`
4. Format code: `make format`

## 📝 License

[Add your license here]

## 👥 Authors

Swaiy Development Team

## 📞 Support

For issues and questions, please open a GitHub issue.
