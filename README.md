# Laz-D-Fend

Lazarus/FPC reimplementacija interfejsa programa **D-Fend Reloaded**
(original: Delphi/VCL projekat u `../D-Fend`).

Cilj ove faze: **funkcionalno isti izgled formi** kao original.
Ažuriranje (update) i funkcionalnost dolaze kasnije, na naš način —
zato se originalni Windows/Delphi kod ne portuje 1:1, nego se pravi
čist Lazarus projekat koji radi i na Linuxu i na Windowsu.

## Build i pokretanje

Build mode-ovi: `Default` = Linux (`bin/Linux/LazDFend`), `Win64`
(`bin/Win64/LazDFend.exe`) — oba su release (optimizacija 2, bez
debug info, strip; ~3 MB umjesto ~28 MB debug builda). Međufajlovi
(`.o`, `.ppu`, `.lfm`) idu u `build/Linux` i `build/Win64`, pa `bin/`
sadrži samo finalne programe.

```
lazbuild LazDFend.lpi                       # Linux -> bin/Linux/LazDFend
./bin/Linux/LazDFend
```

Ili otvoriti `LazDFend.lpi` u Lazarus IDE-u (testirano: Lazarus 4.8, FPC 3.2.2).

### Windows build (cross iz Linuxa)

Potrebni: `gcc-mingw-w64-x86-64` i FPC win64 units
(`fp-units-win-rtl`, `fp-units-win-base/fcl/db/math/misc/gfx/net` —
pažnja: na Debianu se `fp-units-win-rtl` sukobljava sa meta
paketom `fpc` koji vuče upstream `fpc-laz`; taj sukob se ovdje
riješio uklanjanjem Debian `fp-*` paketa i vraćanjem službenih
4.8 `.deb` paketa sa SourceForge-a).

LCL win64 units ne mogu da se pišu u sistemski `/usr/share/lazarus`
(root), pa se ovdje koristi lokalna kopija Lazarus stabla:

```
cp -a /usr/share/lazarus/4.8.0/. /tmp/opencode/lazwin/lazarus/
lazbuild --lazarusdir=/tmp/opencode/lazwin/lazarus \
  --pcp=/tmp/opencode/lazwin/config --scp=/tmp/opencode/lazwin/empty-scp \
  --bm=Win64 LazDFend.lpi    # -> bin/Win64/LazDFend.exe
```

Na Windows računaru je dovoljno otvoriti projekat u Lazarusu,
izabrati Win64 build mode i Build.

Portable pakovanje: `dist/Win64/Laz-D-Fend-Win64-Portable.zip`
sadrži `LazDFend.exe` + Windows DOSBox Staging u `DOSBoxStaging/`
(isti folder uz exe, traži se automatski). Windows runtime je u
`dist/Win64/DOSBoxStaging/` (gitignore). Provjereno pod Wine-om
(aplikacija se otvara i pokreće bundlovani Staging sa generisanim
conf-om; snimak `screenshots/windows-wine.png`).

Za pregled/globalno testiranje pojedinačnih formi korisno je:

```
./bin/Linux/LazDFend --test-form=editor    # otvara editor profila na startu
./bin/Linux/LazDFend --test-form=setup     # otvara Program options
./bin/Linux/LazDFend --test-form=wizard    # otvara wizard za dodavanje igre
./bin/Linux/LazDFend --test-form=setup-page:Security   # otvara datu stranicu podesavanja
```

Snimci ekrana su u folderu `screenshots/`.

## Šta je urađeno (UI faza)

| Forma | Original | Napomena |
|---|---|---|
| `MainFormUnit` | `MainUnit` | Toolbar (Run/Add/Edit/Delete/Setup/Help) + Search, stablo grupa lijevo, lista igara desno, dole tabovi Screenshots/Sounds/Videos/Notes/Data files, status bar |
| `ProfileEditorFormUnit` | `ModernProfileEditorForm` | Tabovi Game info / Program / DOSBox / Sound / Mounting-Autoexec, polja se čuvaju u profil |
| `SetupFormUnit` | `SetupForm` | Stablo kategorija lijevo kao u originalu, stranica podešavanja desno (`SetupPagesUnit`); General/Directories/Security/DOSBox/ScummVM + Menu bar/Toolbar/Games list funkcionalne, ostalo placeholderi |
| `WizardFormUnit` | `WizardForm` | 3 koraka: program/setup fajl (auto-detekcija setupa) → podaci o igri → pregled; profil se snima kao `.prof` sa mountom C: foldera igre, relativne putanje kao u originalu |
| `GameProfileUnit` | `GameDBUnit` (model) | Minimalan model profila + demo podaci za UI |

Radi: pretraga po imenu, filter po stablu (All/Favorites/žanr), Add/Edit/Delete/Copy
profil, favorite, Notes memo, View meni (pokazivanje/skrivanje
toolbar-a, stabla, search-a, donjeg panela; Report/Icons prikaz liste).

### Profili (`.prof`) i uvoz biblioteke

