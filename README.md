# 🎵 Emotion-Based Music Recommendation App

An intelligent mobile application that detects user emotions using facial expressions and recommends music accordingly.

---

## 📌 Overview

This project is designed to enhance user experience by combining **emotion detection** and **music recommendation**. The app captures facial expressions through the camera, analyzes emotions, and suggests songs that match the user’s mood.

---

## 🚀 Features

* 😊 Real-time emotion detection using camera
* 🎧 Music recommendations based on detected emotions
* 🔐 User authentication (Login & Signup)
* 📂 Playlist management with SQLite
* 📱 Clean and user-friendly UI built with Flutter

---

## 🛠️ Tech Stack

### Frontend:

* Flutter (Dart)

### Backend:

* Python (Flask / FastAPI)

### Database:

* SQLite

### Machine Learning:

* Facial Emotion Recognition Model

---

## ⚙️ How It Works

1. The app captures the user's facial expression using the camera
2. The backend processes the image using an emotion detection model
3. The detected emotion is mapped to a music category
4. The app recommends songs based on the emotion

---

## 📂 Project Structure

```
emotion-music-app/
│
├── frontend/        # Flutter app
├── backend/         # Python server (FastAPI)
├── database/        # SQLite database
├── assets/          # Images, icons , Songs
└── README.md
```

---

## ▶️ How to Run the Project

### 1. Clone the repository

```
git clone https://github.com/your-username/emotion-music-app.git
```

### 2. Navigate to the project folder

```
cd emotion-music-app
```

### 3. Run Frontend (Flutter)

```
flutter pub get
flutter run
```

### 4. Run Backend (Python)

```
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

---

## 🔮 Future Scope

* 🎯 Improve emotion detection accuracy using advanced ML models
* 🎶 Integration with Spotify or other music APIs
* 🌐 Deploy backend to cloud
* 📊 Add user analytics and recommendations history

---

## 👩‍💻 Author

**Sneha Padhy**

* GitHub: https://github.com/SnehaPadhy22
* LinkedIn: https://www.linkedin.com/in/snehapadhy

---

## ⭐ Acknowledgements

* Open-source libraries and tools
* Flutter and Python communities

---

## 💡 Note

This project is developed as part of a college project and demonstrates the integration of **Mobile Development + Machine Learning + Backend Systems**.

---

