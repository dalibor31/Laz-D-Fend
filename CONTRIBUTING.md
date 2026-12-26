# Contributing to Laz-D-Fend

**English** | [Srpski](CONTRIBUTING.sr.md)

Thanks for your interest in contributing! Anyone can help by reporting bugs,
improving documentation or translations, or sending code through a pull
request. By participating in this project you agree to follow the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Getting started

1. Fork the repository on GitHub.
2. Clone your fork:

   ```
   git clone git@github.com:<your-username>/Laz-D-Fend.git
   cd Laz-D-Fend
   ```

3. Create a branch from `main`:

   ```
   git checkout -b fix/short-description main
   ```

4. Make your changes and test them.
5. Commit with a clear message in English and push the branch to your fork.
6. Open a Pull Request against `dalibor31/Laz-D-Fend:main`.

You do not need write access to this repository to contribute — all
contributions go through forks and pull requests.

## Reporting issues

- Search existing issues first to avoid duplicates.
- Include steps to reproduce, expected and actual behavior, OS, Lazarus/FPC
  version, and relevant logs or screenshots.
- Do not post API keys, personal profile files or other private data.
- Report security vulnerabilities privately as described in
  [SECURITY.md](SECURITY.md), not through a public issue.

## Development setup

Requirements: Lazarus 4.8 and FPC 3.2.2 (tested with the GTK2 widgetset on
Linux).

```
lazbuild LazDFend.lpi                       # Linux -> bin/Linux/LazDFend
./tools/fetch-dosbox-staging.sh             # Linux x86_64 DOSBox Staging (once)
./bin/Linux/LazDFend
```

Windows cross-compilation instructions are in [README.md](README.md#windows-build-cross-compile-from-linux).
Before opening a PR, make sure a clean build succeeds:

```
lazbuild -B LazDFend.lpi
```

Manually check the forms you changed; individual forms can be opened directly
for testing, for example:

```
./bin/Linux/LazDFend --test-form=editor
./bin/Linux/LazDFend --test-form=setup
./bin/Linux/LazDFend --test-form=setup-page:Security
```

## Coding guidelines

- Follow the existing naming and style of the project (`*FormUnit.pas`, units
  in the project root, forms laid out according to the original D-Fend
  Reloaded).
- Keep changes focused and avoid unrelated reformatting.
- Write source comments in English.
- All user-visible text must go through `LangStr`. Add new keys to every
  `Lang/*.ini` file (all used keys must exist in all languages) and keep
  placeholder formats (`%s`, `%d`) identical across translations.
- Do not modify inherited original help files under `Help/` unless the change
  is directly related to the task.
- Keep compatibility with original D-Fend Reloaded `.prof` and INI files;
  unknown keys must be preserved on save.
- New third-party code or assets must be compatible with GNU GPL v3 and
  documented in `THIRD_PARTY_NOTICES.md` and `THIRD_PARTY_NOTICES.sr.md`.

## What not to commit

Do not commit local or generated files:

- `LazDFend.ini` (personal settings and API keys)
- `DOSBoxStaging/` (fetched with `tools/fetch-dosbox-staging.sh` and bundled
  in release packages)
- build outputs (`bin/`, `build/`, `dist/`, `cross-win64/`, `Cache/`,
  `Settings/`, `.lps`, `.o`, `.ppu`, etc.)
- test profiles, screenshots from your own library, or temporary files

These are covered by `.gitignore` — please do not force-add them.

## Commit messages and pull requests

- Commit messages must be in English, with a clear imperative subject (for
  example `Fix: ...`, `Docs: ...`, `Setup: ...`).
- Keep each pull request focused; mention related issues with `Closes #123`.
- Fill in the pull request template: summary, changes, testing and screenshots
  for UI changes.
- By submitting a pull request you agree that your contribution is licensed
  under GNU GPL v3 (see [LICENSE](LICENSE)). No CLA is required.
- The maintainer may squash or edit commits when merging.

## License

Laz-D-Fend is free software under GNU GPL v3. See [LICENSE](LICENSE) and
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for details.
