from sqlalchemy.orm import Session
from models import User
from schemas import UserCreate
from werkzeug.security import generate_password_hash, check_password_hash

# Create new user
def create_user(db: Session, user: UserCreate):
    hashed_pw = generate_password_hash(user.password)
    db_user = User(username=user.username, email=user.email, password=hashed_pw)
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user

# Get user by email
def get_user_by_email(db: Session, email: str):
    return db.query(User).filter(User.email == email).first()
