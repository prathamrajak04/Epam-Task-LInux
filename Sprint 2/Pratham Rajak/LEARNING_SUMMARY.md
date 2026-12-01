# Lumora Journey Builder — Database Layer

Built the PostgreSQL relational database schema for the Lumora Journey Builder MVP (`universes`, `universe_summaries`, and `journey_recommendations`) using **SQLAlchemy 2.0**, **PostgreSQL**, **psycopg2-binary**, and **Alembic** for schema migrations. Through this work, I learned how to translate system architecture specs into strongly typed ORM models with PostgreSQL-native `UUID`, `JSONB`, and `ENUM` types, enforce foreign key and uniqueness constraints, and manage database sessions cleanly behind the API Gateway.
