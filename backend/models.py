from sqlalchemy import Column, Integer, String, create_engine
from sqlalchemy.orm import declarative_base, sessionmaker
from backend.music_data import music_db   # <-- important

DATABASE_URL = "sqlite:///./test.db"

Base = declarative_base()
engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# ----------------------
# Database Models
# ----------------------

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String)


class Song(Base):
    __tablename__ = "songs"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String)
    artist = Column(String)
    url = Column(String)
    emotion = Column(String)  # happy, sad, angry, neutral etc.


class Emotion(Base):
    __tablename__ = "emotions"
    id = Column(Integer, primary_key=True, index=True)
    emotion = Column(String)


# ----------------------
# Database Setup
# ----------------------

def create_db_and_tables():
    Base.metadata.create_all(bind=engine)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# ----------------------
# Song Seeder
# ----------------------

def seed_songs(db):
    # Avoid duplicate insertion
    if db.query(Song).first():
        return

    for emotion, songs in music_db.items():
        for song in songs:
            db.add(
                Song(
                    title=song["title"],
                    artist=song["artist"],
                    url=song["url"],
                    emotion=emotion
                )
            )

    db.commit()
