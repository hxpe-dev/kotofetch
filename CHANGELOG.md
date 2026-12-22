# Changelog

## v0.2.24

### Changed
- Updated dependencies, including security fixes
- Smaller and slightly faster release binary
- Dynamic mode only redraws when the terminal is resized

### Fixed
- `kotofetch init anki` failing with the default AnkiConnect URL
- Anki decks with fully Japanese names overwriting each other
- Anki import issues with control characters, HTML entities and ruby markup
- Crashes with an out-of-range `--index`, invalid hex colors, and closed pipes (e.g. `kotofetch | head`)
- Missing help text for the animation options
- Missing version in the Windows release file name


## v0.2.23

### Fixed
- Animations issues (#32)


## v0.2.22

### Added
- Animations (#31)
- Shell autocompletion (#30)

### Fixed
- Help comments (#29)


## v0.2.21

### Added
- Multiple translations display
- New furigana position option
- New quotes

### Fixed
- Quotes translations issues 


## v0.2.19

### Added
- Anki integration: import decks as kotofetch quote files via `kotofetch init anki` (requires Anki running with AnkiConnect plugin)
- Anki importer supports interactive deck selection, field mapping, and furigana conversion from Anki's `kanji[reading]` syntax
- Sample navigation during Anki import: type `next` to cycle through up to 10 sample notes when the first card is unhelpful
- Non-interactive Anki import mode via flags (`--deck`, `--japanese-field`, `--translation-field`, etc.) for scripting
- Furigana display mode (`--translation furigana`): readings are shown centered below their kanji using inline `kanji(reading)` markup
- Support for compound-word furigana annotations (e.g. `大事(だいじ)`)
- New built-in quotes: *A Place Further Than the Universe*, *My Dress-Up Darling*, *Toradora!*
- New Japanese proverbs about growth, resilience, and everyday wisdom

### Fixed
- NixOS install failure
