# mkŻmij (dawniej mkPyEdek) – problemy do rozwiązania

**Wersja sprawdzana:** 3.0.0.0 (`mkZmij.py`), poprawki do 3.1.0.0 · **Testy na Windows:** 12.12.2026 (wersja 3.1.0.0) · **Docelowy system:** Windows (aplikacja .exe, PyInstaller w trybie katalogu)
**Metoda:** analiza całego kodu oraz testy automatyczne w prawdziwym PyQt6 6.12 / QScintilla 2.14 (tryb offscreen, z wymuszonym rysowaniem okna tam, gdzie wynik zależy od kolorowania składni), uruchamianie programów przez runner F5 i porównanie z `python plik.py` (Python 3.13), `pyflakes` (bez uwag). Każde znalezisko jest potwierdzone testem, chyba że zaznaczono „analiza kodu”.

Legenda: 🔴 błąd realny · 🟠 nieścisłość / błąd brzegowy · 🟡 bezpieczeństwo i odporność · ⚪ porządki w kodzie · 💡 propozycja

---

## Stan poprzedniej listy

Wszystkie problemy z poprzedniej listy (wersja 1.0.8.0) zostały rozwiązane w wersjach 1.0.8.1 – 2.0.8.0. Szczegóły są w `CHANGELOG.md`. W tej rundzie ponownie sprawdzono: kolejność i filtrowanie podpowiedzi, parowanie nawiasów przy polskich znakach, zapis atomowy i komunikat `sys.exit("…")` w runnerze. Wszystkie działają poprawnie.

| Problem z poprzedniej listy | Rozwiązane w |
|---|---|
| Runner F5 połykał komunikat z `sys.exit("…")` | 1.0.8.1 |
| Otwarcie i zapis pliku binarnego niszczył go | 1.0.8.2 |
| Zapis pliku nie był atomowy | 1.0.8.3 |
| Uszkodzony `config.json` kasował ustawienia | 2.0.1.0 |
| Kolejność listy podpowiedzi (stałe i `_nazwy` na górze) | 2.0.2.0 |
| Parowanie nawiasów przed istniejącym tekstem | 2.0.3.0 |
| `shutil.which` sprawdzał bieżący katalog | 2.0.4.0 |
| Dziennik rósł bez końca | 2.0.5.0 |
| Adres `AccountChooser` w jednej stałej, wybór konta w Classroom | 2.0.6.0 |
| Błędy przed utworzeniem okna były niewidoczne | 2.0.7.0 |
| Dwa okna nadpisywały sobie `config.json` | 2.0.8.0 |

---

## 🔴 Błędy realne

### ~~1. Ten sam plik w dwóch oknach – zapis jednego okna po cichu kasuje pracę drugiego~~

> Rozwiązane w 3.1.0.0: stan pliku (czas modyfikacji w ns + rozmiar) zapamiętywany przy otwarciu i zapisie. Przed zapisem (Ctrl+S, F5, zamykanie okna) przy zmianie na dysku pytanie „Nadpisz / Zapisz jako… / Anuluj”; po powrocie do okna propozycja wczytania aktualnej wersji (raz dla danej zmiany, przy niezapisanych zmianach domyślnie „Nie”). Plik usunięty z dysku jest zapisywany bez pytania. Test: 17/17 scenariuszy (dwa okna, inny program, F5, zamykanie, „Zapisz jako” anulowane, nowy plik zapisany na istniejący, plik usunięty, ścieżka przez aktywację okna).

Program pozwala otworzyć kilka okien, np. po ponownym dwukliku pliku w Eksploratorze. Edytor nie sprawdza, czy plik zmienił się na dysku od chwili otwarcia.

| Krok | Treść pliku na dysku |
|---|---|
| Okna A i B otwierają `zad.py` (`print(1)`) | `print(1)` |
| A dopisuje linię i zapisuje | `print(1)` + linia z A |
| B dopisuje linię i zapisuje – **bez żadnego ostrzeżenia** | `print(1)` + linia z B (praca z A przepadła) |

Ten sam scenariusz dotyczy pliku zmienionego w innym programie (Notatnik, IDLE) lub przez synchronizację Dysku Google albo OneDrive.

