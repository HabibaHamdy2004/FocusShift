# Connecting FocusShift to Your Own Firebase Project

FocusShift already works **100% offline** with local salted SHA-256 accounts and local storage.
When you are ready to connect your own Firebase project (for cloud Auth and the optional AI backend):

## 1. Create a Firebase Project
1. Open https://console.firebase.google.com/ and click **Add project**.
2. Name it `focusshift` (or any name you like) and create it.

## 2. Register Your Android App
1. Click the **Android** icon in your Firebase project.
2. Package name: `com.example.focusshift` (matches `android/app/build.gradle.kts`).
3. Download `google-services.json` and place it in:
   `android/app/google-services.json`.

## 3. Enable Authentication
1. In the Firebase console, go to **Build -> Authentication -> Get started**.
2. Enable **Email/Password**.

## 4. Deploy the Optional Buddy AI Backend (`backend/index.js`)
- Never put an API key inside Flutter code.
- Deploy `backend/index.js` as a Firebase Cloud Function (or any Node.js host).
- Set the server secret environment variable `AI_API_KEY`.
- Paste the deployed HTTPS URL into **Settings -> Buddy AI Backend** inside the app and toggle consent on.

## Privacy Note (What Is Sent to the AI)
Only when you explicitly enter a backend URL **and** enable consent in Settings, FocusShift sends:
- Your message and language/chat style preference
- Your name and optional obstacle-profile answers
- Titles/due dates of open tasks (never private emotional chat previews)
- Recent focus session count and past intervention outcomes
