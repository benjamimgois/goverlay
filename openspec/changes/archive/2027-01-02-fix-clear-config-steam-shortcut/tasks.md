# Tasks

## 1. Preserve Steam shortcut integration assets

- [x] 1.1 Extend `CleanDirectoryWithPreservedBackups` with exact preserved-file skipping for `goverlay-steam-launch.sh` and `goverlay.png`
- [x] 1.2 Add `PreserveSteamShortcutAssets` and call it during Clear Configuration cleanup
- [x] 1.3 Add logic regression test covering preservation of Steam wrapper/icon alongside removal of config and payload files

## 2. Verification and Deck repair

- [x] 2.1 Run `make test-logic` (record unrelated `mangohud-server` failure) and `make goverlay`
- [x] 2.2 Restore missing `~/.local/share/goverlay/goverlay-steam-launch.sh` and `goverlay.png` on the Steam Deck
- [x] 2.3 Rebuild and deploy updated AppImage to `/home/deck/AppImages/goverlay.appimage`
