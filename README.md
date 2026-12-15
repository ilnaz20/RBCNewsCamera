# RBCNewsCamera

iOS-приложение на SwiftUI в стиле видоискателя камеры для просмотра новостной ленты РБК и биржевых котировок, вместе с серверным генератором данных.

## Структура репозитория

- `ios/` — Xcode-проект (`RBCNewsCamera.xcodeproj`):
  - `Views/CameraHUDView.swift`, `Views/StocksView.swift`, `Views/ArticleDetailView.swift`, `Views/ContentView.swift`
  - `Services/APIService.swift` — сетевой клиент
  - `Models/Models.swift` — модели новостей и котировок
- `server/` — серверный скрипт:
  - `build_rbc_data.py` — парсер новостей РБК и генератор итогового JSON-файла для фронтенда и iOS-приложения.

## Как приложение обращается к серверу

1. На сервере сервис `tg_news_bot` периодически запускает `build_rbc_data.py`, который собирает новости/котировки и сохраняет статический JSON в `/var/www/html/rbc/rbc_data.json`.
2. Nginx отдаёт директорию `/var/www/html/rbc` по адресу `https://ai.iloveputinnnn.ru/rbc/`.
3. iOS-приложение (`ios/RBCNewsCamera/Services/APIService.swift`) выполняет HTTP `GET`-запрос к:
   `https://ai.iloveputinnnn.ru/rbc/rbc_data.json`
   и отображает полученные материалы и котировки в интерфейсе камеры.
