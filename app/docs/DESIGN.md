# Smallbloom / notatki projektowe

Cel: ktoś zagląda na kilka sekund i jedną ręką odnotowuje drobną czynność. Właściwą akcją jest zaznaczenie kółka, nie przechodzenie przez rozbudowany ekran szczegółów. Otwieranie edycji przypisano nazwie i ikonie. Profil pozwala dotrzeć także do nawyków, które dziś nie wypadają.

## Materiał i zakres

Punktem odniesienia był [rozdział Smallbloom w filmie Codesistency](https://www.youtube.com/watch?v=XXIlx_ei9ME&t=312s), opis zawartości 05:12–07:02 i [prompty 4–7](https://dub.sh/6-3-astra-prompts). Własna implementacja na podstawie analizy materiałów, nie kod autora. Nie odtwarza piksel w piksel ujęć ani dokładnego timingu. Żaden kadr filmu nie wchodzi w skład aplikacji. Oddzielna strona promocyjna z późniejszego rozdziału nie jest jej ekranem.

## Cztery zasady zastosowane lokalnie

1. [impeccable](https://github.com/pbakaus/impeccable/blob/main/.agents/skills/impeccable/SKILL.md) · Apache-2.0. Hierarchia Today: dzień, postęp, lista. Brak sztucznych serii startowych. Widok powrotu nie tworzy drugiego profilu.
2. [ui-ux-pro-max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/blob/main/.claude/skills/ui-ux-pro-max/SKILL.md) · MIT. Wspólne tokeny w lib/ui.dart. Wanilia #FFFCF6, brązowy tusz #2B2321, róż #D85A78, ciemna jagoda #91334D do tekstu. Jedna rodzina fontów, jeden zestaw ikon, powtarzalne odstępy; stany odróżnia nie tylko kolor.
3. [no-ai-design-slop](https://github.com/MengTo/Skills/blob/main/agent-skills/ui/no-ai-design-slop/SKILL.md) · MIT. Porównanie zrzutów zamiast oceniania wyłącznie kodu. Usunięto samotną ósmą ikonę w edytorze i ograniczono zajmowanie ekranu przez formularz przy rozwijaniu kalendarza.
4. [animate-expo](https://github.com/emilkowalski/skills/blob/main/skills/animate-expo/SKILL.md) · MIT. Przełożenie zasad na Flutter, bez importowania pakietów Expo. Arkusz można przeciągnąć w dół; miesiąc pojawia się w miejscu daty. Wskaźnik i zaznaczenia reagują na zmianę danych. Krótka haptyka po zmianie, bez wibracji w pętli. Maskotka na osobnej warstwie zatrzymuje zegar w tle oraz przy redukcji ruchu.

Nie instalowano cudzych skilli ani ich skryptów. Nazwy i źródła zgodne z analizą materiału; dokładna rewizja z nagrania nie jest znana.

## Zasoby

- Własna postać Smallbloom: lib/mascot.dart. Warstwy CustomPainter rysują bryłę, nauszniki, oczy, rumieniec, dłonie i laptop. Niezależne gesty: ruch dłoni, krótkie mrugnięcia, pauza w pisaniu i spojrzenie w stronę widza. Ikony launcherów z tego samego rysunku. Żadnego wideo, zdjęć stockowych ani kosztów API.
- [Plus Jakarta Sans Variable](https://github.com/google/fonts/tree/main/ofl/plusjakartasans) · SIL OFL 1.1, lokalny font i licencja w assets/fonts. Material Icons z Flutter SDK · Apache-2.0, licencja obok fontu.
- Wspólny Dart z pakietami material_ui oraz shared_preferences. Zależności i wersje w pubspec.lock, licencje pakietów są zbierane przez narzędzia Fluttera przy buildzie.
