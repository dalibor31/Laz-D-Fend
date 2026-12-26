# Doprinos projektu Laz-D-Fend

[English](CONTRIBUTING.md) | **Srpski**

Hvala što želiš da doprineseš projektu! Svako može da pomogne prijavom greške,
poboljšanjem dokumentacije ili prevoda, ili slanjem koda kroz pull request.
Učešćem u projektu prihvataš pravila iz
[Kodeksa ponašanja](CODE_OF_CONDUCT.md).

## Kako početi

1. Forkuj repozitorijum na GitHubu.
2. Kloniraj svoj fork:

   ```
   git clone git@github.com:<tvoje-ime>/Laz-D-Fend.git
   cd Laz-D-Fend
   ```

3. Napravi granu od `main`:

   ```
   git checkout -b fix/kratak-opis main
   ```

4. Napravi izmene i testiraj ih.
5. Commit poruke piši na engleskom i pushuj granu na svoj fork.
6. Otvori Pull Request ka `dalibor31/Laz-D-Fend:main`.

Nije ti potreban write pristup repozitorijumu da bi doprinosio — svi doprinosi
idu preko forka i pull requestova.

## Prijavljivanje problema (issue)

- Prvo proveri postojeće issue-e da ne bi pravio duplikat.
- Navedi korake za reprodukciju, očekivano i stvarno ponašanje, OS, verziju
  Lazariusa/FPC-a i relevantne logove ili snimke ekrana.
- Ne objavljuj API ključeve, lične profile ni druge privatne podatke.
- Bezbednosne propuste prijavi privatno prema uputstvu u
  [SECURITY.md](SECURITY.md), ne kroz javni issue.

## Podešavanje za razvoj

Potrebni su Lazarus 4.8 i FPC 3.2.2 (testirano sa GTK2 widgetsetom na Linuxu).

```
lazbuild LazDFend.lpi                       # Linux -> bin/Linux/LazDFend
./tools/fetch-dosbox-staging.sh             # Linux x86_64 DOSBox Staging (jednom)
./bin/Linux/LazDFend
```

Uputstvo za Windows cross-compile je u [README.sr.md](README.sr.md#windows-build-cross-iz-linuxa).
Pre otvaranja PR-a proveri da čist build prolazi:

```
lazbuild -B LazDFend.lpi
```

Ručno proveri forme koje si menjao; pojedinačne forme mogu da se otvore
direktno za testiranje, na primer:

```
./bin/Linux/LazDFend --test-form=editor
./bin/Linux/LazDFend --test-form=setup
./bin/Linux/LazDFend --test-form=setup-page:Security
```

## Pravila kodiranja

- Prati postojeći način imenovanja i stil projekta (`*FormUnit.pas`, uniti u
  korenu projekta, forme po izgledu originalnog D-Fend Reloaded-a).
- Drži izmene fokusiranim i izbegavaj nepovezano preformatiranje.
- Komentare u kodu piši na engleskom.
- Sav tekst vidljiv korisniku mora da ide kroz `LangStr`. Nove ključeve dodaj
  u svaki `Lang/*.ini` fajl (svi korišćeni ključevi moraju da postoje u svim
  jezicima) i zadrži iste formate placeholdera (`%s`, `%d`) u prevodima.
- Ne menjaj preuzete originalne fajlove pomoći u folderu `Help/` osim ako
  izmena nije direktno vezana za zadatak.
- Očuvaj kompatibilnost sa originalnim D-Fend Reloaded `.prof` i INI
  fajlovima; nepoznati ključevi moraju da se sačuvaju pri upisu.
- Novi kod ili sadržaj trećih strana mora biti kompatibilan sa GNU GPL v3 i
  dokumentovan u `THIRD_PARTY_NOTICES.md` i `THIRD_PARTY_NOTICES.sr.md`.

## Šta ne treba commitovati

Ne commituj lokalne ni generisane fajlove:

- `LazDFend.ini` (lična podešavanja i API ključevi)
- `DOSBoxStaging/` (preuzima se sa `tools/fetch-dosbox-staging.sh` i pakuje u
  release pakete)
- build izlaze (`bin/`, `build/`, `dist/`, `cross-win64/`, `Cache/`,
  `Settings/`, `.lps`, `.o`, `.ppu` i sl.)
- test profile, snimke iz sopstvene biblioteke ni privremene fajlove

Ovi fajlovi su pokriveni sa `.gitignore` — nemoj ih silom dodavati u git.

## Commit poruke i pull requestovi

- Commit poruke moraju biti na engleskom, sa jasnim naslovom u imperativu
  (na primer `Fix: ...`, `Docs: ...`, `Setup: ...`).
- Svaki pull request drži fokusiranim; poveži issue preko `Closes #123`.
- Popuni pull request šablon: opis, izmene, testiranje i snimke ekrana za
  izmene interfejsa.
- Slanjem pull requesta prihvataš da tvoj doprinos bude licenciran pod GNU GPL
  v3 (vidi [LICENSE](LICENSE)). CLA nije potreban.
- Održavalac može da squash-uje ili izmeni commitove pri merge-u.

## Licenca

Laz-D-Fend je slobodan softver pod GNU GPL v3. Detalje pogledaj u
[LICENSE](LICENSE) i [THIRD_PARTY_NOTICES.sr.md](THIRD_PARTY_NOTICES.sr.md).
