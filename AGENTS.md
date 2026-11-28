# AGENTS.md

Code notes for agents. The design and every rule live in the bible,
[docs/design/README.md](docs/design/README.md); this file maps them to code.

## Stack

- Swift 6.0, Swift Package Manager, macOS 13+, no package dependencies.
- System frameworks: Contacts (CNContactStore), Foundation, sqlite3 (C API).
- `Sources/contacts-organizer/Info.plist` is embedded so TCC shows a usage
  string.

## Layout

- `Sources/contacts-organizer/`
  - `main.swift`: usage text, argument parsing, `stats`, `lists`, `audit`,
    `doctor`.
  - `ContactStore.swift`: `ContactsRepo` (access, container choice, fetch,
    writes), `AppError`, stderr silencing.
  - `ContactsFallback.swift`: note-fault detection and AppleScript writes.
  - `ModificationDates.swift`: AddressBook store read.
  - `Queue.swift`: `QueueBuilder` (unfiled, triage order).
  - `Triage.swift`: the triage walk.
  - `Render.swift`: `Style` (colour) and `Render` (card, display name).
  - `Picker.swift`: `Picker` dispatch, line picker, checkbox line picker,
    `Shell.open`, `Prompt.confirm`.
  - `InteractivePicker.swift`, `Keys.swift`: raw-mode picker, frame, key
    decoder, terminal restore.
  - `Wishlist.swift`: `WishlistGroups`, `WishlistQueue`, `WishlistCard`,
    `WishlistExport`, `WishlistWalk`.
  - `WishlistCommand.swift`: `wishlist` subcommands and stats section.
  - `WhatsApp.swift`: `PhoneNumber`, `DiwaliWindow`, `WhatsAppStore`,
    `SQLiteReader`.
  - `Config.swift`: `IgnoreConfig` parser and writer.
- `Tests/contacts-organizerTests/`: XCTest suites, plus `TerminalSimulator`.
- `docs/screenshot.svg`: README image only, generated from the real
  `Render.card` and `InteractivePicker.frame` output with invented names.
- `docs/design/`: the bible. `docs/manual/`: the user manual.
  `docs/notes/`: working notes.

## Commands

```sh
swift build -c release   # binary at .build/release/contacts-organizer
swift test               # whole suite, no Contacts permission needed
swift test --filter WishlistTests
```

Tests never touch the live Contacts store, wacli store or real config: they
build throwaway sqlite stores and config files in temporary directories.

## Tests by bible rule

- Triage, Which contacts and Order: `QueueBuilderTests`;
  `ModificationDateTests` (newest row still in `-wal`).
- Interactive picker: `KeyDecoderTests`, `PickerModelTests`, `RedrawTests`
  (via `TerminalSimulator`).
- Line picker fallback: `LinePickerTests` (stdin pointed at a file).
- Writes and note-bearing cards: `ContactsFallbackTests` (wrapped fault,
  quoting), `StderrTests`.
- Wishlist pass, Phone matching: `PhoneNumberTests`.
- Wishlist pass, WhatsApp store and Known risks: `WhatsAppStoreTests` (phone
  and `@lid` chats, newest message beats stale chat row, received message is
  not a wish, chat in `-wal`).
- Wishlist pass, Order, Card, Export, Effect on existing commands:
  `WishlistTests`.
- Ignore groups, Storage: `IgnoreConfigTests`.
- Ignore groups, Rules and Command (hiding, review/export unaffected,
  checkbox picker model and frame width): `WishlistTests`.

## Evidence

- Wishlist reserved names, case-insensitive: `Wishlist.swift`,
  `WishlistGroups.isReserved`.
- Store open modes: `WhatsApp.swift`, `SQLiteReader.open`;
  `ModificationDates.swift`, `read(path:)` (never `immutable=1`).
- Diwali window: `WhatsApp.swift`, `DiwaliWindow.lastYear`.
