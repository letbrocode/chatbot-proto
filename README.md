# 🧠 MindEase – Mental Health Chatbot

**MindEase** is an empathetic, AI-powered mental health chatbot built with Flutter and powered by Google Gemini (or any LLM backend). It offers a supportive conversational experience for users dealing with stress, anxiety, or emotional struggles. With a beautiful and responsive UI and a secure Flask backend, MindEase is a smart, mobile-first mental health companion.

---

## 🚀 Features

- 🤖 **AI-Powered Conversations** – Powered by a fine-tuned AI model (Gemini or BlenderBot) for natural, human-like responses.
- 💬 **Emotionally Supportive** – Trained specifically for mental health topics with a calm, compassionate tone.
- 🧠 **Context-Aware** – Maintains recent conversation and summarizes older interactions for meaningful continuity.
- 📱 **Flutter Mobile App** – Cross-platform UI for Android, iOS, and web.
- 🌐 **Flask Backend** – Handles AI prompts, conversation summarization, and exposes RESTful APIs.
- 🔄 **Adaptive Prompt Management** – Trims and summarizes conversation to prevent token overload and ensure fast responses.

---

## 🛠️ Tech Stack

| Frontend | Backend      | AI Model / API      |
| -------- | ------------ | ------------------- |
| Flutter  | Flask + CORS | Google Gemini (LLM) |

---

## 📸 Demo Screenshots

<h4 align="center">🖼️ App UI Screens</h4>

<p align="center">
  <img src="assets/screenshots/homescreen.png" width="200" alt="Home Screen"/>
  <img src="assets/screenshots/moodlogscreen.png" width="200" alt="Mood Log Screen"/>
  <img src="assets/screenshots/chatbotscreen.png" width="200" alt="Chatbot Screen"/>
</p>

<p align="center">
  <img src="assets/screenshots/loginscreen.png" width="200" alt="Login Screen"/>
  <img src="assets/screenshots/sidebar.png" width="200" alt="Sidebar"/>
  <img src="assets/screenshots/resources.png" width="200" alt="Resources Screen"/>
</p>

<p align="center">
  <sub>
    🏠 Home &nbsp; | &nbsp; 📓 Mood Log &nbsp; | &nbsp; 💬 Chatbot <br/>
    🔐 Login &nbsp; | &nbsp; 📂 Sidebar &nbsp; | &nbsp; 📚 Resources
  </sub>
</p>

---

## 🧩 Installation & Setup

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/letbrocode/chatbot-proto.git
cd chatbot-proto
```

---

### 2️⃣ Run the Flask Backend

1. Install dependencies:

```bash
pip install flask flask-cors python-dotenv google-genai
```

2. Start the Flask server:

```bash
python server.py
```

- The backend listens on `http://localhost:5000` by default.
- Supports **emulator, web, and real devices** automatically.

---

### 3️⃣ Run the Flutter App

1. Open the Flutter app folder.

2. Run the Flutter app:

```bash
flutter pub get
flutter run
```

- The app automatically detects whether it’s running on **web**, **Android emulator**, or **real device**, and adjusts the backend URL accordingly.

---

## 🧩 Features Explained

### 1. Context Management

- Recent messages (last 10) are sent to the AI for immediate context.
- Older conversation is summarized automatically to maintain continuity without overloading the prompt.

### 2. Response Cleanup

- The AI’s replies are cleaned to remove role labels like `"Assistant:"`.
- Responses are concise, empathetic, and contextually aware.

---

## ⚠️ Limitations

- MindEase is **not a substitute** for professional therapy or mental health care.
- AI-generated responses may not always be accurate or suitable.
- Requires **internet access** to reach the AI backend.

---

## 💡 Future Improvements

- Add real-time summarization for very long conversations.
- Implement user authentication and personalized session storage.
- Deploy backend to a secure cloud environment for global accessibility.
