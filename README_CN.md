# 🕰️ Bitime - 二进制 IoT 智能时钟 (Binary BCD IoT Clock)

[English](README.md) | [中文说明](README_CN.md)

Bitime 是一款基于 **Wemos D1 Mini (ESP8266)** 开发板与 **8x4 WS2812B (NeoPixel) 点阵屏** 的极简、超薄、免螺丝 3D 打印二进制智能时钟。

它能够通过 Wi-Fi 联网并使用 NTP 服务器自动校时，同时提供了一个优雅的局域网后台控制面板（采用暗黑玻璃拟态风格设计），支持在网页端实时配置灯光颜色、蛇形布线模式、上下左右方向反转、一键校时及网络重置等功能。

---

## 🎨 项目特色

* **超薄便携**：经过硬件堆叠优化，外壳主体厚度缩减至极简的 **19.5mm**。
* **免螺丝按压式设计**：后盖与外壳采用**碰珠卡扣定位（Ball Detent Snap-Fit）**，无需任何螺丝，用力按压即可紧密扣合。
* **独立的内部支架**：采用滑轨式定位夹层放置 Wemos D1 Mini，完美避开主板裸露焊点及灯板触点，防短路且散热良好。
* **全平台本地控制台**：运行在开发板上的轻量级 Web 服务器，支持流式传输技术（RAM 占用小于 1KB），在极低功耗下提供精美的控制面板。

---

## 🔌 硬件清单

| 硬件名称 | 规格/说明 | 数量 | 备注 |
| :--- | :--- | :--- | :--- |
| **Wemos D1 Mini** | 基于 ESP8266 的 MicroPython 开发板 | 1 | 建议 Type-C 接口版本 |
| **8x4 LED 点阵屏** | WS2812B (NeoPixel) 幻彩灯珠，尺寸 69.8mm x 31.3mm | 1 | Pitch 间距为 8.4mm x 7.8mm |
| **导线** | 约 3-5cm 长的细硅胶线 | 3 | 用于连接主板与灯板 |
| **外壳主体 (`case_body.stl`)** | 3D 打印件，建议使用任何不透光耗材（如 PLA） | 1 | 带 Type-C 开口及定位扣眼 |
| **后盖板 (`back_cover.stl`)** | 3D 打印件，建议使用任何耗材 | 1 | 实心 5x5x5mm 角柱，带卡扣碰珠 |
| **遮光光栅 (`grid.stl`)** | 3D 打印件，**必须使用黑色不透光耗材** | 1 | 用于物理隔离每颗灯珠，防止串光 |
| **前置柔光片 (`diffuser.stl`)** | 3D 打印件，**必须使用白色或半透明耗材** | 1 | 厚度 0.6mm，用于均匀发光 |
| **主板定位夹层 (`d1_holder.stl`)** | 3D 打印件，建议使用任何耗材 | 1 | 滑轨定位架，带 4mm 隔离支撑脚 |

---

## 🗺️ 接线说明

将 Wemos D1 Mini 与 LED 点阵屏的输入端（**DIN** 侧，通常有方向箭头指入）进行三线焊接：

```text
LED 点阵屏 (输入端)          Wemos D1 Mini
┌─────────────────┐        ┌───────────────┐
│       5V (VCC)  ├───────>│      5V       │  (电源供电)
│       GND (G)   ├───────>│      G        │  (共地)
│       DIN (信号)├───────>│      D4 (GPIO2)│  (数据输出)
└─────────────────┘        └───────────────┘
```

> [!IMPORTANT]
> 1. 请务必将导线焊接在点阵屏的 **DIN**（数据输入）端，而不是 DOUT（数据输出）端。
> 2. 焊接时尽量让线缆保持适中长度（3-5cm），过长会导致外壳内部空间拥挤。

---

## 🛠️ 装配步骤

安装时，请先将外壳正面朝下平放，按以下顺序由下至上进行“三明治”层叠装配：

