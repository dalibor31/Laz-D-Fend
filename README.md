# Laz-D-Fend

![Laz-D-Fend logo](Resources/icons/hicolor/128x128/apps/lazdfend.png)

**English** | [Srpski](README.sr.md)

[![Latest release](https://img.shields.io/github/v/release/dalibor31/Laz-D-Fend)](https://github.com/dalibor31/Laz-D-Fend/releases/latest)
[![License: GPL v3](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)

Laz-D-Fend is a native DOS game launcher and frontend for **DOSBox Staging**,
written in Lazarus/FPC. It is compatible with **D-Fend Reloaded** profiles and
libraries and runs on Linux and Windows. The UI follows the layout of the
original D-Fend Reloaded (Delphi/VCL project by Alexander Herzog, GPLv3), while
the implementation is a clean Lazarus project built for both platforms.

> **Project origin note:** this project was developed with the use of AI
> technologies (AI-assisted development). Architecture, decisions, testing and
> maintenance are led by the project author.

**Author:** Dalibor Marković

Contributions are welcome — see [`CONTRIBUTING.md`](CONTRIBUTING.md).
Questions, ideas and showcases are welcome in
[GitHub Discussions](https://github.com/dalibor31/Laz-D-Fend/discussions).

## Download

Get the latest build from
[Releases](https://github.com/dalibor31/Laz-D-Fend/releases/latest):

- **Linux x86_64** — `Laz-D-Fend-<version>-linux-x86_64.tar.gz` (includes
  DOSBox Staging 0.83.1)
- **Windows x64** — `Laz-D-Fend-<version>-win64-portable.zip` (portable,
  includes DOSBox Staging 0.83.1)

Extract the archive and run `LazDFend` (Linux) or `LazDFend.exe` (Windows). On
Linux the GTK2 libraries are required (usually already present on desktop
distributions). Existing D-Fend Reloaded profiles in `~/DOS/Confs` are detected
automatically; any folder with `.prof` files can be imported via
**File → Import profiles from folder...**.

## Highlights

- Compatible with existing D-Fend Reloaded `.prof` libraries (round-trip safe)
- Bundled DOSBox Staging 0.83.1, per-profile DOSBox configuration generation,
  ScummVM support and Windows profiles
- Profile editor, add-game wizard, folder scanner with AutoSetup templates
- Screenshots, sounds and videos tabs with integrated viewers
- DOSBox extended settings, multiple DOSBox installations, input/icon options
- Icon manager, package manager, template manager, transfer profiles,
  shortcuts, disk image tools
- 17 UI languages, with a built-in language editor
- Online metadata and image lookup (TheGamesDB and MobyGames)

## Screenshots

<table width="100%">
  <tr>
    <td width="50%"><img width="100%" src="screenshots/main-window.png" alt="Main window with selected game and its screenshots"><br><sub>Main window — selected game and screenshots</sub></td>
    <td width="50%"><img width="100%" src="screenshots/profile-editor.png" alt="Profile editor"><br><sub>Profile editor</sub></td>
  </tr>
  <tr>
    <td width="50%"><img width="100%" src="screenshots/setup-general.png" alt="Program options"><br><sub>Program options</sub></td>
    <td width="50%"><img width="100%" src="screenshots/wizard.png" alt="Add game wizard"><br><sub>Add game wizard</sub></td>
  </tr>
</table>

## Naming

- **Laz-D-Fend** is the name of this application and project. It is used in the
  program UI and in the project documentation.
- **D-Fend Reloaded** is the original project by Alexander Herzog, used as the
  reference implementation. Its name is kept in attribution, compatibility
  statements and in the inherited original help files under `Help/`.

## License and attribution

- **Laz-D-Fend project code** is licensed under **GNU GPL v3** — see
  [`LICENSE`](LICENSE). The complete source code is in this repository; every
  binary package release is accompanied by the corresponding source tag/archive.
- **D-Fend Reloaded** (author Alexander Herzog, GPLv3,
  https://sourceforge.net/projects/dfendreloaded/) is the original project this
  work is based on. Files taken from its distribution (`Help/`, `Lang/`,
  `AutoSetup/`, `Templates/`, `IconLibrary/`, `DOSBoxLang/`,
  `IconSets/Classic/`) retain the GPLv3 license and copyright notices.
- **`IconSets/Modern/`** contains icons from the famfamfam Mini and Silk sets
  (author Mark James) under the **Creative Commons Attribution 2.5** license —
  the original pages are down; archive/mirror addresses and the full license
  text are in `IconSets/Modern/License.txt`.
- **Logo and icons in `Resources/`** were created for the Laz-D-Fend project and
  are released under GPLv3.
- Bundled emulator **DOSBox Staging 0.83.1** is licensed under
  **GPL-2.0-or-later** (some components have other licenses) — see
  `DOSBoxStaging/LICENSE` and `DOSBoxStaging/doc/licenses/`; source:
  https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1.
- A detailed list of all third parties and licenses is in
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
- This project is not the official D-Fend Reloaded and is not affiliated with
  its author.

## Build and run

Build modes: `Default` = Linux (`bin/Linux/LazDFend`), `Win64`
(`bin/Win64/LazDFend.exe`) — both are release builds (optimization level 2,
no debug info, stripped; ~5 MB instead of a ~28 MB debug build). Intermediate
files (`.o`, `.ppu`, `.lfm`) go to `build/Linux` and `build/Win64`, so `bin/`
contains only the final executables.

```
lazbuild LazDFend.lpi                       # Linux -> bin/Linux/LazDFend
./tools/fetch-dosbox-staging.sh             # Linux x86_64 DOSBox Staging (once)
./bin/Linux/LazDFend
```

Or open `LazDFend.lpi` in the Lazarus IDE (tested: Lazarus 4.8, FPC 3.2.2).

### Windows build (cross-compile from Linux)

Required: `gcc-mingw-w64-x86-64` and FPC win64 units
(`fp-units-win-rtl`, `fp-units-win-base/fcl/db/math/misc/gfx/net` — note: on
Debian `fp-units-win-rtl` conflicts with the `fpc` meta package that pulls
upstream `fpc-laz`; that conflict was resolved here by removing the Debian
`fp-*` packages and restoring the official 4.8 `.deb` packages from
SourceForge).

LCL win64 units cannot be written to the system `/usr/share/lazarus`
directory (root), so a local copy of the Lazarus tree is used:

```
cp -a /usr/share/lazarus/4.8.0/. ~/lazwin/lazarus/
lazbuild --lazarusdir=$HOME/lazwin/lazarus \
  --pcp=$HOME/lazwin/config --scp=$HOME/lazwin/empty-scp \
  --bm=Win64 LazDFend.lpi    # -> bin/Win64/LazDFend.exe
```

On a Windows machine it is enough to open the project in Lazarus, select the
Win64 build mode and Build.

Portable package: `dist/Win64/Laz-D-Fend-Win64-Portable.zip` contains
`LazDFend.exe` + Windows DOSBox Staging in `DOSBoxStaging/` (same folder as the
exe, located automatically). The Windows runtime is in
`dist/Win64/DOSBoxStaging/` (gitignored). Verified under Wine (the application
opens and starts the bundled Staging with a generated conf).

For inspecting/globally testing individual forms, these options are useful:

```
./bin/Linux/LazDFend --test-form=editor    # opens the profile editor on start
./bin/Linux/LazDFend --test-form=setup     # opens Program options
./bin/Linux/LazDFend --test-form=wizard    # opens the add-game wizard
./bin/Linux/LazDFend --test-form=setup-page:Security   # opens the given settings page
```

More screenshots are in the `screenshots/` folder.

### Releasing a new version

1. Bump `LazDFendVersion` in `ProgramUpdateCheckUnit.pas`.
2. Move the entries from `## [Unreleased]` in `CHANGELOG.md` under the new
   version.
3. Commit and push `main`.
4. Run `tools/make-release.sh <version>` — it builds the Linux and Windows
   packages, creates the tag and publishes the GitHub release with the
   `version.txt` update feed.

The application checks the `version.txt` asset of the latest release and
offers to open the release page when a newer version is available.

## What has been done (UI phase)

| Form | Original | Notes |
|---|---|---|
| `MainFormUnit` | `MainUnit` | Toolbar (Run/Add/Edit/Delete/Setup/Help) + Search, group tree on the left, game list on the right, bottom tabs Screenshots/Sounds/Videos/Notes/Data files, status bar |
| `ProfileEditorFormUnit` | `ModernProfileEditorForm` | Tabs Game info / Program / DOSBox / Sound / Mounting-Autoexec, fields are saved to the profile |
| `SetupFormUnit` | `SetupForm` | Category tree on the left as in the original, settings page on the right (`SetupPagesUnit`); pages cover General, User interface, Profile editor, Programs, DOSBox, ScummVM, Language, Update/Service and more |
| `WizardFormUnit` | `WizardForm` | 3 steps: program/setup file (auto-detection of setup) → game info → summary; the profile is saved as `.prof` with a C: mount of the game folder, relative paths as in the original |
| `GameProfileUnit` | `GameDBUnit` (model) | Profile model with `.prof` serialization, checksums, ScummVM/Windows fields and demo data fallback |

Working: search by name, filter by tree (All/Favorites/genre), Add/Edit/Delete/Copy
profile, favorite, Notes memo, View menu (showing/hiding toolbar, tree, search,
bottom panel; Report/Icons list view).

### Profiles (`.prof`) and library import

- The format is **compatible with the original D-Fend Reloaded** (INI, sections
  `[Extra]`/`[ExtraInfo]`/`[sdl]`…; multiline Notes/autoexec encoded as
  `[13][10]`; mount lines `path;TYPE;Letter;…`). Unknown keys from original
  profiles are preserved and written back (round-trip verified: all keys of a
  test profile remain identical after saving).
- On startup, profiles are searched in order: `<program folder>/Confs/*.prof`,
  then `<home>/DOS/Confs/*.prof` (existing D-Fend library), then demo profiles.
- **File → Import profiles from folder...** imports `.prof` files from any
  folder (skips already loaded ones). Games are run from the folder the profiles
  point to relatively (e.g. a game folder outside the program folder).
- Add/Edit/Copy/Favorite/Notes are saved to `.prof` (new profiles in `Confs/`
  next to the program, or in the folder the library was loaded from).
  Profiles can be removed through the uninstall dialog, which can also delete
  the game files and components when selected.
- **Mount editor** (Mounting/Autoexec tab in the profile editor): Add/Edit/Delete/
  Delete all mount lines; type-specific dialog (Harddisk, Floppy drive,
  CDROM drive, Floppy/CD/HD image) with drive letter (with a warning for an
  occupied letter), I/O control and label for CD-ROM, freesize for harddisk and
  geometry for HD image — the same format DOSBox conf uses.
- ANSI (CP1252) characters from old profiles are converted to UTF-8 for display.

Running a game from the library has been verified end-to-end on a local test
environment (profile imported, DOSBox `.conf` generated and the bundled DOSBox
Staging started).

## DOSBox Staging (default emulator)

As in the original D-Fend, the emulator is kept in the program folder
(`DOSBoxStaging/`), but the third-party binary is **not stored in the Git
repository**. For a source checkout on Linux x86_64, fetch the pinned release
once:

```
./tools/fetch-dosbox-staging.sh
```

The script downloads the official tarball, verifies its SHA-256 and extracts it
into the gitignored `DOSBoxStaging/` folder. Release packages already contain
this folder.

- `DOSBoxStaging/dosbox` — **DOSBox Staging 0.83.1** (Linux x86_64, GPL-2.0+)
- Source: https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1
- Tarball SHA-256: `3c7c925e28a5c88ae9f9f1a315ad07d91176b135fbe5f6f240eeee148ed176b0`
- License and resources are in the fetched/bundled emulator folder
  (`DOSBoxStaging/LICENSE`, `doc/licenses/`, `resources/`…)
- For Windows, put the portable build (`dosbox-staging.exe`) into the same
  folder; the code finds it automatically, then falls back to
  `dosbox-staging`/`dosbox-x`/`dosbox` from PATH

Updating the emulator: update the version/URL/SHA-256 in
`tools/fetch-dosbox-staging.sh`, remove the old `DOSBoxStaging/` folder and run
the script again.

Running a game (Run / double-click): `DosBoxUnit` generates `.conf` from the
profile and starts the bundled Staging with `--noprimaryconf --conf <generated>`.

ScummVM (Run / double-click on a ScummVM profile): `ScummVMUnit` finds
`scummvm` (program settings path, relative to the program folder or `PATH`),
generates a temporary `scummvm.ini` with a `[DFR<target>]` section and starts
`scummvm --config=<temp> ... DFR<target>`. The `-z` games list is used to pick
the target. Verified on Linux with ScummVM 2.9.0 and Beneath a Steel Sky; the
ScummVM executable itself is not bundled.

## Program settings (`PrgSetupUnit`)

As in the original (`DFend.ini`), settings are stored in an INI file — here
`LazDFend.ini` in the program root, using the same key names in `[ProgramSets]`
(`DefLoc` = base folder, `Location` = DOSBox emulator, `DefGameLoc`,
`DefDataLoc`, `CaptureDefaultPath`, `ScummVMPath`, `MinimizeToTray`,
`StartWithWindows`, `SingleInstanceOnly`, `DeleteOnlyInBaseDir`,
`DeleteToRecycleBin`, `UseCheckSumsForProfiles`, `OfferRunAsAdmin`,
`CommandLineParameters`, `Hideconsole`, `CenterDOSBoxWindow`,
`DisableScreensaver`, `WaitOnError`, `ScummVMAdditionalCommandLine`,
`MinimizeOnScummVMStart`, `CenterScummVMWindow`, `HideScummVMConsole`,
`RestoreWhenScummVMCloses`, `LanguageFile`, `ShowFilterTree`, `ShowSearchBox`,
`ShowMainMenu`, `ShowToolbar`, `ShowToolbarButton*`,
`Favorites.Bold/Italic/Underline`, `NonFavorites.Bold/Italic/Underline`,
`RestoreLastSelectedProfile`, `LastSelectedProfile`, `VideoPlayer`
(empty/`Internal` = auto vlc/mpv/ffplay, `Default` = xdg-open, otherwise a path
to the player; double-click on the Videos tab plays the recording — on Linux
DOSBox ZMBV AVI is decoded by ffmpeg/VLC libraries, the VfW codec installer is
Windows-only as in the original), `AskBeforeDelete`…). Unknown keys are
preserved.

The **Program options** dialog has a category tree like the original (groups
General, User interface, Profile editor, Programs, Update/Service). Pages
include:

- **General** – minimize to tray, start with Windows, single instance
- **Menu bar** – show menubar
- **Toolbar** – show toolbar and individual buttons (Run, Run setup, Add, Edit,
  Delete, Setup, Help, Search box)
- **Games list** – bold/italic/underline for favorites and other games (applied
  to the games list) and restoring the last selected game on startup
- **Directories** – base/game/data/capture folder (capture is stored relative
  to the base folder, like `.\Capture\` in the original)
- **Security** – ask before delete, protection against deleting outside the
  base folder, checksum verification, recycle bin list and “run as admin”
- **DOSBox** – bundled Staging vs. custom exe/folder (preferred over PATH;
  profile-level `DOSBoxDirectory` in `.prof` takes precedence over the global
  one), extra command line parameters (passed to the emulator), hide
  console/center/screensaver/wait on error
- **ScummVM** – path, extra parameters, minimize/restore/center/hide console
- **Language** – UI language selection and built-in translation editor
- **Viewer programs, FreeDOS, QBasic, text editor, wave encoder, ZIP programs,
  interpreters, more emulators, defaults, automatic configuration, update,
  service, compression** – additional pages from the original UI

**Internet game data (TheGamesDB / MobyGames):** the *Internet...* button in
the profile editor and wizard opens a dialog that searches by game name and
downloads genre, developer, publisher, year, description and images
(boxart/screenshot/fanart…) into the profile's capture folder. API keys are
entered in the dialog and stored in `LazDFend.ini`
(`[ProgramSets] TheGamesDBApiKey` and `[ProgramSets] MobyGamesApiKey`).

The menubar and toolbar cannot both be hidden at once (OK reports an error in
the dialog) so access to settings is never lost.

More screenshots are available in the `screenshots/` folder.

## Game icons

As in the original (`MakeAbsIconName`): `Icon=` from the profile — the path is
resolved relative to the profile's BaseDir, only the filename is searched for
in `IconLibrary/` (and subfolders); without an icon `IconLibrary/dosbox.ico` is
used (bundled from the original D-Fend). Icons (32×32, cached per file) are
shown in the games list and in the Icons view. The Icon field is edited in the
profile editor (Game info).

## Scan games folder (Extras)

Scans subfolders of the selected folder (default: `DefGameLoc`), skips folders
that already have a profile, and for the rest selects the main program using
the original heuristics (`RUNME.BAT`/`RUN.BAT`=20, `GAME.*`=10, other `.BAT`=1,
`SETUP.*`=-10, DOS4GW/README are skipped). Results can be reviewed (profile name
and program file are chosen from a candidate list), and selected ones are added
as `.prof` profiles with a C: mount, capture folder and icon from the folder.
AutoSetup templates are matched by MD5 and applied to newly created profiles.

## Capture tabs (Screenshots / Sounds / Videos)

As in the original (`UpdateScreenshotList` + `AddScreenshotsToList`): for the
selected profile, screenshots from its `captures` folder are listed
(png/jpg/jpeg/gif/bmp, sorted, 160×100 thumbnails in the gallery; double-click
opens the `ViewImageFormUnit` viewer with Previous/Next), sounds
(wav/mp3/ogg/mid/midi) and videos (avi/mpg/mpeg/wmv), with info messages when
the list is empty. Note: GTK/LCL owner-draw and icon-view imagelist do not draw
reliably here, so the gallery is implemented as a PaintBox inside a ScrollBox
(same visual result, works on all widgetsets).

## Project status and limitations

Laz-D-Fend is under active development. The main D-Fend Reloaded workflows are
implemented and the interface is translated into all bundled languages.

Known limitations:

- There is no built-in self-updater; the update check only reports when a newer
  version is available.
- The cheat manager is not implemented yet.
- ScummVM must be installed separately; it is not bundled with Laz-D-Fend.
- Bundled DOSBox Staging packages are provided for Linux x86_64 and Windows
  x64. Other platforms need a matching DOSBox Staging build in
  `DOSBoxStaging/` or a configured emulator path.
- Wine-specific integration from the original is intentionally not included;
  Laz-D-Fend is a native Linux/Windows application.

See [Releases](https://github.com/dalibor31/Laz-D-Fend/releases) for changes
and [`CONTRIBUTING.md`](CONTRIBUTING.md) if you want to help.