- Format je **kompatibilan sa originalnim D-Fend Reloaded-om** (INI, sekcije
  `[Extra]`/`[ExtraInfo]`/`[sdl]`…; višelinijski Notes/autoexec kodirani kao
  `[13][10]`; mount linije `path;TYPE;Letter;…`). Nepoznati ključevi iz
  originalnih profila se čuvaju i zapisuju nazad (round-trip provjeren:
  svih 254 ključa Prince of Persia profila identično poslije save-a).
- Na startu se profili traže redom: `<folder programa>/Confs/*.prof`, pa
  `~/DOS/Confs/*.prof` (postojeća D-Fend biblioteka), pa demo profili.
- **File → Import profiles from folder...** uvozi `.prof` iz proizvoljnog
  foldera (preskače već učitane). Igre se pokreću iz foldera na koji profili
  relativno pokazuju (npr. `~/DOS/VirtualHD/...`).
- Add/Edit/Copy/Favorite/Notes se snimaju u `.prof` (novi profili u
  `Confs/` pored programa, odnosno u folder odakle je biblioteka učitana).
  Delete za sada samo uklanja iz liste — fajl na disku se čuva.
- **Mount editor** (tab Mounting/Autoexec u editoru profila): Add/Edit/Delete/
  Delete all nad mount linijama; dialog po tipu (Harddisk, Floppy drive,
  CDROM drive, Floppy/CD/HD image) sa slovom pogona (upozorenje za zauzeto
  slovo), I/O control i labelom za CD-ROM, freesize za harddisk i geometrijom
  za HD image — isti format koji generiše DOSBox conf.
- ANSI (CP1252) znakovi iz starih profila se konvertuju u UTF-8 za prikaz.

Pokretanje igre iz biblioteke je provjereno end-to-end (Prince of Persia,
`~/DOS/VirtualHD/prince/PRINCE.EXE`, bundlovani DOSBox Staging):
`screenshots/prince-of-persia.jpg`.

## Bundlovani DOSBox Staging (default emulator)

Kao i originalni D-Fend, emulator se drži u folderu programa:

- `DOSBoxStaging/dosbox` — **DOSBox Staging 0.83.1** (Linux x86_64, GPL-2.0+)
- Izvor: https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1
- SHA-256 tarballa: `3c7c925e28a5c88ae9f9f1a315ad07d91176b135fbe5f6f240eeee148ed176b0`
- Licenca i resursi su uz emulator (`DOSBoxStaging/LICENSE`, `resources/`…)
- Za Windows se u isti folder ubacuje portable build (`dosbox-staging.exe`);
  kod ga pronalazi automatski, pa fallbackom na `dosbox-staging`/`dosbox-x`/`dosbox` iz PATH-a

Ažuriranje emulatora: skinuti novi tarball/zip sa gore navedene stranice,
provjeriti SHA-256 i raspakovati preko foldera `DOSBoxStaging/`.

Pokretanje igre (Run / dvoklik): `DosBoxUnit` generiše `.conf` iz profila
i startuje bundlovani Staging sa `--noprimaryconf --conf <generisani>`.

## Podešavanja programa (`PrgSetupUnit`)

Kao i original (`DFend.ini`), podešavanja se čuvaju u INI fajlu —
kod nas `LazDFend.ini` u korijenu programa, sa istim imenima ključeva
u `[ProgramSets]` (`DefLoc` = base folder, `Location` = DOSBox emulator,
`DefGameLoc`, `DefDataLoc`, `CaptureDefaultPath`, `ScummVMPath`,
`MinimizeToTray`, `StartWithWindows`, `SingleInstanceOnly`,
`DeleteOnlyInBaseDir`, `DeleteToRecycleBin`, `UseCheckSumsForProfiles`,
`OfferRunAsAdmin`, `CommandLineParameters`, `Hideconsole`,
`CenterDOSBoxWindow`, `DisableScreensaver`, `WaitOnError`,
`ScummVMAdditionalCommandLine`, `MinimizeOnScummVMStart`,
`CenterScummVMWindow`, `HideScummVMConsole`, `RestoreWhenScummVMCloses`,
`LanguageFile`, `ShowFilterTree`, `ShowSearchBox`, `ShowMainMenu`,
`ShowToolbar`, `ShowToolbarButton*`, `Favorites.Bold/Italic/Underline`,
`NonFavorites.Bold/Italic/Underline`, `RestoreLastSelectedProfile`,
`LastSelectedProfile`, `VideoPlayer` (prazno/`Internal` = auto
vlc/mpv/ffplay, `Default` = xdg-open, inače putanja do plejera;
dvoklik na Videos tab pušta snimak — DOSBox ZMBV AVI na Linuxu
dekodiraju ffmpeg/VLC biblioteke, VfW codec instaler kao kod
originala je Windows-only), `AskBeforeDelete`…).
Nepoznati ključevi se čuvaju.

Dijalog **Program options** ima stablo kategorija kao original
(grupe General, User interface, Profile editor, Programs, Update/Service).
Funkcionalne stranice su:

- **General** – minimize to tray, start with Windows, single instance
- **Menu bar** – show menubar
- **Toolbar** – show toolbar i pojedinačna dugmad (Run, Run setup, Add,
  Edit, Delete, Setup, Help, Search box)
