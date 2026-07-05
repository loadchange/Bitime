import machine
import neopixel
import time
import network
import ntptime
import json
import socket
import uasyncio as asyncio
PIN_NUM = 2
NUM_LEDS = 32
pin = machine.Pin(PIN_NUM, machine.Pin.OUT)
np = neopixel.NeoPixel(pin, NUM_LEDS)
rtc = machine.RTC()
CONFIG_FILE = "config.json"
SETTINGS_FILE = "settings.json"
default_config = {    "wifi_ssid": "",    "wifi_password": ""}
default_settings = {    "serpentine": True,    "invert_rows": True,    "invert_cols": False,    "color_hh": [255, 0, 255],    "color_mm": [0, 255, 255],    "color_ss": [255, 80, 0],    "color_dd": [0, 255, 0]}
config = default_config.copy()
settings = default_settings.copy()
def load_json(filename, default_val):
    try:
        with open(filename, 'r') as f:
            return json.load(f)
    except Exception:
        save_json(filename, default_val)
        return default_val.copy()
def save_json(filename, data):
    try:
        with open(filename, 'w') as f:
            json.dump(data, f)
    except Exception as e:
        print(f"Error saving {filename}: {e}")
config = load_json(CONFIG_FILE, default_config)
settings = load_json(SETTINGS_FILE, default_settings)
is_ap_mode = False
local_ip = "192.168.4.1"
COL_VALID_BITS = [2, 4, 3, 4, 3, 4, 2, 4]
def set_pixel(col, row, color):
    c = 7 - col if settings["invert_cols"] else col
    r = 3 - row if settings["invert_rows"] else row
    if settings["serpentine"]:
        if r % 2 == 1:
            idx = r * 8 + (7 - c)
        else:
            idx = r * 8 + c
    else:
        idx = r * 8 + c
    np[idx] = color
def display_column(col, value):
    valid_bits = COL_VALID_BITS[col]
    if col in [0, 1]:
        color_active = tuple(settings["color_hh"])
    elif col in [2, 3]:
        color_active = tuple(settings["color_mm"])
    elif col in [4, 5]:
        color_active = tuple(settings["color_ss"])
    else:
        color_active = tuple(settings["color_dd"])
    # 硬件安全限制：物理输出亮度缩减至 15% (约 38 灰度值)，防止 LED 功耗过高和刺眼
    hw_color = (int(color_active[0] * 0.15), int(color_active[1] * 0.15), int(color_active[2] * 0.15))
    for r in range(4):
        if r < valid_bits:
            bit_mask = 1 << r
            if value & bit_mask:
                set_pixel(col, r, hw_color)
            else:
                set_pixel(col, r, (0, 0, 0))
        else:
            set_pixel(col, r, (0, 0, 0))
def clear():
    for i in range(NUM_LEDS):
        np[i] = (0, 0, 0)
    np.write()
def blink_matrix(color, count=2, delay=0.2):
    for _ in range(count):
        for i in range(NUM_LEDS):
            np[i] = color
        np.write()
        time.sleep(delay)
        clear()
        time.sleep(delay)
def sync_time_via_ntp():
    """
    通过 NTP 获取网络时间，并设置本地 RTC 为北京时间（UTC+8）
    """
    print("Syncing time via NTP...")
    try:
        ntptime.host = "ntp.aliyun.com"
        ntptime.settime()
        utc_sec = time.time()
        local_sec = utc_sec + 8 * 3600
        tm = time.localtime(local_sec)
        rtc.datetime((tm[0], tm[1], tm[2], tm[6], tm[3], tm[4], tm[5], 0))
        print("NTP sync success:", time.localtime())
        return True
    except Exception as e:
        print("NTP sync failed:", e)
        return False
COMMON_CSS = ""
with open("style.css", "r") as f: COMMON_CSS = f.read()
def rgb_to_hex(rgb):
    return f"#{rgb[0]:02x}{rgb[1]:02x}{rgb[2]:02x}"
# HTML templates are streamed directly in handle_client to save RAM
def urldecode(val):
    val = val.replace('+', ' ')
    parts = val.split('%')
    res = parts[0]
    for part in parts[1:]:
        if len(part) >= 2:
            try:
                res += chr(int(part[:2], 16)) + part[2:]
            except ValueError:
                res += '%' + part
        else:
            res += '%' + part
    return res
