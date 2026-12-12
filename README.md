# mkŻmij 🐍

**mkŻmij** (dawniej **mkPyEdek**) to darmowe narzędzie stworzone przez Krzysztofa Markowskiego, służące jako edytor dla początkujących programistów języka Python. Interfejs jest ograniczony do minimum, tak aby nie oszałamiać ilością narzędzi.

Aktualna wersja: **3.1.0.0** – historia zmian znajduje się w pliku [CHANGELOG.md](CHANGELOG.md).

Program przeznaczony jest dla systemu **Windows**.

---

## 🚀 Jak pobrać i zainstalować?

Aby korzystać z programu, nie musisz pobierać kodu źródłowego. Gotowy instalator znajdziesz w sekcji **Releases**:

1. Przejdź do zakładki [Releases](https://github.com/StaryDooh/mkZmij/releases) (po prawej stronie ekranu).
2. Pobierz najnowszą wersję instalatora: `Setup_Zmij_vX.X.X.X.exe`.
3. Uruchom pobrany plik i postępuj zgodnie z instrukcjami instalacji.

### Aktualizacja z mkPyEdek
mkŻmij to nowa nazwa programu **mkPyEdek** (od wersji 3.0.0.0). Wystarczy uruchomić `Setup_Zmij_vX.X.X.X.exe` na komputerze z zainstalowanym mkPyEdek:
*   program zostanie zaktualizowany w dotychczasowym folderze (`Program Files\mkPyEdek`), a stare skróty „mkPyEdek” zostaną zastąpione nowymi: folder „mkŻmij” w menu Start i ikona „Żmij” na Pulpicie,
*   ustawienia (motyw, lista ostatnich plików, wskazany interpreter) zostaną przeniesione automatycznie przy pierwszym uruchomieniu z folderu `.mkPyEdek` do `.mkZmij`.

Nowe instalacje trafiają do folderu `Program Files\Zmij`.

**Instalacja nienadzorowana** (np. w pracowni): `Setup_Zmij_vX.X.X.X.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART`

### Wymagania
*   **System Windows.**
*   **Zainstalowany Python 3** ([python.org/downloads](https://www.python.org/downloads/)). Edytor uruchamia programy za pomocą interpretera zainstalowanego w systemie.
*   Przy instalacji Pythona warto zaznaczyć opcję **„Add python.exe to PATH”** – wtedy mkŻmij wykryje go automatycznie.
*   Jeśli Python nie zostanie wykryty, program wyświetli okno z możliwością **wskazania pliku `python.exe`** lub przejścia do strony pobierania. Wskazany plik jest sprawdzany, czy rzeczywiście jest działającym interpreterem.

## ✨ Kluczowe funkcje

### Pisanie kodu
*   **Prostota:** intuicyjny interfejs – tylko najpotrzebniejsze polecenia.
*   **Kolorowanie składni** i numeracja linii, także dla f-stringów, dekoratorów i docstringów.
*   **6 motywów kolorystycznych:** Jasny, Ciemny, Kontrastowy, Monokai, Solarized Light, Oceanic.
*   **Podpowiedzi kodu (autouzupełnianie)** oparte na bibliotece Jedi:
    *   pojawiają się po kropce lub po wpisaniu kilku liter; można je też wywołać skrótem `Ctrl+Spacja`,
    *   obejmują biblioteki zainstalowane przez ucznia (np. `pygame`, `numpy`) oraz własne moduły z folderu, w którym leży plik,
    *   lista jest uporządkowana alfabetycznie; nazwy specjalne (`__doc__`, `_prywatne`) pojawiają się dopiero po wpisaniu „_”,
    *   nie wyskakują w komentarzach, napisach ani po kropce w liczbie (np. `3.`),
    *   działają w tle i nie spowalniają pisania.
*   **Automatyczne nawiasy i cudzysłowy:**
    *   po wpisaniu `(`, `[`, `{`, `"` lub `'` edytor dopisuje znak zamykający – ale tylko wtedy, gdy za kursorem nie ma tekstu (poprawianie istniejącego kodu nie tworzy zbędnych znaków),
    *   wpisanie znaku zamykającego, który już stoi za kursorem, po prostu go przeskakuje, a `Backspace` między pustą parą usuwa oba znaki,
    *   trzy cudzysłowy tworzą od razu docstring `"""|"""`,
    *   w komentarzach i napisach apostrofy i nawiasy wpisują się normalnie (`# don't`, `":("`), a w f-stringach `{` dostaje parę `{}`.
*   **Znajdź, Znajdź następny (F3) i Zamień** – działają spójnie, rozróżniając wielkość liter (tak jak Python). F3 informuje o braku wyników i o powrocie do początku pliku, a „Zamień wszystko” nie przesuwa widoku i daje się cofnąć jednym `Ctrl+Z`.

### Uruchamianie programów
*   **Sprawdzanie składni przed uruchomieniem:** jeśli w kodzie jest błąd składni, program go nie uruchomi – zaznaczy błędną linię, poda numer linii i kolumny, a kursor ustawi dokładnie w miejscu błędu.
*   **Uruchamianie w osobnym oknie konsoli (F5):**
    *   programy korzystające z `input()` działają poprawnie,
    *   okno nie zamyka się samo po zakończeniu programu, po błędzie ani po `exit()`,
    *   komunikaty z `sys.exit("…")` są wyświetlane tak jak w zwykłym Pythonie.

### Udostępnianie kodu nauczycielowi
*   **Udostępnij w Classroom** – zapisuje plik, otwiera Google Classroom i folder z zaznaczonym plikiem, gotowym do dołączenia do zadania.
*   **Wyślij kod przez Gmail** – otwiera nową wiadomość z kodem w treści (z wyborem konta Google, co jest ważne na wspólnych komputerach w pracowni). Jeśli kod jest zbyt długi, program poprosi o wysłanie go jako załącznika `.py`, zapisze plik i pokaże go w folderze.
*   **Skopiuj cały kod programu** – jednym kliknięciem do schowka.

### Bezpieczeństwo pracy
*   **Bezpieczny zapis:** plik jest najpierw zapisywany w kopii tymczasowej, a dopiero potem podmieniany. Błąd zapisu (pełny dysk, utrata połączenia z dyskiem sieciowym lub OneDrive) nie niszczy poprzedniej wersji pliku.
*   **Plik zmieniony poza edytorem:** jeśli ten sam plik został w międzyczasie zapisany w innym oknie mkŻmij lub w innym programie, edytor nie nadpisze go po cichu – przed zapisem zapyta, czy nadpisać, zapisać pod inną nazwą, czy anulować, a po powrocie do okna zaproponuje wczytanie aktualnej wersji.
*   **Ochrona przed utratą zmian:** pytanie o zapis niezapisanych zmian oraz automatyczna kopia awaryjna kodu w razie nieoczekiwanego błędu programu.
*   **Kodowanie znaków:** obsługa plików UTF-8, Windows-1250, ISO-8859-2 i UTF-16 (np. z Notatnika) bez utraty polskich znaków; przed zapisem w UTF-8 program pyta o zgodę i poprawia deklarację `# -*- coding: … -*-`.
*   **Końce linii Windows (CRLF)** są zachowywane.
*   **Ochrona plików binarnych:** obrazy, archiwa czy pliki `.exe` nie są otwierane, aby nie uległy uszkodzeniu; przed otwarciem bardzo dużego pliku (> 2 MB) program prosi o potwierdzenie.
*   **Lista ostatnio otwieranych plików** (10 pozycji) – brakujący plik jest zgłaszany komunikatem i usuwany z listy.

## ⌨️ Skróty klawiszowe

| Skrót | Działanie |
|---|---|
| `Ctrl+N` | Nowy plik |
| `Ctrl+O` | Otwórz plik |
| `Ctrl+S` | Zapisz |
| `Ctrl+Shift+S` | Zapisz jako |
| `F5` | Uruchom kod |
| `Ctrl+Z` / `Ctrl+Y` | Cofnij / Ponów |
| `Ctrl+X` / `Ctrl+C` / `Ctrl+V` | Wytnij / Kopiuj / Wklej |
| `Ctrl+A` | Zaznacz wszystko |
| `Ctrl+F` | Znajdź |
| `F3` | Znajdź następny |
| `Ctrl+H` | Zamień |
| `Ctrl+Spacja` | Pokaż podpowiedzi kodu |

## 🛠️ Rozwiązywanie problemów

Ustawienia i pliki pomocnicze programu znajdują się w folderze użytkownika: `C:\Users\<nazwa_użytkownika>\.mkZmij\`

| Plik / folder | Zawartość |
|---|---|
| `config.json` | Ustawienia: motyw, ostatnie pliki, ostatni folder, ręcznie wskazany interpreter Pythona |
| `config.json.bak` | Kopia uszkodzonego pliku ustawień (tworzona automatycznie; ustawienia, które dało się odczytać, zostają odzyskane) |
| `app.log` | Dziennik błędów – przydatny przy zgłaszaniu problemu (starsze wpisy w `app.log.1` i `app.log.2`, łącznie do ok. 3 MB) |
| `recovery\` | Kopie awaryjne kodu zapisane po nieoczekiwanym błędzie programu |

*   **Po naciśnięciu F5 nic się nie dzieje lub konsola miga i znika** – błędna ścieżka do interpretera jest wykrywana i usuwana automatycznie. Jeśli problem nie ustępuje, zamknij program i usuń plik `config.json`; przy następnym uruchomieniu edytor ponownie wykryje Pythona.
*   **Program zgłasza brak Pythona, choć jest zainstalowany** – wybierz „Wskaż plik” i wskaż `python.exe`, zwykle w folderze `C:\Users\<nazwa_użytkownika>\AppData\Local\Programs\Python\Python3xx\`.
*   **Podpowiedzi nie obejmują zainstalowanej biblioteki** – sprawdź, czy biblioteka jest zainstalowana w tym samym Pythonie, którego używa edytor; ewentualny problem zostanie opisany w pliku `app.log`.
*   **Nie można zapisać pliku** – poprzednia wersja pliku na dysku pozostaje bez zmian. Spróbuj ponownie lub użyj „Zapisz jako…”, aby zapisać plik w innym miejscu.
*   **Zgłaszając błąd**, dołącz opis kroków, które do niego prowadzą, oraz – jeśli to możliwe – zawartość pliku `app.log`.

## 📄 Licencja
mkŻmij jest **wolnym oprogramowaniem** na licencji **GNU General Public License v3** (GNU GPL v3).
*   Program można bezpłatnie używać w dowolnym celu, kopiować i przekazywać innym.
*   Kod źródłowy jest dostępny w tym repozytorium.
*   Zmienione wersje można rozpowszechniać tylko na tej samej licencji, z kodem źródłowym i wyraźnym oznaczeniem, że są zmienione; nie mogą używać nazwy „mkŻmij” ani ikony programu.
*   Pełny tekst licencji: [LICENSE](LICENSE); streszczenie po polsku i spis bibliotek: [Licencja.txt](Licencja.txt).

Program korzysta z bibliotek: PyQt6 i QScintilla (Riverbank Computing, GPL v3), Qt 6 (LGPL v3), Jedi i parso (MIT) oraz Pythona (PSF). Ich licencje znajdują się w pliku [Licencje_zewnetrzne.txt](Licencje_zewnetrzne.txt).

## 👤 Autor
**Krzysztof Markowski**
Jeśli masz pytania lub chcesz zgłosić błąd, możesz skontaktować się ze mną poprzez https://github.com/StaryDooh/mkZmij/issues (duży zielony przycisk "New issue" lub "Otwórz zgłoszenie").

---
*Program dostarczany w stanie "takim, w jakim jest" (as is), bez jakiejkolwiek gwarancji – zob. punkty 15 i 16 licencji GNU GPL v3.*

_______________________
Krzysztof Markowski
https://www.youtube.com/@StaryDooh
