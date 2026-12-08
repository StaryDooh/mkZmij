@echo off
setlocal
:: Praca zawsze w folderze, w ktorym lezy ten skrypt (dziala tez po dwukliku z innego miejsca)
cd /d "%~dp0"

echo ==========================================
echo Budowanie Zmij - mkZmij.exe + instalator
echo ==========================================

:: ------------------------------------------------------------------
:: 1. Czyszczenie starych kompilacji
:: ------------------------------------------------------------------
if exist build rd /s /q build
if exist dist rd /s /q dist
:: Plik .spec ze starej nazwy (mkPyEdek) zawieral sztywne sciezki do jedi/parso - nie jest juz uzywany
if exist mkPyEdek.spec del /q mkPyEdek.spec
if exist Setup_Zmij_v*.exe del /q Setup_Zmij_v*.exe

echo.
echo [1/4] Stare pliki usuniete.

:: ------------------------------------------------------------------
:: 2. Lokalizacja zrodel jedi i parso (od wersji 1.0.7.6)
:: Autouzupelnianie uruchamia w Pythonie ucznia proces pomocniczy Jedi, ktory potrzebuje
:: plikow zrodlowych .py pakietow jedi i parso. PyInstaller domyslnie pakuje je w postaci
:: skompilowanej, dlatego dolaczamy oba katalogi jako dane (--add-data).
:: ------------------------------------------------------------------
echo [2/4] Szukam pakietow jedi i parso...
set "JEDI_DIR="
set "PARSO_DIR="
for /f "delims=" %%i in ('python -c "import jedi, os; print(os.path.dirname(jedi.__file__))"') do set "JEDI_DIR=%%i"
for /f "delims=" %%i in ('python -c "import parso, os; print(os.path.dirname(parso.__file__))"') do set "PARSO_DIR=%%i"

if not defined JEDI_DIR goto brak_pakietow
if not defined PARSO_DIR goto brak_pakietow
if not exist "%JEDI_DIR%\inference\compiled\subprocess\__main__.py" goto brak_pakietow
echo       jedi:  %JEDI_DIR%
echo       parso: %PARSO_DIR%

:: ------------------------------------------------------------------
:: 3. Kompilacja programu do katalogu dist\mkZmij (--onedir)
:: ------------------------------------------------------------------
echo [3/4] Buduje mkZmij.exe (PyInstaller)...
python -m PyInstaller ^
	--noconfirm ^
	--onedir ^
	--noconsole ^
	--distpath "dist" ^
	--icon="ikona.ico" ^
	--version-file="wersja.txt" ^
	--add-data "ikona.ico;." ^
	--add-data "%JEDI_DIR%;jedi" ^
	--add-data "%PARSO_DIR%;parso" ^
	mkZmij.py
if errorlevel 1 goto blad_pyinstaller
if not exist "dist\mkZmij\mkZmij.exe" goto blad_pyinstaller
echo       Gotowe: dist\mkZmij\mkZmij.exe

:: ------------------------------------------------------------------
:: 4. Budowanie instalatora (Inno Setup 6 lub 7)
:: Instalator powstaje najpierw w lokalnym katalogu tymczasowym %TEMP_OUT%, a dopiero
:: potem jest kopiowany do katalogu skryptu. Zapis gotowego instalatora bezposrednio
:: na Dysku Google konczyl sie bledem: antywirus (Arcabit) usuwal swiezy plik z pamieci
:: podrecznej Dysku w trakcie kompilacji i Inno Setup zglaszal "Nie mozna odnalezc
:: okreslonego pliku".
:: ------------------------------------------------------------------
echo [4/4] Buduje instalator Setup_Zmij_vX.X.X.X.exe (Inno Setup)...
set "ISCC="
for /f "delims=" %%i in ('where ISCC.exe 2^>nul') do if not defined ISCC set "ISCC=%%i"
if not defined ISCC if exist "%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles%\Inno Setup 7\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 7\ISCC.exe"
if not defined ISCC if exist "%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not defined ISCC goto brak_inno

set "TEMP_OUT=C:\Temp\Zmij"
if exist "%TEMP_OUT%" rd /s /q "%TEMP_OUT%"
mkdir "%TEMP_OUT%"
if not exist "%TEMP_OUT%\" goto blad_temp

:: /O - katalog wyjsciowy (zastepuje OutputDir z pliku .iss)
"%ISCC%" /O"%TEMP_OUT%" "Budowanie_instalatora.iss"
if errorlevel 1 goto blad_inno
set "SETUP_EXE="
for %%f in ("%TEMP_OUT%\Setup_Zmij_v*.exe") do set "SETUP_EXE=%%~nxf"
if not defined SETUP_EXE goto blad_inno

:: Kopiowanie instalatora do katalogu skryptu
echo       Kopiuje %SETUP_EXE% do %CD% ...
copy /y "%TEMP_OUT%\%SETUP_EXE%" "%CD%\" >nul
if errorlevel 1 goto blad_kopii
:: Chwila na reakcje antywirusa / Dysku Google - sprawdzamy, czy kopia nadal istnieje
timeout /t 3 /nobreak >nul
if not exist "%CD%\%SETUP_EXE%" goto blad_kopii

:: Sprzatanie katalogu tymczasowego
rd /s /q "%TEMP_OUT%"

echo.
echo ==========================================
echo SUKCES:
echo   program:    dist\mkZmij\mkZmij.exe
echo   instalator: %CD%\%SETUP_EXE%
echo ==========================================
goto koniec

:brak_pakietow
echo.
echo ##########################################
echo BLAD: Nie znaleziono pakietow jedi/parso.
echo Zainstaluj je poleceniem: python -m pip install jedi
echo ##########################################
goto koniec

:blad_pyinstaller
echo.
echo ##########################################
echo BLAD: PyInstaller nie zbudowal mkZmij.exe.
echo Instalator NIE zostal zbudowany.
echo ##########################################
goto koniec

:brak_inno
echo.
echo ##########################################
echo BLAD: Nie znaleziono kompilatora Inno Setup (ISCC.exe).
echo Program zbudowano w dist\mkZmij, ale instalatora nie.
echo Zainstaluj Inno Setup: https://jrsoftware.org/isdl.php
echo ##########################################
goto koniec

:blad_temp
echo.
echo ##########################################
echo BLAD: Nie udalo sie utworzyc katalogu %TEMP_OUT%.
echo ##########################################
goto koniec

:blad_kopii
echo.
echo ##########################################
echo BLAD: Nie udalo sie skopiowac instalatora do %CD%
echo (prawdopodobnie usunal go antywirus lub Dysk Google).
echo Gotowy instalator zostal w: %TEMP_OUT%\%SETUP_EXE%
echo ##########################################
goto koniec

:blad_inno
echo.
echo ##########################################
echo BLAD: Inno Setup nie zbudowal instalatora.
echo Sprawdz komunikaty powyzej.
echo ##########################################

:koniec
endlocal
pause