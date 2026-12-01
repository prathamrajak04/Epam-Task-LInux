from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from models import Base, Universe, UniverseSummary, JourneyRecommendation, UniverseStatus
import uuid

DATABASE_URL = "postgresql+psycopg2://postgres:password@localhost:5432/lumora_db"
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(bind=engine)


def run_verification():
    session = SessionLocal()
    try:
        sample_universe = Universe(
            universe_key="forest_memory",
            name="Forest of Memories",
            description="A tranquil woodland environment focused on cognitive reframing.",
            theme="Forest Exploration",
            difficulty="medium",
            tags={"cbt_focus": "cognitive_reframing", "mood": "calm"},
            r2_object_key="packages/forest_memory_v1.pkc",
            status=UniverseStatus.published,
        )
        session.add(sample_universe)
        session.commit()
        session.refresh(sample_universe)

        sample_player_id = uuid.uuid4()
        summary = UniverseSummary(
            player_id=sample_player_id,
            universe_id=sample_universe.universe_id,
            summary="Player explored themes of self-compassion and practiced reframing.",
        )
        session.add(summary)

        recommendation = JourneyRecommendation(
            player_id=sample_player_id,
            previous_universe_id=None,
            recommended_universe_id=sample_universe.universe_id,
            reasoning="Recommended calm environment aligned with initial player preferences.",
        )
        session.add(recommendation)
        session.commit()

        print("Verification passed: Universe, Summary, and Recommendation persisted.")
    finally:
        session.close()


if __name__ == "__main__":
    run_verification()
