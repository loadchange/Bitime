# 🕰️ Bitime - Binary IoT Smart Clock (Binary BCD IoT Clock)

[English](README.md) | [中文说明](README_CN.md)

Bitime is a minimalist, ultra-slim, screwless 3D-printed desktop binary clock powered by a **Wemos D1 Mini (ESP8266)** microcontroller and an **8x4 WS2812B (NeoPixel) addressable LED matrix**.

It has a built-in **DS3231 precision real-time clock**, so it keeps accurate time through power loss and without any network. Join the clock's `Bitime` hotspot with your phone and the settings page pops up automatically, setting the clock from your phone's time. Wi-Fi is optional: if you configure one, the clock connects once a day for an NTP sync and disconnects right after. The dark-glassmorphism settings page lets you customize LED colors, configure serpentine wiring layouts and invert display axes in real-time.

---

## 🎨 Features

* **Ultra-Slim & Compact**: Optimized hardware stack reducing overall depth to a sleek **18.6mm**.
* **Screwed Back Cover**: Six M2×8 countersunk screws hold the back cover and sit flush with the case: two through each end face into the cover's corner posts, and one in the middle of the top and bottom faces into a beam that spans the cover. They replace the earlier ball-detent snap fit, which turned out to be less reliable.
* **Short-Circuit Protection**: Features a custom PCB carrier (`d1_holder`) with screw-down lids that physically separates the Wemos D1 Mini from the LED matrix, avoiding exposed solder joint contact and providing clean heat dissipation.
* **Accurate Offline Timekeeping**: A temperature-compensated DS3231 (±2–5 ppm, roughly 5–13 s/month) with its own coin cell keeps time through power loss. Phone sync plus an optional daily NTP sync; Wi-Fi stays off the rest of the time.
* **Ultra-Light Web Stack**: Runs a lightweight streaming Web server on the ESP8266, keeping heap RAM usage under 1KB per page load to ensure extreme stability. A captive portal opens the panel automatically when a phone joins the hotspot.

---

## 🔌 Hardware BOM

| Component | Description | Qty | Remarks |
| :--- | :--- | :--- | :--- |
| **Wemos D1 Mini** | ESP8266-based MicroPython development board | 1 | Type-C interface recommended |
| **8x4 LED Matrix** | WS2812B (NeoPixel) individually addressable, 69.8mm x 31.3mm | 1 | Pitch spacing is 8.4mm x 7.8mm |
| **DS3231 RTC Module** | "DS3231 For Pi" mini board (`+ D C NC -` pins, built-in CR927 cell) | 1 | Header must be cut off, see assembly |
| **Connecting Wires** | Thin silicone wires (~3-5cm) | 7 | 3 for the LED matrix, 4 for the DS3231 |
| **Case Body (`case_body.stl`)** | 3D printed shell. Opaque filament recommended | 1 | Features the Type-C slot and 6 countersunk screw holes (2 on each end face, 1 in the middle of the top and bottom faces) (the slot follows the sunken D1 Mini, so **an old case will not fit: reprint it**) |
| **Back Cover (`back_cover.stl`)** | 3D printed lid. Any filament | 1 | Solid 5x5mm corner posts, thickened to 7mm where the screws go, plus a beam across the middle from top to bottom; all six have sideways Ø1.9 × 6.4mm pilot holes for the case screws. The middle of the beam is shallower to leave room for the wires underneath; the posts are 0.2mm longer than the measured height of the carrier and D1 lid, so tightening the screws presses all the internals together (**reprint it**) |
| **Optical Grid (`grid.stl`)** | 3D printed divider. **Black opaque filament required** | 1 | Isolates light between cells to prevent bleeding |
| **Diffuser (`diffuser.stl`)** | 3D printed faceplate. **White/translucent filament required** | 1 | 0.6mm thickness for even light diffusion |
| **Carrier (`d1_holder.stl`)** | 3D printed carrier. Any filament | 1 | Two sunken drop-in boxes for the D1 Mini and the DS3231; from the USB end to the end of the DS3231 box the underside is one flat face sitting directly on the back of the LED matrix (no legs); the tail around the wiring window stays 4mm above the matrix |
| **D1 Mini Lid (`d1_lid.stl`)** | 3D printed lid. Any filament | 1 | An I-shaped plate flush with the carrier top once fitted: a window over the WiFi shield (locator + cooling) with a rim pressing the ESP module board, the two ends span the board ends, 4 corner screws; both header rows stay exposed in wiring channels |
| **DS3231 Lid (`rtc_lid.stl`)** | 3D printed lid. Any filament | 1 | A rounded flat plate covering the whole box, standing about 1.3mm proud of the carrier top once fitted; only a wire opening on the pin side |
| **M2×4 Self-Tapping Screws** | Pan head, Ø3.5 head | 8 | 4 for the DS3231 lid + 4 for the D1 Mini lid; they cut their own thread in the Ø1.9 pilot holes in the carrier, heads fully recessed |
| **M2×8 Countersunk Screws** | 90° flat head, Ø3.8 head | 6 | Case → back cover: 2 through each end face into the corner posts, 1 in the middle of the top and bottom faces into the beam; heads sit flush (about 0.2mm below the surface) and each screw bites 6.0mm |
| **Fit Tests (`rtc_test.stl` / `d1_test.stl` / `usb_test.stl`)** | Optional 3D printed test pieces | 1 each | The DS3231 box section of the carrier, the D1 Mini's USB end (the two edge screws), and the USB end of the case (end wall + Type-C opening); they print quickly so you can test-fit before printing the full parts |

