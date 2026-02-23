# 📱 Habit Tracker App – README

## 🧠 What This App Does

This is a **Flutter-based Habit Tracker application** that helps users:

* Add and manage daily habits
* Track habit completion based on selected dates
* Store data locally so it persists after closing the app
* Fetch sample habits from an online API
* Display motivational quotes from the internet
* Switch between light and dark themes

---

## 🚀 Features

### ✅ Habit Management

* Add new habits using a text field
* Mark habits as completed for specific dates
* Delete habits anytime

### 📅 Date-Based Tracking

* Select any date using a calendar
* View habit completion for that particular day

### 💾 Persistent Storage

* Uses local storage to save habits
* Data remains even after restarting the app

### 🌐 API Integration

* Fetch sample habits from an online API
* Get random motivational quotes

### 🎨 Theme Toggle

* Switch between light and dark mode
* Smooth UI adaptation based on theme

---

## 🧩 How It Works

### 1. Habit Storage

* Habits are stored as a list of objects:

```
{
  "title": "Drink Water",
  "completedDates": ["2026-02-23"]
}
```

---

### 2. Adding a Habit

* User enters text
* Habit is added to list
* Saved locally

---

### 3. Marking a Habit

* Checkbox toggles completion
* Stores date of completion
* Allows tracking across different days

---

### 4. Fetching Quotes

* App calls an online API
* Displays a random motivational quote
* Updates when user taps or changes date

---

### 5. Theme Switching

* A boolean variable controls theme
* UI rebuilds when toggled

---

## 📦 Technologies Used

* Flutter (UI Framework)
* Dart (Programming Language)
* HTTP package (API calls)
* SharedPreferences (Local storage)

---

## 📂 Project Structure (Simplified)

```
lib/
 └── habit_tracker_screen.dart
```

---

## ▶️ How to Run

1. Open project in Flutter environment
2. Run:

```
flutter pub get
flutter run
```

---

## ⚠️ Requirements

* Flutter SDK installed
* Internet connection (for quotes & API data)

---

## 💡 Future Improvements

* Add habit streak tracking
* Add notifications/reminders
* Sync with cloud database
* Better UI/animations

---

## 🧾 Summary

This app demonstrates:

* State management
* API integration
* Local data persistence
* Dynamic UI updates

It is a simple yet functional example of a **real-world Flutter application**.
