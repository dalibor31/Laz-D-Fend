# Changelog

All notable changes to Laz-D-Fend are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Fixed

- About dialog now shows the current version and no longer mentions the
  outdated initial "interface / forms look" phase.

## [0.1.1] - 2026-12-26

### Added

- Update-available dialog with an **Open release page** button.
- `tools/make-release.sh` script for building and publishing versioned releases.
- `CHANGELOG.md` and release `version.txt` update feed.

### Changed

- Update checks now use the Laz-D-Fend release feed instead of the original
  D-Fend Reloaded update URL.
- HTTP downloads follow redirects, which is required for GitHub release assets.

### Fixed

- Existing `LazDFend.ini` files with the inherited D-Fend Reloaded update URL
  are migrated automatically to the Laz-D-Fend feed.

## [0.1.0] - 2026-12-26

### Added

- Initial public release.
- Native Linux and Windows DOS game launcher/frontend for DOSBox Staging.
- D-Fend Reloaded-compatible `.prof` profile library support.
- Bundled DOSBox Staging 0.83.1 in Linux and Windows release packages.
- Profile editor, add-game wizard, folder scanner with AutoSetup templates.
- Screenshots, sounds and videos tabs.
- 17 UI languages with a built-in language editor.
- TheGamesDB and MobyGames metadata/image lookup.
- Icon manager, template manager, package manager, profile transfer,
  shortcuts and disk image tools.
- GPLv3 license, English and Serbian documentation.
