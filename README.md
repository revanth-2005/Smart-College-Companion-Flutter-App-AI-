# Smart College Companion App (Flutter + AI)

A robust, real-world, full-stack application designed to be the ultimate productivity and study assistant for college students. This project seamlessly integrates a highly responsive mobile-first UI with a scalable backend and state-of-the-art Generative AI from Google Gemini, making it a stellar demonstration for an AI Engineering or Full-Stack portfolio.

---

## 🚀 Tech Stack

- **Frontend (Mobile/Web):** Flutter + Dart
- **Backend APIs:** Node.js + Express.js
- **Database:** MongoDB Atlas (NoSQL)
- **Authentication:** JWT (JSON Web Tokens) with auto-interception and token invalidation
- **Generative AI:** Google Gemini 1.5 Pro (Chatbot & Contextual Generators)

---

## ✨ Core Features & Application Workflow

### 1. Secure User Authentication
- The app features a complete JWT User Authentication flow.
- **Sign Up / Login:** Users register and their credentials (passwords) are securely hashed in MongoDB using `bcrypt` before a JSON Web Token is assigned.
- **Session Expiry:** A centralized API service layer intercepts all HTTP calls. If it detects a `401 Unauthorized` token expiry from the Node backend, it gracefully intercepts the call, wipes local storage preferences, and routes the user back to the Login Screen.

### 2. The Smart Dashboard
- Once authenticated, users land on the Dashboard which acts as the neurological center of the app.
- **Dynamic Greeting:** Uses backend endpoints to fetch real-time profile data.
- **At-A-Glance Modules:** Horizontally scrolling widgets instantly reflect actual `Attendance` percentages and shortcuts to active `Assignments`, driven completely by real SQL/NoSQL data schemas.

### 3. AI Study Assistant (Gemini Integration)
- A persistent, fully stateful chat interface connected to Google's Gemini LLM.
- **Persistent Memory:** As the user speaks to the AI instructor, the interaction payloads are sent to Node, relayed to Gemini, returned to the user, and simultaneously dumped into MongoDB to build a permanent chat history per user account.

### 4. Smart Notes & Auto-Summarization
- A complete CRUD (Create, Read, Update, Delete) module for tracking study notes.
- **AI "Magic Summary":** A standout feature where users can enter pages of raw, unformatted textbook notes, tap the ✨ magic button, and the backend routes the block through Gemini's prompt builder to generate highly concise, bulleted summarizations of their notes structurally.

### 5. Assignments Manager
- Allows the user to execute deep CRUD logic for "Pending" and "Completed" assignments. 
- Features color-coded metadata labels for upcoming tight deadlines, visually prioritizing the student's workload.

### 6. Interactive Attendance Tracking
- An elegant percentage-crunching module pulling down deep attendance arrays.
- It dynamically computes aggregates (e.g., Mathematical ratios of `Attended` / `Total` classes) and shifts interface hues (Green / Yellow / Red) to enforce psychological feedback based on user metrics passing / failing standard deviation limits.

---

## 🔧 Setup & Installation (Local Development)

### 1. The Backend (Node/Express)
```bash
cd backend
npm install
```
- Create a `.env` file and insert your API keys:
  - `PORT=5000`
  - `MONGO_URI=mongodb+srv://...`
  - `JWT_SECRET=your_jwt_secret`
  - `GEMINI_API_KEY=your_gemini_api_key`
- Start the server: `npm run dev` or `node index.js`
- Swagger Documentation is widely available for all endpoint testing at `http://localhost:5000/api-docs`.

### 2. The Frontend (Flutter)
```bash
cd smart_college
flutter pub get
```
- Create `.env` inside the `smart_college` folder:
  - `API_BASE_URL=http://localhost:5000/api`
  - `GEMINI_API_KEY=your_gemini_api_key`
- Start the application (Chrome Web or Emulator):
```bash
flutter run -d chrome
```

---

## 🧠 What's Next for AI Engineering
*(Future implementations designed to demonstrate advanced AI architectural patterns)*

- **RAG + Vector Search:** Allowing users to upload PDF textbooks and syllabi, converting the chunks to Vector Embeddings in MongoDB, and using similarity-search algorithms to constrain Gemini conversations entirely strictly to the provided class documentation.
- **Multi-Modal Flashcard Generation:** Utilizing Gemini 1.5's Vision capabilities to let users snap photographs of whiteboards and dynamically render automated `JSON` Flashcards.

---
*Built with passion to elevate modern student experiences.*
