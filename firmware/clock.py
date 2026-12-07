import machine
import neopixel
import time
import network
import json
import socket
import struct
import gc
try:
    import asyncio
except ImportError:
    import uasyncio as asyncio

# ---------------------------------------------------------------------------
# 硬件与行为参数
# ---------------------------------------------------------------------------
PIN_NUM = 2                 # D4 (GPIO2) -> 点阵屏 DIN
NUM_LEDS = 32
PIN_SDA = 4                 # D2 (GPIO4) -> DS3231 "D"
PIN_SCL = 5                 # D1 (GPIO5) -> DS3231 "C"
DS3231_ADDR = 0x68

AP_SSID = "Bitime"
AP_IP = "192.168.4.1"
AP_WINDOW_S = 600           # 上电后热点开放 10 分钟
AP_TXPOWER = 13             # 热点发射功率 (dBm，满功率约 20)：手机就在钟旁边，降一些减小电流尖峰
MAX_CLIENTS = 2             # 同时处理的网页连接数上限：手机一连上会同时开很多连接，
                            # ESP8266 的 Wi-Fi 协议栈只有约 10KB 内存，连接一多就会卡死 (看门狗复位)
CLIENT_TIMEOUT_MS = 5000    # 连接 5 秒内没发完请求就断开，空闲连接不占内存
AP_IDLE_S = 180             # 每次有网页访问，热点至少再保持 3 分钟
SYNC_OK_S = 86400           # 联网校时成功后，24 小时后再校一次
SYNC_RETRY_S = 3600         # 失败则 1 小时后重试
WIFI_TIMEOUT_MS = 20000
NTP_HOSTS = ("ntp.aliyun.com", "ntp.tencent.com", "pool.ntp.org")

# MicroPython 在 ESP8266 上的纪元是 2000-01-01，桌面/部分移植是 1970-01-01
EPOCH_UNIX = 946684800 if time.localtime(0)[0] == 2000 else 0
NTP_DELTA = 2208988800 + EPOCH_UNIX

np = neopixel.NeoPixel(machine.Pin(PIN_NUM, machine.Pin.OUT), NUM_LEDS)
rtc = machine.RTC()

CONFIG_FILE = "config.json"
SETTINGS_FILE = "settings.json"
default_config = {"wifi_ssid": "", "wifi_password": ""}
default_settings = {"serpentine": True, "invert_rows": True, "invert_cols": False,
                    "color_hh": [255, 0, 255], "color_mm": [0, 255, 255],
                    "color_ss": [255, 80, 0], "color_dd": [0, 255, 0],
                    "tz": 480}      # 时区偏移（分钟），手机对时会自动更新


def save_json(filename, data):
    try:
        with open(filename, 'w') as f:
            json.dump(data, f)
    except Exception as e:
        print("Error saving", filename, e)


def load_json(filename, default_val):
    # 以默认值为底再覆盖，旧版本留下的 settings.json 缺新字段时不会 KeyError
    data = dict(default_val)
    try:
        with open(filename, 'r') as f:
            data.update(json.load(f))
    except Exception:
        save_json(filename, data)
    return data


config = load_json(CONFIG_FILE, default_config)
settings = load_json(SETTINGS_FILE, default_settings)

# ---------------------------------------------------------------------------
# 运行状态
# ---------------------------------------------------------------------------
ds = None                   # DS3231 驱动实例，未检测到则为 None
time_valid = False          # 当前时间是否可信（DS3231 未掉电 / 已校时）
st_ap = False               # 热点开放中
st_sync = False             # 正在联网校时
dirty = True                # 需要重绘
sync_req = False            # 网页请求立即联网校时
sync_left = SYNC_RETRY_S    # 距下次联网校时的秒数
last_sync = None            # (成功?, "MM-DD HH:MM")
ap_until = 0
hw_colors = [(0, 0, 0)] * 4


# ---------------------------------------------------------------------------
# DS3231 驱动 (同样适用于 DS3231M / DS3231SN)
# ---------------------------------------------------------------------------
def _bcd(b):
    return (b >> 4) * 10 + (b & 0x0F)


