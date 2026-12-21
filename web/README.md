# Smallbloom · strona produktu

Lokalny landing dla demonstracyjnego trackera nawyków we Flutterze. Oparty na kremoworóżowym hero Smallbloom z filmu Codesistency; zawiera makietę z prawdziwym ekranem Today, własną ilustrację i działający tygodniowy podgląd. Strona i aplikacja to oddzielne projekty. Niczego nie trzeba instalować ze sklepu.

## Uruchomienie na Windowsie

Rozpakuj ZIP. W PowerShell przejdź do katalogu z tym README, a następnie uruchom:

~~~powershell
py -m http.server 4173 --bind 127.0.0.1 --directory site
~~~

Otwórz http://127.0.0.1:4173. Jeśli Python jest dostępny jako `python` lub `python3`, użyj tego polecenia zamiast `py`. Zatrzymaj serwer przez Ctrl+C. Katalog `site/` to landing i krótkie demo bez npm, CDN, kluczy, śledzenia i backendu. Pełne demo wymaga osobnego builda Flutter. Na rozpakowanej paczce Direct Upload serwuj jej katalog główny zamiast `site/`; wówczas działa również przycisk Open full demo. Użyj serwera HTTP zamiast polegać na polityce plików lokalnych Chrome/Safari. To instrukcja uruchomienia lokalnego; nie publikuje zmian.

**Co sprawdzić:** naciśnij iOS albo Android. W podglądzie zaznacz wodę, wróć przyciskiem „Continue demo on the page” i sprawdź, że stan pozostał. Cofnij zaznaczenie, zajrzyj na środę i piątek, dodaj przykładowy nawyk, odśwież i wyzeruj przyciskiem „Reset sample”. Demo używa fikcyjnego tygodnia 16–22 marca. Nowy nawyk jest codzienny od przykładowego czwartku; dodasz maksymalnie cztery. Dane zostają w tej przeglądarce przy tym samym adresie i porcie albo tylko w karcie, jeśli pamięć lokalna jest niedostępna. Nie wpisuj danych wrażliwych. Plakietki są podglądami, nie linkami do App Store ani Google Play.

## Zbudowanie pełnego dema pod /demo/

W repozytorium Flutter zainstaluj zależności zgodne z pubspec.lock, potem:

~~~bash
flutter build web --base-href /demo/ --dart-define PUBLIC_SAMPLE=true --no-web-resources-cdn --no-wasm-dry-run
~~~

W repozytorium landingu uruchom `bash qa/stage.sh ../mallow/build/web dist-pages`. Skrypt składa nowy katalog z landingiem i pełnym demem, bez service workera i map debug. Serwuj przez lokalny HTTP katalog `dist-pages/`. Zmienna `RELEASE_STAGE` w `qa/release.cjs` może wskazywać dowolny katalog z takim wynikiem. W pełnym demie użyj **Open sample journal**: bez pseudonimu, kodu lub konta, z fikcyjnym tygodniem Mili i lokalnym zapisem. Po resecie ponowne otwarcie odtwarza dane startowe. Kod 2468 dotyczy tylko starszego, zwykłego uruchomienia Fluttera, nie publicznego builda.

## Testy i materiały

- [QA i decyzje projektowe](docs/QA.md).
- [Plansza desktop + mobile z rzeczywistych zrzutów](docs/Smallbloom-web.png).
- Interakcje można odtworzyć przez skrypt `qa/capture.cjs`; potrzebny opcjonalny Playwright 1.62.1 i Chromium, ale nie są częścią strony.

~~~powershell
npm install --prefix qa --no-save --no-package-lock playwright@1.62.1
npx --prefix qa playwright install chromium
node qa/capture.cjs
~~~

Jeśli masz własny Chromium, ustaw ścieżkę do niego w zmiennej CHROMIUM. Skrypt testowy sam uruchamia lokalny serwer i zapisuje zrzuty w `qa-output/`.


Pakiet repozytorium zachowuje kod, fonty, zasoby i testy; archiwalne nagrania i zrzuty QA są poza repo. Instrukcje pełnego lokalnego dema: [README główny](../README.md).