Poprawka: zapamiętać czas modyfikacji i rozmiar pliku przy otwarciu i po każdym zapisie (`os.stat`). Przed zapisem porównać te dane z dyskiem i przy różnicy zapytać: „Plik został zmieniony poza edytorem. Nadpisać? / Zapisz jako… / Anuluj”. Opcjonalnie: to samo sprawdzenie przy powrocie do okna (`changeEvent` już istnieje) i propozycja ponownego wczytania pliku.

### 2. Tab w pliku wciętym tabulatorami → `IndentationError` przy kodzie, który wygląda poprawnie

Edytor zawsze wstawia 4 spacje (`setIndentationsUseTabs(False)`), a tabulator wyświetla jako 4 kolumny. Wiele plików od nauczyciela lub z Internetu (np. z Notepad++, gdzie tabulatory są domyślne) jest wciętych tabulatorami. Uczeń dopisuje linię w takim bloku i oba wcięcia **wyglądają identycznie**, ale Python liczy tabulator jako 8 kolumn:

```
if x:
→   y = 1        ← tabulator (z pliku)
    z = 2        ← 4 spacje (z klawisza Tab w edytorze)
```

Wynik: `IndentationError: unindent does not match any outer indentation level`. Uczeń nie ma szans zobaczyć przyczyny.

Poprawka: przy otwieraniu pliku wykryć styl wcięć. Jeśli wcięte linie zaczynają się od `\t`, ustawić `setIndentationsUseTabs(True)`, a przy nowym pliku wrócić do spacji. Warto też włączyć `setIndentationGuides(True)`. Zaawansowana opcja: przy otwarciu pliku z mieszanymi wcięciami zaproponować zamianę tabulatorów na 4 spacje.

---

## 🟠 Nieścisłości i błędy brzegowe

### 3. Komunikat błędu po F5 zawiera 5 linii „z wnętrza” edytora i nie ma kolorów

Runner łapie wyjątek i wypisuje go przez `traceback.print_exc()`. Do śladu trafia ramka runnera i trzy ramki `runpy`, których przy `python plik.py` nie ma:

```
Traceback (most recent call last):
  File "<string>", line 5, in <module>                ← runner
    runpy.run_path(path, run_name='__main__')
    ~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "<frozen runpy>", line 294, in run_path        ← wnętrze runpy
  File "<frozen runpy>", line 98, in _run_module_code
  File "<frozen runpy>", line 88, in _run_code
  File "C:\...\prog.py", line 4, in <module>          ← dopiero tu kod ucznia
```

Dla początkującego to szum, który odciąga uwagę od jego własnego błędu. Ustawione `PYTHON_COLORS=1` nic nie daje: `traceback.print_exc()` nie koloruje, kolory daje tylko domyślny `sys.excepthook` (Python 3.13+).

Poprawka w tekście runnera (`_launch_process`). Obcina ramki do pierwszej z pliku ucznia i wypisuje błąd tak jak Python:

```python
"except BaseException as e:\n"
"    tb = e.__traceback__\n"
"    target = os.path.normcase(os.path.abspath(path))\n"
"    while tb is not None and os.path.normcase(os.path.abspath(tb.tb_frame.f_code.co_filename)) != target:\n"
"        tb = tb.tb_next\n"
"    if tb is not None:\n"
"        e.__traceback__ = tb\n"
"    sys.excepthook(type(e), e, e.__traceback__)\n"
```

Przetestowane: dzielenie przez zero, `IndexError` w module ucznia, `SyntaxError` w importowanym module, `EOFError` z `input()`, `KeyboardInterrupt`. W każdym przypadku wynik jest identyczny jak przy `python plik.py`, a przy `PYTHON_COLORS=1` pojawiają się kolory. `traceback` nie będzie już potrzebny w imporcie runnera.

### 4. Sprawdzanie składni wersją Pythona wbudowaną w .exe może zablokować poprawny kod

`run_code` sprawdza składnię wbudowanym `compile()`, czyli Pythonem, którym zbudowano `mkZmij.exe`, a nie interpreterem ucznia. Jeśli uczeń ma nowszego Pythona niż ten użyty przy budowaniu, poprawny dla niego kod jest odrzucany i **nie da się go uruchomić**. Test (Python 3.13 jako wbudowany, kod dla 3.14):

| Kod (poprawny w Pythonie 3.14) | Wynik w edytorze |
|---|---|
| `except ValueError, TypeError:` | „multiple exception types must be parenthesized” |
| `print(t"{x}")` (t-string) | „invalid syntax” |

