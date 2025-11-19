"""Base database models and utilities."""

import uuid
from datetime import datetime
from typing import Any

from sqlalchemy import Column, DateTime, String
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.ext.declarative import declared_attr
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    """Base class for all database models."""
    
    # This will be overridden in each model
    __name__: str
    
    @declared_attr
    def __tablename__(cls) -> str:
        """Generate __tablename__ automatically from class name."""
        return cls.__name__.lower() + "s"


class UUIDMixin:
    """Mixin for UUID primary key."""
    
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        index=True
    )


class TimestampMixin:
    """Mixin for created_at and updated_at timestamps."""
    
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=datetime.utcnow,
        nullable=False,
        index=True  # Index for performance on time-based queries
    )
    
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=datetime.utcnow,
        onupdate=datetime.utcnow,
        nullable=False
    )


class BaseModel(Base, UUIDMixin, TimestampMixin):
    """Base model with UUID primary key and timestamps."""
    
    __abstract__ = True
    
    def dict(self) -> dict[str, Any]:
        """Convert model to dictionary."""
        return {
            column.name: getattr(self, column.name)
            for column in self.__table__.columns
        }
    
    def __repr__(self) -> str:
        """String representation of the model."""
        attrs = ", ".join(
            f"{k}={v!r}"
            for k, v in self.dict().items()
            if k not in ("created_at", "updated_at")
        )
        return f"{self.__class__.__name__}({attrs})"


# Import all models here for Alembic to detect them
# This ensures Alembic can generate migrations for all models
def import_models():
    """Import all models for Alembic."""
    # Will be populated as we create models
    # from app.db.models.user import User  # noqa: F401
    # from app.db.models.rider import Rider  # noqa: F401
    # from app.db.models.order import Order  # noqa: F401
    # from app.db.models.payment import Payment  # noqa: F401
    # from app.db.models.chat import Chat  # noqa: F401
    pass
