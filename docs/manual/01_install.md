# 1. Install and permissions

This chapter gets the tool built, installed and allowed to read your contacts.
The chapters after it assume this is done.

## Build and install

You need macOS 13 or later and Swift 6 (Xcode or the command line tools).

```sh
swift build -c release
ln -sf "$PWD/.build/release/contacts-organizer" ~/.local/bin/contacts-organizer
```

`~/.local/bin` must be on your PATH. The link points at the build output, so to
update, pull and run `swift build -c release` again.

## Contacts permission

macOS grants Contacts access to the **terminal app**, not to this program. The
first run asks; approve it.

If you denied it before, no prompt appears. Either switch your terminal on
under System Settings → Privacy & Security → Contacts, or clear the old choice:

```sh
tccutil reset AddressBook
```

## Cards with a note

A card that has a **note** cannot be saved by this program directly: since
macOS 13 the note field needs an entitlement only Apple grants, and the save
fails with `Cocoa error 134092`. For those cards the tool asks Contacts.app to
make the change instead, and says so:

```
  → Bike and Vehicles  (via Contacts.app: this card has a note)
```

That hand-off runs `osascript`, so the terminal also needs Automation
permission: System Settings → Privacy & Security → Automation, then switch
Contacts on under your terminal. Nothing else uses Contacts.app.

## Something is wrong

Run `contacts-organizer doctor`. See [Other commands](04_commands.md#doctor).

______________________________________________________________________

[Back to contents](README.md) · [Next: Triage: filing contacts](02_triage.md)