Na razie to rzadkie, ale ryzyko rośnie z każdym nowym wydaniem Pythona, a uczniowie instalują zwykle najnowszą wersję.

Poprawka (do wyboru):
- a) sprawdzać składnię interpreterem ucznia: `[python_cmd, "-c", "import sys; compile(open(sys.argv[1], encoding='utf-8').read(), sys.argv[1], 'exec')", plik]` po zapisie, z odczytem linii i kolumny z wyjścia; to dodatkowe ~50–100 ms;
- b) przy błędzie składni pokazać obok przycisk „Uruchom mimo to”. Wtedy błąd zgłosi interpreter ucznia.

### 5. „Zamień” (jedno wystąpienie) po „Znajdź” zamienia następne trafienie, a nie zaznaczone

Uczeń szuka `a` (zaznaczone pierwsze wystąpienie), wybiera „Zamień” → „Nie” (tylko jedno). Wyszukiwanie zaczyna się od kursora, czyli od **końca zaznaczenia**, więc zamieniane jest drugie wystąpienie:

```
a = 1        a = 1          ← zaznaczone, ale niezmienione
a = 2   →    b = 2          ← zamienione
a = 3        a = 3
```

Poprawka w `replace_text`: jeśli zaznaczony tekst jest równy szukanemu, zamienić zaznaczenie, a w przeciwnym razie wyszukać. Przydałoby się też zaznaczenie kolejnego trafienia po zamianie, żeby kolejne Ctrl+H, a potem F3 dawały naturalny ciąg „zamień – następny”.

### 6. Interpretera nie da się zmienić po pierwszym ustawieniu, a okno wyboru dopuszcza `pythonw.exe` *(analiza kodu)*

- Okno „Brak interpretera Python” pojawia się tylko wtedy, gdy żaden Python nie został znaleziony. Jeśli autodetekcja wybierze nie ten interpreter (np. stary Python 3.8 w `PATH`, a uczeń instaluje biblioteki do 3.12), nie ma polecenia, żeby to zmienić. Program nie pokazuje też nigdzie, którego Pythona używa. Jedyne wyjście to ręczna edycja `config.json`.
- Filtr `python*.exe py.exe` w oknie „Wskaż plik” pokazuje także `pythonw.exe`. `pythonw.exe --version` przechodzi walidację, ale program ucznia uruchomiony przez `pythonw.exe` nie ma konsoli: `print()` nic nie pokazuje, a `input()` kończy się błędem, którego nie widać.

Poprawka: w menu „Uruchom” dodać pozycję „Wybierz interpreter Pythona…” (to samo okno co teraz) i pokazać wersję na pasku stanu, np. „Python 3.12.4”. `pythonw.exe` zamieniać na `python.exe` z tego samego folderu albo go odrzucać.

### 7. Migracja ustawień z mkPyEdek powtarza się po każdym usunięciu `config.json`

`_migrate_old_settings` kopiuje `%USERPROFILE%\.mkPyEdek\config.json` przy każdym starcie, gdy w `.mkZmij` nie ma konfiguracji. Typowa metoda „resetu” ustawień, czyli usunięcie `.mkZmij\config.json`, nie działa: test potwierdził, że stara konfiguracja wraca przy następnym uruchomieniu, razem z ewentualnym błędnym wpisem.

Poprawka: po migracji (udanej lub nie) zapisać znacznik, np. plik `.mkZmij\migrated` albo klucz `"migrated_from": "mkPyEdek"` w konfiguracji, i nie migrować ponownie. Inna możliwość: migrować tylko wtedy, gdy folder `.mkZmij` został właśnie utworzony.

### 8. Numery linii ucinane po powiększeniu (Ctrl+kółko myszy, Ctrl++)

Szerokość marginesu jest liczona raz (`setMarginWidth(0, "00000")`) dla czcionki 12 pt. Po powiększeniu, np. przy pokazywaniu kodu na projektorze, numery się nie mieszczą. Test: 8 kroków powiększenia, margines 37 px, a potrzeba 58 px.

Poprawka: przeliczać szerokość po zmianie powiększenia. QScintilla wysyła wtedy powiadomienie `SCN_ZOOM`, więc wystarczy podłączyć sygnał `SCN_ZOOM` i wywołać ponownie `setMarginWidth(0, "00000")`.

