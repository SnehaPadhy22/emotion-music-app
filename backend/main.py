from fastapi import FastAPI, UploadFile, File, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from backend.models import (
    Song,
    get_db,
    create_db_and_tables,
    SessionLocal,
    seed_songs
)
from fer import FER
import numpy as np
import cv2
import logging

# -------------------------------------------------------
# APP INIT
# -------------------------------------------------------
app = FastAPI()

logging.basicConfig(level=logging.INFO)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],   # testing only
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# -------------------------------------------------------
# LOAD EMOTION MODEL
# -------------------------------------------------------
# Using MTCNN for better face detection
detector = FER(mtcnn=True)

# -------------------------------------------------------
# HEALTH CHECK
# -------------------------------------------------------
@app.get("/test")
def test():
    return {"status": "API is working"}

# -------------------------------------------------------
# EMOTION DETECTION (IMAGE → EMOTION)
# -------------------------------------------------------
@app.post("/detect-emotion")
async def detect_emotion(file: UploadFile = File(...)):
    print("🔥 /detect-emotion HIT")
    try:
        image_bytes = await file.read()

        if not image_bytes:
            logging.warning("No image data received")
            return {"emotion": "no_image", "confidence": 0}

        # Convert bytes to numpy array
        np_array = np.frombuffer(image_bytes, np.uint8)
        img = cv2.imdecode(np_array, cv2.IMREAD_COLOR)

        if img is None:
            logging.warning("Failed to decode image")
            return {"emotion": "invalid_image", "confidence": 0}

        logging.info(f"Image shape: {img.shape}")

        # Detect all emotions with scores
        emotion_scores = detector.detect_emotions(img)
        
        if not emotion_scores or len(emotion_scores) == 0:
            logging.warning("No face detected in image")
            return {"emotion": "no_face_detected", "confidence": 0}

        # Get the first face's emotions
        face_emotions = emotion_scores[0]['emotions']
        logging.info(f"All emotion scores: {face_emotions}")

        # Find the emotion with highest score
        top_emotion = max(face_emotions.items(), key=lambda x: x[1])
        emotion, confidence = top_emotion

        logging.info(f"✅ Detected emotion: {emotion} (confidence: {confidence:.2f})")
        logging.info(f"📊 All scores: happy={face_emotions.get('happy', 0):.2f}, "
                    f"sad={face_emotions.get('sad', 0):.2f}, "
                    f"angry={face_emotions.get('angry', 0):.2f}, "
                    f"neutral={face_emotions.get('neutral', 0):.2f}")

        return {
            "emotion": emotion,
            "confidence": float(confidence),
            "all_emotions": face_emotions  # Send all scores for debugging
        }

    except Exception as e:
        logging.error(f"Error in emotion detection: {str(e)}")
        import traceback
        logging.error(traceback.format_exc())
        return {"emotion": "error", "confidence": 0}

# -------------------------------------------------------
# GET SONGS BY EMOTION
# -------------------------------------------------------
@app.get("/songs/{emotion}")
def get_songs_by_emotion(emotion: str, db: Session = Depends(get_db)):
    emotion = emotion.lower()

    songs = db.query(Song).filter(Song.emotion == emotion).all()

    if not songs:
        return {"emotion": emotion, "songs": []}

    return {
        "emotion": emotion,
        "songs": [
            {
                "id": s.id,
                "title": s.title,
                "artist": s.artist,
                "url": s.url,
            }
            for s in songs
        ]
    }

# -------------------------------------------------------
# STARTUP EVENTS
# -------------------------------------------------------
@app.on_event("startup")
def on_startup():
    create_db_and_tables()
    with SessionLocal() as db:
        seed_songs(db)
    logging.info("Database ready & songs seeded")
