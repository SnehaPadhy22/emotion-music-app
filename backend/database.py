from sqlalchemy import Column, Integer, String, create_engine
from sqlalchemy.orm import declarative_base, sessionmaker
from models import Song   # <-- import Song model
from music_data import music_db  # <-- emotion-wise songs data

DATABASE_URL = "sqlite:///./test.db"

Base = declarative_base()
engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


# ---------------------- TABLE MODELS ------------------------
class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String)

class Song(Base):
    __tablename__ = "songs"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String)
    artist = Column(String)
    emotion = Column(String)



# ---------------------- DB INIT ------------------------
def create_db_and_tables():
    Base.metadata.create_all(bind=engine)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()



# ---------------------- SEED SONGS ------------------------
def seed_songs(db):
    existing = db.query(Song).all()
    if existing:
        return  # already inserted

    print("Seeding songs...")

    for emotion, songs in music_db.items():
        for song in songs:
            db_song = Song(
                title=song["title"],
                artist=song["artist"],
                emotion=emotion
            )
            db.add(db_song)

    db.commit()
    print("Song seeding complete!")