---

## 🟡 Bezpieczeństwo i odporność

Brak nowych problemów. Pozostaje jedna świadoma decyzja autora: krótki kod wysyłany przez Gmail trafia w treści adresu URL, a więc do historii przeglądarki.

---

## ⚪ Nadmiarowy kod i porządki

Pozostałe z poprzedniej listy (nadal aktualne):

- **Kod dla macOS i Linuksa jest martwy**: gałęzie `Darwin`/`else` w `_launch_process` (~30 linii, w tym ponowny `import tempfile, stat` wewnątrz funkcji), w `_reveal_in_file_manager` (także jej opis), w `_detect_python` i w filtrze „Wskaż plik”. Po usunięciu niepotrzebny będzie import `shlex` i większość wywołań `platform.system()`.
- **Motywy zdefiniowane w dwóch miejscach**: `apply_theme` i `apply_ui_theme`, plus lista `is_dark` wpisana na sztywno. Jeden słownik `THEMES` z kompletem kolorów usunie duplikację.
- **Motyw nakładany dwa razy przy starcie** (`PythonEditor.__init__` → „Jasny”, potem `change_theme`). `change_theme` przy każdym starcie zapisuje też `config.json`.
- **Nadmiarowe zapisy**: każdy zapis pliku zapisuje też `config.json` (`add_to_recent`). F5 na nowym pliku zapisuje plik i konfigurację dwukrotnie (`save_as_file` + `save_file`).
- `lexer.setDefaultFont(font)` jest zbędne (baza `lexer.setFont(font)` dla wszystkich stylów).
- `getattr(self, '_original_encoding', 'utf-8')` w `save_file`: atrybut jest zawsze ustawiany w `__init__`.
- Zbędne nawiasy: `key_text == '.' or (key_text.isalnum() or key_text == '_')`.
- Lepiej przekazywać `line` i `index` w sygnale `result_ready` niż odczytywać wątek przez `self.sender()`.
- `except Exception` w `resource_path` lepiej zawęzić do `AttributeError`.
- `_context_at_cursor` na końcu pliku buduje cały tekst (`self.text()[-1:]`); wystarczy `SendScintilla(SCI_GETCHARAT, pos - 1)`.
- **Lista ostatnich plików** pokazuje tylko nazwę. Dwa pliki `main.py` z różnych folderów są nie do odróżnienia, więc warto dodać podpowiedź z pełną ścieżką (`action.setToolTip(path)` + `recent_menu.setToolTipsVisible(True)`).
- Domyślny folder `~/Documents` może nie istnieć przy przekierowaniu do OneDrive (`OneDrive\Dokumenty`). Lepiej użyć `QStandardPaths.writableLocation(QStandardPaths.StandardLocation.DocumentsLocation)`.

Nowe:

- **Akcje listy ostatnich plików nie są usuwane.** `update_recent_menu` tworzy nowe obiekty `QAction` z rodzicem `self`, a `recent_menu.clear()` usuwa je tylko z menu, nie z pamięci. Test: po 200 zapisach okno ma 241 akcji zamiast 41, a przy pełnej liście 10 plików przybywa 10 akcji na każdy zapis. Skutek przy jednej lekcji jest pomijalny, ale poprawka jest prosta: tworzyć akcje z rodzicem `self.recent_menu`, wtedy `clear()` je usuwa.
- `import time` jest teraz używany (`atomic_write_text`), więc punkt o nieużywanym imporcie z poprzedniej listy jest nieaktualny.

Wrapper `select_all` **nie jest** nadmiarowy i powinien zostać. Sygnał `triggered` przekazuje `checked=False`, więc bezpośrednie podpięcie `editor.selectAll` odznaczałoby tekst zamiast go zaznaczać.

---

## 💡 Propozycje dla ucznia (nie są błędami)

