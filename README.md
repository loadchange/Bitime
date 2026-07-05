# 🕰️ Bitime - Binary IoT Smart Clock (Binary BCD IoT Clock)

[English](README.md) | [中文说明](README_CN.md)

Bitime is a minimalist, ultra-slim, screwless 3D-printed desktop binary clock powered by a **Wemos D1 Mini (ESP8266)** microcontroller and an **8x4 WS2812B (NeoPixel) addressable LED matrix**.

It synchronizes automatically via Wi-Fi using NTP servers and features an elegant, local dark-glassmorphism web control panel. Through the web panel, users can customize LED colors, configure serpentine wiring layouts, invert display axes, force time synchronization, or reset Wi-Fi credentials in real-time.

---

## 🎨 Features

* **Ultra-Slim & Compact**: Optimized hardware stack reducing overall depth to a sleek **19.5mm**.
* **Screwless Snap-Fit Assembly**: Utilizes parametric **ball detent snap-fit joints** on the outer shell and back cover. The lid snaps shut securely with zero screws.
* **Short-Circuit Protection**: Features a custom sliding PCB carrier (`d1_holder`) that physically separates the Wemos D1 Mini from the LED matrix, avoiding exposed solder joint contact and providing clean heat dissipation.
* **Ultra-Light Web Stack**: Runs a lightweight streaming Web server on the ESP8266, keeping heap RAM usage under 1KB per page load to ensure extreme stability.

---

## 🔌 Hardware BOM

| Component | Description | Qty | Remarks |
| :--- | :--- | :--- | :--- |
| **Wemos D1 Mini** | ESP8266-based MicroPython development board | 1 | Type-C interface recommended |
| **8x4 LED Matrix** | WS2812B (NeoPixel) individually addressable, 69.8mm x 31.3mm | 1 | Pitch spacing is 8.4mm x 7.8mm |
| **Connecting Wires** | Thin silicone wires (~3-5cm) | 3 | For connecting D1 Mini and LED matrix |
| **Case Body (`case_body.stl`)** | 3D printed shell. Opaque filament recommended | 1 | Features Type-C slot and snap detents |
| **Back Cover (`back_cover.stl`)** | 3D printed lid. Any filament | 1 | Solid 5x5x5mm corner legs with snap-fit pins |
| **Optical Grid (`grid.stl`)** | 3D printed divider. **Black opaque filament required** | 1 | Isolates light between cells to prevent bleeding |
| **Diffuser (`diffuser.stl`)** | 3D printed faceplate. **White/translucent filament required** | 1 | 0.6mm thickness for even light diffusion |
| **Carrier (`d1_holder.stl`)** | 3D printed slide bracket. Any filament | 1 | Slider bracket with 4mm isolation legs |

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

> [!IMPORTANT]
> 1. Ensure wires are soldered to the **DIN** (Data Input) side of the matrix, NOT the DOUT (Data Output) side.
> 2. Keep the wires relatively short (3-5cm) to prevent cable crowding inside the slim case.

---

## 🛠️ Assembly Instructions

Lay the case body face-down on a flat surface, and stack the components from bottom to top:

1. Insert **`diffuser.stl` (White Diffuser)**.
2. Insert **`grid.stl` (Black Optical Grid)**.
3. Place the **LED Matrix** (LED beads facing down into the grid).
4. Slide the soldered Wemos D1 Mini into the tracks of **`d1_holder.stl` (Carrier)**.
5. Push the **`d1_holder.stl`** into the case body (ensure the 4 spacer legs face down, resting on the borders of the LED board to keep a safe distance).
6. Snugly fit the **`back_cover.stl` (Back Cover)** by aligning the corner legs and pressing down until the ball joints click into the case sockets.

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
   Download the stable generic ESP8266 2MB+ binary firmware (e.g. v1.23.0) from the [MicroPython official download page](https://micropython.org/download/esp8266/) and flash it:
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
> `clock.mpy` is precompiled using `mpy-cross`. This is critical for the memory-constrained ESP8266, preventing `MemoryError` heap exhaustion during startup compiling.

---

## 🚀 Setup & Operation

### Step 1: Initial Wi-Fi Provisioning
1. Power up the clock. The bottom row of the display will light up with a dim blue light, indicating it is in **AP mode**.
2. Connect to the open Wi-Fi network named **`Bitime`** using your phone or computer.
3. Open your browser and go to: **`http://192.168.4.1`**.
4. Input your local home Wi-Fi SSID and Password, and click **"Save & Connect"**. The device will save credentials and reboot.

### Step 2: Customizing via Local Web Dashboard
1. After rebooting, Bitime connects to your home Wi-Fi and automatically syncs the time via NTP.
2. In your browser, open the IP address assigned to the clock (e.g. **`http://192.168.31.38`**).
3. In the control panel, you can:
   * **Adjust Colors**: Customize LED colors for Hours (HH), Minutes (MM), Seconds (SS), and Date (DD) using color pickers. Changes are reflected on both the web preview and the physical clock in real-time.
   * **Orientations**: Invert rows/columns or enable serpentine wiring path adjustments to fit different assembly orientations.
   * **Maintenance**: Force time synchronization or wipe Wi-Fi configuration to enter AP provisioning mode.

---

## 📄 License

This project is licensed under the **Apache License 2.0**. Feel free to modify, distribute, or use it for commercial projects.