1. 放入 **`diffuser.stl`（白色柔光片）**。
2. 放入 **`grid.stl`（黑色遮光光栅）**。
3. 放入 **LED 点阵屏**（灯珠面朝下对准光栅）。
4. 将焊接好的 Wemos D1 Mini 顺着导轨滑入 **`d1_holder.stl`（定位器）**。
5. 将 **`d1_holder.stl`** 扣入外壳（4 个支撑脚朝下抵在灯板的边缘上，保持安全距离）。
6. 最后盖上 **`back_cover.stl`（后盖板）**，对准四个角，用力按压卡入外壳定位凹坑中，伴随着“咔哒”一声即装配完成。

---

## 💾 固件烧录与部署

### 1. 准备工具
在电脑终端安装烧录和文件传输工具：
```bash
pip3 install esptool mpremote
```

### 2. 烧录 MicroPython 固件
1. 连接 Wemos D1 Mini 到电脑 USB 接口，确认串口设备号（macOS 通常为 `/dev/cu.usbserial-*`，Windows 通常为 `COM*`）。
2. **擦除闪存**：
   ```bash
   esptool.py --port /dev/cu.usbserial-A5069RR4 erase_flash
   ```
3. **下载并写入固件**：
   从 [MicroPython 官方下载页](https://micropython.org/download/esp8266/) 下载适用于 ESP8266 2MB+ 的稳定版二进制固件（`.bin` 格式，如 v1.23.0），并写入板子：
   ```bash
   esptool.py --port /dev/cu.usbserial-A5069RR4 --baud 460800 write_flash --flash_size=detect 0 esp8266-xxxxxx.bin
   ```

### 3. 上传代码
进入本项目的 `firmware` 目录，执行以下命令将主控代码和网页静态资源一键传输至板载 Flash 空间：
```bash
# 上传主程序
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp main.py :main.py
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp clock.mpy :clock.mpy

# 上传网页静态资源 (流式传输，省电省内存)
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp style.css :style.css
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp provision.html :provision.html
mpremote connect /dev/cu.usbserial-A5069RR4 fs cp settings.html :settings.html
```

> [!TIP]
> `clock.mpy` 是通过 `mpy-cross` 预编译的字节码文件，这对于内存极其有限的 ESP8266 来说非常关键，能够防止在启动大文件时发生 `MemoryError` 内存溢出。

---

## 🚀 系统运行与配置方法

### 第一步：首次开机配网
1. 将时钟插上 USB-C 电源。由于未配置 Wi-Fi，时钟屏幕最底下一排将亮起微弱的蓝色指示灯，提示处于 **配网热点（AP）模式**。
2. 使用手机或电脑搜索并连接 Wi-Fi 热点：**`Bitime`**（无密码）。
3. 连接成功后，在浏览器中打开：**`http://192.168.4.1`**。
4. 输入你家中的 Wi-Fi 名称 (SSID) 与密码，点击 **“保存并连接”**。设备会自动保存并重启。

### 第二步：局域网智能设置
1. 重启后，时钟将自动连上你家的 Wi-Fi，并通过 NTP 阿里云校时服务器同步时间。
2. 此时，你可以在家里任何连接了同一个 Wi-Fi 的设备上，通过浏览器访问时钟获取到的 IP 地址（例如：**`http://192.168.31.38`**）。
3. 进入控制面板后台，你可以：
   * **动态调色**：自由设定小时 (HH)、分钟 (MM)、秒钟 (SS) 和日期 (DD) 的显示颜色，网页拾色器选择后，时钟将实时反馈。
   * **布线校准**：如果打印方向或排线原因导致字体反转，可通过勾选 **“蛇形布线”**、**“行反转”**、**“列反转”** 实时进行屏幕画面的方向校正。
   * **设备维护**：一键强制校时，或者清空网络重新进入 AP 配网。

---

## 📄 开源许可证

本项目硬件 3D 打印件设计与固件代码均基于 **Apache License 2.0** 开源，欢迎自由修改、复刻及进行商业定制！
