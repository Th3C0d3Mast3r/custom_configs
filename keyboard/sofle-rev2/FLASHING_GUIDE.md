# Flashing a Sofle with the QMK tools

A start to finish guide, for someone who has a Sofle and a new layout, but has never flashed a keyboard before. The steps are for Windows.

**The short version**

1. Make the layout on QMK Configurator, and download the `.hex`.
2. Unplug the USB, then remove the TRRS cable. Plug the USB into the left half.
3. Start the flash command. It waits for the keyboard.
4. Reset the left half.
5. Look for `bytes of flash verified`. Done.

- [Words used here](#words-used-here)
- [Step 0: Check your board](#step-0-check-your-board)
- [Step 1: Install the tools](#step-1-install-the-tools)
- [Step 2: Make the layout](#step-2-make-the-layout)
- [Step 3: Get the firmware file](#step-3-get-the-firmware-file)
- [Step 4: Prepare the keyboard](#step-4-prepare-the-keyboard)
- [Step 5: Save the old firmware](#step-5-save-the-old-firmware-optional)
- [Step 6: Flash it](#step-6-flash-it)
- [Step 7: Test it](#step-7-test-it)
- [Troubleshooting](#troubleshooting)

---

## Words used here

| Word | Meaning |
|---|---|
| **Layout / keymap** | Which key does what. Saved as a `.json` file |
| **Firmware** | The program that runs on the keyboard, with your layout inside it. A `.hex` file for a Pro Micro |
| **Flashing** | Writing the firmware to the keyboard |
| **Bootloader** | A small program on the chip that accepts new firmware. It opens for a few seconds after a reset |
| **TRRS cable** | The audio-like cable that joins the two halves |

## Step 0: Check your board

Look at the controller, the small board with the USB port, and read the text on its biggest chip.

| Text on the chip | Common boards | Can you follow this guide? |
|---|---|---|
| `MEGA32U4` | Pro Micro and its clones | **Yes** |
| `MEGA32U4` | Elite-C | Yes, but it usually shows up as `Atmel DFU`, not `Caterina`. Use QMK Toolbox (Method B) |
| `RP2040` / `RP2-B2` | Elite-Pi, KB2040, Helios, Liatris | Only Steps 0 to 2. See [RP2040 boards](#rp2040-boards) |
| `nRF52840` | nice!nano | No. It uses ZMK, not QMK |

Also check which Sofle you have, as the wrong one gives you the wrong firmware:

| Sofle | Pick this in QMK |
|---|---|
| v1, v2, or RGB | `sofle/rev1` |
| Bought from Keyhive | `sofle/keyhive` |
| Choc | `sofle_choc` |
| Pico | `sofle_pico` |

## Step 1: Install the tools

| Tool | What it does | Link |
|---|---|---|
| **QMK Configurator** | Makes the layout and the firmware. Runs in the browser, nothing to install | [config.qmk.fm](https://config.qmk.fm/#/sofle/rev1/LAYOUT) |
| **QMK MSYS** | A terminal with every QMK command ready | [msys.qmk.fm](https://msys.qmk.fm/) |
| **QMK Toolbox** | An app with buttons for flashing. Also installs the drivers | [Releases page](https://github.com/qmk/qmk_toolbox/releases) |

1. Install both QMK MSYS and QMK Toolbox.
2. Open QMK Toolbox once. If it asks to install drivers, say yes.
3. Open QMK MSYS and run this once. It downloads QMK, so it can take a while. Say `y` to its questions:

```bash
qmk setup
```

4. Check that all is well:

```bash
qmk doctor
```

## Step 2: Make the layout

1. Open [QMK Configurator](https://config.qmk.fm/#/sofle/rev1/LAYOUT), and check that the keyboard says `sofle/rev1`.
2. Already have a `.json`? Import it. Otherwise, start from the default one.
3. Drag keys onto the layout. Use the layer numbers on the side to fill the other layers.
4. Give the keymap a name **without spaces**.
5. **Download the `.json` and keep it safe.** It is the only file you can edit later.

**Check these before going ahead:**

- [ ] There is an `Enter`, `Space`, `Backspace` and `Shift`
- [ ] The symbols you need are there, such as `-`, `=`, `[`, `]` and `\`
- [ ] Some key takes you to each extra layer, such as `MO(1)` or `LT(1, KC_ENT)`
- [ ] There is a way back to Layer 0. `MO` and `LT` go back on their own when released

> [!TIP]
> Put `QK_BOOT` on an extra layer. Pressing it opens the bootloader, so next time you would not need the reset pins.

## Step 3: Get the firmware file

**Option 1, the easy one:** press **Compile** in QMK Configurator, wait for it to finish, and download the firmware `.hex`.

**Option 2, on your own laptop:** in QMK MSYS, run:

```bash
cd ~/qmk_firmware
qmk compile "/c/Users/YourName/Downloads/my_layout.json"
```

`C:\Users` is written as `/c/Users` here. Keep the quotes, in case there is a space in the path. The `.hex` is saved in the `qmk_firmware` folder.

## Step 4: Prepare the keyboard

> [!WARNING]
> **Never plug or unplug the TRRS cable while the USB is connected.** It carries power, and a wrong contact can damage the controllers.

1. **Unplug the USB.**
2. Remove the TRRS cable.
3. Plug the USB into the **left** half. Use a data cable, not a charge-only one.

**Find how to reset it:**

- **Has a reset button:** press it twice, quickly.
- **No button:** use metal tweezers to touch the `RST` and `GND` pins together, twice, quickly. Some boards have two holes marked `RESET` for this. Stay away from `VCC`.

Do not reset yet. The bootloader stays open for only **about 8 seconds**, so the tool has to be ready first. A reset alone does not erase anything.

## Step 5: Save the old firmware (optional)

If you still have the old `.json`, that is your best backup, and you can skip this step.

To copy what is on the chip, you need its COM port. Open **Device Manager > Ports (COM & LPT)**, reset the keyboard, and note the port that appears for a few seconds. Then type this in QMK MSYS with your port, **reset the keyboard, and press Enter right away**:

```bash
avrdude -p atmega32u4 -c avr109 -P COM12 -U flash:r:old_firmware.hex:i
```

> [!CAUTION]
> This copy also has the bootloader inside it. Keep it as a record, but do not flash it back as it is.

## Step 6: Flash it

### Method A: QMK MSYS (recommended)

It waits up to 10 minutes for the keyboard and finds the COM port by itself.

1. Close QMK Toolbox, so that both do not fight over the port.
2. Run this, with your own file:

```bash
qmk flash "/c/Users/YourName/Downloads/my_layout.hex"
```

3. Wait for `Please reset your keyboard into bootloader mode now!`
4. **Now reset the left half.**
5. Do not touch anything until it finishes. It takes a few seconds.
6. Look for this line:

```text
avrdude: 20110 bytes of flash verified
```

The number will differ. **If the word `verified` is not there, it did not work.** Run it again.

### Method B: QMK Toolbox (with buttons)

1. Press **Open** and choose your `.hex`. **Read the file name again.** Picking an old file is an easy mistake.
2. Set the MCU to `ATmega32U4`.
3. Tick **Auto-Flash**.
4. Reset the left half.
5. Wait for it to finish, then untick **Auto-Flash**.

> [!IMPORTANT]
> Do not trust `Flash complete` alone. It showed that for me once, and the new layout was not on the keyboard. Look for the `verified` line, and test the keys.

### What about the right half?

The layout comes from the half that has the USB, so for a layout change, **flashing the left one is enough**.

Flash the right half only if it is a new build or its firmware is broken. Use the same file and the same steps, with the USB in the right half. If both halves worked before, leave the right one alone.

> [!NOTE]
> On my keyboard, the halves stopped talking when both had the new firmware. It worked with the new one on the left and the older one on the right. I do not know the exact reason.

## Step 7: Test it

1. **Unplug the USB.**
2. Connect the TRRS cable to both halves, and push it in fully.
3. Plug the USB into the **left** half.
4. Test every key, on a site such as [this one](https://www.onlinemictest.com/keyboard-test/):
   - [ ] Left half
   - [ ] Right half
   - [ ] Thumb keys
   - [ ] Every extra layer
   - [ ] Both knobs

From now on, the USB always goes in the left half.

## Troubleshooting

| Problem | What to do |
|---|---|
| Nothing happens on reset | Try the double reset faster. Then try another USB cable, as many only charge |
| Toolbox shows `NO DRIVER` | **Tools > Install Drivers** in QMK Toolbox |
| `programmer is not responding`, or the port is not found | The 8 seconds ran out. Start the command first, then reset |
| `Access is denied` on the COM port | Another app is using it. Close QMK Toolbox and any serial monitor |
| It says complete, but the old layout is still there | Wrong file, or it was not written. Check the file name and flash with Method A |
| Right half types left-side letters when alone | Normal. The half with the USB acts as the left one |
| Letters are on the wrong sides, with both connected | The USB is in the right half. Move it to the left |
| Other half glows, but does not type | Glowing only means power. Unplug the USB, push the TRRS in again. Try another cable, with **3 black rings** on the plug |
| Lights keep blinking, and nothing types | It keeps going back to the bootloader. Unplug the USB, wait 10 seconds, plug it back |
| One key is dead, but the others work | Mostly hardware. Check the switch, its solder joints and its diode |
| Compile fails with `lib/lufa/... No such file` | Run `qmk git-submodule` in the `qmk_firmware` folder |
| Compile says the firmware is too large | Turn off features you do not use, such as OLED or mouse keys |

**Did it stop in the middle?** Do not panic. The bootloader is separate from the layout and normally survives, so reset and flash again.

## RP2040 boards

These need a `.uf2` file, and appear as a USB drive.

1. Compile for them in QMK MSYS:

```bash
cd ~/qmk_firmware
qmk compile -e CONVERT_TO=rp2040_ce "/c/Users/YourName/Downloads/my_layout.json"
```

2. Hold **BOOT** while plugging in the USB. A drive called `RPI-RP2` appears.
3. Copy the `.uf2` file to it. The drive disappears by itself, and it is done.

`rp2040_ce` is for boards that follow the Pro Micro RP2040 CE pinout. Check the [converter list](https://docs.qmk.fm/feature_converters) for yours. Use the same kind of controller in both halves. *(I have not tried this one on my own keyboard.)*

## More reading

- [QMK: flashing and bootloaders](https://docs.qmk.fm/flashing)
- [QMK: setting up](https://docs.qmk.fm/newbs_getting_started)
- [Sofle build guide](https://josefadamcik.github.io/SofleKeyboard/build_guide.html)
- [My layout and current status](./README.md)
