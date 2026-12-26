# Laz-D-Fend

![Laz-D-Fend logo](Resources/icons/hicolor/128x128/apps/lazdfend.png)

**Srpski** | [English](README.md)

[![Latest release](https://img.shields.io/github/v/release/dalibor31/Laz-D-Fend)](https://github.com/dalibor31/Laz-D-Fend/releases/latest)
[![License: GPL v3](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)

Laz-D-Fend je native pokretač DOS igara i frontend za **DOSBox Staging**,
napisan u Lazarus/FPC tehnologiji. Kompatibilan je sa **D-Fend Reloaded**
profilima i bibliotekama i radi na Linuxu i Windowsu. Interfejs prati izgled
originalnog D-Fend Reloaded-a (Delphi/VCL projekat autora Alexandera Herzoga,
GPLv3), dok je implementacija čist Lazarus projekat napravljen za obe
platforme.

> **Napomena o nastanku projekta:** projekat je razvijen primenom AI
> tehnologija (AI-asistirani razvoj). Arhitektura, odluke, testiranje i
> održavanje su vođeni od strane autora projekta.

**Autor:** Dalibor Marković

Doprinosi su dobrodošli — vidi [`CONTRIBUTING.sr.md`](CONTRIBUTING.sr.md).
Pitanja, ideje i primere su dobrodošli u
[GitHub Discussions](https://github.com/dalibor31/Laz-D-Fend/discussions).

## Preuzimanje

Najnoviju verziju preuzmi sa
[Releases](https://github.com/dalibor31/Laz-D-Fend/releases/latest) stranice:

- **Linux x86_64** — `Laz-D-Fend-<version>-linux-x86_64.tar.gz` (sadrži
  DOSBox Staging 0.83.1)
- **Windows x64** — `Laz-D-Fend-<version>-win64-portable.zip` (portable,
  sadrži DOSBox Staging 0.83.1)

Raspakuj arhivu i pokreni `LazDFend` (Linux) ili `LazDFend.exe` (Windows). Na
Linuxu su potrebne GTK2 biblioteke (uglavnom već postoje na desktop
distribucijama). Postojeći D-Fend Reloaded profili u `~/DOS/Confs` se
pronalaze automatski; bilo koji folder sa `.prof` fajlovima može da se uveze
preko **File → Import profiles from folder...**.

## Najvažnije

- Kompatibilnost sa postojećim D-Fend Reloaded `.prof` bibliotekama
  (round-trip bez gubitka ključeva)
- Bundlovani DOSBox Staging 0.83.1, generisanje DOSBox konfiguracije po
  profilu, ScummVM podrška i Windows profili
- Editor profila, čarobnjak za dodavanje igre i skener foldera sa AutoSetup
  šablonima
- Tabovi za snimke ekrana, zvuk i video sa ugrađenim pregledačima
- DOSBox proširena podešavanja, više DOSBox instalacija, opcije ulaza i ikona
- Icon manager, package manager, template manager, transfer profila, prečice,
  alati za slike diskova
- 17 jezika interfejsa i ugrađeni editor prevoda
- Onlajn pretraga podataka i slika (TheGamesDB i MobyGames)

## Snimci ekrana

<table width="100%">
  <tr>
    <td width="50%"><img width="100%" src="screenshots/main-window.png" alt="Glavni prozor sa izabranom igrom i njenim snimcima"><br><sub>Glavni prozor — izabrana igra i snimci ekrana</sub></td>
    <td width="50%"><img width="100%" src="screenshots/profile-editor.png" alt="Editor profila"><br><sub>Editor profila</sub></td>
  </tr>
  <tr>
    <td width="50%"><img width="100%" src="screenshots/setup-general.png" alt="Programske opcije"><br><sub>Programske opcije</sub></td>
    <td width="50%"><img width="100%" src="screenshots/wizard.png" alt="Čarobnjak za dodavanje igre"><br><sub>Čarobnjak za dodavanje igre</sub></td>
  </tr>
</table>

## Naziv

- **Laz-D-Fend** je naziv ovog programa i projekta. Koristi se u interfejsu
  programa i u projektnoj dokumentaciji.
- **D-Fend Reloaded** je originalni projekat autora Alexandera Herzoga, koji
  služi kao referentna implementacija. Njegov naziv se zadržava u atribuciji,
  izjavama o kompatibilnosti i u preuzetoj originalnoj pomoći u folderu
  `Help/`.

## Licenca i atribucija

- **Kod projekta Laz-D-Fend** je pod licencom **GNU GPL v3** — vidi
  [`LICENSE`](LICENSE). Kompletan izvorni kod je u ovom repozitorijumu;
  svako izdanje binarnog paketa prati odgovarajući izvorni tag/arhiva.
- **D-Fend Reloaded** (autor Alexander Herzog, GPLv3,
  https://sourceforge.net/projects/dfendreloaded/) je original na kome je
  projekat zasnovan. Datoteke preuzete iz njegove distribucije (`Help/`,
  `Lang/`, `AutoSetup/`, `Templates/`, `IconLibrary/`, `DOSBoxLang/`,
  `IconSets/Classic/`) zadržavaju GPLv3 licencu i autorska prava.
- **`IconSets/Modern/`** su ikone iz famfamfam Mini i Silk setova
  (autor Mark James) pod licencom **Creative Commons Attribution 2.5** —
  originalne stranice su ugašene, a arhivske/mirror adrese i potpuni tekst
  licence su u `IconSets/Modern/License.txt`.
- **Logo i ikone u `Resources/`** su napravljeni za projekat Laz-D-Fend i
  izdaju se pod GPLv3.
- Bundlovani emulator **DOSBox Staging 0.83.1** je pod licencom
  **GPL-2.0-or-later** (pojedine komponente imaju druge licence) — vidi
  `DOSBoxStaging/LICENSE` i `DOSBoxStaging/doc/licenses/`; izvor:
  https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1.
- Detaljan spisak svih trećih strana i licenci je u
  [`THIRD_PARTY_NOTICES.sr.md`](THIRD_PARTY_NOTICES.sr.md) (engleski original:
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)).
- Ovaj projekat nije zvanični D-Fend Reloaded niti je povezan sa autorom
  originalnog projekta.

## Build i pokretanje

Build mode-ovi: `Default` = Linux (`bin/Linux/LazDFend`), `Win64`
(`bin/Win64/LazDFend.exe`) — oba su release (optimizacija 2, bez
debug info, strip; ~5 MB umesto ~28 MB debug builda). Međufajlovi
(`.o`, `.ppu`, `.lfm`) idu u `build/Linux` i `build/Win64`, pa `bin/`
sadrži samo finalne programe.

```
lazbuild LazDFend.lpi                       # Linux -> bin/Linux/LazDFend
./tools/fetch-dosbox-staging.sh             # Linux x86_64 DOSBox Staging (jednom)
./bin/Linux/LazDFend
```

Ili otvoriti `LazDFend.lpi` u Lazarus IDE-u (testirano: Lazarus 4.8, FPC 3.2.2).

### Windows build (cross iz Linuxa)

Potrebni: `gcc-mingw-w64-x86-64` i FPC win64 units
(`fp-units-win-rtl`, `fp-units-win-base/fcl/db/math/misc/gfx/net` —
pažnja: na Debianu se `fp-units-win-rtl` sukobljava sa meta
paketom `fpc` koji vuče upstream `fpc-laz`; taj sukob se ovde
rešio uklanjanjem Debian `fp-*` paketa i vraćanjem službenih
4.8 `.deb` paketa sa SourceForge-a).

LCL win64 units ne mogu da se pišu u sistemski `/usr/share/lazarus`
(root), pa se ovde koristi lokalna kopija Lazarus stabla:

```
cp -a /usr/share/lazarus/4.8.0/. ~/lazwin/lazarus/
lazbuild --lazarusdir=$HOME/lazwin/lazarus \
  --pcp=$HOME/lazwin/config --scp=$HOME/lazwin/empty-scp \
  --bm=Win64 LazDFend.lpi    # -> bin/Win64/LazDFend.exe
```

Na Windows računaru je dovoljno otvoriti projekat u Lazarusu,
izabrati Win64 build mode i Build.

Portable pakovanje: `dist/Win64/Laz-D-Fend-Win64-Portable.zip`
sadrži `LazDFend.exe` + Windows DOSBox Staging u `DOSBoxStaging/`
(isti folder uz exe, traži se automatski). Windows runtime je u
`dist/Win64/DOSBoxStaging/` (gitignore). Provereno pod Wine-om
(aplikacija se otvara i pokreće bundlovani Staging sa generisanim
conf-om).

Za pregled/globalno testiranje pojedinačnih formi korisno je:

```
./bin/Linux/LazDFend --test-form=editor    # otvara editor profila na startu
./bin/Linux/LazDFend --test-form=setup     # otvara Program options
./bin/Linux/LazDFend --test-form=wizard    # otvara wizard za dodavanje igre
./bin/Linux/LazDFend --test-form=setup-page:Security   # otvara datu stranicu podesavanja
```

Više snimaka ekrana je u folderu `screenshots/`.

### Izdavanje nove verzije

1. Podigni `LazDFendVersion` u `ProgramUpdateCheckUnit.pas`.
2. Prebaci stavke iz `## [Unreleased]` u `CHANGELOG.md` pod novu verziju.
3. Commit i push na `main`.
4. Pokreni `tools/make-release.sh <version>` — gradi Linux i Windows pakete,
   pravi tag i objavljuje GitHub release sa `version.txt` update feed-om.

Aplikacija proverava `version.txt` asset najnovijeg release-a i kada je
dostupna novija verzija nudi otvaranje release stranice u pregledaču.

## Šta je urađeno (UI faza)

| Forma | Original | Napomena |
|---|---|---|
| `MainFormUnit` | `MainUnit` | Toolbar (Run/Add/Edit/Delete/Setup/Help) + Search, stablo grupa levo, lista igara desno, dole tabovi Screenshots/Sounds/Videos/Notes/Data files, status bar |
| `ProfileEditorFormUnit` | `ModernProfileEditorForm` | Tabovi Game info / Program / DOSBox / Sound / Mounting-Autoexec, polja se čuvaju u profil |
| `SetupFormUnit` | `SetupForm` | Stablo kategorija levo kao u originalu, stranica podešavanja desno (`SetupPagesUnit`); stranice pokrivaju General, User interface, Profile editor, Programs, DOSBox, ScummVM, Language, Update/Service i druge |
| `WizardFormUnit` | `WizardForm` | 3 koraka: program/setup fajl (auto-detekcija setupa) → podaci o igri → pregled; profil se snima kao `.prof` sa mountom C: foldera igre, relativne putanje kao u originalu |
| `GameProfileUnit` | `GameDBUnit` (model) | Model profila sa `.prof` serijalizacijom, checksumima, ScummVM/Windows poljima i demo podacima kao fallback |

Radi: pretraga po imenu, filter po stablu (All/Favorites/žanr), Add/Edit/Delete/Copy
profil, favorite, Notes memo, View meni (pokazivanje/skrivanje
toolbar-a, stabla, search-a, donjeg panela; Report/Icons prikaz liste).

### Profili (`.prof`) i uvoz biblioteke

- Format je **kompatibilan sa originalnim D-Fend Reloaded-om** (INI, sekcije
  `[Extra]`/`[ExtraInfo]`/`[sdl]`…; višelinijski Notes/autoexec kodirani kao
  `[13][10]`; mount linije `path;TYPE;Letter;…`). Nepoznati ključevi iz
  originalnih profila se čuvaju i zapisuju nazad (round-trip proveren:
  svi ključevi test profila ostaju identični posle save-a).
- Na startu se profili traže redom: `<folder programa>/Confs/*.prof`, pa
  `<home>/DOS/Confs/*.prof` (postojeća D-Fend biblioteka), pa demo profili.
- **File → Import profiles from folder...** uvozi `.prof` iz proizvoljnog
  foldera (preskače već učitane). Igre se pokreću iz foldera na koji profili
  relativno pokazuju (npr. folder igre izvan foldera programa).
- Add/Edit/Copy/Favorite/Notes se snimaju u `.prof` (novi profili u
  `Confs/` pored programa, odnosno u folder odakle je biblioteka učitana).
  Profili se uklanjaju kroz dijalog za deinstalaciju, koji može da obriše i
  fajlove igre i komponente ako su označene.
- **Mount editor** (tab Mounting/Autoexec u editoru profila): Add/Edit/Delete/
  Delete all nad mount linijama; dialog po tipu (Harddisk, Floppy drive,
  CDROM drive, Floppy/CD/HD image) sa slovom pogona (upozorenje za zauzeto
  slovo), I/O control i labelom za CD-ROM, freesize za harddisk i geometrijom
  za HD image — isti format koji generiše DOSBox conf.
- ANSI (CP1252) znakovi iz starih profila se konvertuju u UTF-8 za prikaz.

Pokretanje igre iz biblioteke je provereno end-to-end na lokalnom test
okruženju (uvezen profil, generisan DOSBox `.conf` i pokrenut bundlovani
DOSBox Staging).

## DOSBox Staging (default emulator)

Kao i originalni D-Fend, emulator se drži u folderu programa
(`DOSBoxStaging/`), ali third-party binary **nije u Git repozitorijumu**. Za
source checkout na Linux x86_64 jednom preuzmi pinovanu verziju:

```
./tools/fetch-dosbox-staging.sh
```

Skripta skida zvanični tarball, proverava SHA-256 i raspakuje ga u gitignored
folder `DOSBoxStaging/`. Release paketi već sadrže taj folder.

- `DOSBoxStaging/dosbox` — **DOSBox Staging 0.83.1** (Linux x86_64, GPL-2.0+)
- Izvor: https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1
- SHA-256 tarballa: `3c7c925e28a5c88ae9f9f1a315ad07d91176b135fbe5f6f240eeee148ed176b0`
- Licenca i resursi su u preuzetom/bundlovanom folderu emulatora
  (`DOSBoxStaging/LICENSE`, `doc/licenses/`, `resources/`…)
- Za Windows se u isti folder ubacuje portable build (`dosbox-staging.exe`);
  kod ga pronalazi automatski, pa fallbackom na `dosbox-staging`/`dosbox-x`/`dosbox` iz PATH-a

Ažuriranje emulatora: promeni verziju/URL/SHA-256 u
`tools/fetch-dosbox-staging.sh`, ukloni stari `DOSBoxStaging/` folder i pokreni
skriptu ponovo.

Pokretanje igre (Run / dvoklik): `DosBoxUnit` generiše `.conf` iz profila
i startuje bundlovani Staging sa `--noprimaryconf --conf <generisani>`.

ScummVM (Run / dvoklik na ScummVM profil): `ScummVMUnit` nalazi `scummvm`
(putanja iz podešavanja programa, relativno uz folder programa ili `PATH`),
generiše privremeni `scummvm.ini` sa `[DFR<target>]` sekcijom i startuje
`scummvm --config=<temp> ... DFR<target>`. Lista iz `-z` se koristi za izbor
targeta. Provereno na Linuxu sa ScummVM 2.9.0 i igrom Beneath a Steel Sky;
sam ScummVM izvršni fajl nije uključen u paket.

## Podešavanja programa (`PrgSetupUnit`)

Kao i original (`DFend.ini`), podešavanja se čuvaju u INI fajlu —
kod nas `LazDFend.ini` u korenu programa, sa istim imenima ključeva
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
Stranice uključuju:

- **General** – minimize to tray, start with Windows, single instance
- **Menu bar** – show menubar
- **Toolbar** – show toolbar i pojedinačna dugmad (Run, Run setup, Add,
  Edit, Delete, Setup, Help, Search box)
- **Games list** – bold/italic/underline za favorite i ostale igre
  (primenjuje se na listu igara) i vraćanje zadnje izabrane igre na startu
- **Directories** – base/game/data/capture folder (capture se čuva
  relativno prema base folderu, kao `.\Capture\` u originalu)
- **Security** – ask before delete, zaštita brisanja van base foldera,
  checksum provera, recycle bin lista i „run as admin”
- **DOSBox** – bundlovani Staging vs. sopstveni exe/folder (prednost nad
  PATH-om; profilni `DOSBoxDirectory` u `.prof` ima prednost nad
  globalnim), dodatni command line parametri (prosljeđuju se emulatoru),
  hide console/center/screensaver/wait on error
- **ScummVM** – putanja, dodatni parametri, minimize/restore/center/hide
  console
- **Language** – izbor jezika interfejsa i ugrađeni editor prevoda
- **Viewer programs, FreeDOS, QBasic, text editor, wave encoder, ZIP programs,
  interpreters, more emulators, defaults, automatic configuration, update,
  service, compression** – dodatne stranice iz originalnog interfejsa

**Internet podaci o igri (TheGamesDB / MobyGames):** dugme *Internet...* u
profile editoru i wizardu otvara dijalog koji pretražuje po imenu igre i
preuzima žanr, developera, publishera, godinu, opis i slike
(boxart/screenshot/fanart…) u capture folder profila. API ključevi se upisuju
u dijalog i čuvaju u `LazDFend.ini` (`[ProgramSets] TheGamesDBApiKey` i
`[ProgramSets] MobyGamesApiKey`).

Menubar i toolbar se ne mogu oba sakriti odjednom (OK u dijalogu prijavljuje
grešku), da se ne izgubi pristup podešavanjima.

Više snimaka ekrana je u folderu `screenshots/`.

## Ikone igara

Kao i original (`MakeAbsIconName`): `Icon=` iz profila — putanja se
rešava u odnosu na BaseDir profila, samo ime fajla se traži u
`IconLibrary/` (i podfolderima); bez ikone koristi se
`IconLibrary/dosbox.ico` (bundlovan iz originalnog D-Fend-a).
Ikone (32×32, cache po fajlu) se prikazuju u listi igara i u
Icons prikazu. Polje Icon se uređuje u editoru profila (Game info).

## Scan games folder (Extras)

Skenira podfoldere izabranog foldera (default: `DefGameLoc`),
preskače foldere koji već imaju profil i za ostale bira glavni
program po heuristici originala (`RUNME.BAT`/`RUN.BAT`=20,
`GAME.*`=10, ostali `.BAT`=1, `SETUP.*`=-10, DOS4GW/README se
preskaču). Rezultati se mogu pregledati (ime profila i program
fajl se biraju iz liste kandidata), a označeni se dodaju kao
`.prof` profili sa mountom C:, capture folderom i ikonom iz foldera.
AutoSetup šabloni se uparuju po MD5 i primenjuju na nove profile.

## Capture tabovi (Screenshots / Sounds / Videos)

Kao i original (`UpdateScreenshotList` + `AddScreenshotsToList`):
za izabrani profil se iz njegovog `captures` foldera listaju
screenshotovi (png/jpg/jpeg/gif/bmp, sortirano, thumbnaili 160×100
u galeriji; dvoklik otvara viewer `ViewImageFormUnit` sa
Previous/Next), zvukovi (wav/mp3/ogg/mid/midi) i videi
(avi/mpg/mpeg/wmv), uz info poruke kad je lista prazna.
Napomena: GTK/LCL owner-draw i icon-view imagelist ovde ne crtaju
pouzdano, pa je galerija rađena kao PaintBox u ScrollBoxu
(isti vizuelni rezultat, radi na svim widgetsetovima).

## Status i ograničenja

Laz-D-Fend je u aktivnom razvoju. Glavni D-Fend Reloaded tokovi rada su
implementirani, a interfejs je preveden na sve uključene jezike.

Poznata ograničenja:

- Nema ugrađenog self-updatera; provera ažuriranja samo prijavljuje kada je
  dostupna novija verzija.
- Cheat manager još nije implementiran.
- ScummVM se instalira odvojeno; nije uključen u Laz-D-Fend paket.
- Bundlovani DOSBox Staging paketi postoje za Linux x86_64 i Windows x64. Za
  druge platforme je potreban odgovarajući DOSBox Staging build u
  `DOSBoxStaging/` ili podešena putanja emulatora.
- Wine integracija iz originala namerno nije uključena; Laz-D-Fend je native
  Linux/Windows aplikacija.

Pogledaj [Releases](https://github.com/dalibor31/Laz-D-Fend/releases) za
izmene i [`CONTRIBUTING.sr.md`](CONTRIBUTING.sr.md) ako želiš da pomogneš.
