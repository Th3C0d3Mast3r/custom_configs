# Sofle Bootloader Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A guided local web page that turns a Sofle layout (JSON or layer images) into firmware, saves what is on the keyboard, flashes the left half and verifies it.

**Architecture:** The Docker build phase compiles QMK templates once and records where the keymap sits. The final `scratch` image serves static files. The browser does everything else: reads the layout, patches the template, and talks to the bootloader over Web Serial.

**Tech Stack:** Plain JavaScript modules, `node --test`, tesseract.js (served locally), Go static server, QMK, Docker.

**Spec:** `docs/superpowers/specs/2026-12-23-sofle-bootloader-design.md`

## Global Constraints
- All paths below are under `keyboard/sofle-bootloader/`.
- Final image: `FROM scratch`, no shell, package manager, compiler or dev tools; non-root; works with a read-only filesystem.
- No network requests from the page except to its own server.
- QMK pinned to commit `38815db7`. Target `sofle/rev1`. 8 layers, 10 x 6 matrix, 60 keys per layer.
- ATmega32U4: application area `0x0000`-`0x6FFF`. Nothing at `0x7000` or above is ever written. Page size 128 bytes. Signature `1E 95 87`.
- Bootloader USB filters: `2341:0036`, `2341:0037`, `1B4F:9205`, `1B4F:9206`, `2A03:0036`, `2A03:0037`.
- Only the left half is flashed. Writing stays blocked until a backup is saved.
- Commit only when the user asks.

## Review Focus
- Port vanishes in the middle of a write: page asks for another reset, starts the write again, and never shows success early.
- JSON from another keyboard, or with a layer that does not have 60 keys: rejected with a plain reason.
- An image with the wrong crop, scale or theme: unsure keys are flagged, never guessed silently.
- Browser without Web Serial, or a page opened on a plain-HTTP address that is not `localhost`: explains why, and still offers the firmware download.
- User picks the wrong serial device: signature check fails before anything is erased.

---

### Task 1: Firmware templates
**Files:** Create `firmware/make_template.py`, `firmware/build.sh`, `firmware/test_make_template.py`

**Interfaces:** Produces `web/firmware/manifest.json`:
`{"qmk": string, "layers": 8, "matrix": [[row, col] x 60], "boards": {"promicro": {"file", "format": "hex", "offset"}, "rp2040": {"file", "format": "uf2", "offset"}}}`, and `web/keycodes.json`: `{name: number}` including aliases.

- [ ] Test: `find_block(image: bytes, block: bytes) -> int` returns the offset of a single match, and raises `ValueError` for zero or two matches.
- [ ] Implement `make_template.py`: emit a keymap with 480 distinct marker values, find them in the built firmware, write the manifest and keycodes from QMK's own data files.
- [ ] `build.sh` compiles the ATmega32U4 `.hex`, then the RP2040 `.uf2` with `CONVERT_TO=rp2040_ce`.
- [ ] Run in QMK MSYS. Expected: both files, and the `.hex` application under 28672 bytes. If the RP2040 build cannot run here, it is checked in Docker (Task 8).

### Task 2: Keycodes and layout checks
**Files:** Create `web/js/keycodes.js`, `web/js/layout.js`, `test/layout.test.js`

**Interfaces:** Produces `encodeKeycode(text, table) -> number` (throws `KeycodeError`), `parseLayout(jsonText, table) -> {name, layers: string[][]}`, `checkLayout(layers) -> [{level: "error"|"warning", layer, message}]`

- [ ] Tests: `KC_A` = `0x0004`; `LT(1,KC_ENT)` = `0x4128`; `MO(1)` = `0x5221`; `LCTL_T(KC_A)`, `LSFT(KC_1)` and `ANY(0x4128)` match QMK; a macro is rejected by name; 59 keys, 9 layers and `keyboard: "planck"` are rejected.
- [ ] Tests: warnings for no Enter, no way to reach a layer, no way back from a `TO()` layer. The user's October layout gives no errors.
- [ ] Implement and run `node --test`.

### Task 3: Hex, UF2 and patching
**Files:** Create `web/js/ihex.js`, `web/js/uf2.js`, `web/js/patch.js`, `test/patch.test.js`

