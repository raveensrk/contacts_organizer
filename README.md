# contacts-organizer

![Swift](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white)
![Platform](https://img.shields.io/badge/platform-macOS%2013%2B-000000?logo=apple&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-none-4c9a2a)
![Tests](https://img.shields.io/badge/tests-95%20passing-4c9a2a)

Files unsorted iCloud contacts into lists, from the terminal.

![contacts-organizer in a terminal](docs/screenshot.svg)

Contacts that belong to no group are treated as an inbox: the tool walks them
one at a time and you file each into one of your lists. A second walk decides
who gets Diwali wishes.

Only the **iCloud** account is touched. Google, Exchange and "On My Mac"
contacts are ignored — macOS cannot reliably edit their groups.

## Install

```sh
swift build -c release
ln -sf "$PWD/.build/release/contacts-organizer" ~/.local/bin/contacts-organizer
```

macOS 13 or later, no runtime dependencies. Tests: `swift test`.

## Docs

- [User manual](docs/manual/README.md): permissions, every command, keys and
  common tasks.
- [Design](docs/design/README.md): the bible, every rule the tool keeps.
- [Notes](docs/notes/README.md): research, history and plans.
- [AGENTS.md](AGENTS.md): code notes for agents.
