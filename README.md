<<<<<<< HEAD
# Smart E-waste Vending System

A prize-winning solution for SIH 2025: combining IoT, Hardware, mobile technology, and web platform to revolutionize waste management.

---

## 🚀 Project Overview

**Problem:**  
India faces a rapid rise in e-waste and solid waste. Most bins overflow due to lack of smart monitoring, awareness, and incentives for proper disposal.

**Innovation:**  
A smart vending machine with sensors (Arduino/ESP32, weight, IR, ultrasonic) detects e-waste, rewards responsible users, and tracks bin status in real-time.

**Features:**
- Automated detection (≥1kg waste dispensed = juice packet reward)
- Real-time monitoring with GPS + Firebase
- Mobile app for users to find bins, track history, compete for rewards
- Website for admin/collector to monitor fill levels and manage bins
- Gamified leaderboard for user engagement

---

## 🛠 Tech Stack

- **Mobile App:** Flutter, Firebase
- **Website:** React/Node.js (or your choice), Firebase backend
- **IoT:** Arduino/ESP32, Sensors, MQTT
- **Cloud:** Google Firebase (Firestore/Realtime DB)
- **Machine Learning:** Waste image classification (Python/TensorFlow if used)
- **Other:** Google Maps API (for locations), REST APIs

---

## 📱 App and Website Structure

/smart-e-waste-vending-system
/mobile_app # Flutter app code
/web_platform # Website frontend & backend
/iot_firmware # Arduino or ESP8266/ESP32 sketches
/docs # Project report, architecture diagrams, hackathon poster
/dataset # Waste image dataset (CSV)
README.md # Full project explanation and instructions
LICENSE # MIT license
.gitignore # Combined Flutter, Node, and OS ignores


---

## ⚡ How to Run

### Mobile App:
cd mobile_app
flutter pub get
flutter run

### Website:
cd web_platform
npm install
npm start

*(Add `npm run build` for production if needed)*

### IoT Firmware:
- Connect Arduino/ESP32, upload firmware from /iot_firmware.

---

## 👨‍💻 Team Members
- Ankush N (mobile)
- M B Girish (website)
- Karthik v d (hardware and sensors)
- Vikith U S (mobile)
- Karthik Metagud (website)
- Nisha S (hardware and sensors)
---

## 🏆 Hackathon Highlights
- Award-driven solution for green cities
- Scalable for municipalities, institutions
- AI-powered waste classification ready for deployment

## 📄 License

This project is open source under the MIT License—see LICENSE for details.
=======
# smart_bin

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
>>>>>>> f7b8924 (Initial commit - Flutter mobile app)
