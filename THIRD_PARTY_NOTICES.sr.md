# Third-party notices / Obaveštenja o licencama

**Srpski** | [English](THIRD_PARTY_NOTICES.md)

Ovaj dokument je sažetak licenci i izvora komponenti i datoteka koje se nalaze u
projektu **Laz-D-Fend**. Potpuni licencni tekstovi se nalaze u navedenim
datotekama i moraju se zadržati u svakoj distribuciji (AppImage, .deb, .rpm,
Windows instalater, arhiva izvornog koda).

## Laz-D-Fend

Autorsko pravo (c) autor projekta Laz-D-Fend.
Licenca: **GNU General Public License v3.0** — vidi `LICENSE`.
Izvorni kod je u ovom repozitorijumu (uključujući izvorni kod svakog izdanja).
Logo i ikone u folderu `Resources/` su napravljeni za projekat Laz-D-Fend i
izdaju se pod istom licencom GPLv3.

## D-Fend Reloaded

- Autor: Alexander Herzog
- Licenca: **GNU General Public License v3.0**
- Izvor: https://sourceforge.net/projects/dfendreloaded/
- Deo ovog projekta je prerada i/ili preuzima datoteke iz D-Fend Reloaded
  distribucije: `Help/`, `Lang/`, `AutoSetup/`, `Templates/`, `IconLibrary/`,
  `DOSBoxLang/`, `IconSets/Classic/` i kompatibilne datoteke/profili.
  Zbog toga su ove datoteke pod GPLv3, uz navedeno autorstvo.
- Nasleđeni jezički fajlovi u folderu `Lang/` su izmenjeni tako da za ovaj
  program koriste naziv Laz-D-Fend.
- Ovaj projekat nije zvanični D-Fend Reloaded.

## Ikone: famfamfam (IconSets/Modern)

- `IconSets/Modern/` sadrži ikone (GIF, 16x16) iz famfamfam setova
  "Mini" i "Silk", autor **Mark James**; set je preuzet iz D-Fend Reloaded
  distribucije i uključuje i nekoliko dodatnih (D-Fend specifičnih) ikona.
- Originalne stranice više nisu dostupne (domen famfamfam.com se ne
  razrešava); arhivirane kopije:
  - Silk: https://web.archive.org/web/20221224123234/http://www.famfamfam.com/lab/icons/silk/
  - Mini: https://web.archive.org/web/20221227150914/http://www.famfamfam.com/lab/icons/mini/
- Dostupni mirrori:
  - Silk: https://github.com/markjames/famfamfam-silk-icons
  - Mini: https://github.com/legacy-icons/famfamfam-mini
- Licenca: **Creative Commons Attribution 2.5**
  (https://creativecommons.org/licenses/by/2.5/)
- Kratko obaveštenje o autorstvu i potpuni tekst licence su u
  `IconSets/Modern/License.txt` i moraju ostati u svakoj distribuciji.

## DOSBox Staging

- Verzija koju projekat koristi i koja je u release paketima: **DOSBox Staging 0.83.1**
  (nije u Git repozitorijumu; za source checkout preuzmi je sa
  `tools/fetch-dosbox-staging.sh`)
- Licenca: **GNU General Public License v2.0 or later** (GPL-2.0-or-later),
  osim pojedinih komponenti koje imaju sopstvene licence.
- Licencni tekstovi: `DOSBoxStaging/LICENSE` i `DOSBoxStaging/doc/licenses/`
  (BSD-2-Clause, BSD-3-Clause, LGPL-2.1, MIT, Zlib i dr.).
- Izvor tačne verzije:
  https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1
- Distribucija binarnog paketa sa DOSBox Staging komponentom mora da prati
  licencne tekstove i omogući pristup odgovarajućem izvornom kodu (link na
  izvor iznad ili priložena izvorna arhiva/ponuda).

## Lazarus / Free Pascal

- Program je kompajliran Lazarusom/FPC-om (LCL ima svoju licencu — modified
  LGPL; FPC RTL ima linking exception).
- Licencni tekstovi i uslovi za Lazarus/FPC dostupni su u upstream projektu.
  Distribucija binarnog paketa treba da uključi odgovarajuće licence i
  informacije o izvoru; za LCL/FPC pogledati https://www.lazarus-ide.org/ i
  https://www.freepascal.org/.

## Napomena o GPLv3 obavezama

Za svako javno izdanje binarnog paketa (AppImage, .deb, .rpm, Windows
instalater) mora biti dostupan kompletan odgovarajući izvorni kod projekta
(ovaj repozitorijum/tag izdanja) i sve licencne napomene iz ovog dokumenta.
Ako se menjaju datoteke iz D-Fend Reloaded-a, mora biti naznačeno da su
izmenjene.
