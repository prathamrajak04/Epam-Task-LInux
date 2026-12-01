import enum
import uuid
from datetime import datetime, timezone
from sqlalchemy import String, Text, DateTime, ForeignKey, UniqueConstraint
from sqlalchemy.dialects.postgresql import UUID, JSONB, ENUM as PgEnum
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship


class Base(DeclarativeBase):
    pass


class UniverseStatus(str, enum.Enum):
    draft = "draft"
    published = "published"
    archived = "archived"


class Universe(Base):
    __tablename__ = "universes"

    universe_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    universe_key: Mapped[str] = mapped_column(String, unique=True, nullable=False)
    name: Mapped[str] = mapped_column(String, nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    theme: Mapped[str] = mapped_column(String, nullable=False)
    difficulty: Mapped[str] = mapped_column(String, nullable=False)
    tags: Mapped[dict] = mapped_column(JSONB, nullable=False)
    r2_object_key: Mapped[str] = mapped_column(String, nullable=False)
    status: Mapped[UniverseStatus] = mapped_column(
        PgEnum(UniverseStatus, name="universe_status_enum", create_type=True),
        nullable=False,
        default=UniverseStatus.draft,
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, default=lambda: datetime.now(timezone.utc)
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
    )

    summaries = relationship(
        "UniverseSummary", back_populates="universe", cascade="all, delete-orphan"
    )
    recommendations_as_recommended = relationship(
        "JourneyRecommendation",
        foreign_keys="[JourneyRecommendation.recommended_universe_id]",
        back_populates="recommended_universe",
    )
    recommendations_as_previous = relationship(
        "JourneyRecommendation",
        foreign_keys="[JourneyRecommendation.previous_universe_id]",
        back_populates="previous_universe",
    )


class UniverseSummary(Base):
    __tablename__ = "universe_summaries"

    summary_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    player_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), nullable=False)
    universe_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("universes.universe_id", ondelete="CASCADE"), nullable=False
    )
    summary: Mapped[str] = mapped_column(Text, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
    )

    __table_args__ = (
        UniqueConstraint("player_id", "universe_id", name="uq_player_universe_summary"),
    )

    universe = relationship("Universe", back_populates="summaries")


class JourneyRecommendation(Base):
    __tablename__ = "journey_recommendations"

    recommendation_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    player_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), nullable=False)
    previous_universe_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True), ForeignKey("universes.universe_id", ondelete="SET NULL"), nullable=True
    )
    recommended_universe_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("universes.universe_id", ondelete="RESTRICT"), nullable=False
    )
    reasoning: Mapped[str] = mapped_column(Text, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, default=lambda: datetime.now(timezone.utc)
    )

    previous_universe = relationship(
        "Universe",
        foreign_keys=[previous_universe_id],
        back_populates="recommendations_as_previous",
    )
    recommended_universe = relationship(
        "Universe",
        foreign_keys=[recommended_universe_id],
        back_populates="recommendations_as_recommended",
    )
