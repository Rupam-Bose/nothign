# 📝 TaskFlow - iOS To-Do List App

A clean, minimalist, and user-isolated To-Do List application for iOS built with **SwiftUI**, **Firebase Authentication**, and **Cloud Firestore**.

[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg?style=flat&logo=swift)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS%2016%2B%20%7C%20macOS-lightgrey.svg?style=flat&logo=apple)](https://developer.apple.com/ios/)
[![Firebase](https://img.shields.io/badge/Firebase-v11%2B-FFCA28.svg?style=flat&logo=firebase)](https://firebase.google.com/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

---

## ✨ Features

- **Minimalist Native Design**: Simple, distraction-free interface built using 100% native SwiftUI components.
- **Firebase Authentication**:
  - Secure **Email & Password** Sign Up and Log In.
  - Quick submit by pressing **Return / Enter** on the keyboard.
  - Persistent login session with automatic state management.
- **Strict User Data Isolation**:
  - Each user's tasks are stored in their own isolated Firestore subcollection (`/users/{userId}/todos/{todoId}`).
  - One user can **never** see or access another user's list.
  - Instant memory wipe on logout.
- **Task Management (CRUD)**:
  - **Add Tasks**: Provide both **Title** and optional **Description** right from the top bar.
  - **Edit Tasks**: Tap the pencil icon to modify both Title and Description via a native modal sheet.
  - **Delete Tasks**: Swipe-to-delete support and Edit mode.
  - **Toggle Completion**: Tap the circular checkbox with animated strikethrough styling.
- **Profile Dashboard**:
  - Shows current user's name, email, and live task statistics (Total Tasks vs Completed).
  - Quick button to navigate straight to the To-Do list.
  - One-tap sign out.
- **Offline Resilience & Caching**:
  - Tasks are cached locally per user (`todos_cache_{userId}`) and synchronize seamlessly with Cloud Firestore in real time.

---

## 🏗️ Architecture & Project Structure

The project follows a clean MVVM-inspired structure:

```text
todolist/
├── todolistApp.swift        # App entry point, initializes Firebase
├── ContentView.swift        # Root view routing between Auth & Main app
├── MainTabView.swift        # Tab bar linking Profile and Tasks
│
├── Models/
│   └── TodoModel.swift      # Data models (TodoItem & UserProfile)
│
├── ViewModels/
│   ├── AuthManager.swift    # Firebase Auth operations (Sign in, Sign up, Sign out)
│   └── TodoManager.swift    # Firestore synchronization & isolated task CRUD
│
├── Views/
│   ├── AuthView.swift       # Front page with Login & Sign Up forms
│   ├── ProfileView.swift    # User profile & task summary dashboard
│   └── TodoListView.swift   # Simple task list with add, edit, delete & complete
│
└── GoogleService-Info.plist # Firebase project configuration
```

---

## 🔒 Firestore Security Rules

To enforce strict user data isolation on the database level, apply the following rules in your [Firebase Console](https://console.firebase.google.com/) under **Firestore Database > Rules**:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/todos/{todoId} {
      // Users can only access their own tasks
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## 🚀 Getting Started

### Prerequisites

- macOS with **Xcode 15+** installed.
- A Firebase project with **Authentication (Email/Password)** and **Cloud Firestore** enabled.

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/Rupam-Bose/Todo-List.git
   cd Todo-List
   ```

2. **Open in Xcode**:
   Double-click `todolist.xcodeproj` or run:
   ```bash
   open todolist.xcodeproj
   ```

3. **Firebase Setup**:
   - Ensure your `GoogleService-Info.plist` from your Firebase Console is placed inside the `todolist/` folder.
   - Verify that **Email/Password** is enabled in Firebase Console (**Authentication > Sign-in method > Email/Password**).
   - Verify that **Cloud Firestore** is created in Test or Production mode.

4. **Build and Run**:
   - Select an **iOS Simulator** (e.g. *iPhone 16*) from the device selector at the top.
   - Press **`⌘R`** (Run).

---

## 📱 How to Use

1. **Sign Up / Log In**: Open the app, enter your name, email, and password (min 6 characters), then press **Return / Enter** or tap **Sign Up**.
2. **View Profile**: After logging in, you land on your **Profile** showing your account details and task counts.
3. **Open To-Do List**: Tap **"Go to To-Do List"** (or tap the **Tasks** tab).
4. **Add Tasks**: Enter a title and an optional description in the top box and press **Add**.
5. **Edit Tasks**: Tap the **pencil** icon to update title or description.
6. **Mark Done**: Tap the **circle** icon to toggle completion.
7. **Delete Tasks**: Swipe left on any task item.
8. **Log Out**: Return to the **Profile** tab and tap **Log Out**.

---

## 🛠️ Tech Stack

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Reactive Framework**: Combine
- **Backend & Auth**: Firebase Authentication & Cloud Firestore (Firebase iOS SDK 11+)
- **Storage**: Realtime Cloud Firestore with local `UserDefaults` caching

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).

