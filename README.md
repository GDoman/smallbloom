# Smallbloom

Portfolio demo. [Otwórz działające demo](https://smallbloom.domangaul.com/).

- `app/`: źródła aplikacji mobilnej, zależności przypięte w pliku lock.
- `web/`: źródła landingu i skrypty do podglądu / eksportu.

## Start

Aplikacja Flutter oraz strona HTML/CSS/JavaScript. Konfiguracja poniżej.

## Landing z pełnym demem

Testowano Flutter 3.50.3 / Dart 3.14.3. W `app/`: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d chrome` (lub lokalne urządzenie). Wariant publiczny buduje się przez `flutter build web --base-href /demo/ --dart-define PUBLIC_SAMPLE=true --no-web-resources-cdn --no-wasm-dry-run`. W `web/`: `bash qa/stage.sh ../app/build/web dist-pages` (na Windowsie Git Bash lub WSL), potem `py -m http.server 4173 --bind 127.0.0.1 --directory dist-pages`. Sam landing: zastąp `dist-pages` przez `site`. `PUBLIC_SAMPLE=true` włącza wyłącznie fikcyjny dziennik demonstracyjny.

## Materiały

Niezależna implementacja inspirowana pokazem Codesistency, nie kod autora pokazu ani jego zasoby. Opis pochodzenia i licencje zasobów w dokumentacji komponentów. Publikacja kodu nie nadaje dodatkowej licencji całemu projektowi. Produkty, zamówienia i przykładowe dane są fikcyjne. Repo nie zawiera kont, kluczy, danych użytkowników ani gotowych instalatorów.
