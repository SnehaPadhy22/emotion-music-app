import cv2
import numpy as np

def predict_emotion(image_bytes):
    np_img = np.frombuffer(image_bytes, np.uint8)
    img = cv2.imdecode(np_img, cv2.IMREAD_COLOR)

    # Dummy emotion logic — replace with real model later
    h, w, _ = img.shape
    if h % 2 == 0:
        return "happy"
    else:
        return "sad"
