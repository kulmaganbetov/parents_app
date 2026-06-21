# PhysicsLab AR — Қазақ тіліндегі Физика Білім Беру Қосымшасы

Dark sci-fi эстетикасындағы Flutter қосымшасы. Қазақстан орта мектеп оқушыларына арналған.

## Мүмкіндіктер

- 🔐 Email/пароль арқылы тіркелу және кіру
- 📚 4 интерактивті сабақ (Маятник, Омның заңы, Жарық шағылысуы, Еркін құлау)
- 🔬 4 физика симуляциясы (CustomPainter анимациялары)
- 🧪 4 тест, әрқайсысы 5 сұрақтан тұрады
- 🤖 AI Көмекші (GPT-4o mini, қазақ тілінде)
- 💾 Үлгерімді сақтау (SharedPreferences)

## Орнату

### 1. Пакеттерді орнату

```bash
flutter pub get
```

### 2. OpenAI API кілтін орнату

`lib/services/ai_service.dart` файлын ашыңыз:

```dart
// TODO: Replace with your actual OpenAI API key before production
static const String _apiKey = 'YOUR_OPENAI_API_KEY';
```

`YOUR_OPENAI_API_KEY` орнына нақты API кілтіңізді қойыңыз:
```dart
static const String _apiKey = 'sk-proj-...';
```

API кілтін алу: https://platform.openai.com/api-keys

### 3. Қосымшаны іске қосу

```bash
flutter run
```

Нақты платформа үшін:
```bash
flutter run -d android
flutter run -d ios
flutter run -d windows
flutter run -d chrome
```

## Жобаның құрылымы

```
lib/
├── main.dart                    # Қосымшаның кіру нүктесі
├── theme/
│   └── app_theme.dart           # Dark sci-fi тема
├── services/
│   ├── auth_service.dart        # Тіркелу/кіру (SharedPreferences)
│   ├── storage_service.dart     # Үлгерім/тест нәтижелерін сақтау
│   └── ai_service.dart          # OpenAI API интеграциясы
├── data/
│   ├── lessons_data.dart        # Сабақ мазмұны (қазақ тілінде)
│   └── quiz_data.dart           # Тест сұрақтары
├── widgets/
│   ├── glass_card.dart          # Glassmorphism карточка виджеті
│   └── animated_background.dart # Анимациялы фон
└── screens/
    ├── splash_screen.dart
    ├── main_screen.dart
    ├── auth/
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── home/
    │   └── home_screen.dart
    ├── lessons/
    │   ├── lessons_screen.dart
    │   └── lesson_detail_screen.dart
    ├── labs/
    │   ├── labs_screen.dart
    │   ├── lab_pendulum_screen.dart
    │   ├── lab_ohm_screen.dart
    │   ├── lab_light_screen.dart
    │   └── lab_freefall_screen.dart
    ├── practice/
    │   ├── practice_screen.dart
    │   └── quiz_screen.dart
    └── ai/
        └── ai_screen.dart
```

## Техникалық ақпарат

| Технология | Мақсаты |
|---|---|
| Flutter 3.x / Dart 3.x | Cross-platform фреймворк |
| `flutter_animate` | Экран анимациялары |
| `google_fonts` | Rajdhani + Inter қаріптері |
| `shared_preferences` | Локалды деректер сақтау |
| `http` | OpenAI API сұраулары |
| `crypto` | SHA-256 пароль хэштеу |

## Ескертулер

- Auth деректері локалды (SharedPreferences) сақталады. Production үшін Firebase Auth немесе нақты backend қолданыңыз.
- OpenAI API кілтін `.gitignore` арқылы жасырыңыз немесе environment variable ретінде сақтаңыз.
- AI функциясы жұмыс істеуі үшін интернет байланысы қажет.
