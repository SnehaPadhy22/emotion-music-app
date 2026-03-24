from pydantic import BaseModel

# ---------------------------
# Users
# ---------------------------

class UserCreate(BaseModel):
    name: str
    email: str

class UserResponse(BaseModel):
    id: int
    name: str
    email: str

    # Pydantic v2 replacement for orm_mode
    model_config = {"from_attributes": True}


# ---------------------------
# Songs
# ---------------------------

class SongCreate(BaseModel):
    title: str
    artist: str

class SongResponse(BaseModel):
    id: int
    title: str
    artist: str

    model_config = {"from_attributes": True}


# ---------------------------
# Feedback
# ---------------------------

class FeedbackCreate(BaseModel):
    user_id: int
    comment: str
    rating: int

class FeedbackResponse(BaseModel):
    id: int
    user_id: int
    comment: str
    rating: int

    model_config = {"from_attributes": True}
