
from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError

from auth.schemas import RegisterRequest
from auth.database import get_db
from auth.models import Player, PlayerIdentity
from auth.security import hash_password


app = FastAPI(
    title="Lumora Authentication API",
    description="Authentication service for Lumora game",
    version="1.0.0"
)


@app.get("/")
def home():
    return {
        "message": "Welcome to Lumora Authentication API",
        "status": "running"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy"
    }


@app.post("/api/v1/auth/register", status_code=201)
def register_player(
    player: RegisterRequest,
    db: Session = Depends(get_db)
):

    username = player.username.strip().lower()
    email = str(player.email).strip().lower()

    if len(username) < 3:
        raise HTTPException(
            status_code=422,
            detail="Username must contain at least 3 characters."
        )

    # Check whether username already exists
    existing_username = db.query(Player).filter(
        Player.username == username
    ).first()

    if existing_username:
        raise HTTPException(
            status_code=409,
            detail={
                "code": "USERNAME_TAKEN",
                "message": "Username is already taken."
            }
        )


    existing_email = db.query(PlayerIdentity).filter(
        PlayerIdentity.email == email
    ).first()

    if existing_email:
        raise HTTPException(
            status_code=409,
            detail={
                "code": "EMAIL_TAKEN",
                "message": "Email is already registered."
            }
        )

    # Hash password using Argon2
    hashed_password = hash_password(player.password)

    try:
        # Create player
        new_player = Player(
            username=username
        )

        db.add(new_player)

        # Generate player_id before creating identity
        db.flush()

        # Create player identity
        new_identity = PlayerIdentity(
            player_id=new_player.player_id,
            provider="email",
            provider_subject=email,
            email=email,
            email_verified=False,
            password_hash=hashed_password
        )

        db.add(new_identity)

        # Save both records atomically
        db.commit()

        return {
            "success": True,
            "message": "Registration successful. Please log in.",
            "player_id": str(new_player.player_id)
        }

    except IntegrityError:
        db.rollback()

        raise HTTPException(
            status_code=409,
            detail={
                "code": "REGISTRATION_CONFLICT",
                "message": "Username or email is already registered."
            }
        )