- **Backspace we wcięciu usuwa jedną spację**, a nie cały poziom: z 8 spacji robi się 7 i wcięcie się rozjeżdża. `setBackspaceUnindents(True)` cofa o cały poziom (8 → 4). Przetestowane.
- **Podświetlanie pary nawiasów**: obecnie wyłączone (`NoBraceMatch`). `setBraceMatching(QsciScintilla.BraceMatch.SloppyBraceMatch)` pokazuje, który nawias zamyka który, co bardzo pomaga przy błędach „'(' was never closed”.
- **Ostrzeżenie przy zapisie pliku o nazwie modułu standardowego** (`random.py`, `turtle.py`, `math.py`…) z pomocą `sys.stdlib_module_names`. To częsty błąd w szkole: `import random` importuje wtedy plik ucznia. Python 3.13+ podpowiada to w komunikacie błędu, starsze wersje nie.
- Automatyczne wcięcie po dwukropku **działa**: QScintilla robi je sama, gdy linia jest już pokolorowana. W testach bez rysowania okna wyglądało na wyłączone, więc nie ma potrzeby go dopisywać.

---

## Sprawy projektu (poza kodem)

- ~~**Licencja niezgodna z PyQt6/QScintilla (GPL v3)**~~ – **rozwiązane w 3.0.0.0:** program na licencji GNU GPL v3 (`LICENSE`, `Licencja.txt` ze streszczeniem po polsku i dodatkowymi warunkami z punktu 7: oznaczanie zmienionych wersji, brak praw do nazwy i ikony), licencje bibliotek w `Licencje_zewnetrzne.txt`, nagłówek licencji w `mkZmij.py`. Repozytorium `mkZmij` będzie publiczne – kod źródłowy jest dostępny, jak wymaga GPL.
- [ ] Po upublicznieniu repozytorium: sprawdzić, czy GitHub rozpoznał licencję (etykieta „GPL-3.0” na stronie repozytorium) i czy w wydaniu (Release) jest instalator.

---

## Do sprawdzenia na Windows (nie dało się przetestować w tym środowisku)

- [ ] **Explorer `/select` ze spacjami w ścieżce** (Classroom, Gmail z załącznikiem); sprawdzona tylko postać linii poleceń.
- [ ] **Runner F5 z prawdziwym `msvcrt`**: program `import sys; sys.stdin.close(); 1/0` oraz program kończący się `exit()`. Okno powinno czekać na klawisz.
- [ ] **Podpowiedzi z bibliotek ucznia w zbudowanym .exe**: `import pygame` → `pygame.`. Sprawdzić istnienie `dist\mkZmij\_internal\jedi\inference\compiled\subprocess\__main__.py`.
- [ ] **Środowisko Jedi z launcherem `py.exe`**: autodetekcja w Windows wybiera najpierw `py`, a działanie Jedi z launcherem nie było testowane.
- [ ] **`pythonw.exe` wskazany w oknie „Wskaż plik”**: potwierdzić opis z punktu 6.

## Potwierdzone na Windows (12.12.2026, wersja 3.1.0.0)

- [x] **Budowanie skryptem `Budowanie_EXE_mkZmij.bat`**: instalator powstaje w `C:\Temp\Zmij`, jest kopiowany do folderu projektu, a `C:\Temp\Zmij` jest usuwany.
- [x] **Aktualizacja instalacji mkPyEdek** instalatorem `Setup_Zmij_v3.1.0.0.exe`:
  - program zostaje w `Program Files\mkPyEdek`, `mkPyEdek.exe` jest usunięty;
  - w menu Start jest folder „mkŻmij” ze skrótem „Żmij”, a stare foldery „mkPyEdek” i „Żmij” zniknęły;
  - na Pulpicie jest skrót „Żmij”;
  - ustawienia zostały przeniesione do `%USERPROFILE%\.mkZmij`.
- [x] **Nowa instalacja** na czystym komputerze trafia do `Program Files\Zmij`. „mkŻmij” w tytule okna, kreatorze instalacji i „Aplikacjach i funkcjach” oraz polskie znaki w licencji wyświetlają się poprawnie.
- [x] **Licencja w instalatorze**: strona licencji pokazuje streszczenie po polsku i tekst GPL; w folderze programu są `Licencja.txt` i `Licencje_zewnetrzne.txt`.
- [x] **Plik zmieniony poza oknem (3.1.0.0)**: dwa okna z tym samym plikiem, zapis w jednym → przejście do drugiego pokazuje propozycję wczytania; zapis w drugim pyta „Nadpisz / Zapisz jako… / Anuluj”. To samo po zmianie pliku w Notatniku oraz na Dysku Google.
- [x] **Nowa ikona**: wygląd w menu Start, na pasku zadań i na Pulpicie przy skalowaniu 100% i 150%.
