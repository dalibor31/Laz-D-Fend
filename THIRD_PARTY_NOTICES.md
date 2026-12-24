# Third-party notices

**English** | [Srpski](THIRD_PARTY_NOTICES.sr.md)

This document is a summary of the licenses and sources of the components and
files contained in the **Laz-D-Fend** project. The full license texts are in the
listed files and must be retained in every distribution (AppImage, .deb, .rpm,
Windows installer, source archive).

## Laz-D-Fend

Copyright (c) the Laz-D-Fend project author.
License: **GNU General Public License v3.0** — see `LICENSE`.
The source code is in this repository (including the source code of every release).
The logo and icons in `Resources/` were created for the Laz-D-Fend project and
are released under the same GPLv3 license.

## D-Fend Reloaded

- Author: Alexander Herzog
- License: **GNU General Public License v3.0**
- Source: https://sourceforge.net/projects/dfendreloaded/
- Part of this project is a rework and/or takes files from the D-Fend Reloaded
  distribution: `Help/`, `Lang/`, `AutoSetup/`, `Templates/`, `IconLibrary/`,
  `DOSBoxLang/`, `IconSets/Classic/` and compatible files/profiles.
  Therefore these files are under GPLv3, with the stated attribution.
- The inherited language files under `Lang/` were modified to use the
  Laz-D-Fend name for this application.
- This project is not the official D-Fend Reloaded.

## Icons: famfamfam (IconSets/Modern)

- `IconSets/Modern/` contains icons (GIF, 16x16) from the famfamfam "Mini" and
  "Silk" sets, author **Mark James**; the set was taken from the D-Fend
  Reloaded distribution and also includes several additional (D-Fend specific)
  icons.
- The original pages are no longer available (the famfamfam.com domain does not
  resolve); archived copies:
  - Silk: https://web.archive.org/web/20221224123234/http://www.famfamfam.com/lab/icons/silk/
  - Mini: https://web.archive.org/web/20221227150914/http://www.famfamfam.com/lab/icons/mini/
- Available mirrors:
  - Silk: https://github.com/markjames/famfamfam-silk-icons
  - Mini: https://github.com/legacy-icons/famfamfam-mini
- License: **Creative Commons Attribution 2.5**
  (https://creativecommons.org/licenses/by/2.5/)
- A short attribution notice and the full license text are in
  `IconSets/Modern/License.txt` and must remain in every distribution.

## DOSBox Staging

- Version used by the project and included in release packages: **DOSBox Staging 0.83.1**
  (not stored in the Git repository; for source checkouts fetch it with
  `tools/fetch-dosbox-staging.sh`)
- License: **GNU General Public License v2.0 or later** (GPL-2.0-or-later),
  except for certain components which have their own licenses.
- License texts: `DOSBoxStaging/LICENSE` and `DOSBoxStaging/doc/licenses/`
  (BSD-2-Clause, BSD-3-Clause, LGPL-2.1, MIT, Zlib, etc.).
- Source of the exact version:
  https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1
- Distribution of a binary package containing the DOSBox Staging component must
  include the license texts and provide access to the corresponding source code
  (a link to the source above or an attached source archive/offer).

## Lazarus / Free Pascal

- The program is compiled with Lazarus/FPC (LCL has its own license — modified
  LGPL; FPC RTL has a linking exception).
- License texts and terms for Lazarus/FPC are available in the upstream
  project. Distribution of a binary package should include the appropriate
  licenses and source information; for LCL/FPC see https://www.lazarus-ide.org/
  and https://www.freepascal.org/.

## Note on GPLv3 obligations

For every public binary package release (AppImage, .deb, .rpm, Windows
installer), the complete corresponding source code of the project (this
repository/release tag) and all license notices from this document must be
available. If files from D-Fend Reloaded are modified, it must be indicated that
they were changed.
