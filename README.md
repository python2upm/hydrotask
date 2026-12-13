
# 💧 HydroTrack: Smart Hydration Tracking & Wellness Management App

**Course:** SSW3401 Mobile Application Development (Semester 1, 2026/2027)  
**Institution:** Faculty of Computer Science and Information Technology, Universiti Putra Malaysia (UPM)  
**Supervisor:** Ts. Dr. Muhammad Sufri bin Muhammad  

---

## 📖 Overview

**HydroTrack** is a mobile wellness application designed to help users monitor their daily water intake, stay on track with hydration goals, and build sustainable drinking habits. Tailored primarily for university students—as well as working professionals, health-conscious individuals, and fitness enthusiasts—HydroTrack eliminates the friction of tedious manual logging through fast interactions, visual progress tracking, and smart local reminders.

---

## 🎯 Problem Statement & Objectives

Many people struggle to stay adequately hydrated due to busy schedules, forgetfulness, and inconvenient tracking methods—leading to fatigue, reduced concentration, and headaches. 

### Project Objectives
1. **Frictionless Logging:** Enable users to set a daily hydration goal and log water intake within **3 taps** or by **holding down the bottle icon**.
2. **Visual Insights:** Clearly visualize real-time daily hydration progress and weekly intake history.
3. **Habit Formation:** Deliver customizable local push notifications to encourage consistent drinking habits.
4. **User Engagement:** Drive retention and loyalty through gamification and adaptive features (Streaks, Badges, and Smart Goals).

---

## ✨ Key Features

### Core Features (Free Tier)
* **Custom Hydration Goals:** Manually input and update daily water intake targets.
* **Fast Intake Logging (Full CRUD):** Create, view, edit, and delete water intake records effortlessly.
* **Real-Time Daily Progress:** Interactive visual progress tracking of daily consumption.
* **Smart Local Reminders:** Schedule time-based local notifications with vibration-only alerts and configurable **Quiet Hours**.
* **Chronological Intake History:** Persistent storage and visual charts of past daily water intake.
* **Local Authentication:** Secure on-device registration, login, and logout with hashed passwords.

### Supporting & Premium Features (*HydroTrack+*)
* **Streaks, Badges & Weekly Insights:** Track consecutive goal-completion days and unlock milestone badges.
* **Smart Hydration Goal:** Dynamically adjust daily water targets based on optional triggers such as physical exercise or hot weather.
* **Interactive Mascot:** A dynamic water-drop mascot that reflects the user's real-time hydration status.

---

## 🛠️ Tech Stack & Architecture

| Category | Technology |
| :--- | :--- |
| **Framework** | Flutter (Dart) |
| **Local Database** | SQLite (`sqflite`) |
| **State Management** | Provider |
| **Authentication** | Local Storage with Hashed Passwords |
| **Notifications** | `flutter_local_notifications` |
| **Charts & Custom UI** | `fl_chart`, Flutter `CustomPainter` |
| **Project Management** | GitHub Projects (Kanban Board, 1-week iterations) |

---

## 📱 Application Scope & Screens

The Android application (distributed via APK) includes **6 core screens** with consistent navigation, input validation, and minimal data collection:
1. **Login / Register** – Local user authentication.
2. **Home** – Daily hydration progress, quick-log bottle interaction, and mascot status.
3. **Log Intake** – Detailed intake entry and editing (CRUD).
4. **History** – Weekly hydration charts and chronological logs.
5. **Reminders / Settings** – Notification schedules, quiet hours, and Smart Goal toggles.
6. **Profile** – Personal daily targets, streaks, and earned badges.

---

## 🚀 Getting Started

### Prerequisites
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable version)
* Android Studio / VS Code with Flutter & Dart plugins
* Android Emulator or physical Android device

### Installation
1. **Clone the repository:**
   ```bash
   git clone [https://github.com/your-username/hydrotrack.git](https://github.com/your-username/hydrotrack.git)
   cd hydrotrack

```

2. **Install dependencies:**
```bash
flutter pub get

```


3. **Run the application:**
```bash
flutter run

```


4. **Build APK (Optional):**
```bash
flutter build apk --release

```



---

## 👥 Project Team (Group 2)

| No. | Name | Matric / Email | Role | LinkedIn
| --- | --- | --- | --- | --- |
| 1 | **Qistyn Nur Aneesa Mohd Zamri** | 229922@student.upm.edu.my | Project Leader | 
| 2 | **Chong Yu Ming** | 228714@student.upm.edu.my | UI/UX Designer |
| 3 | **Shawn Song-Yang Hee** | 227845@student.upm.edu.my | Frontend Developer | www.linkedin.com/in/shawnhee
| 4 | **Poh Kok Hao** | 229099@student.upm.edu.my | Data / Backend Developer | www.linkedin.com/in/jason-poh-kok-hao-a31b17331 |
| 5 | **Tye Zi Li** | 231373@student.upm.edu.my | Mobile Integration / Testing Developer | www.linkedin.com/in/zi-li-tye-9a68b7445 |
| 6 | **Lim Ye Xuan** | 230847@student.upm.edu.my | Business / Quality Coordinator | www.linkedin.com/in/ye-xuan-lim-6a2ba6352 |