> [!NOTE]
> The DS3231 box is sized for a 14×14mm, 7.0mm-thick module (0.3mm clearance per side) and sinks all the way down to the back of the LED matrix: from the USB end to the end of the DS3231 box, the carrier's underside is a single flat face resting on the matrix. The tail beyond that (the frame around the wiring window at the end away from the USB port) still floats 4mm above the matrix as before, leaving room for the matrix's wires underneath. **This assumes the matrix back is flat (traces/pads only) under the flat part**; if yours has components there, raise `led_gap` (and lower `rtc_floor_t` by the same amount so the parts stay where they are). There is only 7.5mm from the matrix back to the carrier top, so with a 0.9mm floor and a 7mm module the lid stands about 1.3mm proud: it is a rounded flat plate covering the whole box, 1.0mm thick over the module, with two screw tabs underneath that sink into the carrier. The lid's inner face sits 6.9mm above the box floor, so tightening the screws clamps the module by 0.1mm. Board sizes vary between sellers (published outlines range from 14×13.5 to 14×16mm), so measure yours with calipers and, if needed, change `rtc_pcb_x` / `rtc_pcb_y` / `rtc_h` in `binary_clock_case.scad` and re-export `part="d1_holder"` and `part="rtc_lid"`. If the module still moves after test-fitting, raise `press_adj` by 0.1; if the lid won't sit flat or the screws won't seat, lower it.
>
> The D1 Mini box sinks the same way, with a 0.8mm floor (**the matrix back must be flat there too**). The board goes in ESP shield up. Its Type-C receptacle sits on the underside and hangs 3.4mm below the PCB (Type-C + PCB = 4.4mm), making it the lowest point, so the front of the board stands on the Type-C. A 3mm-wide pad sits under the tail at the antenna end. It is 3.6mm tall: the Type-C height plus one 0.2mm layer, because a test fit showed the tail wants to sit slightly higher than the front. Beyond the pad, between the two antenna-end screws, an end wall stands 1.5mm above the screw seats. The whole end face of the board (PCB and ESP module board) butts against it, and the lid is relieved around it. The chips in the middle float. With a 0.4mm nozzle at 0.2mm layers, the floor (0.8mm), the pad top (4.4mm) and the end-wall top (6.2mm above the bed) all land on layer lines, so the slicer does not round them by ±0.1mm. The old 0.9mm floor fell mid-layer. There is no wall at the USB end: the board's end is flush with the end of the carrier and left open, with the case closing it off, so the cable goes in exactly as deep as before. The 5.8mm mid-board thickness is split as bottom chips 2.0 + PCB 1.0 + ESP module board 0.8 + WiFi shield 2.0.
>
> The lid locates the board: it has a window over the WiFi shield, so the shield keys into it and can breathe. The window clears the shield by 0.3mm at the sides and 1.5mm extra towards the antenna (to clear the module's LED). Along the board there is no play: the antenna end of the board butts against the end wall of the box, and the USB-side edge of the window touches the shield, so the board cannot slide when a cable is plugged in or pulled out. If the lid won't drop over the shield, raise `d1_win_usb_clr` by 0.1; a rim around the window reaches down and presses the ESP module board by 0.1mm, and a 3mm-wide bar runs across the full width of the board's USB end, joined to the two USB-end screw tabs, so the whole end of the PCB is held down rather than just its two corners. The bar was made one layer (0.2mm) shorter after a test fit showed the old corner pads pressing too hard. In the model it now sits 0.1mm above the PCB top; if the USB end can still move up and down, raise `d1_usb_press` by 0.1–0.2. The lid is flush with the carrier top; the shield stands about 0.6mm above it, exposed in the window for cooling. The shield size and position (`d1_shield` / `d1_shield_x0`) were estimated from a photo, so check them with calipers before printing. All four screws sit in counterbores with their heads fully recessed, so nothing sticks up above the lid. The two antenna-end screws are beyond the end of the board; the two USB-end screws are centred as far as possible in the 2.85mm side walls (0.2mm off centre, 0.25mm of wall inside the pilot hole and 0.7mm outside). Where these USB-end tabs sit on their seats they start `d1_usb_notch` (0.5mm) outside the box wall. Both the lid and the board can shift about 0.2mm sideways, and without this relief the board edge could end up under a tab and hold one side of the lid up. Their counterbores are open by about 0.3mm on the case-wall side, and the head edge clears the case wall by 0.1mm. The 0.25mm inner skin is thinner than one extrusion line, so turn on "Detect thin wall" when slicing.
>
> **Reprint the case and the back cover.** With the D1 Mini sunk into the carrier, its Type-C receptacle sits about 2.65mm lower (towards the display) than the hole in the old case, so an old case will not fit. The opening now follows the receptacle under the board: the receptacle shell (3.26mm) is the lowest part of the board and sits directly on the 0.8mm D1 box floor. The opening is centred on the shell plus half of `cover_clamp_gap`, then snapped so that its top and bottom edges land on 0.2mm layer lines (the case prints front face down). A test fit with the back cover pressing on the internals showed the receptacle sitting about 0.8mm towards the back of that, so the opening was moved 0.8mm towards the back of the previous print (`usb_conn_z_offset` = 0.97 relative to the model receptacle centre). The result is z = -1.2, edges 7.8 and 12.4mm above the bed. Before the opening edges touch it, the shell can move 0.5mm towards the display or 0.84mm towards the back, and the plug can move 0.875mm sideways. The old 5mm corner posts on the back cover stopped 1.4mm short of the carrier, so the whole stack (diffuser, grid, LED matrix, carrier) could slide 1.4mm towards the back and the Type-C never lined up reliably. The posts now reach down to `cover_clamp_gap` (0.2mm) above the carrier and the D1 lid. In a test fit the cover still stopped about 1.2mm short: the real internals stand about 1.4mm higher than the model (`cover_stack_extra`). The posts are now 5.2mm long, 1.0mm shorter than in that print. That leaves them 0.2mm longer than the real stack (`cover_clamp_gap` = -0.2, a preload). The cover first sits slightly proud, and tightening the countersunk screws draws it home and squeezes everything below it together so nothing rattles. Tighten the six screws a little at a time, alternating. If they won't start, move `cover_clamp_gap` towards 0; if the stack still rattles once they are tight, make it more negative. The screw bosses and the ends of the beam stop at least 0.5mm above the internals, so only the four posts press on them. With the back cover screwed on, the stack is held against the front wall. At the wiring-window end the posts skip the window corners so they don't pinch the LED wires. Y offset: a photo of the new internals in the old case showed the receptacle about 0.7mm right of the old -1.6 hole centre, so it is now -1.0. Print `usb_test.stl` first, push the internals' USB end into it, press them towards the display, and check that the receptacle sits centred and the cable goes all the way in. If it is off, adjust `usb_conn_z_offset` / `usb_hole_y` in 0.2mm steps and re-export `part="case"`.
>
> Print orientation: the carrier now prints **bottom face on the bed**. From the USB end to the end of the DS3231 box the underside is one flat face (the old legs and the gaps between them are filled in solid), and every pocket, screw seat and hole opens upwards. **The only part that needs supports is the tail**: the frame around the wiring window floats 4mm above the bed (about 146mm², 3mm-wide strips), so let the slicer support it or paint supports under it. The wiring window itself still goes all the way through. Both lids have a single flat top face and print face down without supports. Screw holes reuse the sizes test-fitted in the new-s3 project: Ø1.9 pilot for M2×4 self-tapping screws and Ø2.4 clearance; the counterbores are Ø3.9 × 1.6mm deep for Ø3.5 heads, with 1.2mm of material under the head.

---

## 🗺️ Wiring Diagram

Solder 3 wires from the Wemos D1 Mini to the Input pads of the LED matrix (**DIN** side, indicated by arrows pointing inwards):

```text
LED Matrix (Input side)          Wemos D1 Mini
┌─────────────────┐             ┌───────────────┐
│       5V (VCC)  ├────────────>│      5V       │  (Power supply)
│       GND (G)   ├────────────>│      G        │  (Common Ground)
│       DIN (Data)├────────────>│      D4 (GPIO2)│ (Data signal)
└─────────────────┘             └───────────────┘
```

Then connect the DS3231 module (header removed) to the D1 Mini with 4 wires:

```text
DS3231 Module                    Wemos D1 Mini
┌─────────────────┐             ┌────────────────┐
│       +  (VCC)  ├────────────>│      3V3       │  (3.3V only!)
│       D  (SDA)  ├────────────>│      D2 (GPIO4)│  (I2C data)
│       C  (SCL)  ├────────────>│      D1 (GPIO5)│  (I2C clock)
│       NC        │  not used   │                │
│       -  (GND)  ├────────────>│      G         │  (shared with LED GND)
└─────────────────┘             └────────────────┘
```

> [!IMPORTANT]
> 1. Ensure wires are soldered to the **DIN** (Data Input) side of the matrix, NOT the DOUT (Data Output) side.
> 2. Keep the wires relatively short (3-5cm) to prevent cable crowding inside the slim case.
> 3. **Power the DS3231 `+` from 3V3, never 5V.** The module's I2C pull-up resistors are tied to its VCC, so 5V would drive 5V onto the ESP8266 GPIOs (rated 3.6V max).
> 4. The D1 Mini has a single G pad; solder both the LED and DS3231 ground wires there.
> 5. 3V3 is on the opposite header row (at the USB end, next to where 5V is on the other side). Solder it in the wiring channel on the other side of the lid.

---

## 🛠️ Assembly Instructions

Lay the case body face-down on a flat surface, and stack the components from bottom to top:

1. Insert **`diffuser.stl` (White Diffuser)**.
2. Insert **`grid.stl` (Black Optical Grid)**.
3. Place the **LED Matrix** (LED beads facing down into the grid).
4. **Prepare the DS3231**: cut the female header off with flush cutters right at its plastic body, leaving about 1mm of pin. Solder 4 wires to `+ D C -` (leave `NC` unconnected) and the other ends to the D1 Mini per the wiring diagram. Keep the cutters away from the coin cell next to the header to avoid shorting it.
5. Drop the soldered Wemos D1 Mini into the D1 box of **`d1_holder.stl` (Carrier)** **ESP shield up**, with the Type-C end at the open end of the carrier (the board's end flush with the carrier's end). Fit **`d1_lid.stl` (D1 Lid)** so the WiFi shield keys into its window, and drive 4 M2×4 self-tapping screws at the corners. Both header rows stay exposed in the wiring channels beside the lid.
6. Drop the DS3231 into the box on the right side of the carrier **chip side down, battery side up**, with the pin edge facing the D1 Mini. Route the wires out through the lid's wire opening, fit **`rtc_lid.stl` (Lid)** and drive 4 M2×4 self-tapping screws through the counterbores. No glue is needed. The box reaches down to just above the LED matrix, so wires can no longer pass under the carrier at that point: if the 3 LED wires need to reach the far end of the matrix, run them over the carrier and down through the window on its right.
7. Push the **`d1_holder.stl`** into the case body, flat underside down, so it sits directly on the back of the LED board; route the LED board's wires under the floating tail and up through the window at the end away from the USB port.
8. Fit the **`back_cover.stl` (Back Cover)** into the back of the case, press it down until the posts rest on the carrier and the D1 lid, and drive the 6 M2×8 countersunk screws in: 4 through the end faces into the corner posts, 2 through the middle of the top and bottom faces into the beam. The posts hold the internals against the front wall, which keeps the Type-C aligned with the opening.

---

## 💾 Firmware Installation & Flashing

### 1. Prerequisite Tools
Install the serial flasher and MicroPython remote controller via terminal:
```bash
pip3 install esptool mpremote
```

### 2. Flash MicroPython Firmware
1. Connect Wemos D1 Mini to your computer via USB. Identify the port (e.g. `/dev/cu.usbserial-*` on macOS, or `COM*` on Windows).
2. **Erase Flash**:
   ```bash
   esptool.py --port /dev/cu.usbserial-A5069RR4 erase_flash
   ```
3. **Write Firmware**:
   Download the generic ESP8266 2MB+ binary firmware **v1.23.0** (`ESP8266_GENERIC-20240602-v1.23.0.bin`) from the [MicroPython official download page](https://micropython.org/download/esp8266/) and flash it. Use exactly this version: on v1.29.0 the board locked up and watchdog-reset as soon as a phone joined the hotspot, so the phone could never connect or save settings. v1.23.0 uses the same bytecode format as the bundled `clock.mpy`:
   ```bash
   esptool.py --port /dev/cu.usbserial-A5069RR4 --baud 460800 write_flash --flash_size=detect 0 esp8266-xxxxxx.bin
   ```

### 3. Upload Code & Web Assets
Navigate into the `firmware/` directory of the project and execute:
```bash
# Upload bootloader and precompiled core logic
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp main.py :main.py
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp clock.mpy :clock.mpy

# Upload Web UI assets
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp style.css :style.css
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp provision.html :provision.html
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp settings.html :settings.html
```

> [!TIP]
> `clock.mpy` is precompiled using `mpy-cross`. This is critical for the memory-constrained ESP8266, preventing `MemoryError` heap exhaustion during startup compiling. After editing `clock.py`, recompile it with `pip3 install mpy-cross && mpy-cross clock.py`. When upgrading from an older version, the existing `config.json` / `settings.json` on the board are filled in with the new fields automatically; there is no need to delete them.

---

## 🚀 Setup & Operation

### Step 1: Power On
1. Plug in USB-C. The display immediately shows the time stored in the DS3231 (its coin cell keeps it running while unplugged).
2. If a Wi-Fi network is configured, the clock first connects and syncs via NTP (green status LED at the top of the minute-tens column, a few seconds), then turns Wi-Fi off again.
3. It then opens the **`Bitime`** hotspot for 10 minutes (blue status LED at the top of the hour-tens column).

### Step 2: Phone Time Sync & Settings via the Hotspot
1. Join the open Wi-Fi network **`Bitime`** with your phone. The settings page pops up automatically; if it doesn't, open **`http://192.168.4.1`** in a browser.
2. As soon as the page loads, it writes your phone's time and time zone into the DS3231 and shows how many seconds the clock was fast or slow. **The clock works fully without any Wi-Fi configured.**
3. On the settings page you can also:
   * **Adjust Colors**: Customize LED colors for Hours (HH), Minutes (MM), Seconds (SS), and Date (DD) using color pickers. Changes are reflected on both the web preview and the physical clock in real-time.
   * **Orientations**: Invert rows/columns or enable serpentine wiring path adjustments to fit different assembly orientations.
   * **Wi-Fi Time Sync (optional)**: Enter your home Wi-Fi to sync via NTP right away and then once a day (retrying hourly on failure). The clock disconnects after every sync and stays off the network otherwise.
4. The hotspot closes 10 minutes after power-on, or 3 minutes after your last page action if you're still using it. To change settings later, just unplug and replug the clock.

### Status LEDs
Three positions in the BCD display can never light up (hour tens ≤ 2, minute tens ≤ 5, day tens ≤ 3), so the firmware uses them as status LEDs:

| Position | Color | Meaning |
| :--- | :--- | :--- |
| Top of the hour-tens column | Blue | `Bitime` hotspot is open |
| Top of the minute-tens column | Green | Syncing time over Wi-Fi |
| Top of the day-tens column | Red | Time not set yet (new DS3231 or dead cell); join the hotspot with your phone |

> [!NOTE]
> Without a DS3231 fitted, the firmware falls back to the ESP8266 internal clock (lost on power-off and less accurate), and the settings page shows a warning.

---

## 📄 License

This project is licensed under the **Apache License 2.0**. Feel free to modify, distribute, or use it for commercial projects.
