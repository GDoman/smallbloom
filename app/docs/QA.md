# Kontrola wersji demonstracyjnej

Flutter stable 3.50.3 / Dart 3.14.3, Linux x64. Źródła i build lokalny, bez publikacji. Poniżej zakres sprawdzony, nie deklaracja zgodności każdego telefonu.

| Sprawdzenie | Wynik |
| --- | --- |
| flutter analyze | bez uwag |
| flutter test, TZ=Europe/Warsaw | **19/19**: 12 przypadków logiki + 7 testów widgetów i interakcji |
| flutter build web --no-web-resources-cdn --no-wasm-dry-run | powodzenie, lokalnie osadzony CanvasKit |
| Playwright w Chromium, dotyk 393×852 i 320×640 | obie ścieżki od pierwszego startu po odświeżenie i powrót z zachowanymi dwoma wpisami przeszły |
| Ikony | wyrenderowane z kodu Fluttera osobnym poleceniem testowym, poza liczbą 19 |
| Android APK i bundle arm64 | wywołano, oba zablokowane przez brak Android SDK; nie ma APK |
| iOS | nie kompilowano i nie uruchamiano z Linuksa |

### Co pokryto

- Walidacja, wybór 0/1/5, zabezpieczenie ponownego zatwierdzenia, jawny kod demo i błędny kod. Dodawanie, edycja, usuwanie i anulowanie wpisu. Edycja harmonogramu z zachowaniem wcześniejszych dni. Niedozwolone przyszłe wpisy. Liczenie serii wyłącznie po zaplanowanych dniach.
- Daty kalendarzowe z pól czasu lokalnego, arytmetyka UTC bez dodawania 24 godzin do chwili lokalnej. Weekend wiosennej i jesiennej zmiany czasu oraz granica roku, zmiana dnia w uruchomionej aplikacji na kontrolowanym zegarze. Sprawdzanie daty co 15 s i po wznowieniu.
- Flutter WidgetTester 320×640 i 412×915: zachowanie bezpiecznych obszarów, symulowana klawiatura 250 px, dłuższy tytuł, nawigacja wstecz, otwarcie arkusza, wybór daty i dni tygodnia, modyfikacja, usunięcie, reset. Tekst 140% przy 320 px. Zatrzymanie animacji przy ograniczeniu ruchu i przejściu do tła.
- [22 zrzuty](previews/) z lokalnego Flutter Web, każdy stan w dwóch szerokościach. Przeglądarka z obsługą dotyku, włączona semantyka Fluttera i wyszukiwanie po rolach kontrolek. Zewnętrzne żądania sieciowe zablokowane w tej próbie. Redukcja ruchu ustawiona w mniejszym profilu. Po ponownym załadowaniu, odblokowaniu kodem 2468: stan 2/5 i ten sam profil. Brak wyjątków pageerror.
- Po przeglądzie zrzutów poprawiono układ ikon z 7+1 na 8 lub 4+4. W trybie wyboru daty pola formularza chwilowo ustępują miejsca kalendarzowi i wierszowi dni tygodnia, bez utraty treści. Po poprawkach ponowiono analizę, testy, kompilację i przebiegi dotykowe.

### Nadal wymaga urządzeń

Brak testów Androida/iOS na urządzeniu lub emulatorze. Weryfikacja semantyki nie zastępuje testu TalkBack/VoiceOver; trzeba jeszcze sprawdzić klawiaturę systemową, gesty systemowe, realną haptykę, płynność i zachowanie po ubiciu procesu na telefonie. Kod 2468 jest elementem dema; przechowywanie w SharedPreferences nie jest mechanizmem ochrony prywatnych danych.

## Smallbloom — build publicznego demo

Publiczny wariant Smallbloom pod `/demo/` otwiera próbny, fikcyjny dziennik jednym kliknięciem, nie pyta o pseudonim ani kod i nie wymaga konta. W zwykłym lokalnym demo kod 2468 pozostaje bez zmian. Testy publicznej wersji na 320, 393 i 1440 px obejmowały start z landingu oraz bezpośrednio, zaznaczenie nawyku, wszystkie zakładki, cofnięcie, odtworzenie stanu po przeładowaniu i reset. Brak zewnętrznych żądań w tych przebiegach, zero rejestracji service workera i błędów konsoli. `flutter analyze` bez uwag, 20/20 testów. [Zrzuty publicznego builda](public-screens/) zastępują planszę dawnego wariantu; starszy zestaw w previews/ dokumentuje pierwszą implementację, ale nie jest częścią publikacji.
