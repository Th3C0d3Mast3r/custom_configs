# Sofle/rev1

This is the repo that stores the keymaps for my split `sofle/rev1` that I made, with the help of my friend. Check the below keymap images for the different version of the keymaps *(the latest version is the one that is present on my keyboard)*.

## KEYMAPS
### `v1.0`
![Layer0](../assets/sofle_v1_L0.png)
![Layer1](../assets/sofle_v1_L1.png)

## CURRENT STATUS
*(as of 23rd December, 2026)*

| Half | Firmware on it | Notes |
|---|---|---|
| **Left** | [`sofle_rev1_layout_2026-10-02.json`](./sofle_rev1_layout_2026-10-02.json) | USB **always** goes here |
| **Right** | Older firmware | Only sends its key presses to the left half, so its own keymap is not used |

**Controller**: Pro Micro (USB-C), `ATmega32U4`, Caterina bootloader- one on each half.

### Keys not working (left half)
These are mostly **hardware-level** problems, not the keymap:

| Key | Position | What is known |
|---|---|---|
| `Space` | Small thumb key, just before the big thumb key | Dead on both the old and the new firmware |
| `Shift` | Outermost key of the thumb row | Was already dead before this flash |
| `Delete` | Outermost key, left of `Z` | Was already dead before this flash |

Every other key in their rows and columns works, so the controller and the shared lines are fine. That leaves the switch, its solder joints, or the diode of each key.

- **For now**: use `Space` on the right half (both thumb keys) and the right `Shift`.
- **To fix** *(unplug the USB first)*:
  - [ ] Check the switch for a bent pin, and reseat it if it is hot-swap
  - [ ] Try a known working switch in that place
  - [ ] Reheat the switch and diode solder joints
  - [ ] Replace the diode if it is still dead

### Missing in this keymap
There is no `-`, `=`, `[`, `]` or `\` on either layer. Also, the left big thumb key is the **only** `Enter`, and holding it is the only way to reach Layer 1- so keep that in mind before remapping it.

## HOW TO FLASH NEW KEYMAPS
This is very essential- how to load the new keymaps to the sofle.

> [!TIP]
> Never done this before? Follow the full **[flashing guide](./FLASHING_GUIDE.md)**, with every step from the start. The below is the short version, for my own keyboard.

> [!WARNING]
> **Never plug or unplug the TRRS cable while the USB is connected.** It carries power, and can short the controller. Always remove the USB first.

> [!IMPORTANT]
> Flash only the **LEFT** half for a keymap change. The keymap is read from the half that has the USB. When the new firmware was on both halves, they stopped talking to each other (the exact reason is not known); it worked with the new one on the left and the older one on the right.

### 1. Make and compile
1. Make the keymap on [QMK Configurator](https://config.qmk.fm/#/sofle/rev1/LAYOUT) and download the `.json`.
2. Install **QMK MSYS** and **QMK Toolbox** from [here](https://qmk.fm/toolbox). For the setup, check- [link#1](https://youtu.be/z4gDNtQnBYg?si=HAUOF_5rruXUrviC) | [link#2](https://youtu.be/fuBJbdCFF0Q?si=3ZEfsf761t87SAJM)
3. Open QMK MSYS and compile it. The `.hex` gets saved in the `qmk_firmware` folder:

```bash
cd ~/qmk_firmware
qmk compile "/c/path/to/keymap.json"
```

### 2. Put the left half in bootloader mode
There is no reset button on this build. Bridge the two **RESET** holes below the controller (`RST` and `GND`) with metal tweezers, **twice, quickly**. Do not touch `VCC`.

- A new COM port shows up in Device Manager *(it was `COM12` for me)*.
- It stays for only **~8 seconds**, and then the old firmware starts again. So keep the flash command ready **before** the reset.
- Resetting alone does not erase anything.

### 3. Flash and verify
Close QMK Toolbox, type this in QMK MSYS with your own COM port and file name, do the reset, and then press Enter:

```bash
avrdude -p atmega32u4 -c avr109 -P COM12 -U flash:w:your_keymap.hex:i
```

It is done only when it says **`bytes of flash verified`**.

> [!NOTE]
> QMK Toolbox (with Auto-Flash) can do this too, but do not trust its `Flash complete` alone. It showed that once, and the new keymap was not on the chip. Look for the `verified` line, and check that the correct `.hex` is selected.

### 4. Test
1. With the USB unplugged, connect the TRRS to both halves, and then the USB to the **LEFT** half.
2. Test the keys on both halves, the thumb keys, and Layer 1 (hold the left big thumb).

### If something goes wrong
| Problem | What to do |
|---|---|
| `programmer is not responding` | The 8 seconds ran out- reset and try again |
| Red lights keep blinking, and the half does not type | It is looping into the bootloader. Unplug the USB, wait 10 seconds, plug it back |
| One half alone types the wrong side's letters | Normal. The half with the USB acts as the left one |
| Other half glows but does not type | Glowing only means power. Remove the USB, reseat the TRRS, and try again. If still dead, put the older firmware back on the right half |
| Compile fails with `lib/lufa/LUFA/makefile: No such file` | The QMK submodules are incomplete. Run `qmk git-submodule` |

### Going back to the old firmware
The backups are on my laptop in the `qmk_firmware` folder, and not in this repo:
- `sofle_left_old_app_only.hex`- the older firmware, safe to flash on either half.
- `sofle_left_backup_*.hex` and `sofle_right_backup_*.hex`- full chip copies **with the bootloader**. Do not flash these directly.

## KEYCAPS LINK
Well, if you liked the current setup that I have *(as uploaded and seen in the above image)* - here is the current keycap theme, and its link to buy:-
- **THEME**:- Evangelion
- **LINK**:- 
- **KEYCAP COST**:- ~1600INR

