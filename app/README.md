# Smallbloom · małe nawyki

Działający lokalnie tracker nawyków we Flutterze. Interfejs po angielsku. Bez serwera, kont, reklam, płatności i zewnętrznych usług. Profil **Mila** to zmienialny pseudonim demonstracyjny, nie konto użytkownika. Przy ponownym włączeniu wpisz **2468**. To jawny kod pokazowy, a nie prawdziwe zabezpieczenie. Nie wpisuj prywatnego hasła ani wrażliwych danych.

![Smallbloom: sześć rzeczywistych widoków z Flutter Web](docs/Smallbloom.png)

## Windows bez Xcode

1. Rozpakuj projekt, np. do C:\dev\mallow. Otwórz PowerShell w katalogu z plikiem pubspec.yaml. Zainstaluj Git i [Flutter SDK](https://docs.flutter.dev/install/manual) z Dartem. Sprawdzone narzędzia: [Flutter stable 3.50.3](https://docs.flutter.dev/install/archive) / Dart 3.14.3. Dodaj katalog bin Fluttera do PATH. Pobranie zależności i pierwszy build wymagają internetu.
2. Najszybszy podgląd w Chrome:

~~~powershell
flutter --version
flutter pub get
flutter run -d chrome
~~~

3. **Android**: zainstaluj [Android Studio i Android SDK](https://docs.flutter.dev/platform-integration/android/setup) wraz z Command-line Tools, Platform-Tools i Build-Tools. Uruchom emulator lub podłącz telefon z debugowaniem USB i zatwierdź swój komputer. Zapoznaj się z licencjami narzędzi Androida. Flutter odtworzy brakujące lokalne pliki Gradle.

~~~powershell
flutter doctor -v
flutter doctor --android-licenses
flutter devices
flutter run
~~~

Jeśli pojawi się lista urządzeń, wybierz Androida. Żeby zbudować do testów APK na skonfigurowanym komputerze, użyj **flutter build apk --debug**. Wynik: build/app/outputs/flutter-apk/app-debug.apk. To nie jest podpisany pakiet do dystrybucji sklepowej.

4. **iOS**: ten sam kod Dart i szkielet w ios/. Android i wersja webowa nie wymagają Maca. Do [natywnego builda iPhone](https://docs.flutter.dev/platform-integration/ios/setup) potrzebne jest środowisko macOS z Xcode i odpowiednim podpisem, np. osobna maszyna lub zaufany CI. Niczego nie wysłano do zewnętrznego builda. Wersja webowa nie jest testem iOS.

## Co wyklikać

- **Get started → Continue**. Zaznacz pierwsze pięć propozycji. Przycisk zmieni liczbę wybranych nawyków od 0 do 5. Na ekranie Today stuknij w prawe kółka przy wodzie i czytaniu. Wskaźnik ma pokazać 2/5; ponowne stuknięcie wycofuje wpis.
- **Today → +**. Podaj nazwę, cel i ikonę. Stuknij Start date, wybierz datę i dni tygodnia. Możesz wybrać datę w przeszłości i uzupełnić rzeczywiste wpisy przez Calendar. Jeśli pierwszy dzień nie pasuje do harmonogramu, nawyk zaczyna się w pierwszym pasującym dniu od wybranej daty. Nie można odhaczać z wyprzedzeniem.
- **Calendar** pokazuje wpisy dla wybranego dnia, **Progress** faktyczny ostatni tydzień i serie. Dni bez zaplanowanego nawyku nie zrywają serii; bieżący dzień pozostaje do dyspozycji aż do północy. Zmiana harmonogramu nie przepisuje przeszłości. Usunięcie nawyku po potwierdzeniu usuwa też jego historię.
- Stuknij nazwę nawyku lub wejdź w **Profile** i edytuj go. **Lock demo** albo odświeżenie aplikacji prowadzi do kodu 2468. **Reset demo** po potwierdzeniu czyści lokalny profil. Dane są w SharedPreferences urządzenia lub w pamięci tej konkretnej przeglądarki i adresu. Brak synchronizacji, szyfrowania i kopii w chmurze. W wersji webowej zmiana portu oznacza inny magazyn danych.

## Powtarzalna kontrola

~~~powershell
flutter analyze
flutter test
flutter build web --no-web-resources-cdn --no-wasm-dry-run
~~~

Flagę CDN wyłączono, by osadzić także zasoby silnika Flutter Web w katalogu wynikowym. Gotowy katalog build/web wymaga serwera HTTP, nie otwieraj pliku HTML przez file://. Dodatkowe testy przeglądarki są opcjonalne. Potrzebują Node.js (testowano 24.x) i Playwright (1.62.1); to narzędzia QA, a nie zależności aplikacji. Polecenia z katalogu projektu:

~~~powershell
npm install --prefix qa --no-save --no-package-lock playwright@1.62.1
npx --prefix qa playwright install chromium
node qa/check.cjs
node qa/sheet.cjs
~~~

Alternatywnie ustaw zmienną CHROMIUM na ścieżkę do lokalnego Chromium. Pliki trafią do build/screens. Ikony aplikacji można wygenerować ponownie z warstw wektorowych przez **flutter test qa/render_icons.dart**. Szczegóły: [QA](docs/QA.md), [decyzje projektowe i źródła](docs/DESIGN.md).

## Publiczny wariant Smallbloom Web

W buildzie przygotowanym dla landingu publiczne demo jest pod `/demo/` i nie używa ekranu kodu ani danych użytkownika. Jedno kliknięcie ładuje fikcyjny dziennik Mili z pięcioma nawykami i przykładową historią tygodnia, która jest oparta o lokalną datę. Dane i reset dotyczą tylko naszej przestrzeni w tej przeglądarce. Publiczny wariant od zwykłego uruchomienia rozróżnia `--dart-define PUBLIC_SAMPLE=true`; przygotowuje się go poleceniem `flutter build web --base-href /demo/ --dart-define PUBLIC_SAMPLE=true --no-web-resources-cdn --no-wasm-dry-run`. Kod **2468** pozostaje wyłącznie w standardowym wariancie demo.


Pakiet repozytorium zachowuje kod, fonty, zasoby i testy; archiwalne nagrania i zrzuty QA są poza repo. Instrukcje pełnego lokalnego dema: [README główny](../README.md).