def _tobcd(v):
    return ((v // 10) << 4) | (v % 10)


class DS3231:
    def __init__(self, i2c):
        self.i2c = i2c
        self.buf = bytearray(7)
        ctrl = self._get(0x0E)
        if ctrl & 0x80:     # EOSC=1 时芯片在电池供电下会停振，必须清零
            self._put(0x0E, ctrl & 0x7F)

    def _get(self, reg):
        return self.i2c.readfrom_mem(DS3231_ADDR, reg, 1)[0]

    def _put(self, reg, val):
        self.i2c.writeto_mem(DS3231_ADDR, reg, bytes((val,)))

    def lost_power(self):
        # OSF 位：振荡器曾经停止过（首次上电 / 电池耗尽），时间不可信
        return bool(self._get(0x0F) & 0x80)

    def datetime(self):
        """返回 (年, 月, 日, 时, 分, 秒, 星期0-6)"""
        b = self.buf
        self.i2c.readfrom_mem_into(DS3231_ADDR, 0, b)
        h = b[2]
        if h & 0x40:        # 12 小时制（被其他程序设置过时兼容读取）
            hour = _bcd(h & 0x1F) % 12 + (12 if h & 0x20 else 0)
        else:
            hour = _bcd(h & 0x3F)
        return (2000 + _bcd(b[6]), _bcd(b[5] & 0x1F), _bcd(b[4] & 0x3F),
                hour, _bcd(b[1] & 0x7F), _bcd(b[0] & 0x7F), ((b[3] & 7) + 6) % 7)

    def set(self, tm):
        """tm 为 time.localtime() 格式 (年, 月, 日, 时, 分, 秒, 星期0-6, ...)。
        写秒寄存器会复位芯片内部的 1Hz 分频链，所以应在整秒边界调用"""
        self.i2c.writeto_mem(DS3231_ADDR, 0, bytes((
            _tobcd(tm[5]), _tobcd(tm[4]), _tobcd(tm[3]), tm[6] + 1,
            _tobcd(tm[2]), _tobcd(tm[1]), _tobcd(tm[0] - 2000))))
        self._put(0x0F, self._get(0x0F) & 0x7F)    # 清 OSF


def init_rtc_chip():
    global ds, time_valid
    try:
        # D1 mini 的 D1/D2 板上没有上拉；"For Pi" 版模块通常也不带（树莓派板载了）。
        # 先打开 ESP8266 内部上拉，SoftI2C 初始化不会清掉它。
        machine.Pin(PIN_SDA, machine.Pin.IN, machine.Pin.PULL_UP)
        machine.Pin(PIN_SCL, machine.Pin.IN, machine.Pin.PULL_UP)
        I2C = getattr(machine, "SoftI2C", machine.I2C)
        i2c = I2C(scl=machine.Pin(PIN_SCL), sda=machine.Pin(PIN_SDA), freq=100000)
        if DS3231_ADDR not in i2c.scan():
            print("DS3231 not found, falling back to internal RTC")
            return
        ds = DS3231(i2c)
        time_valid = not ds.lost_power()
        tm = ds.datetime()
        rtc.datetime((tm[0], tm[1], tm[2], tm[6], tm[3], tm[4], tm[5], 0))
        print("DS3231 ok:", tm, "valid" if time_valid else "NOT SET")
    except Exception as e:
        print("DS3231 init error:", e)
        ds = None


def now():
    """当前本地时间 (年, 月, 日, 时, 分, 秒, 星期)，优先 DS3231，读失败退回内部 RTC"""
    if ds:
        try:
            return ds.datetime()
        except OSError:
            pass
    d = rtc.datetime()
    return (d[0], d[1], d[2], d[4], d[5], d[6], d[3])


def clock_secs():
    t = now()
    return time.mktime((t[0], t[1], t[2], t[3], t[4], t[5], 0, 0))


def set_clock(secs):
    """secs 为本地时间（自 MicroPython 纪元起的秒数）"""
    global time_valid, dirty
    tm = time.localtime(secs)
    if ds:
        try:
            ds.set(tm)
        except OSError as e:
            print("DS3231 write error:", e)
    rtc.datetime((tm[0], tm[1], tm[2], tm[6], tm[3], tm[4], tm[5], 0))
    time_valid = True
    dirty = True
    return tm


async def set_clock_aligned(secs, ms, t0):
    """已知 t0(ticks_ms) 时刻的准确时间为 secs 秒 + ms 毫秒：
    等到下一个整秒边界再写入，把误差压到几十毫秒以内"""
    el = ms + time.ticks_diff(time.ticks_ms(), t0)
    secs += el // 1000 + 1
    await asyncio.sleep_ms(1000 - el % 1000)
    return set_clock(secs)


def fmt_time(tm):
    return "%04d-%02d-%02d %02d:%02d:%02d" % tm[:6]


# ---------------------------------------------------------------------------
# 点阵显示
# ---------------------------------------------------------------------------
COL_VALID_BITS = [2, 4, 3, 4, 3, 4, 2, 4]
OFF = (0, 0, 0)


def apply_settings():
    global hw_colors, dirty
    # 硬件安全限制：物理输出亮度缩减至 15%，防止 LED 功耗过高和刺眼
    hw_colors = [tuple(int(c * 0.15) for c in settings[k])
                 for k in ("color_hh", "color_mm", "color_ss", "color_dd")]
    dirty = True


def set_pixel(col, row, color):
    c = 7 - col if settings["invert_cols"] else col
    r = 3 - row if settings["invert_rows"] else row
    if settings["serpentine"] and r % 2 == 1:
        np[r * 8 + (7 - c)] = color
    else:
        np[r * 8 + c] = color


def display_column(col, value):
    valid_bits = COL_VALID_BITS[col]
    color = hw_colors[col >> 1]
    for r in range(4):
        set_pixel(col, r, color if r < valid_bits and value & (1 << r) else OFF)


def draw_status():
    # 利用 BCD 显示中永远不亮的 3 个顶角位置做状态灯：
    #   小时十位顶部 = 热点开放(蓝)  分钟十位顶部 = 联网校时中(绿)  日期十位顶部 = 时间未设置(红)
    set_pixel(0, 3, (0, 0, 10) if st_ap else OFF)
    set_pixel(2, 3, (0, 10, 0) if st_sync else OFF)
    set_pixel(6, 3, (12, 0, 0) if not time_valid else OFF)


def clear():
    for i in range(NUM_LEDS):
        np[i] = OFF
    np.write()


async def clock_render_task():
    global dirty
    last_sec = -1
    while True:
        try:
            tm = now()
            if dirty or tm[5] != last_sec:     # 只在秒变化或设置变化时刷新灯珠
                dirty = False
                last_sec = tm[5]
                vals = divmod(tm[3], 10) + divmod(tm[4], 10) + divmod(tm[5], 10) + divmod(tm[2], 10)
                for col in range(8):
                    display_column(col, vals[col])
                draw_status()
                np.write()
        except Exception as e:
            print("Clock render error:", e)
            await asyncio.sleep(1)
        await asyncio.sleep_ms(100)


# ---------------------------------------------------------------------------
# 联网校时 (NTP)：连上 -> 校时 -> 立即断开
# ---------------------------------------------------------------------------
def ntp_time(host):
    """返回 (UTC 秒, 毫秒, 对应的 ticks_ms)"""
    addr = socket.getaddrinfo(host, 123)[0][-1]
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.settimeout(2)
        pkt = bytearray(48)
        pkt[0] = 0x1B
        t0 = time.ticks_ms()
        s.sendto(pkt, addr)
        msg = s.recv(48)
        t1 = time.ticks_ms()
    finally:
        s.close()
    if len(msg) < 48 or msg[1] == 0:
        raise OSError("bad NTP reply")
    sec, frac = struct.unpack("!II", msg[40:48])
    # 加上半个往返时延补偿网络传输
    return sec - NTP_DELTA, frac // 4294968 + time.ticks_diff(t1, t0) // 2, t1


async def wifi_sync():
    global st_sync, dirty, last_sync, sync_left
    ssid = config.get("wifi_ssid", "")
    if not ssid:
        sync_left = SYNC_RETRY_S
        return False
    st_sync = True
    dirty = True
    ok = False
    sta = network.WLAN(network.STA_IF)
    try:
        sta.active(True)
        sta.connect(ssid, config.get("wifi_password", ""))
        t0 = time.ticks_ms()
        while not sta.isconnected() and time.ticks_diff(time.ticks_ms(), t0) < WIFI_TIMEOUT_MS:
            await asyncio.sleep_ms(250)
        if sta.isconnected():
            print("Wi-Fi connected:", sta.ifconfig()[0])
            for host in NTP_HOSTS:
                try:
                    secs, ms, t1 = ntp_time(host)
                    tm = await set_clock_aligned(secs + settings["tz"] * 60, ms, t1)
                    print("NTP sync ok via", host, fmt_time(tm))
                    ok = True
                    break
                except Exception as e:
                    print("NTP", host, "failed:", e)
        else:
            print("Wi-Fi connect timeout:", ssid)
    except Exception as e:
        print("Wi-Fi error:", e)
    finally:
        try:
            sta.disconnect()
        except Exception:
            pass
        sta.active(False)
        st_sync = False
        dirty = True
    t = now()
    last_sync = (ok, "%02d-%02d %02d:%02d" % (t[1], t[2], t[3], t[4]))
    sync_left = SYNC_OK_S if ok else SYNC_RETRY_S
    return ok


# ---------------------------------------------------------------------------
# 热点窗口 + 强制门户 DNS（手机连上热点会自动弹出设置页）
# ---------------------------------------------------------------------------
def ap_touch(sec):
    global ap_until
    t = time.ticks_add(time.ticks_ms(), sec * 1000)
    if time.ticks_diff(t, ap_until) > 0:
        ap_until = t


def dns_reply(q, ip):
    # 对所有 A 记录查询都回答本机 IP；其他类型回答空结果
    i = 12
    while q[i]:
        i += q[i] + 1
    qtype = (q[i + 1] << 8) | q[i + 2]
    is_a = qtype == 1
    r = q[:2] + b"\x81\x80" + q[4:6] + (b"\x00\x01" if is_a else b"\x00\x00") + b"\x00\x00\x00\x00" + q[12:i + 5]
    if is_a:
        r += b"\xc0\x0c\x00\x01\x00\x01\x00\x00\x00\x3c\x00\x04" + ip
    return r


async def dns_task():
    ip = bytes(int(x) for x in AP_IP.split("."))
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        s.bind(socket.getaddrinfo("0.0.0.0", 53)[0][-1])
        s.setblocking(False)
        while True:
            try:
                q, addr = s.recvfrom(256)
            except OSError:
                await asyncio.sleep_ms(50)
                continue
            try:
                s.sendto(dns_reply(q, ip), addr)
            except Exception:
                pass
    finally:
        s.close()


async def ap_window():
    global st_ap, dirty, sync_req, ap_until
    ap = network.WLAN(network.AP_IF)
    # ESP8266 的 active()/config() 都会写 flash；手机正连着热点时来回开关、重写配置会把 SDK 搞崩
    # (看门狗复位 -> 开机 SDK 自动开热点 -> 手机又连上 -> 又崩，死循环)。所以只在需要时才改。
    if not ap.active():
        ap.active(True)
    try:
        is_open = ap.config("security") == 0
    except Exception:
        is_open = ap.config("authmode") == 0
    if ap.config("essid") != AP_SSID or not is_open:
        try:
            ap.config(essid=AP_SSID, security=0)
        except Exception:
            ap.config(essid=AP_SSID, authmode=0)     # 老版本固件的参数名
    try:
        ap.config(txpower=AP_TXPOWER)
    except Exception:
        pass
    st_ap = True
    dirty = True
    ap_until = time.ticks_add(time.ticks_ms(), AP_WINDOW_S * 1000)
    print("AP open: %s, http://%s" % (AP_SSID, AP_IP))
    dns = asyncio.create_task(dns_task())
    while time.ticks_diff(ap_until, time.ticks_ms()) > 0:
        if sync_req:
            sync_req = False
            await wifi_sync()
        await asyncio.sleep(1)
    dns.cancel()
    ap.active(False)
    st_ap = False
    dirty = True
    print("AP closed")


async def net_task():
    global sync_req, sync_left
    if config.get("wifi_ssid"):
        await wifi_sync()
    await ap_window()
    while True:
        await asyncio.sleep(10)
        sync_left -= 10
        if sync_req or sync_left <= 0:
            sync_req = False
            await wifi_sync()


# ---------------------------------------------------------------------------
# Web 服务
# ---------------------------------------------------------------------------
def rgb_to_hex(rgb):
    return "#%02x%02x%02x" % tuple(rgb)


def hex_to_rgb(hex_str):
    hex_str = hex_str.lstrip('#')
    return [int(hex_str[i:i + 2], 16) for i in (0, 2, 4)]


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace('"', "&quot;")


def urldecode(val):
    # 按字节还原后再整体 UTF-8 解码，中文 SSID / 密码才不会乱码
    val = val.replace('+', ' ')
    if '%' not in val:
        return val
    parts = val.split('%')
    out = bytearray(parts[0].encode())
    for part in parts[1:]:
        try:
            if len(part) < 2:
                raise ValueError
            out.append(int(part[:2], 16))
            out.extend(part[2:].encode())
        except ValueError:
            out.extend(('%' + part).encode())
    return str(out, 'utf-8')


def parse_post_data(body):
    params = {}
    for pair in body.split('&'):
        if '=' in pair:
            k, v = pair.split('=', 1)
            params[urldecode(k)] = urldecode(v)
    return params


def tz_text(m):
    return "UTC%s%d%s" % ("+" if m >= 0 else "-", abs(m) // 60, ":%02d" % (abs(m) % 60) if m % 60 else "")


def status_subs():
    ssid = config.get("wifi_ssid", "")
    if not ds:
        st_clock = "⚠️ 未检测到 DS3231，使用芯片内部时钟（断电后丢失）"
    elif time_valid:
        st_clock = "DS3231 运行正常 · 当前 " + fmt_time(now())
    else:
        st_clock = "⚠️ DS3231 时间未设置（首次上电或电池耗尽）"
    if not ssid:
        st_net = "未配置 Wi-Fi，离线运行：每次连接热点时自动用手机时间校准"
    elif last_sync is None:
        st_net = "Wi-Fi「%s」· 尚未联网校时" % esc(ssid)
    else:
        st_net = "Wi-Fi「%s」· 上次联网校时 %s %s · 之后每天自动校时一次" % (
            esc(ssid), last_sync[1], "成功" if last_sync[0] else "失败")
    return {"{st_clock}": st_clock, "{st_net}": st_net, "{st_tz}": tz_text(settings["tz"]),
            "{ntp_style}": "" if ssid else "display:none"}


async def send_page(writer, filename, subs):
    writer.write(b"HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n"
                 b"Cache-Control: no-store\r\nConnection: close\r\n\r\n")
    with open(filename, "r") as f:
        for line in f:
            if "{COMMON_CSS}" in line:
                # 公共样式直接从文件流式输出，不常驻内存（约省 5KB RAM）
                head, line = line.split("{COMMON_CSS}", 1)
                writer.write(head.encode())
                with open("style.css", "r") as css:
                    while True:
                        chunk = css.read(512)
                        if not chunk:
                            break
                        writer.write(chunk.encode())
                        await writer.drain()
            if "{" in line:
                for k in subs:
                    if k in line:
                        line = line.replace(k, subs[k])
            writer.write(line.encode())
            await writer.drain()


async def response_html(writer, html):
    data = html.encode('utf-8')
    writer.write(b"HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n")
    writer.write(b"Content-Length: %d\r\nConnection: close\r\n\r\n" % len(data))
    writer.write(data)
    await writer.drain()


async def response_text(writer, text, ctype="text/plain"):
    data = text.encode('utf-8')
    writer.write(b"HTTP/1.1 200 OK\r\nContent-Type: %s\r\nCache-Control: no-store\r\n" % ctype.encode())
    writer.write(b"Content-Length: %d\r\nConnection: close\r\n\r\n" % len(data))
    writer.write(data)
    await writer.drain()


async def response_redirect(writer, location):
    writer.write(b"HTTP/1.1 302 Found\r\nLocation: %s\r\nContent-Length: 0\r\nConnection: close\r\n\r\n" % location.encode())
    await writer.drain()


async def response_error(writer, code, msg):
    writer.write(("HTTP/1.1 %d %s\r\nContent-Type: text/plain\r\nConnection: close\r\n\r\n%s" % (code, msg, msg)).encode())
    await writer.drain()


def notice_page(msg, delay=3):
    return ("<html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width'>"
            "<meta http-equiv='refresh' content='%d;url=/'></head><body style='font-family:sans-serif;"
            "background:#0b0c10;color:#f5f6fa;text-align:center;padding:60px 20px'><h3>%s</h3></body></html>" % (delay, msg))


active_clients = 0


async def read_line(reader):
    return await asyncio.wait_for_ms(reader.readline(), CLIENT_TIMEOUT_MS)


async def handle_client(reader, writer):
    global active_clients
    if active_clients >= MAX_CLIENTS:
        # 连接太多：直接关掉，手机会重试；不读请求、不分配缓冲
        try:
            await writer.aclose()
        except Exception:
            pass
        return
    active_clients += 1
    try:
        await serve_client(reader, writer)
    finally:
        active_clients -= 1


async def serve_client(reader, writer):
    global sync_req
    try:
        req_line = await read_line(reader)
        req_parts = req_line.decode('utf-8').split()
        if len(req_parts) < 2:
            return
        method, path = req_parts[0], req_parts[1].split('?')[0]
        content_length = 0
        host = ""
        while True:
            line = await read_line(reader)
            if line == b'\r\n' or not line:
                break
            line_str = line.decode('utf-8')
            if ':' in line_str:
                k, v = line_str.split(':', 1)
                k = k.strip().lower()
                if k == 'content-length':
                    content_length = int(v.strip())
                elif k == 'host':
                    host = v.strip()
        body = ""
        if method == "POST" and content_length > 0:
            body = (await asyncio.wait_for_ms(reader.readexactly(content_length), CLIENT_TIMEOUT_MS)).decode('utf-8')
        print("[%s] %s%s" % (method, host, path))
        if st_ap:
            ap_touch(AP_IDLE_S)     # 有人在用，热点别关

        if method == "GET":
            if st_ap and host and not host[0].isdigit():
                # 强制门户：手机系统的联网检测 (captive.apple.com / generate_204 ...) 一律引导到设置页
                await response_redirect(writer, "http://%s/" % AP_IP)
            elif path == "/":
                subs = status_subs()
                subs.update({
                    "{c_hh}": rgb_to_hex(settings["color_hh"]), "{c_mm}": rgb_to_hex(settings["color_mm"]),
                    "{c_ss}": rgb_to_hex(settings["color_ss"]), "{c_dd}": rgb_to_hex(settings["color_dd"]),
                    "{chk_serp}": "checked" if settings["serpentine"] else "",
                    "{chk_row}": "checked" if settings["invert_rows"] else "",
                    "{chk_col}": "checked" if settings["invert_cols"] else ""})
                await send_page(writer, "settings.html", subs)
            elif path == "/wifi":
                subs = status_subs()
                subs["{ssid}"] = esc(config.get("wifi_ssid", ""))
                subs["{clear_style}"] = "" if config.get("wifi_ssid") else "display:none"
                await send_page(writer, "provision.html", subs)
            elif path == "/ping":
                await response_text(writer, "ok")
            elif st_ap and path != "/favicon.ico":
                await response_redirect(writer, "/")
            else:
                await response_error(writer, 404, "Not Found")

        elif method == "POST":
            params = parse_post_data(body)
            if path == "/settime":
                # 浏览器提交手机的 Unix 毫秒时间戳 t 与时区 tz（分钟，东正西负）
                t0 = time.ticks_ms()
                t = int(params["t"])
                tz = int(params.get("tz", settings["tz"]))
                if not -720 <= tz <= 840:
                    raise ValueError("bad tz")
                local = t // 1000 - EPOCH_UNIX + tz * 60
                old = clock_secs() if time_valid else None
                if tz != settings["tz"]:
                    settings["tz"] = tz
                    save_json(SETTINGS_FILE, settings)
                tm = await set_clock_aligned(local, t % 1000, t0)
                drift = "null" if old is None else str(old - local)
                print("Time set from browser:", fmt_time(tm))
                await response_text(writer, '{"ok":1,"t":"%s","d":%s,"tz":"%s","ds":%d}' % (
                    fmt_time(tm), drift, tz_text(tz), 1 if ds else 0), "application/json")
            elif path == "/settings":
                settings["serpentine"] = "serpentine" in params
                settings["invert_rows"] = "invert_rows" in params
                settings["invert_cols"] = "invert_cols" in params
                for k in ("color_hh", "color_mm", "color_ss", "color_dd"):
                    if k in params:
                        settings[k] = hex_to_rgb(params[k])
                save_json(SETTINGS_FILE, settings)
                apply_settings()
                await response_redirect(writer, "/")
            elif path == "/sync":
                if config.get("wifi_ssid"):
                    sync_req = True
                    await response_html(writer, notice_page(
                        "正在联网校时（约 20 秒）……<br><br><small>期间热点可能短暂断开，手机会自动重连</small>", 25))
                else:
                    await response_html(writer, notice_page("尚未配置 Wi-Fi"))
            elif path == "/configure":
                ssid = params.get("ssid", "").strip()
                if ssid:
                    pwd = params.get("password", "")
                    if not pwd and ssid == config.get("wifi_ssid"):
                        pwd = config.get("wifi_password", "")     # 名称不变、密码留空 = 保持原密码
                    config["wifi_ssid"] = ssid
                    config["wifi_password"] = pwd
                    save_json(CONFIG_FILE, config)
                    sync_req = True     # 立即用新网络试一次校时，不必重启
                    await response_html(writer, notice_page(
                        "已保存 Wi-Fi「%s」，正在联网校时（约 20 秒）……<br><br>"
                        "<small>期间热点可能短暂断开，手机会自动重连。之后每天自动联网校时一次，校完即断开。</small>"
                        % esc(ssid), 25))
                else:
                    await response_redirect(writer, "/wifi")
            elif path == "/reset_wifi":
                config["wifi_ssid"] = ""
                config["wifi_password"] = ""
                save_json(CONFIG_FILE, config)
                await response_html(writer, notice_page("已清除 Wi-Fi 配置，时钟将仅离线运行"))
            else:
                await response_error(writer, 404, "Not Found")
        else:
            await response_error(writer, 405, "Method Not Allowed")
    except Exception as e:
        print("Web handling error:", e)
        try:
            await response_error(writer, 400, "Bad Request")
        except Exception:
            pass
    finally:
        await writer.aclose()
        gc.collect()


async def web_server_task():
    try:
        await asyncio.start_server(handle_client, "0.0.0.0", 80)
        print("Web server listening on :80")
    except Exception as e:
        print("Server crashed:", e)


def main():
    clear()
    apply_settings()
    # ESP8266 会把 Wi-Fi 开关状态存进 flash，开机时 SDK 会按上次的状态自动开热点。
    # 热点不在这里先关后开 (手机可能已经连上了，见 ap_window)，只关掉 STA，后面按需打开
    network.WLAN(network.STA_IF).active(False)
    init_rtc_chip()
    loop = asyncio.get_event_loop()
    loop.create_task(clock_render_task())
    loop.create_task(web_server_task())
    loop.create_task(net_task())
    try:
        loop.run_forever()
    except KeyboardInterrupt:
        print("Stopping...")
    finally:
        clear()


if __name__ == "__main__":
    main()
