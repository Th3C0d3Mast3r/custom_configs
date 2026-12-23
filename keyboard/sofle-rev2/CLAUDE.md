# Sofle: notes for Claude

Read [README.md](README.md) first: it has the current firmware on each half, the dead keys and the full steps.

## Facts
- QMK target is `sofle/rev1` (the folder name says rev2, ignore it). Pro Micro, ATmega32U4, Caterina bootloader `2341:0037`; running keyboard is `FC32:0287`.
- USB goes in the **left** half. That half supplies the keymap; the right one only reports key presses.
- Known good state: new keymap on the left, older firmware on the right. With the new build on both halves the link failed, cause unknown. **Do not flash the right half unless the user asks.**
- Dead keys on the left half (small thumb `Space`, outer `Shift`, `Delete`) are hardware faults. Do not debug them as firmware.
- `~/qmk_firmware` is the QMK checkout; the backups are there too. `sofle_left_old_app_only.hex` is the safe rollback. Never write the `*_backup_*.hex` files, they contain the bootloader.

## Flashing a new keymap
1. Do not change the user's layout unless asked. Do warn if it has no `Enter`, or no way to reach a layer.
2. Compile in QMK MSYS (`C:\QMK_MSYS\usr\bin\bash.exe -l script.sh`, with `MSYSTEM=MINGW64`): `cd ~/qmk_firmware && qmk compile "<keymap.json>"`. It takes about 3 minutes. Put the commands in a script file: the Windows username has a space, and inline quoting breaks.
3. Get the user's OK, then run `flash.ps1` **in the background** and check that it printed `ARMED`:
   `powershell -ExecutionPolicy Bypass -File flash.ps1 -Hex "<file.hex>"`
4. **Only then** tell the user to reset: bridge `RST` and `GND` twice with tweezers, and leave it alone for 30 seconds. The window is about 8 seconds, so a reset before the script is armed does nothing.
5. Report success only on `RESULT: VERIFIED`. QMK Toolbox's "Flash complete" has been wrong before. `-VerifyOnly` checks a chip without writing.
6. Ask the user to test both halves, the thumb keys, and Layer 1. Then update the status table in the README.

## Safety and gotchas
- USB out **before** the TRRS cable goes in or out, every time.
- One half on its own acts as the left one, so the right half types left-side letters. That is normal.
- Blinking red lights with no typing means it is looping into the bootloader: unplug USB, wait 10 seconds, replug.
- Lights on the other half only prove power, not data.
