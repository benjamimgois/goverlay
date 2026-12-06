# bgmod — Agent Context & Architecture

`bgmod` is a native compiled Free Pascal wrapper (`bgmod.lpr`) designed to replace the legacy `fgmod` bash script inside GOverlay. It intercepts game execution arguments, configures environment variables, handles Wine DLL overrides, manages upscale plugins, and executes the target game.

## Architecture & Workflow

1. **Resolution**: On startup, it resolves the target game directory from execution arguments, Lutris game IDs, or `STEAM_COMPAT_INSTALL_PATH`.
2. **Configuration**: It parses configuration values and environment variables from `bgmod.conf`.
3. **Upscaler Setup**: If OptiScaler is toggled, it backs up original system/game DLLs, copies dynamic link libraries (`OptiScaler.dll`, XeSS, FidelityFX, fake-nvapi), and sets up the plugins directory.
4. **Execution**: Exports active environment variables and launches the target game subprocess using `execvp`.

---

## Key Files & Structure

| File | Type | Purpose |
|---|---|---|
| `bgmod` | Binary | Main compiled wrapper executable. |
| `bgmod-uninstaller` | Binary | Native uninstaller. Restores backed up files and cleans game folders. |
| `bgmod.conf` | INI Config | Configuration file containing `[Config]`, `[Env]`, and `[Launchers]` sections. |

---

## Configuration Format (`bgmod.conf`)

`bgmod.conf` is stored next to the wrapper binary (either globally or inside game-specific config directories).

### `[Config]` Section
- `GOVERLAY_MANGOHUD` (0/1): Toggles MangoHud overlay.
- `GOVERLAY_VKBASALT` (0/1): Toggles vkBasalt overlay.
- `GOVERLAY_VKSUMI` (0/1): Toggles vkSumi color grading post-processor.
- `GOVERLAY_OPTISCALER` (0/1): Toggles OptiScaler.
- `GOVERLAY_TWEAKS` (0/1): Toggles Proton tweaks and env vars.
- `DLL` (string): Target DLL name to load (default: `dxgi.dll`).
- `PRESERVE_INI` (true/false): Toggles persistence of `OptiScaler.ini`.

### `[Env]` Section
Standard environment variables to export before running the game (e.g. `PROTON_ENABLE_HDR=1`).

### `[Launchers]` Section
Dynamic rules to match launcher EXEs and redirect them to target game EXEs.
Format: `GameSubstring = LauncherEXE|ActualGameEXE`
Example:
```ini
[Launchers]
Cyberpunk 2077 = REDprelauncher.exe|bin/x64/Cyberpunk2077.exe
Witcher 3 = REDprelauncher.exe|bin/x64_dx12/witcher3.exe
```
If the launchers section or file is missing, the binary falls back to its built-in default launchers list.

---

## Uninstallation Model

The uninstaller `bgmod-uninstaller` resolves the game directory, and:
1. Deletes copied upscaler and overlay DLLs and configuration files.
2. Removes the `plugins/` directory recursively.
3. Restores original game files from `.b` backups.
4. Deletes the wrapper symlinks, wrapper logs, and itself.
5. Supports the `-g` / `--global` flag to clean up the central GOverlay config directory.

---

## Timezone Guard (`tzguard.pas`)

The Free Pascal runtime parses the system timezone file from the `Unix` unit's
initialization section, before the program's `begin` block. FPC 3.2.2 does not
validate that file: a non-TZif or truncated source can abort the wrapper at
startup with `Runtime error 216`/`203`, before any GOverlay code or log line
runs (issue #501). `bgmod`, `bgmod-uninstaller` and `bgmod-splash` therefore
list `tzguard` as their **first** unit, so it runs before the runtime parser.

What the guard does:

1. **Resolve** the effective source, mirroring the runtime order: a `TZ` value
   starting with `:` (absolute, or relative to `TZDIR`/`/usr/share/zoneinfo`),
   then the first line of `/etc/timezone`, then `/etc/localtime`, then
   `/usr/lib/zoneinfo/localtime`. A `TZ` value without `:` is a POSIX rule
   string that the runtime ignores, so the guard ignores it too.
2. **Validate** the candidate as a TZif file: 44-byte header, `TZif` magic,
   header counts bounded by the real file size, every `isdst` byte `0` or `1`,
   and no `ttisstdcnt`/`ttisgmtcnt` larger than `typecnt` (FPC writes those
   arrays past `types` otherwise).
3. **Substitute** a safe source when validation fails, in order:
   `/usr/share/zoneinfo/UTC`, `/usr/share/zoneinfo/Etc/UTC`,
   `/usr/lib/zoneinfo/UTC`, the 51-byte embedded minimal UTC TZif written to
   `$TMPDIR/goverlay-utc.tzif`, and finally the non-existent path
   `/nonexistent/goverlay-timezone` (a failed open makes the runtime bail out
   safely instead of reading the original file).
4. **Set `TZ`** to `:<absolute chosen path>` so the runtime reads exactly the
   file that was validated, and append one line to `/tmp/bgmod.log` (or the
   matching uninstaller/splash log): `tzguard: source=<origin>:<path>
   accepted` or `... rejected=<reason> fallback=<path>`.

When the original source is valid, local log timestamps are preserved. When a
fallback is used, timestamps are in the fallback zone (UTC) — startup safety
wins over timestamp accuracy.

`bgmod` restores the original `TZ`/`TZDIR` in the environment it passes to the
game, so the guard never changes the game's timezone.

---

## Logging
Execution logs are written to:
1. `/tmp/bgmod.log` (wrapper) and `/tmp/bgmod-uninstaller.log` (uninstaller).
2. Central GOverlay logs directory: `~/.local/share/goverlay/logs/[Game Name]/bgmod.log`.

Game directories remain clean and free of log files to ensure compatibility with anti-cheat software and integrity checkers.