def parse_post_data(body):
    params = {}
    if not body:
        return params
    pairs = body.split('&')
    for pair in pairs:
        if '=' in pair:
            k, v = pair.split('=', 1)
            params[urldecode(k)] = urldecode(v)
    return params
def hex_to_rgb(hex_str):
    """
    转换网页Hex颜色到RGB
    """
    if hex_str.startswith('#'):
        hex_str = hex_str[1:]
    r = int(hex_str[0:2], 16)
    g = int(hex_str[2:4], 16)
    b = int(hex_str[4:6], 16)
    return [r, g, b]
async def handle_client(reader, writer):
    global settings, config
    try:
        req_line = await reader.readline()
        if not req_line:
            return
        req_parts = req_line.decode('utf-8').split()
        if len(req_parts) < 2:
            return
        method, path = req_parts[0], req_parts[1]
        content_length = 0
        while True:
            line = await reader.readline()
            if line == b'\r\n' or not line:
                break
            line_str = line.decode('utf-8')
            if ':' in line_str:
                k, v = line_str.split(':', 1)
                if k.strip().lower() == 'content-length':
                    content_length = int(v.strip())
        body = ""
        if method == "POST" and content_length > 0:
            body_bytes = await reader.readexactly(content_length)
            body = body_bytes.decode('utf-8')
        print(f"[{method}] {path}")
        if method == "GET" and path == "/":
            writer.write(b"HTTP/1.1 200 OK\r\n")
            writer.write(b"Content-Type: text/html; charset=utf-8\r\n")
            writer.write(b"Connection: close\r\n\r\n")
            await writer.drain()
            if is_ap_mode:
                with open("provision.html", "r") as f:
                    for line in f:
                        writer.write(line.replace("{COMMON_CSS}", COMMON_CSS).encode('utf-8'))
                        await writer.drain()
            else:
                c_hh = rgb_to_hex(settings["color_hh"])
                c_mm = rgb_to_hex(settings["color_mm"])
                c_ss = rgb_to_hex(settings["color_ss"])
                c_dd = rgb_to_hex(settings["color_dd"])
                chk_serp = "checked" if settings["serpentine"] else ""
                chk_row = "checked" if settings["invert_rows"] else ""
                chk_col = "checked" if settings["invert_cols"] else ""
                with open("settings.html", "r") as f:
                    for line in f:
                        l = line.replace("{COMMON_CSS}", COMMON_CSS)\
                                .replace("{c_hh}", c_hh)\
                                .replace("{c_mm}", c_mm)\
                                .replace("{c_ss}", c_ss)\
                                .replace("{c_dd}", c_dd)\
                                .replace("{chk_serp}", chk_serp)\
                                .replace("{chk_row}", chk_row)\
                                .replace("{chk_col}", chk_col)
                        writer.write(l.encode('utf-8'))
                        await writer.drain()
        elif method == "POST" and path == "/configure":
            params = parse_post_data(body)
            ssid = params.get("ssid", "")
            password = params.get("password", "")
            config["wifi_ssid"] = ssid
            config["wifi_password"] = password
            save_json(CONFIG_FILE, config)
            html = "<html><body><h2 style='text-align:center;margin-top:50px;'>配置已保存！时钟将在 2 秒后重启并尝试连接。</h2></body></html>"
            await response_html(writer, html)
            await asyncio.sleep(2)
            machine.reset()
        elif method == "POST" and path == "/settings":
            params = parse_post_data(body)
            settings["serpentine"] = "serpentine" in params
            settings["invert_rows"] = "invert_rows" in params
            settings["invert_cols"] = "invert_cols" in params
            if "color_hh" in params: settings["color_hh"] = hex_to_rgb(params["color_hh"])
            if "color_mm" in params: settings["color_mm"] = hex_to_rgb(params["color_mm"])
            if "color_ss" in params: settings["color_ss"] = hex_to_rgb(params["color_ss"])
            if "color_dd" in params: settings["color_dd"] = hex_to_rgb(params["color_dd"])
            save_json(SETTINGS_FILE, settings)
            await response_redirect(writer, "/")
        elif method == "POST" and path == "/sync":
            success = sync_time_via_ntp()
            if success:
                html = "<html><body><script>alert('时间同步成功！');window.location.href='/';</script></body></html>"
            else:
                html = "<html><body><script>alert('对时失败，请检查网络联通性！');window.location.href='/';</script></body></html>"
            await response_html(writer, html)
        elif method == "POST" and path == "/reset_wifi":
            config["wifi_ssid"] = ""
            config["wifi_password"] = ""
            save_json(CONFIG_FILE, config)
            html = "<html><body><h2 style='text-align:center;margin-top:50px;'>网络配置已清空，正在重启至配网模式...</h2></body></html>"
            await response_html(writer, html)
            await asyncio.sleep(2)
            machine.reset()
        else:
            await response_error(writer, 404, "Page Not Found")
    except Exception as e:
        print("Web handling error:", e)
    finally:
        await writer.aclose()
