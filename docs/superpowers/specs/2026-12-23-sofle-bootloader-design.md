# Sofle Bootloader: design

Location: `keyboard/sofle-bootloader/`. Status: approved in chat on 2026-12-23, with two additions from the user (save the config already on the keyboard; small two-phase Docker image).

## Why
Putting a new keymap on a Sofle needs QMK, a compiler, a flashing tool and good timing. This app turns it into one guided page that anyone can start with Docker.

## Goals
- Guided steps: pick the board, unplug USB then TRRS, plug USB into the left half, upload JSON or layer images, check the keys, get the firmware, flash.
- **Save the config already on the keyboard** before anything is written, and offer to restore it.
- Say "done" only after the chip has been read back and matches.
- Final image holds only what runs: no shell, package manager, compiler or dev tools.
- Everything stays on the user's computer.

## Non-goals (first version)
- Other keyboards; one-click flashing for boards other than Pro Micro types.
- Custom QMK code, macros or lighting effects. Keycodes the firmware cannot do are rejected by name.
- Flashing the right half.

## Would make it a failure
- Writing over the bootloader, writing without a saved backup, or claiming success without a check.
- Silently flashing a misread image.

## Constraints
- Docker on Windows cannot easily reach USB, so the **browser** flashes through Web Serial (desktop Chrome or Edge).
- Web Serial needs `localhost` or HTTPS. If Docker runs in a VM, open the page inside the VM with the USB device passed to it, or forward the port so the host sees it as `localhost`.
- The Caterina bootloader stays open for about 8 seconds, so reset comes last.
- The new build on both halves broke the split link once (cause unknown). Only the left half is flashed.

## Approaches
| Approach | Trade-off |
|---|---|
| Compile QMK for every request | Any QMK feature, but the running image needs a shell, make, Python and gcc. Conflicts with the small image. |
| **Compile once in the build phase, swap the keymap later (chosen)** | Instant, tiny final image. Limited to features compiled in, and to 8 layers. |
| Use QMK's online compile service | Small, but sends layouts to a third party and needs internet. |

The swap works because the keymap is one block of 16-bit keycodes. A template is compiled with marker values, and the build records where they landed. The build fails if they are not found exactly once.

## Parts
- **Build phase:** compile the templates from a pinned QMK commit, collect the web files and image-reading data, build a static file server.
- **Final image:** `FROM scratch`, one server binary plus static files, non-root, read-only, health check built into the binary.
- **Web app:** plain JavaScript modules, no framework. Separate modules for keycodes, layout checks, firmware patching, image reading, the bootloader protocol and the page.

## Boards
| Board | Upload |
|---|---|
| Pro Micro and other ATmega32U4 with Caterina | One click |
| RP2040 in Pro Micro shape | `.uf2` to drag onto the `RPI-RP2` drive; marked as not tested on hardware |

## Flow and rules
1. Board → 2. Cables (USB out before TRRS) → 3. USB in left → 4. Upload → 5. Check and fix → 6. Ready → 7. Back up, write, verify.
- The check screen draws every layer. Any key can be edited. Unsure image readings are highlighted and must be confirmed.
- Warnings: no Enter, a layer that cannot be reached, a layer with no way back.
- Backup: the whole application area is read twice, both reads must match, and it is saved as a dated `.hex` that is safe to write back. The bootloader area is never written.
- If the backup fails, writing stays blocked.
- If the 8-second window closes, the page asks for another reset and carries on.

## Testing
- Unit tests for keycodes, patching, hex handling and checks.
- The bootloader protocol against a simulated chip, including dropped connections and bad writes.
- Patched firmware compared with the real QMK build of the user's October layout.
- Image reading against the two layer pictures in `keyboard/assets`.
- The page in a browser. The Docker build where Docker is available. A real flash, with the user.