- **Games list** – bold/italic/underline za favorite i ostale igre
  (primjenjuje se na listu igara) i vraćanje zadnje izabrane igre na startu
- **Directories** – base/game/data/capture folder (capture se čuva
  relativno prema base folderu, kao `.\Capture\` u originalu)
- **Security** – ask before delete, zaštita brisanja van base foldera,
  checksum provjera, recycle bin lista i „run as admin”
- **DOSBox** – bundlovani Staging vs. sopstveni exe/folder (prednost nad
  PATH-om; profilni `DOSBoxDirectory` u `.prof` ima prednost nad
  globalnim), dodatni command line parametri (prosljeđuju se emulatoru),
  hide console/center/screensaver/wait on error
- **ScummVM** – putanja, dodatni parametri, minimize/restore/center/hide
  console

**Internet podaci o igri (TheGamesDB):** dugme *Internet...* u profile
editoru i wizardu otvara dijalog koji pretražuje TheGamesDB po imenu
(`DataReaderTGDBUnit`, novi API v1) i preuzima žanr, developer, publisher,
godinu, opis i slike (boxart/screenshot/fanart…) u capture folder profila.
API ključ se upisuje u dijalog i čuva u `LazDFend.ini`
(`[ProgramSets] TheGamesDBApiKey`). Oracleov stari XML API je mrtav,
pa koristimo aktuelni (traži besplatan ključ sa api.thegamesdb.net).

Ostale stranice (Language, Profile editor, FreeDOS, QBasic,
More emulators, Update/Service…) su placeholderi i dodaju se postepeno.
Menubar i toolbar se ne mogu oba sakriti odjednom (OK u dijalogu prijavljuje
grešku), da se ne izgubi pristup podešavanjima.

Snimci: `screenshots/setup-general.png`, `screenshots/setup-menu-bar.png`,
`screenshots/setup-toolbar.png`, `screenshots/setup-games-list.png`,
`screenshots/setup-directories.png`, `screenshots/setup-security.png`,
`screenshots/setup-dosbox.png`, `screenshots/setup-scummvm.png`.

## Ikone igara

Kao i original (`MakeAbsIconName`): `Icon=` iz profila — putanja se
rješava u odnosu na BaseDir profila, samo ime fajla se traži u
`IconLibrary/` (i podfolderima); bez ikone koristi se
`IconLibrary/dosbox.ico` (bundlovan iz originalnog D-Fend-a).
Ikone (32×32, cache po fajlu) se prikazuju u listi igara i u
Icons prikazu. Polje Icon se uređuje u editoru profila (Game info).
Snimak: `screenshots/game-icons.png`.

## Scan games folder (Extras)

Skenira podfoldere izabranog foldera (default: `DefGameLoc`),
preskače foldere koji već imaju profil i za ostale bira glavni
program po heuristici originala (`RUNME.BAT`/`RUN.BAT`=20,
`GAME.*`=10, ostali `.BAT`=1, `SETUP.*`=-10, DOS4GW/README se
preskaču). Rezultati se mogu pregledati (ime profila i program
fajl se biraju iz liste kandidata), a označeni se dodaju kao
`.prof` profili sa mountom C:, capture folderom i ikonom iz foldera.
AutoSetup template match (MD5) još nije uključen.
Snimak: `screenshots/scan-folder.png`.

## Capture tabovi (Screenshots / Sounds / Videos)

Kao i original (`UpdateScreenshotList` + `AddScreenshotsToList`):
za izabrani profil se iz njegovog `captures` foldera listaju
screenshotovi (png/jpg/jpeg/gif/bmp, sortirano, thumbnaili 160×100
u galeriji; dvoklik otvara viewer `ViewImageFormUnit` sa
Previous/Next), zvukovi (wav/mp3/ogg/mid/midi) i videi
(avi/mpg/mpeg/wmv), uz info poruke kad je lista prazna.
Napomena: GTK/LCL owner-draw i icon-view imagelist ovdje ne crtaju
pouzdano, pa je galerija rađena kao PaintBox u ScrollBoxu
(isti vizuelni rezultat, radi na svim widgetsetovima).

## Šta namjerno još NIJE urađeno

- Pokretanje ScummVM-a (DOSBox radi, ScummVM je još stub)
- Brisanje `.prof` fajla sa diska (Delete uklanja samo iz liste)
- Prevodi (`Lang/*.ini`) — captioni su za sada engleski hardkodirani
- Ikone/screenshotovi igara, tray icon, drag & drop
- Ostale forme originala (Package Manager, Cheats, DataReader,
  kreiranje slika diskova, builder instalera...) — dodaju se po potrebi
- Update sistem — radiće se kasnije, na naš način

## Roadmap prijedlog

1. `.prof` save/load + podešavanja u INI (kompatibilno sa originalom)
2. DOSBox conf generisanje + pokretanje (Linux `dosbox` / Windows `DOSBOX.EXE`)
3. Slike/screenshotovi po profilu, ikone
4. Ostale forme po prioritetu
