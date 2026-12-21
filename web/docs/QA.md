# Smallbloom Web / od źródła do wykonania

**Co wiadomo z filmu.** W [09:34–09:49](https://www.youtube.com/watch?v=XXIlx_ei9ME&t=574s) jest jasny kremoworóżowy hero, ciemny „One small habit / at a time.” z akcentem, dwa czarne przyciski i telefon z Today obok pękatej postaci. W 09:45 rozmyte tło i karta demonstracyjna, następnie „Your journal stays with you.”. [Prompty autora #8–9](https://dub.sh/6-3-astra-prompts) proszą o lokalną stronę, podgląd instalacji z działającym demem, animacje i efekty przewijania. Źródłem analizy były transkrypcja i wybrane klatki podglądu; nie potwierdzono każdego kontrolera, dokładnego kroju ani timingu oryginału.

**Co jest nowe.** Smallbloom Web ma własny układ poniżej hero, znacznik „Good things grow slowly”, nowy wektor postaci oparty na oryginalnym projekcie naszej aplikacji, zrzuty Today / wyboru / postępu z Flutter Web, lokalny uproszczony tracker przed instalacją oraz zapis i reset. To nie jest osadzony Flutter ani systemowa instalacja. Nie użyto kadrów YouTube, kont, fikcyjnych linków do sklepów, płatnej generacji ani narzędzi Higgsfield.

## Skille przeniesione na web

- [Impeccable](https://github.com/pbakaus/impeccable/blob/main/.agents/skills/impeccable/SKILL.md): hierarchia — hasło i działanie przed ozdobami; jedna historia od pierwszego check-inu do tygodnia. Jasne etykiety, co jest lokalnym demem.
- [UI/UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/blob/main/.claude/skills/ui-ux-pro-max/SKILL.md): osobny system Smallbloom, stabilne tokeny przygaszonej wanilii, jagody, kształtów i dostępnego fokusu.
- [No AI Design Slop](https://github.com/MengTo/Skills/blob/main/agent-skills/ui/no-ai-design-slop/SKILL.md): zrzuty sprawdzane po renderze, autorski wektor i prawdziwe obrazy apki, zero ocen, zmyślonych statystyk i nieopisanych kontrolek.
- [Animate Expo](https://github.com/emilkowalski/skills/blob/main/skills/animate-expo/SKILL.md): adaptacja zasad zamiast przenoszenia natywnego kodu. Wskaźnik zaliczeń odpowiada danym; kółko potwierdza zmianę, telefon reaguje na kursor i przewijanie bez przejmowania scrolla. Przy ograniczonym ruchu brak przechyłu wejściowego i mrugania. Przeczytano także [webowe animate](https://github.com/emilkowalski/skills/blob/main/skills/animate/SKILL.md) jako dodatkową referencję, nie zidentyfikowany piąty skill filmu.

Nie uruchamiano poleceń instalacji skilli z zewnętrznych źródeł. Wszystko na stronie jest lokalne.

## Zasoby

- `site/assets/smallbloom.svg`, `flower.svg`: ręcznie przygotowane warstwy SVG, wariant maskotki na podstawie naszego projektu Flutter; lokalne gradienty i tekstura SVG.
- `app-*.webp`: zrzuty lokalnego Smallbloom Flutter Web, 393×852, commit aplikacji 3d431bb; rekompresja bezstratna. Tekst i akcje w sekcji demo są osobno, w HTML, a obrazy mają alternatywy opisowe.
- [Plus Jakarta Sans Variable](https://github.com/google/fonts/tree/main/ofl/plusjakartasans) · SIL OFL 1.1, licencja w `site/assets/OFL.txt`. Georgia tylko jako opcjonalny font systemowy. Ikony w demie to ścieżki SVG w repo.

## Sprawdzone

- Chromium 131, Playwright 1.62.1, Linux. Pięć pełnych przebiegów: 320, 390 i 768 px z emulacją dotyku, 1024 i 1440 px z kursorem. Oba dialogi, przełączenie i cofnięcie, przeniesienie tego samego stanu na stronę, dni próbne i zablokowany przyszły dzień, walidacja pustej nazwy, dodanie nazwy z dosłownymi nawiasami ostrymi, odświeżenie, przywrócenie próbek.
- Brak poziomego przewijania w matrycy; dodatkowo kontrola przy 256 CSS px (odpowiednik 320 px przy 125%). Przejrzano zrzuty hero, dialogu, dema i pełnej strony desktop i mobile. Poprawiono łamanie nagłówka na desktopie, położenie podpisu telefonu, błysk dotknięcia w stylu przeglądarki i zasięg dekoracyjnej orbity.
- Klawiatura: skip link, Enter, kolejność Tab w oknie i przekazanie fokusu, Escape i powrót do plakietki. Ograniczony ruch przy 320 px, porównanie nieruchomej transformacji i przechyłu na desktopie. Role, nazwy, stan przycisku i komunikat dla czytników w DOM; bez pełnego testu z rzeczywistym czytnikiem.
- Brak wyjątków JS, błędów konsoli, odpowiedzi HTTP ≥400 i niezamierzonych żądań zewnętrznych w przebiegach. Osobny test treści z wyłączonym JS. Tylko lokalny serwer; żadnej publikacji.
- Plansza z rzeczywistych zrzutów: [Smallbloom-web.png](Smallbloom-web.png). Próbka interakcji bez dźwięku: [Smallbloom-web-demo.mp4](Smallbloom-web-demo.mp4), H.264, 1280×800, ok. 8 s. Materiały nie są częścią uruchamianej strony.

Nie uruchamiano na fizycznym Androidzie, iPhonie, Safari ani Firefoxie. Zrzuty mobilne pochodzą z emulacji Chromium. To rzeczywista strona webowa, nie zapewnienie kompatybilności rodzimej aplikacji Flutter ze sklepami.

## Publiczna paczka Smallbloom

Landing i pełne demo Flutter na `/demo/` są jednym zestawem plików statycznych. Paczka zawiera lokalny CanvasKit, nie rejestruje service workera. Nagłówek `X-Robots-Tag: noindex, nofollow` oraz meta robots są zgodne z podglądowym charakterem strony. To wskazówka dla indeksowania, nie ochrona dostępu. Zrzuty użyte na publicznym landingu powstały ponownie z rzeczywistego publicznego builda po rebrandingu. Fikcyjna Mila jest gotowa bez logowania.

Playwright: pełne przejście na 320 i 393 px (dotyk) i 1440 px, łącznie z wejściem z landingu i bezpośrednim, przeglądarkowym wstecz, przeładowaniem, zachowaniem postępu i resetem. Bez błędów konsoli, 404 i zewnętrznych żądań w sprawdzonych przepływach. Dodatkowo landing 320/390/768/1024/1440, klawiatura i fallback bez JavaScript. Instrukcja staged builda znajduje się w README.
