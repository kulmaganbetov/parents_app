# ОқуMonitor / УчёбаMonitor

Мобильное Flutter-приложение для **родителей**, которые следят за учёбой и успеваемостью ребёнка.

Приложение помогает вести оценки, домашние задания и получать советы от ИИ-помощника — всё в одном месте на телефоне.

## Возможности

- **Регистрация и вход** — email и пароль с локальным хранением аккаунта
- **Обзор** — имя ребёнка, школа, класс, средняя оценка, невыполненные задания
- **Оценки** — добавление и просмотр оценок по предметам с датами
- **Домашние задания** — список задач, сроки, отметка о выполнении
- **ИИ-помощник** — чат в стиле ChatGPT с быстрыми вопросами для родителей
- **Профиль** — данные родителя и ребёнка, смена языка, выход из аккаунта
- **Два языка** — казахский и русский

## Экраны

| Раздел | Описание |
|--------|----------|
| Главная | Сводка: ребёнок, средний балл, последняя оценка, невыполненные задания |
| Оценки | Список оценок и добавление новых |
| Домашка | Управление домашними заданиями |
| ИИ-көмекші | Чат с ИИ: советы по мотивации, подготовке к экзаменам и помощи с уроками |
| Профиль | Настройки профиля и языка |

## Установка и запуск

### 1. Зависимости

```bash
flutter pub get
```

### 2. OpenAI API-ключ (для ИИ-помощника)

Откройте `lib/data/services/openai_service.dart` и укажите свой API-ключ OpenAI.

Ключ можно получить на [platform.openai.com/api-keys](https://platform.openai.com/api-keys).

> ИИ-помощник работает только при наличии интернета.

### 3. Запуск

```bash
flutter run
```

Для конкретной платформы:

```bash
flutter run -d android
flutter run -d ios
flutter run -d windows
flutter run -d chrome
```

### 4. Сборка APK

```bash
flutter build apk --release
```

Готовый файл: `build/app/outputs/flutter-apk/app-release.apk`

## Структура проекта

```
lib/
├── main.dart                              # Точка входа
├── theme/
│   └── app_theme.dart                     # Тёмная тема Material Design
├── core/
│   ├── database/
│   │   └── database_helper.dart           # SQLite
│   ├── l10n/
│   │   └── app_strings.dart               # Локализация (kk / ru)
│   └── utils/
│       └── password_hasher.dart           # Хэширование паролей
├── data/
│   ├── models/                            # User, Student, Grade, Homework, ChatMessage
│   ├── repositories/                      # Auth, Student, Grade, Homework
│   └── services/
│       └── openai_service.dart            # OpenAI API
└── presentation/
    ├── providers/                         # State management (Provider)
    ├── widgets/                           # Общие UI-компоненты
    └── screens/
        ├── splash_screen.dart
        ├── main_screen.dart               # Нижняя навигация
        ├── auth/                          # Вход и регистрация
        ├── home/                          # Обзор
        ├── grades/                        # Оценки
        ├── homework/                      # Домашние задания
        ├── ai_assistant/                  # ИИ-помощник
        └── profile/                       # Профиль
```

## Технологии

| Технология | Назначение |
|------------|------------|
| Flutter 3.x / Dart 3.x | Кроссплатформенный UI |
| Provider | Управление состоянием |
| sqflite | Локальная база данных |
| shared_preferences | Настройки (язык и др.) |
| google_fonts | Шрифты Rajdhani + Inter |
| flutter_animate | Анимации |
| http | Запросы к OpenAI API |
| crypto | SHA-256 для паролей |
| intl | Форматирование дат |

## Примечания

- Данные хранятся **локально** на устройстве (SQLite + SharedPreferences). Для продакшена потребуется облачный backend или Firebase.
- Папки `build/` и `.dart_tool/` не нужно коммитить в Git — они уже указаны в `.gitignore`.
- Не публикуйте API-ключ OpenAI в открытый репозиторий.

## Лицензия

Приватный проект. Все права защищены.