async def response_html(writer, html):
    writer.write(b"HTTP/1.1 200 OK\r\n")
    writer.write(b"Content-Type: text/html; charset=utf-8\r\n")
    writer.write(f"Content-Length: {len(html.encode('utf-8'))}\r\n".encode())
    writer.write(b"Connection: close\r\n\r\n")
    writer.write(html.encode('utf-8'))
    await writer.drain()
async def response_redirect(writer, location):
    writer.write(b"HTTP/1.1 303 See Other\r\n")
    writer.write(f"Location: {location}\r\n".encode())
    writer.write(b"Connection: close\r\n\r\n")
    await writer.drain()
async def response_error(writer, code, msg):
    resp = f"HTTP/1.1 {code} {msg}\r\nContent-Type: text/plain\r\n\r\n{msg}"
    writer.write(resp.encode('utf-8'))
    await writer.drain()
async def web_server_task():
    print(f"Starting web server on {local_ip}:80...")
    try:
        server = await asyncio.start_server(handle_client, "0.0.0.0", 80)
        while True:
            await asyncio.sleep(1)
    except Exception as e:
        print("Server crashed:", e)
async def clock_render_task():
    print("Clock rendering loop started.")
    while True:
        try:
            dt = rtc.datetime()
            day = dt[2]
            hour = dt[4]
            minute = dt[5]
            second = dt[6]
            d_tens, d_units = divmod(day, 10)
            h_tens, h_units = divmod(hour, 10)
            m_tens, m_units = divmod(minute, 10)
            s_tens, s_units = divmod(second, 10)
            display_column(0, h_tens)
            display_column(1, h_units)
            display_column(2, m_tens)
            display_column(3, m_units)
            display_column(4, s_tens)
            display_column(5, s_units)
            display_column(6, d_tens)
            display_column(7, d_units)
            np.write()
            await asyncio.sleep(0.1)
        except Exception as e:
            print("Clock render error:", e)
            await asyncio.sleep(1)
def start_network():
    global is_ap_mode, local_ip
    wlan = network.WLAN(network.STA_IF)
    wlan.active(True)
    ssid = config.get("wifi_ssid", "")
    password = config.get("wifi_password", "")
    if ssid:
        print(f"Attempting to connect to Wi-Fi: {ssid}")
        wlan.connect(ssid, password)
        for attempt in range(25):
            if wlan.isconnected():
                break
            clear()
            pos = attempt % 8
            set_pixel(pos, 3, (0, 0, 30))
            np.write()
            time.sleep(0.5)
        if wlan.isconnected():
            local_ip = wlan.ifconfig()[0]
            print("Successfully connected! IP:", local_ip)
            blink_matrix((0, 30, 0), count=2)
            sync_time_via_ntp()
            return
    is_ap_mode = True
    print("Starting Access Point (AP) mode...")
    ap = network.WLAN(network.AP_IF)
    ap.active(True)
    ap_ssid = "Bitime"
    ap.config(essid=ap_ssid, security=0)
    local_ip = ap.ifconfig()[0]
    print(f"AP Mode Active. SSID: {ap_ssid}, Web page: http://{local_ip}")
    blink_matrix((0, 0, 30), count=3)
    clear()
    for col in range(8):
        set_pixel(col, 0, (0, 0, 15))
    np.write()
def main():
    clear()
    start_network()
    loop = asyncio.get_event_loop()
    loop.create_task(clock_render_task())
    loop.create_task(web_server_task())
    try:
        loop.run_forever()
    except KeyboardInterrupt:
        print("Stopping...")
    finally:
        clear()
if __name__ == "__main__":
    main()