**Interfaces:** Produces `parseHex(text) -> Uint8Array` (application image; throws on a bad checksum or data at `0x7000`+), `writeHex(bytes) -> string`, `patchFirmware(template, board, manifest, codes: number[][]) -> Uint8Array`

- [ ] Tests: hex round trip; bad checksum; bootloader data refused; unused layers become `KC_TRNS` (`0x0001`); only keymap bytes change.
- [ ] Test: the October layout's patched keymap equals the 240-byte keymap in the real compiled `.hex` (small fixture copied into `test/fixtures`).
- [ ] Implement and run.

### Task 4: Bootloader protocol
**Files:** Create `web/js/caterina.js`, `web/js/serial.js`, `test/caterina.test.js`, `test/fake-chip.js`

**Interfaces:** Consumes a transport `{write(bytes), read(n, timeoutMs), close()}`. Produces class `Caterina` with `identify()`, `readApp(onProgress) -> Uint8Array`, `writeApp(image, onProgress)`, `verifyApp(image) -> {ok, firstBad}`, `exit()`; and `WebSerialTransport`.

- [ ] Commands: `S`, `s`, `b`, `P`, `A` (word address), `g`, `e`, `B`, `L`, `E`. Check software id `CATERIN` and the signature before any erase.
- [ ] Tests on the fake chip: full read, write and verify; wrong signature means no erase; a dropped port throws `ConnectionLost`; a corrupted byte fails the check with its address; an image over 28672 bytes is refused.
- [ ] Implement and run.

### Task 5: Reading layer images
**Files:** Create `web/js/geometry.js`, `web/js/ocr.js`, `web/js/labels.js`, `test/labels.test.js`, `test/ocr.test.js`

**Interfaces:** Produces `readLayer(imageData) -> [{keycode: string|null, confidence, text}] x 60`, `labelToKeycode(text, position) -> {keycode, confidence}`

- [ ] Find the key caps by their shape, match them to the 60 known positions, crop and enlarge each one, then read it. Arrow symbols are matched by shape, not as text.
- [ ] Tests: `Back Space`, `LT 0 Space`, `Bright ▲` and `! 1` map correctly; unknown text gives `null`.
- [ ] Test on both images in `keyboard/assets`, compared with the October JSON. Target: every wrong answer is flagged as unsure, and at least 54 of 60 keys right per layer.

### Task 6: The page
**Files:** Create `web/index.html`, `web/style.css`, `web/js/app.js`, `web/js/board-view.js`, `web/js/flash-flow.js`, `test/flash-flow.test.js`

**Interfaces:** Consumes Tasks 1-5. Produces `FlashFlow` with states `idle, waitReset, backingUp, needReset, writing, verifying, done, failed`.

- [ ] Tests: writing cannot start without a backup; the two backup reads must match; a lost port goes to `needReset`; `done` only follows a passed check; restore uses the same path.
- [ ] Build the seven steps from the spec. The device picker opens first, then the page says "reset now", because the board shows up for only about 8 seconds.
- [ ] The backup downloads as `sofle-backup-<date>.hex` and can be chosen later to restore.
- [ ] Use the frontend-design skill for the look. Check at phone and desktop widths, by keyboard, and in light and dark.

### Task 7: Server and Docker image
**Files:** Create `server/main.go`, `server/main_test.go`, `server/go.mod`, `Dockerfile`, `.dockerignore`, `compose.yaml`

- [ ] Server: static files embedded in the binary, port 8080, strict Content-Security-Policy, `-health` flag for the health check. Tests for the headers, a missing file and the health check.
- [ ] Build phase: QMK templates, unit tests, vendored image-reading files, static Go binary. Final phase: `FROM scratch`, `USER 65532`, only the binary.
- [ ] `compose.yaml`: `127.0.0.1:8080:8080`, `read_only: true`, all capabilities dropped, `no-new-privileges`.

### Task 8: Full check and docs
**Files:** Create `README.md`; modify `keyboard/sofle-rev2/README.md` (one link)

- [ ] Run every test, and go through the page in a browser with the JSON and with the images.
- [ ] Where Docker is available: build, start, open the page, confirm that running `sh` in the container fails, and list the image's size and files.
- [ ] With the user: back up, flash and verify the left half.
- [ ] README: start command, supported boards, how to open the page when Docker runs in a VM, how to restore a backup, limits.
