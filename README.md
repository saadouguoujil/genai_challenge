# GenAI Challenge

Application mobile Flutter qui s'appuie sur l'IA générative pour proposer des défis (challenges) à l'utilisateur. Le projet est composé d'une application Flutter (front) et d'un serveur Python (backend).

## Fonctionnalités

- Interface mobile développée avec Flutter
- Page de défi interactive (`challenge_page.dart`)
- Communication avec un service d'IA (`ai_service.dart`)
- Backend Python qui traite les requêtes

## Structure du projet

```
genai_challenge_V_etudiants/
├── lib/
│   ├── main.dart             # Point d'entrée de l'application
│   ├── challenge_page.dart   # Page du challenge
│   └── ai_service.dart       # Appels au service d'IA / backend
├── backend/
│   ├── main.py               # Serveur Python
│   └── requirements.txt      # Dépendances Python
├── android/                  # Configuration Android
├── ios/                      # Configuration iOS
├── test/                     # Tests
└── pubspec.yaml              # Dépendances Flutter
```

## Prérequis

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Python 3.9+](https://www.python.org/downloads/)
- Un émulateur Android/iOS ou un appareil physique

## Installation

### 1. Cloner le dépôt

```bash
git clone https://github.com/saadouguoujil/genai_challenge.git
cd genai_challenge
```

### 2. Lancer le backend

```bash
cd backend
pip install -r requirements.txt
python main.py
```

### 3. Lancer l'application Flutter

Dans un autre terminal, à la racine du projet :

```bash
flutter pub get
flutter run
```

## Configuration

Si le projet utilise une clé API (OpenAI, Gemini, etc.), ne l'écris jamais directement dans le code. Place-la dans un fichier `.env` (ignoré par Git) ou dans une variable d'environnement.

## Technologies

- Flutter / Dart
- Python
- IA générative

