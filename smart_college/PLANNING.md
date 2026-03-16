# Smart College Companion App - Project Plan

## 1. App Architecture (Clean Architecture)

We will follow a Feature-first Clean Architecture approach.

```mermaid
graph TD
    UserUI[Flutter UI (Widgets/Pages)] --> Presentation[Presentation Layer (Riverpod Providers/Controllers)]
    Presentation --> Domain[Domain Layer (Use Cases/Entities)]
    Domain --> Data[Data Layer (Repositories/Data Sources)]
    Data --> Remote[Remote Data Source (Firebase/AI API)]
    Data --> Local[Local Data Source (Hive/SharedPrefs)]
```

**Layers:**
- **Presentation**: UI, State Management (Riverpod).
- **Domain**: Business Logic, Entities (Pure Dart objects), Use Case Definitions.
- **Data**: Data models (DTOS), API calls, Database interactions.

## 2. Folder Structure

```
lib/
├── core/
│   ├── constants/          # App constants (Strings, Colors, API Keys)
│   ├── theme/              # App Theme (Material 3)
│   ├── utils/              # Helper functions, Date formatters
│   ├── errors/             # Custom Failures/Exceptions
│   ├── services/           # Global services (Service Locator, Navigation)
│   └── widgets/            # Reusable global widgets (Buttons, TextFields)
├── features/
│   ├── auth/               # Login, Signup, Forgot Password
│   ├── dashboard/          # Home screen, Summary widgets
│   ├── attendance/         # Attendance tracking & Stats
│   ├── assignments/        # Assignment management
│   ├── chatbot/            # AI Chatbot related code
│   ├── notes/              # Notes summarization
│   └── study_planner/      # Study planning logic
└── main.dart               # Entry point
```

## 3. Database Schema (Cloud Firestore)

**Collection: `users`**
- `uid` (string)
- `email` (string)
- `displayName` (string)
- `department` (string)
- `semester` (int)
- `createdAt` (timestamp)

**Collection: `attendance` (Sub-collection of users or Top-level with userId)**
- `userId` (string)
- `subjectName` (string)
- `totalClasses` (int)
- `attendedClasses` (int)
- `history` (array of objects: `{date, status}`)

**Collection: `assignments`**
- `id` (string)
- `userId` (string)
- `title` (string)
- `subject` (string)
- `description` (string)
- `dueDate` (timestamp)
- `isCompleted` (boolean)
- `priority` (string: High, Medium, Low)

**Collection: `ai_chats`**
- `chatId` (string)
- `userId` (string)
- `mode` (string: Exam, Doubt, Planner)
- `messages` (sub-collection)
    - `content` (string)
    - `role` (string: user, ai)
    - `timestamp` (timestamp)

**Collection: `notes`**
- `id` (string)
- `userId` (string)
- `originalContent` (string/url)
- `summary` (string)
- `keyPoints` (array<string>)
- `definitions` (map<term, deg>)
- `tags` (array<string>)

## 4. AI Prompt Templates

**System Prompt (General):**
"You are a smart academic assistant providing helpful, accurate, and encouraging responses to college students. Your tone is professional yet friendly."

**Feature: Notes Summarization**
"Summarize the following study notes provided in [TEXT/IMAGE] format. Structure the response with:
1. Executive Summary (2-3 sentences)
2. Key Bullet Points
3. Important Definitions
4. Exam Highlight (what is likely to be asked)"

**Feature: Question Generator**
"Generate [NUMBER] [TYPE] questions from the following text based on [DIFFICULTY] level.
Types: MCQ, Short Answer.
Format: JSON."

**Feature: Study Planner**
"Create a study schedule for [DATE] considering these subjects: [SUBJECTS]. I have [HOURS] available. Prioritize [WEAK_SUBJECT]. Format as a timeline."

## 5. Development Roadmap

**Phase 1: Foundation (Current)**
- [x] Project Creation
- [ ] Folder Structure Setup
- [ ] Core Theme & Constants
- [ ] Firebase Integration (Auth)

**Phase 2: Core Features - Academics**
- [ ] Dashboard UI
- [ ] Attendance Tracker
- [ ] Assignment Manager

**Phase 3: AI Power-Up**
- [ ] Chatbot Interface & API integration
- [ ] Visual Note Summarizer (Text/OCR)

**Phase 4: Advanced Features**
- [ ] Study Planner
- [ ] Question Generator
- [ ] PDF Export of reports

**Phase 5: Polish**
- [ ] Animations
- [ ] Dark/Light Mode toggle check
- [ ] Offline caching
