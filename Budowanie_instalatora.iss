; mkŻmij (dawniej mkPyEdek) – skrypt instalatora Inno Setup 6.1+
; Plik zapisany w UTF-8 z BOM – wymagane, aby polskie znaki („Ż”) były poprawnie odczytane.

; Wersja pobierana automatycznie z zasobu wersji pliku .exe (nadanego przez wersja.txt
; podczas budowania PyInstallerem) – nie trzeba jej wpisywać ręcznie.
; MyAppName      – pełna nazwa: kreator instalacji, „Aplikacje i funkcje”, folder w menu Start
; MyShortcutName – krótka nazwa skrótów uruchamiających program (Pulpit, menu Start)
#define MyAppName "mkŻmij"
#define MyShortcutName "Żmij"
#define MyAppExeName "mkZmij.exe"
#define MyAppExe "dist\mkZmij\mkZmij.exe"
#if !FileExists(AddBackslash(SourcePath) + MyAppExe)
  #error Nie znaleziono dist\mkZmij\mkZmij.exe – najpierw zbuduj program (Budowanie_EXE_mkZmij.bat)
#endif
#define MyAppVersion GetVersionNumbersString(AddBackslash(SourcePath) + MyAppExe)
#if MyAppVersion == ""
  #error Plik mkZmij.exe nie zawiera informacji o wersji – sprawdź wersja.txt
#endif

[Setup]
; Unikalny identyfikator aplikacji – NIE ZMIENIAĆ (ten sam co w mkPyEdek: mkŻmij aktualizuje
; dotychczasowe instalacje mkPyEdek zamiast instalować się obok nich)
AppId={{61000D35-DDAF-4F06-8104-0777F0173727}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
VersionInfoVersion={#MyAppVersion}
AppPublisher=Krzysztof Markowski
AppPublisherURL=https://github.com/StaryDooh/mkZmij
AppSupportURL=https://github.com/StaryDooh/mkZmij/issues
AppUpdatesURL=https://github.com/StaryDooh/mkZmij/releases

; Domyślny folder instalacji – tylko dla NOWYCH instalacji.
; Aktualizacja mkPyEdek zostaje w dotychczasowym folderze (Program Files\mkPyEdek)
; (domyślne UsePreviousAppDir=yes).
DefaultDirName={autopf}\Zmij
; Folder w menu Start zawsze „mkŻmij” – także przy aktualizacji (stare foldery usuwa [InstallDelete])
DefaultGroupName={#MyAppName}
UsePreviousGroup=no
AllowNoIcons=yes

; Wyświetlanie licencji podczas instalacji (GNU GPL v3 ze streszczeniem po polsku; UTF-8 z BOM)
LicenseFile=Licencja.txt

; Przy ręcznej kompilacji instalator trafia do folderu ze skryptem.
; Budowanie_EXE_mkZmij.bat zastępuje to przez /O (buduje w C:\Temp\Zmij i kopiuje tutaj).
OutputDir=.
OutputBaseFilename=Setup_Zmij_v{#MyAppVersion}

; Ikona instalatora i deinstalatora (w „Aplikacje i funkcje”)
SetupIconFile=ikona.ico
UninstallDisplayIcon={app}\ikona.ico

; Próbuje zamknąć uruchomiony edytor przed aktualizacją
CloseApplications=yes

; Kompresja i wygląd
Compression=lzma
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "polish"; MessagesFile: "compiler:Languages\Polish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

; --- Sprzątanie po poprzedniej nazwie programu (mkPyEdek) ---
; Przy aktualizacji starej instalacji zostałby stary plik .exe i skróty uruchamiające go
; obok nowego mkZmij.exe. Na nowych komputerach tych plików nie ma – wpisy nic nie robią.
; (config.json NIE jest usuwany: program sam wykrywa i naprawia błędną konfigurację,
;  a ustawienia z %USERPROFILE%\.mkPyEdek przenosi przy pierwszym uruchomieniu.)
[InstallDelete]
Type: files; Name: "{app}\mkPyEdek.exe"
; Stare foldery w menu Start: „mkPyEdek” (wersje 1.x–2.x) i „Żmij” (pierwsze kompilacje 3.0.0.0)
Type: filesandordirs; Name: "{autoprograms}\mkPyEdek"
Type: filesandordirs; Name: "{autoprograms}\Żmij"
Type: files; Name: "{autodesktop}\mkPyEdek.lnk"

[Files]
; 1. Główny plik wykonywalny
Source: "dist\mkZmij\mkZmij.exe"; DestDir: "{app}"; Flags: ignoreversion

; 2. CAŁY KATALOG _internal wraz z podfolderami
Source: "dist\mkZmij\_internal\*"; DestDir: "{app}\_internal"; Flags: ignoreversion recursesubdirs createallsubdirs

; 3. Zasoby dodatkowe (ikona, licencja programu GNU GPL v3, licencje bibliotek)
Source: "ikona.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "Licencja.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "Licencje_zewnetrzne.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
; Skróty w Menu Start
Name: "{group}\{#MyShortcutName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\ikona.ico"
Name: "{group}\Licencja {#MyAppName}"; Filename: "{app}\Licencja.txt"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"

; Skrót na pulpicie
Name: "{autodesktop}\{#MyShortcutName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\ikona.ico"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
