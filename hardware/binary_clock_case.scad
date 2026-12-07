// =========================================================================
// Parametric Case for Pico W + 8x4 LED Matrix Clock
// Designed by Antigravity AI
// =========================================================================

// --- 选择要渲染的部件 ---
// "case"      : 外壳主体（包含前边框和主仓体，带 USB 出线孔；左右两个端面各 2 个沉头孔拧进后盖角柱，
//               上下两个长边正中各 1 个沉头孔拧进后盖中间横梁，共 6 颗 M2x8 沉头螺丝）
// "grid"      : 遮光光栅（用于物理隔离 LED 光线，建议用黑色耗材打印）
// "diffuser"  : 前置柔光片（厚度 0.6mm，建议用半透明或白色耗材打印）
// "back"      : 后盖板（带散热孔和 4 根角柱；角柱伸长到离托盘/压盖顶面 cover_clamp_gap，把内件压住不再前后晃；
//               角柱外侧有横向自攻底孔；正中一道横梁贯穿上下，两端也有底孔；外壳上 6 颗 M2x8 沉头螺丝拧进来）
// "d1_holder" : 主板托盘 (D1 Mini 下沉小盒 + DS3231 小盒；USB 端到 DS3231 小盒末端的底面是一个平面，
//               直接坐在灯板背面上；尾部 (走线窗口那一圈) 保持原来离灯板 4mm 悬空，下面走灯板的线。
//               底面贴床打印，只有尾部那一圈需要支撑)
// "d1_lid"    : D1 Mini 工字形压盖 (4 颗 M2x4)，顶面朝下打印
// "d1_test"   : 只截取托盘 USB 端那一段 (两颗贴边螺丝孔)，先打这个配 D1 压盖试拧
// "rtc_lid"   : DS3231 小盒盒盖 (罩住模块，排针侧留走线口，4 颗 M2x4)，顶面朝下打印
// "rtc_test"  : 只截取托盘上 DS3231 小盒下半的一块，先打这个配盒盖试装，确认尺寸后再打整块托盘
// "usb_test"  : 只截取外壳 USB 端那一截 (端墙 + Type-C 开孔)，先打这个确认母座对孔，再打整个外壳
// "rtc_view"  : 预览：托盘 + D1 Mini + DS3231 + 两个压盖 (装配状态)
// "all"       : 组装预览模式
part = "all";

// --- 参数配置 (单位: mm) ---
$fn = 60;                    // 圆角精细度

// 点阵屏参数
pitch_x = 8.40;              // 8列方向（长轴，即X轴）LED 灯珠中心距
pitch_y = 7.80;              // 4行方向（短轴，即Y轴）LED 灯珠中心距
cols = 8;                    // 列数
rows = 4;                    // 行数
led_size = 5.0;              // 灯珠尺寸 (5050)
grid_t = 3.0;                // 光栅厚度/高度 (标准 3.0mm)

// PCB 参数
pcb_w = 69.8;                // PCB 长度 (原 71.0mm，缩减 1.2mm)
pcb_h = 31.3;                // PCB 宽度 (原 32.5mm，缩减 1.2mm)
pcb_t = 1.6;                 // PCB 厚度
component_h = 2.5;           // 背面元件最高高度

// 外壳与间隙参数
wall = 2.0;                  // 外壳壁厚
clearance = 0.4;             // 配合间隙
front_lip = 1.5;             // 正面挡边宽度
case_depth = 18.6;           // 外壳内部总深度 (在 19.5mm 基础上降低 0.9mm，内件叠高 12.7mm + 后盖柱 5.0mm 后余 1.4mm 余量)

// 免螺丝球头卡扣参数 (凹坑半径 - 凸球半径 = 0.2mm 配合间隙，勿随意破坏该差值)
// 后盖固定：原来是角柱上的碰珠卡进外壳侧壁凹坑 (免螺丝)，现在改成 6 颗 M2x8 沉头螺丝：
//   - 外壳左右两个端面各 2 颗，横着拧进后盖的 4 根角柱 (就在原来碰珠的位置)；
//   - 外壳上下两个长边正中各 1 颗，拧进后盖中间那道贯穿上下的横梁两端 (原来为了好拆没有这道梁，
//     后盖中间会鼓，现在用螺丝固定就加上)。
// 外壳只有 2mm 壁厚，盘头螺丝沉不进去，所以用 90° 沉头孔：M2 沉头螺丝 (帽径 3.8) 装好后与外壳平齐。
cover_screw_len = 8.0;       // 沉头螺丝长度 (按全长算)：M2x8，帽顶比外壳低 0.2，吃进角柱/横梁 6.0
cover_post_x = 7.0;          // 角柱在螺丝处沿 X 的深度：原来 5，往里加长 2 做成螺丝凸台，M2x8 的底孔才放得下
cover_beam_w = 4.0;          // 中间横梁沿 X 的宽度
cover_beam_mid_h = 3.0;      // 横梁中段高度 (从后盖内表面往下)：中段抬高，给 D1 到 DS3231/灯板的导线留空间
cover_beam_end = 8.5;        // 横梁两端全高段的起点 |Y| (两端要装下 6.4 深的底孔)
cover_cs_d = 4.2;            // 沉头孔口径 (90° 锥)：帽径 3.8 的沉头螺丝装好后比端面低约 0.2
cover_screw_dz = 2.5;        // 螺丝中心离后盖内表面的距离 (= 原碰珠位置)

// Type-C 出线孔参数
usb_hole_w = 10.0;           // 开孔宽度 Y 向 (原 12.0，收窄 2.0mm)
usb_hole_y = -1.0;           // 开孔 Y 向平移，对准实际装机后的母座 (显示屏朝上、正对开孔看：正=右挪，负=左挪。
                             // 旧导轨托盘实测 -1.6 最佳；换成下沉小盒后照片实测母座在旧孔中心右边约 0.7mm，改 -1.0；
                             // 再调以 0.2 为步进)
usb_hole_h = 4.6;            // 开孔高度 Z 向 (原 8.0；母座壳高约 3.26mm，取 4.6 上下各余 0.67mm，吸收堆叠装配浮动)
usb_conn_z_offset = 0.97;    // 开孔中心相对模型母座中心 (盒底 + 壳高/2 = -2.17) 的 Z 微调，负=朝显示屏面，正=朝后盖面。
                             // 实测校准：上一版打印的开孔中心在 -2.0，实装 (后盖压着内件) 看母座比它朝后盖偏约 0.8，
                             // 所以母座实际中心 = -2.0 + 0.8 = -1.2 = 模型 + 0.97。
                             // D1 Mini 的 Type-C 装在板子底面，是板子最低点，直接坐在 D1 小盒盒底上，
                             // 母座中心 = 盒底 + 母座壳高/2，再加 cover_clamp_gap/2 (后盖压住内件后剩下的那点余量取中)，
                             // 最后把孔的上下边对齐到 0.2 层线 (外壳正面贴床打印)。孔高 4.6 - 壳高 3.26 后单边余 0.67
usb_shell_h = 3.26;          // USB-C 母座金属壳高度
layer_h = 0.2;               // 打印层高 (0.4 喷嘴)
cover_stack_extra = 1.4;     // 实测内件顶面比模型高的量：角柱按 0.2 间隙做时，后盖还差约 1.2 装不进 -> 1.2 + 0.2
cover_clamp_gap = -0.2;      // 后盖角柱末端离托盘/压盖顶面 (按实测顶面算) 的间隙；负数 = 预压：
                             // 角柱比内件顶面长 0.2，后盖放上去先高出一点，拧沉头螺丝时锥面把后盖拉到位，
                             // 底下所有东西被压紧不晃 (比上一次打印的角柱短 1.0)。
                             // 拧不进去就往 0 调，拧紧后还能晃就再往负调原来角柱只有 5mm 长，离托盘顶面还有 1.4mm，
                             // 内件 (柔光片 + 光栅 + 灯板 + 托盘) 能前后晃 1.4mm，Type-C 对不准孔；角柱伸长后只剩这点余量

// DS3231 实时时钟模块 ("DS3231 For Pi" 迷你版，CR927 焊片电池，SOIC-16 芯片) 参数
// 安装方式：剪掉 5pin 排母后，芯片面朝下放进托盘上的 DS3231 小盒，电池面朝后盖，
// 再盖上盒盖 (完整罩住模块，只在排针一侧留走线口)，4 颗 M2x4 自攻螺丝锁住 (不用胶)。
// 托盘前段 (USB 端到 DS3231 小盒末端) 底面是一个平面，直接坐在灯板背面上 (前提：灯板背面这一段是平的，
//   只有走线/焊盘)；尾部走线窗口那一圈保持离灯板 4mm 悬空，给灯板的引线留空间。
// 灯板背面到托盘顶面只有 7.5mm，装下盒底 + 7mm 模块后，盒盖整体高出托盘顶面约 1.3mm：
//   盒盖是一块圆角平板，盖住整个小盒 (连同两道侧壁)；下方 ±Y 两侧的螺丝耳沉进托盘，
//   沉头孔让螺丝头完全沉入。
// 螺丝耳放在 ±Y 两侧、夹在两道完整高度的 ±X 侧壁之间。托盘底面贴床打印，所有凹槽和沉台都朝上开口；
//   只有尾部悬空的那一圈要加支撑。盒盖顶面是一个平面，贴床打印。
// 各家 PCB 尺寸不一 (公开外形 14x13.5 ~ 14x16)，打印前请用卡尺量实物后修改下面几项。
rtc_pcb_x = 14.0;            // 模块 PCB 沿 X 尺寸 (焊盘排那条边朝 -X，即朝向 D1 Mini)
rtc_pcb_y = 14.0;            // 模块 PCB 沿 Y 尺寸
rtc_h = 7.0;                 // 模块总厚度 (芯片面 + PCB + 电池面，实测 7.0)
rtc_press_h = 6.9;           // 盒底到盒盖内顶面的距离：比模块薄 0.1mm，拧紧后压紧
rtc_floor_t = 0.9;           // 盒底板厚 (托盘底面直接贴灯板，盒底上表面高度与之前一致)
rtc_cell_x = 8.0;            // 电池中心距焊盘排那条边 (仅用于预览)
rtc_pin_x = 1.3;             // 排针中心距焊盘排那条边
rtc_pin_n = 5;               // 排针数 (+ D C NC -)，2.54 间距，沿 Y 居中
rtc_pcb_t = 1.2;             // 模块 PCB 厚度 (仅用于预览)
rtc_chip_h = 2.65;           // 芯片面最高高度 (SOIC-16 宽体封装最大 2.65)
rtc_clear = 0.3;             // 盒内腔单边间隙
led_gap = 0.0;               // 托盘前段底面离灯板背面的间隙 (0 = 直接坐在灯板上，取代原来的 4 个支撑脚)

// 盒壁、盒盖与螺丝 (孔径沿用 new-s3 FLIGHT RADAR 实测数据)
m2_len = 4.0;                // M2x4 螺丝杆长 (头下长度)
m2_d = 2.0;                  // M2 螺纹外径
m2_pilot = 1.9;              // M2 自攻底孔 (new-s3 实测：Ø2.1 偏松 -> Ø1.9)
m2_clear = 2.4;              // M2 过孔 (与 new-s3 M3 过孔同样 +0.4 余量)
m2_head_d = 3.9;             // 沉头孔直径 (实物螺丝头 Ø3.5 + 0.4)
m2_head_h = 1.6;             // 沉头孔深度 (按盘头最高 1.6 留，螺丝头完全沉入)
head_floor = 1.2;            // 沉头孔下方留料 (同 new-s3)
cb_margin = 0.8;             // 沉头孔四周最少留料
rtc_xwall = 1.6;             // 盒子 ±X 侧壁厚 (这两侧不放螺丝)
rtc_box_x0 = 5.8;            // 盒子 -X 外侧离 D1 小盒末端的距离 (这段托盘放 D1 压盖天线端的 2 颗螺丝)
lid_clr = 0.2;               // 螺丝耳与托盘沉台的单边间隙
lid_t = 1.0;                 // 盒盖在模块正上方的厚度 (5 层 @0.2)
lid_r = 1.0;                 // 盒盖竖向外圆角
press_adj = 0.0;             // 试装微调 (同 new-s3 finger_adj)：压不紧就加，盖不平就减

// D1 Mini 下沉小盒 + 工字形压盖 (ESP 屏蔽罩朝后盖)
// 板子从上方直接放进下沉小盒 (盒底与 DS3231 盒底同高)：前头 Type-C 着地，
//   尾部 (天线端) 搭在 3.6mm 高的垫台上 (比 Type-C 高一层 0.2)，端面顶住比螺丝沉台高 1.5mm 的挡墙，
//   中间的芯片悬空。盒底 0.8、垫台顶面 4.4、挡墙顶面 6.2 (离床面) 都是 0.2 的整数倍。
// USB 端完全不留墙：板子和压盖的 USB 端都与托盘端面齐平、敞开，由外壳挡住 (数据线插入深度与原来一样)。
// 托盘底面贴床打印，USB 端两个角的沉台朝上开口，不需要支撑。
// 板子靠压盖定位：压盖在 WiFi 钢盖 (ESP 屏蔽罩) 的位置开窗，钢盖卡在窗里当限位器，同时散热；
//   X 向不留间隙：板子天线端顶住内腔端墙，窗口 USB 一侧贴住钢盖，插拔数据线时板子前后都不会动；
//   压盖底面压在 ESP 模块板上钢盖四周那一圈，USB 端一条 3mm 宽的压条横跨板宽压住 PCB 端部 (连着两角螺丝耳)，
//   盖好拧紧后板子上下左右都动不了。钢盖比托盘顶面高约 0.6mm，从窗口里露出来散热。
// 压盖顶面与托盘顶面齐平，形状像"工"字：中间一条在两排排针之间，两头各一条横跨板子两端
//   (端部没有排针)；4 颗 M2x4 锁在四个角，螺丝帽全部沉入压盖 (沉头孔)：天线端两颗在板子末端外侧；
//   USB 端两颗在 2.85mm 宽的侧壁里尽量居中 (帽子外缘离外壳内壁 0.1，沉头孔朝外侧敞开 0.3)。
//   两排排针与侧壁之间留出走线槽。
d1_l = 34.3;                 // D1 Mini 板长 (官方图纸 34.3)
d1_w = 25.6;                 // D1 Mini 板宽
d1_h = 5.8;                  // D1 Mini 总厚度 (下面芯片 + PCB + ESP 模块板 + 钢盖，实测 5.8)
d1_pcb_t = 1.0;              // D1 Mini PCB 厚度
d1_usbc_h = 3.4;             // Type-C 母座在 PCB 下方伸出的高度 (Type-C + PCB = 4.4mm 实测)，是板子最低点
d1_pad = [3.0, 3.4 + 0.2];   // 天线端垫台 [沿板长宽度, 高度]：Type-C 高度 3.4 再加一层 (0.2，0.4 喷嘴常用层高)，
                             // 实装确认尾部要比 Type-C 那头略高一点
d1_floor_t = 0.8;            // D1 小盒盒底厚 (托盘底面贴床)：取 0.2 的整数倍，盒底和垫台顶面都落在层线上，
                             // 切片不会再 ±0.1 圆整 (原来跟 DS3231 盒底一样是 0.9，正好落在半层上)
d1_end_wall = [1.2, 1.5];    // 天线端挡墙 [沿板长厚度 (3 道 0.4 线), 比天线端螺丝沉台高出的量]：
                             // 板子尾部端面整个顶在这面墙上；只做在两颗天线端螺丝之间，压盖对应位置让开
d1_usb_notch = 0.5;          // USB 端螺丝耳让开板边的宽度：耳朵坐沉台的那段从内腔壁再往外退这么多，
                             // 压盖和板子各有 ±0.2 的活动量，板边不会再顶到螺丝耳把压盖一侧顶起来
d1_module = [24.0, 16.0];    // ESP-12F 模块板 [长, 宽]，天线端与 D1 板子天线端对齐
d1_module_t = 0.8;           // ESP 模块板厚度
d1_shield = [15.5, 13.0];    // WiFi 钢盖 [长, 宽] (按照片估算，请实测)
d1_shield_h = 2.0;           // WiFi 钢盖高度 (实测 2mm)
d1_shield_x0 = 7.0;          // 钢盖靠天线一侧的边离板子天线端的距离 (请实测)
d1_shield_clr = 0.3;         // 压盖窗口与钢盖的单边间隙 (Y 向两侧和天线一侧)
d1_win_usb_clr = 0.0;        // 窗口 USB 一侧与钢盖的间隙：0 = 贴住钢盖，拔数据线时板子不会往外滑
                             // (盖不下去就加 0.1)
d1_win_ant_extra = 1.5;      // 窗口向天线一侧多开的长度 (让开模块上的 LED)
d1_press = 0.1;              // 压盖压在 ESP 模块板上的压紧量
d1_usb_press = d1_press - 0.2;   // USB 端压条压 PCB 的量：实装两角垫块压得太紧，比原来短一层 (0.2)
d1_usb_bar = 3.0;            // USB 端压条沿板长的宽度：横跨整个板宽，把两角的垫块连成一条，板子 USB 端整条被压住
d1_lid_relief = 0.5;         // 模块以外压盖底面抬高的量 (让开 PCB 顶面的焊点和小元件)
d1_clear = 0.2;              // 小盒内腔 Y 向单边间隙
d1_end_clr = 0.0;            // 板子天线端与内腔端墙的间隙：0 = 顶住端墙，插数据线时板子不会往里退
                             // (USB 端敞开，板子长度有误差也只是在 USB 端多出一点)
d1_spine_hy = 9.5;           // 压盖中间那条的半宽 (排针中心在 ±11.43，带线焊点外缘约 ±10.2)
d1_strap_usb = 7.0;          // USB 端横条长 (最近的排针中心距 USB 端 8.81)
d1_strap_ant = 6.0;          // 天线端横条长 (最近的排针中心距天线端 7.71)
d1_usb_head = [3.5, 1.6];    // 螺丝帽实物 [直径, 最大高度]：全部沉入 m2_head_h 深的沉头孔
d1_ant_screw_y = 11.5;       // 天线端两颗螺丝的 Y 位置 (靠近两个角)

// 内部部件的具体尺寸计算
inner_w = pcb_w + clearance * 2;
inner_h = pcb_h + clearance * 2;
outer_w = inner_w + wall * 2;
outer_h = inner_h + wall * 2;
outer_d = case_depth + wall * 2;

// 主板中面 Z 位 = 前壁内表面 + 匀光片 + 光栅 + 灯板 + 托盘腿 + 半个托盘厚
// (原来出线孔的 Z 位是写死的 -0.8，改 case_depth 时孔不会跟着主板走，这里改为由堆叠推导)
board_z = -outer_d/2 + 1.5 + 0.6 + grid_t + pcb_t + 4.0 + 3.5/2;

// Pico W 尺寸参数（用于设计内部支架和出线孔）
pico_w = 51.5;
pico_h = 21.0;
pico_usb_w = 12.0;           // USB 插头宽度空间
pico_usb_h = 8.0;            // USB 插头高度空间

// =========================================================================
// 核心模块定义
// =========================================================================

// 后盖螺丝在外壳上的过孔 + 90° 沉头孔 (局部 +Z 朝外，原点在外表面)
module cover_cs_hole() {
    translate([0, 0, -wall - 1]) cylinder(d = m2_clear, h = wall + 2, $fn = 24);
    translate([0, 0, -(cover_cs_d - m2_d)/2]) cylinder(d1 = m2_d, d2 = cover_cs_d, h = (cover_cs_d - m2_d)/2 + 0.01, $fn = 32);
    cylinder(d = cover_cs_d, h = 1, $fn = 32);
}

// 1. 外壳主体 (Case Body)
module case_body() {
    difference() {
        // 外壳外轮廓（带圆角）
        minkowski() {
            cube([outer_w - 4, outer_h - 4, outer_d - 2], center=true);
            cylinder(r=2, h=2, center=true);
        }
        
        // 内部主仓体掏空 (简化设计，前壁/正面挡边厚度减薄为 1.5mm 以优化光效并节省耗材，所有内件堆叠依靠正面挡边和后盖紧压)
        translate([0, 0, 1.25])
            cube([inner_w, inner_h, outer_d - 0.5], center=true);
            
        // 正面显示视窗
        cube([inner_w - front_lip*2, inner_h - front_lip*2, outer_d + 2], center=true);
        
        // 侧面 Type-C 接口开孔 (X 向 10mm 确保彻底切透 2mm 侧壁；Y/Z 对中到实际装机后的母座位置)
        translate([-outer_w/2, usb_hole_y, usb_center_z])
            cube([10.0, usb_hole_w, usb_hole_h], center=true);
            
        // 后盖固定螺丝：左右两个端面各 2 个 (对准后盖角柱)，上下两个长边正中各 1 个 (对准后盖横梁)，
        //   都是 M2 过孔 + 90° 沉头孔
        for (x_sign = [-1, 1], y_sign = [-1, 1])
            translate([x_sign * outer_w/2, y_sign * cover_screw_y, cover_screw_z])
                rotate([0, x_sign * 90, 0]) cover_cs_hole();                    // 局部 +Z 朝外
        for (y_sign = [-1, 1])
            translate([0, y_sign * outer_h/2, cover_screw_z])
                rotate([-y_sign * 90, 0, 0]) cover_cs_hole();
    }
}

// 2. 遮光光栅 (Grid Divider)
module grid() {
    grid_w = inner_w - 0.4;
    grid_h = inner_h - 0.4;
    
    difference() {
        // 光栅外框
        cube([grid_w, grid_h, grid_t], center=true);
        
        // 阵列掏空 8x4 灯孔
        for (col = [0 : cols - 1]) {
            for (row = [0 : rows - 1]) {
                // 计算每个灯珠中心相对位置
                x_pos = (col - (cols - 1)/2) * pitch_x;
                y_pos = (row - (rows - 1)/2) * pitch_y;
                
                translate([x_pos, y_pos, 0])
                    cube([led_size + 0.2, led_size + 0.2, grid_t + 1], center=true);
            }
        }
    }
}

// 3. 前置柔光片 (Diffuser)
module diffuser() {
    diff_w = inner_w - 0.4;
    diff_h = inner_h - 0.4;
    diff_t = 0.6; // 适合打印 2-3 层厚度，达到最佳柔光效果
    
    cube([diff_w, diff_h, diff_t], center=true);
}

// 4. 后盖板 (Back Cover)
module back_cover() {
    cover_w = inner_w - 0.4;
    cover_h = inner_h - 0.4;
    cover_t = 2.0;
    
    difference() {
        union() {
            // 后盖主平板
            cube([cover_w, cover_h, cover_t], center=true);
            
            // 4 根角柱紧贴 4 个角 (5mm x 5mm，实心，外侧有横向自攻底孔)
            for (x_sign = [-1, 1]) {
                for (y_sign = [-1, 1]) {
                    x = x_sign * (cover_w/2 - 2.5);
                    y = y_sign * (cover_h/2 - 2.5);
                    
                    // 角柱：伸到离内件顶面 cover_clamp_gap，把内件压在前壁上不再前后晃
                    translate([x, y, cover_t/2 + min(5.0, cover_post_len)/2])
                        cube([5, 5, min(5.0, cover_post_len)], center=true);
                    // 超出 5mm 的部分让开托盘尾部的灯板走线窗口 (四个角柱都切掉同样的内角，后盖装哪个方向都行)
                    if (cover_post_ext > 0)
                        translate([0, 0, cover_t/2 + 5.0 - 0.01])
                            linear_extrude(cover_post_ext + 0.01) difference() {
                                translate([x - 2.5, y - 2.5]) square(5);
                                square([2 * ((inner_w - 0.4)/2 - 3.0), (inner_h - 0.4) - 6.0], center = true);
                            }
                    // 螺丝凸台：角柱在螺丝那一段往里加长到 cover_post_x，M2x8 的底孔才放得下
                    translate([x_sign > 0 ? cover_w/2 - cover_post_x : -cover_w/2, y - 2.5, cover_t/2 - 0.01])
                        cube([cover_post_x, 5, cover_boss_h + 0.01]);
                }
            }

            // 中间横梁：贯穿上下 (Y 向)，两端全高装底孔，中段抬高给导线让路
            for (y_sign = [-1, 1])
                translate([-cover_beam_w/2, y_sign > 0 ? cover_beam_end : -cover_h/2, cover_t/2 - 0.01])
                    cube([cover_beam_w, cover_h/2 - cover_beam_end, cover_boss_h + 0.01]);
            translate([-cover_beam_w/2, -cover_h/2, cover_t/2 - 0.01])
                cube([cover_beam_w, cover_h, cover_beam_mid_h + 0.01]);
        }
        
        // 角柱横向自攻底孔 (外壳端面的 M2 沉头螺丝拧进来)
        for (x_sign = [-1, 1], y_sign = [-1, 1])
            translate([x_sign * (cover_w/2 + 1), y_sign * cover_screw_y, cover_t/2 + cover_screw_dz])
                rotate([0, -x_sign * 90, 0]) cylinder(d = m2_pilot, h = 1 + cover_pilot_depth, $fn = 24);
        // 横梁两端的自攻底孔 (外壳上下长边正中的 M2 沉头螺丝拧进来)
        for (y_sign = [-1, 1])
            translate([0, y_sign * (cover_h/2 + 1), cover_t/2 + cover_screw_dz])
                rotate([y_sign * 90, 0, 0]) cylinder(d = m2_pilot, h = 1 + cover_pilot_depth, $fn = 24);

        // 散热栅格孔 (中间掏空条纹，防止 Wemos D1 Mini 封闭过热；正中那条让给横梁)
        for (i = [-3, -2, -1, 1, 2, 3]) {
            translate([i * 6, 0, 0])
                cube([2.5, cover_h - 12, cover_t + 2], center=true);
        }
    }
}

// 5. D1 Mini 主板定位夹层 (插卡式导轨设计)
holder_t = 3.5;                          // 夹层厚度
leg_h = 4.0;                             // 主平板底面到灯板背面的距离 (前段整体补实；尾部保持这段悬空走线)
win_x0 = (inner_w - 0.4)/2 - 3.0 - 25.0; // 右侧镂空窗口左边缘 X (= 7.1)
rtc_in_x = rtc_pcb_x + rtc_clear * 2;    // DS3231 小盒内腔尺寸
rtc_in_y = rtc_pcb_y + rtc_clear * 2;

// DS3231 小盒位置与高度 (托盘局部坐标：原点 = 托盘中心，+Z 朝后盖)
rtc_drop = leg_h - led_gap;                            // 托盘底面 (= 小盒底面) 低于主平板底面 4.0，直接贴灯板背面
box_x0 = rtc_box_x0;                                   // 盒子 X 向外轮廓
cav_x0 = box_x0 + rtc_xwall;                           // 内腔 (模块 PCB 的 -X 边 = cav_x0 + rtc_clear)
cav_x1 = cav_x0 + rtc_in_x;
box_x1 = cav_x1 + rtc_xwall;
screw_dx = lid_clr + cb_margin + m2_head_d/2;          // 螺丝离螺丝耳 X 端的距离
screw_y = rtc_in_y/2 + cb_margin + m2_head_d/2;        // 螺丝 Y 位置 (沉头孔离内腔边留 cb_margin)
box_hy = screw_y + m2_head_d/2 + cb_margin + lid_clr;  // 盒子 Y 向半宽 (螺丝耳外缘 + 间隙)
rtc_screws = [for (x = [cav_x0 + screw_dx, cav_x1 - screw_dx], s = [-1, 1]) [x, s * screw_y]];
rtc_base_z = -holder_t/2 - rtc_drop + rtc_floor_t;    // 盒底面 (模块芯片面坐在这里)
press_z = rtc_base_z + rtc_press_h;                    // 盒盖内顶面 (压紧面)
lid_top = press_z + lid_t;                             // 盒盖顶面 (一个平面)
seat_z = lid_top - m2_head_h - head_floor;             // 螺丝耳底面 (托盘沉台面)，保证沉头孔深度
cover_inner_z = outer_d/2 - 2.0;                       // 后盖内表面 (装配坐标)
pilot_depth = m2_len - head_floor + 0.4;               // 自攻底孔深度 (从沉台面往下)
wire_hy = (rtc_pin_n - 1) * 2.54 / 2 + 1.2;           // 走线口半宽 (两端排针外侧各留 1.2)
wire_slot_x = rtc_clear + rtc_pin_x + 1.7;             // 走线口伸进内腔的深度 (盖住电池，只露排针)

// 螺丝长度检查 (同 new-s3：螺纹吃进深度要比底孔浅至少 0.2mm)
assert(m2_len - head_floor <= pilot_depth - 0.2, "M2 螺丝太长，底孔不够深");
assert(m2_len - head_floor >= 2.0, "M2 螺丝吃进盒壁不足 2mm，锁不牢");
assert(seat_z - pilot_depth >= -holder_t/2 - rtc_drop + 0.5, "底孔太深，会打穿盒底");
// 螺丝耳必须沉进托盘 (否则盒盖底下会悬空)；盒盖顶面不能碰后盖
assert(seat_z < holder_t/2, "螺丝耳没有沉进托盘");
assert(board_z + lid_top <= cover_inner_z - 0.3, "盒盖太高，会顶到后盖");
// 沉头孔留料、盒子不能超出托盘外框；右侧要给灯板 DIN 的 3 根线留出窗口
assert(screw_dx * 2 + 0.8 <= rtc_in_x, "两颗螺丝的沉头孔在 X 向重叠");
assert(box_hy <= (inner_h - 0.4)/2 - 1.0, "盒子 Y 向太宽，托盘外框剩不到 1mm");
assert((inner_w - 0.4)/2 - 3.0 - box_x1 >= 5.0, "盒子 X 向太长，挤占灯板接线窗口");
assert(led_gap >= 0, "托盘底面不能低于灯板背面");

// D1 Mini 下沉小盒与工字形压盖 (托盘局部坐标)
d1_floor_z = -holder_t/2 - rtc_drop + d1_floor_t;     // 盒底面 (Type-C 着地面)
d1_bot_h = d1_h - d1_pcb_t - d1_module_t - d1_shield_h;    // 下面芯片高度 (= 2.0，悬空，仅用于预览)
d1_pcb_bot = d1_floor_z + d1_usbc_h;                   // PCB 底面 = Type-C / 垫台顶面
d1_pcb_mid = d1_pcb_bot + d1_pcb_t/2;
d1_pcb_top = d1_pcb_bot + d1_pcb_t;
d1_mod_top = d1_pcb_top + d1_module_t;                 // ESP 模块板顶面 (钢盖底)
d1_press_z = d1_mod_top - d1_press;                    // 压盖压紧面 (模块板上钢盖四周一圈)
d1_gen_z = d1_mod_top + d1_lid_relief;                 // 模块以外的压盖底面
d1_lid_top = holder_t/2;                               // 压盖顶面与托盘顶面齐平
d1_seat_z = d1_lid_top - m2_head_h - head_floor;       // 四角螺丝耳底面 (托盘沉台面)
d1_cav_hy = d1_w/2 + d1_clear;                         // 小盒内腔半宽
d1_bx0 = -(inner_w - 0.4)/2;                           // 板子 USB 端 = 托盘端面 (齐平)
d1_bx1 = d1_bx0 + d1_l;                                // 板子天线端
d1_x1 = d1_bx1 + d1_end_clr;                           // 内腔天线端 (板子顶住这面墙)
d1_mx0 = d1_bx1 - d1_module[0];                        // ESP 模块板范围
d1_win_x0 = d1_x1 - d1_shield_x0 - d1_shield[0] - d1_win_usb_clr;  // 钢盖窗口 USB 一侧：板子顶住天线端墙时贴住钢盖
d1_win_x1 = d1_bx1 - d1_shield_x0 + d1_shield_clr + d1_win_ant_extra;
d1_win_hy = d1_shield[1]/2 + d1_shield_clr;
// USB 端两颗：在侧壁里尽量居中 (帽子外缘离外壳内壁 0.1)，沉头孔，螺丝帽完全沉入
d1_usb_ear_x0 = d1_bx0;                               // 螺丝耳与托盘端面齐平
d1_usb_sx = d1_bx0 + m2_head_d/2 + cb_margin;          // 沉头孔离端面留 cb_margin
d1_usb_sy = inner_h/2 - 0.1 - d1_usb_head[0]/2;
d1_usb_ear_x1 = d1_usb_sx + m2_head_d/2 + cb_margin;
d1_usb_ear_y0 = d1_cav_hy - 1.7;                       // 螺丝耳伸到板子上方那段的内边 (压住 PCB 两个角)
d1_usb_seat_z = d1_lid_top - m2_head_h - head_floor;  // 墙上那段的沉台面 (与天线端同深，帽子完全沉入)
d1_usb_ear_zb = d1_pcb_top - d1_usb_press;             // 伸到板子上方那段 + USB 端压条的底面
d1_usb_wall_in = d1_usb_sy - m2_pilot/2 - d1_cav_hy;   // 底孔内侧留料
d1_usb_wall_out = (inner_h - 0.4)/2 - d1_usb_sy - m2_pilot/2;   // 底孔外侧留料
// 天线端两颗：板子末端外侧
d1_ant_sx = d1_x1 + lid_clr + cb_margin + m2_head_d/2;
d1_ant_ear_x1 = d1_ant_sx + m2_head_d/2 + cb_margin;
d1_ant_ear_hy = d1_ant_screw_y + m2_head_d/2 + cb_margin;
d1_screws = [for (s = [-1, 1]) [d1_usb_sx, s * d1_usb_sy], for (s = [-1, 1]) [d1_ant_sx, s * d1_ant_screw_y]];
d1_pilot_depth = m2_len - head_floor + 0.4;

assert(d1_bot_h > 0.5 && d1_bot_h < d1_usbc_h, "D1 Mini 厚度拆分不对");
assert(d1_lid_top - d1_gen_z >= 0.8, "D1 压盖太薄");
assert(d1_lid_top - d1_press_z >= 1.0, "钢盖窗口限位深度不够");
assert(board_z + d1_mod_top + d1_shield_h <= cover_inner_z - 0.5, "钢盖会顶到后盖");
assert(d1_win_hy < d1_module[1]/2 - 0.8, "窗口太宽，压不到模块板两侧");
assert(d1_win_x0 > d1_mx0 + 0.5, "窗口超出模块板 USB 一侧");
assert(d1_usb_wall_in >= 0.2 && d1_usb_wall_out >= 0.6, "USB 端底孔两侧留料太薄");
assert(d1_usb_sy + d1_usb_head[0]/2 <= inner_h/2 - 0.05, "USB 端螺丝帽会顶到外壳内壁");
assert(d1_usb_head[1] <= m2_head_h, "螺丝帽比沉头孔高，会顶到后盖角柱");
assert(d1_usb_seat_z + head_floor - 0.5 >= d1_usb_ear_zb, "USB 端沉头孔底下压 PCB 的那层太薄");
assert(d1_usb_seat_z - d1_pilot_depth >= -holder_t/2 - rtc_drop + 0.5, "USB 端底孔太深");
assert(d1_usb_sy - m2_d/2 - d1_w/2 >= 0.1, "USB 端螺丝离板边太近");
assert(d1_usb_ear_x1 <= d1_bx0 + 8.81 - 1.2 - 0.3, "USB 端螺丝耳会压到排针");
assert(d1_strap_usb <= 8.81 - 1.2 - 0.3, "USB 端横条会压到排针");
assert(d1_usb_bar <= d1_strap_usb, "USB 端压条比横条还宽");
assert(d1_strap_ant <= 7.71 - 1.2 - 0.3, "天线端横条会压到排针");
assert(d1_spine_hy <= 11.43 - 1.2 - 0.5, "压盖中间那条太宽，会压到排针焊点");
assert(d1_ant_ear_hy + lid_clr <= (inner_h - 0.4)/2 - 1.0, "天线端螺丝耳太宽");
assert(rtc_box_x0 >= d1_ant_ear_x1 + lid_clr + 0.4 - 1e-6, "DS3231 小盒和 D1 天线端螺丝耳重叠");
assert(d1_seat_z - d1_pilot_depth >= -holder_t/2 - rtc_drop + 0.5, "D1 压盖底孔太深");
assert(d1_pad[1] > 0 && d1_pad[1] <= d1_usbc_h + 0.4, "天线端垫台高度不对");
d1_wall_hy = d1_ant_screw_y - m2_head_d/2 - cb_margin;   // 挡墙半宽：夹在两颗天线端螺丝的沉头孔之间
d1_wall_top = d1_seat_z + d1_end_wall[1];                 // 挡墙顶面
assert(d1_wall_top > d1_floor_z + d1_pad[1] + d1_pcb_t, "挡墙没有高过 PCB 顶面");
assert(d1_wall_top + lid_clr <= d1_gen_z, "挡墙顶到压盖的天线端横条");

// 外壳 Type-C 开孔中心 (装配坐标)：跟着 D1 Mini PCB 走
usb_center_ideal = board_z + d1_floor_z + usb_shell_h/2 + max(cover_clamp_gap, 0)/2 + usb_conn_z_offset;
usb_center_z = round((usb_center_ideal - usb_hole_h/2 + outer_d/2) / layer_h) * layer_h - outer_d/2 + usb_hole_h/2;
assert(abs(usb_center_z - usb_center_ideal) <= layer_h/2 + 1e-6, "Type-C 开孔对层线时偏得太多");
// 后盖角柱长度：伸到实测内件顶面 (模型顶面 + cover_stack_extra) 上方 cover_clamp_gap
cover_post_len = cover_inner_z - (board_z + holder_t/2 + cover_stack_extra + cover_clamp_gap);
cover_post_ext = cover_post_len - 5.0;                     // 超出原来 5mm 的部分 (要让开走线窗口的角)
assert(cover_post_len > 2.0, "后盖角柱太短");
// 后盖固定螺丝 (装配坐标)
cover_screw_y = (inner_h - 0.4)/2 - 2.5;                    // 角柱中心 Y
cover_screw_z = cover_inner_z - cover_screw_dz;            // 螺丝中心 Z
cover_pilot_depth = cover_screw_len + 0.2 - wall - 0.2 + 0.4;   // 角柱上的底孔深度 (从角柱外侧面算，最长螺丝再留 0.4)
cover_boss_h = cover_screw_dz + m2_pilot/2 + 1.05;          // 螺丝凸台/横梁两端高度 (从后盖内表面往下，底孔下面留 1.05)
assert(cover_pilot_depth <= cover_post_x - 0.5, "后盖螺丝太长，会打穿角柱凸台");
assert((inner_h - 0.4)/2 - cover_pilot_depth >= cover_beam_end + 0.5, "横梁底孔伸进了中段");
assert(cover_beam_mid_h >= 2.5, "横梁中段太薄");
assert(cover_inner_z - cover_boss_h >= board_z + holder_t/2 + cover_stack_extra + 0.3,
       "螺丝凸台/横梁两端离内件太近，会跟角柱抢着顶 (只让角柱压)");
assert(cover_screw_y + cover_cs_d/2 <= outer_h/2 - 2.0, "沉头孔跑到外壳圆角上了");
assert(cover_inner_z - cover_screw_z - m2_pilot/2 >= 1.0, "底孔离后盖板太近");

// DS3231 小盒 (属于托盘)：从盒底一直到托盘顶面的实体
module rtc_box_lower() {
    translate([box_x0, -box_hy, -holder_t/2 - rtc_drop])
        cube([box_x1 - box_x0, box_hy * 2, holder_t + rtc_drop]);
}
// 挖空：模块内腔 (留盒底) + 两侧螺丝耳沉台 (夹在两道完整高度的 ±X 侧壁之间)
module rtc_box_cavity() {
    translate([cav_x0, -rtc_in_y/2, rtc_base_z])
        cube([rtc_in_x, rtc_in_y, holder_t + leg_h]);
    translate([cav_x0, -box_hy, seat_z])
        cube([rtc_in_x, box_hy * 2, holder_t]);
}

// D1 Mini 下沉小盒 (属于托盘)：USB 端到 DS3231 小盒之间整段，从盒底到托盘顶面
module d1_box_lower() {
    translate([-(inner_w - 0.4)/2, -(inner_h - 0.4)/2, -holder_t/2 - rtc_drop])
        cube([rtc_box_x0 + (inner_w - 0.4)/2, inner_h - 0.4, holder_t + rtc_drop]);
}
// 挖空：放板子的内腔 (USB 端敞开，板子与托盘端面齐平) + 四角螺丝耳沉台
//   (托盘底面贴床打印，这些沉台都朝上开口，不需要支撑)
module d1_box_cavity() {
    hw = (inner_w - 0.4)/2;
    hh = (inner_h - 0.4)/2;
    translate([-hw - 1, -d1_cav_hy, d1_floor_z]) cube([d1_x1 + hw + 1, d1_cav_hy * 2, holder_t + leg_h]);   // USB 端敞开
    for (s = [-1, 1])
        translate([d1_bx0 - 1, s > 0 ? d1_cav_hy - 0.01 : -hh - 1, d1_usb_seat_z])
            cube([d1_usb_ear_x1 + lid_clr - d1_bx0 + 1, hh + 1 - d1_cav_hy + 0.01, holder_t]);
    translate([d1_x1 - 0.01, -(d1_ant_ear_hy + lid_clr), d1_seat_z])
        cube([d1_ant_ear_x1 + lid_clr - d1_x1 + 0.01, (d1_ant_ear_hy + lid_clr) * 2, holder_t]);
}

module d1_holder() {
    holder_w = inner_w - 0.4;
    holder_h = inner_h - 0.4;

    difference() {
    union() {
        difference() {
            union() {
                // 主平板 (整条，底面离灯板 leg_h)
                cube([holder_w, holder_h, holder_t], center=true);
                // 前段 (USB 端 → DS3231 小盒末端)：整块补实到灯板背面，底面是一个平面 (取代原来的 4 个支撑脚)；
                //   尾部 (box_x1 以后，走线窗口那一圈) 不补，保持原来悬空，下面走灯板的线
                translate([-holder_w/2, -holder_h/2, -holder_t/2 - rtc_drop])
                    cube([box_x1 + holder_w/2, holder_h, holder_t + rtc_drop]);
            }

            // 5. 右侧灯板走线窗口 (上下贯通，保持不动)
            translate([holder_w/2 - 25.0/2 - 3.0, 0, -rtc_drop/2])
                cube([25.0, holder_h - 6.0, holder_t + rtc_drop + 2], center=true);

        }

        // 7. DS3231 小盒 (填回窗口左半部分)
        rtc_box_lower();
        // 8. D1 Mini 下沉小盒
        d1_box_lower();
    }
        rtc_box_cavity();
        difference() {
            d1_box_cavity();
            // 第一级台阶：天线端垫台 (横跨小盒宽度)，托住 PCB 尾部
            translate([d1_x1 - d1_pad[0], -d1_cav_hy - 1, d1_floor_z - 1]) cube([d1_pad[0] + 1, d1_cav_hy * 2 + 2, d1_pad[1] + 1]);
            // 第二级台阶：天线端挡墙，比螺丝沉台高出 d1_end_wall[1]，板子尾部端面整个顶在上面
            translate([d1_x1, -d1_wall_hy, d1_floor_z - 1]) cube([d1_end_wall[0], d1_wall_hy * 2, d1_wall_top - d1_floor_z + 1]);
        }
        // D1 压盖的 4 个 M2 自攻底孔 (盲孔，从四角沉台面往下)
        for (i = [0 : len(d1_screws) - 1]) let (p = d1_screws[i], z0 = i < 2 ? d1_usb_seat_z : d1_seat_z)
            translate([p[0], p[1], z0 - d1_pilot_depth])
                cylinder(d = m2_pilot, h = d1_pilot_depth + 1, $fn = 24);
        // 4 个 M2 自攻底孔 (盲孔，从螺丝耳沉台面往下)
        for (p = rtc_screws)
            translate([p[0], p[1], seat_z - pilot_depth])
                cylinder(d = m2_pilot, h = pilot_depth + 1, $fn = 24);
    }
}

// DS3231 小盒盒盖 (托盘局部坐标，即装配位置)
//   一块圆角平板，盖住整个小盒 (连同两道 ±X 侧壁)，顶面是一个平面，高出托盘顶面约 1.3mm；
//   模块正上方 lid_t 厚，内顶面压住电池；下方 ±Y 两侧的螺丝耳沉进托盘，各 2 颗 M2x4
//   (沉头孔，螺丝头完全沉入)；只在 -X 侧 (排针那一边) 开走线口。
module rtc_lid_body() {
    eps = 0.01;
    difference() {
        union() {
            // 顶板：坐在 ±X 侧壁顶面和托盘顶面上
            hull() for (x = [box_x0 + lid_r, box_x1 - lid_r], y = [-box_hy + lid_r, box_hy - lid_r])
                translate([x, y, holder_t/2]) cylinder(r = lid_r, h = lid_top - holder_t/2, $fn = 24);
            // 两侧螺丝耳 (沉进托盘沉台)
            for (s = [-1, 1])
                translate([cav_x0 + lid_clr, s > 0 ? rtc_in_y/2 : -(box_hy - lid_clr), seat_z])
                    cube([rtc_in_x - lid_clr * 2, box_hy - lid_clr - rtc_in_y/2, holder_t/2 - seat_z + eps]);
        }
        // 模块上方掏空，内顶面离盒底 rtc_press_h，比模块薄 0.1 = 压紧量
        translate([cav_x0, -rtc_in_y/2, seat_z - 1])
            cube([rtc_in_x, rtc_in_y, press_z - press_adj - seat_z + 1]);
        // 走线口：只露出排针焊点
        translate([box_x0 - 1, -wire_hy, seat_z - 1])
            cube([cav_x0 + wire_slot_x - box_x0 + 1, wire_hy * 2, lid_top - seat_z + 2]);
        // 4 个沉头螺丝孔
        for (p = rtc_screws) translate([p[0], p[1], 0]) {
            translate([0, 0, seat_z - 1]) cylinder(d = m2_clear, h = head_floor + 2, $fn = 24);
            translate([0, 0, seat_z + head_floor]) cylinder(d = m2_head_d, h = lid_top - seat_z, $fn = 32);
        }
    }
}

// 打印姿态：顶面贴床，螺丝耳朝上，无需支撑
module rtc_lid() {
    translate([-box_x0, 0, lid_top]) rotate([180, 0, 0]) rtc_lid_body();
}

// 盒盖装配位置 (托盘局部坐标)
module rtc_lid_assembled() {
    rtc_lid_body();
}

// D1 Mini 工字形压盖 (托盘局部坐标，即装配位置)
//   顶面与托盘顶面齐平；WiFi 钢盖位置开窗 (限位 + 散热)，窗口四周往下伸出一圈压在 ESP 模块板上；
//   模块以外的底面抬高，让开 Type-C 母座；四角螺丝耳沉进托盘，4 颗 M2x4 (螺丝帽全部沉入，压盖顶面上没有凸起)。
module d1_lid_body() {
    eps = 0.01;
    hh = (inner_h - 0.4)/2;
    sy = d1_cav_hy - lid_clr;
    t = d1_lid_top - d1_gen_z;
    difference() {
        union() {
            translate([d1_bx0, -d1_spine_hy, d1_gen_z]) cube([d1_l, d1_spine_hy * 2, t]);                 // 中间一条
            translate([d1_bx0, -sy, d1_gen_z]) cube([d1_strap_usb, sy * 2, t]);                             // USB 端横条
            translate([d1_bx1 - d1_strap_ant, -sy, d1_gen_z]) cube([d1_strap_ant + (d1_x1 - d1_bx1) + lid_clr + eps, sy * 2, t]);  // 天线端横条
            translate([d1_mx0, -d1_module[1]/2, d1_press_z]) cube([d1_module[0], d1_module[1], d1_gen_z - d1_press_z + eps]);  // 压模块板的一圈
            for (s = [-1, 1]) {                                                                               // USB 端螺丝耳
                translate([d1_usb_ear_x0, s > 0 ? d1_cav_hy + d1_usb_notch : -hh, d1_usb_seat_z])             // 墙上那段：坐沉台 (离板边让开 d1_usb_notch)
                    cube([d1_usb_ear_x1 - d1_usb_ear_x0, hh - d1_cav_hy - d1_usb_notch, d1_lid_top - d1_usb_seat_z]);
                translate([d1_usb_ear_x0, s > 0 ? d1_usb_ear_y0 : -(d1_cav_hy + d1_usb_notch + 0.1), d1_usb_ear_zb])  // 板子上方那段：压住 PCB 角
                    cube([d1_usb_ear_x1 - d1_usb_ear_x0, d1_cav_hy + d1_usb_notch + 0.1 - d1_usb_ear_y0, d1_lid_top - d1_usb_ear_zb]);
            }
            translate([d1_bx0, -(d1_cav_hy + d1_usb_notch + 0.1), d1_usb_ear_zb])                           // USB 端压条：横跨板宽，连通两角垫块
                cube([d1_usb_bar, (d1_cav_hy + d1_usb_notch + 0.1) * 2, d1_gen_z - d1_usb_ear_zb + eps]);
            translate([d1_x1 + lid_clr, -d1_ant_ear_hy, d1_seat_z])                                          // 天线端螺丝耳
                cube([d1_ant_ear_x1 - d1_x1 - lid_clr, d1_ant_ear_hy * 2, d1_lid_top - d1_seat_z]);
        }
        // 让开托盘天线端挡墙 (两颗天线端螺丝之间)
        translate([d1_x1 - lid_clr, -(d1_wall_hy + lid_clr), d1_seat_z - 1])
            cube([d1_end_wall[0] + lid_clr * 2, (d1_wall_hy + lid_clr) * 2, d1_wall_top + lid_clr - d1_seat_z + 1]);
        // WiFi 钢盖窗口 (贯穿)：钢盖卡在里面限位，同时散热
        translate([d1_win_x0, -d1_win_hy, d1_press_z - 1]) cube([d1_win_x1 - d1_win_x0, d1_win_hy * 2, d1_lid_top - d1_press_z + 2]);
        // 4 个沉头螺丝孔 (螺丝帽完全沉入，USB 端两颗的沉头孔朝外侧敞开约 0.3mm)
        for (i = [0 : len(d1_screws) - 1]) let (p = d1_screws[i], z0 = i < 2 ? d1_usb_seat_z : d1_seat_z)
            translate([p[0], p[1], 0]) {
                translate([0, 0, min(z0, d1_usb_ear_zb) - 1]) cylinder(d = m2_clear, h = d1_lid_top - min(z0, d1_usb_ear_zb) + 2, $fn = 24);
                translate([0, 0, z0 + head_floor]) cylinder(d = m2_head_d, h = m2_head_h + 1, $fn = 32);
            }
    }
}

// 打印姿态：顶面贴床，压模块的一圈和四角螺丝耳朝上，无需支撑
module d1_lid() {
    translate([-d1_bx0, 0, d1_lid_top]) rotate([180, 0, 0]) d1_lid_body();
}

// D1 Mini 示意模型 (ESP 屏蔽罩朝上，仅用于预览/干涉检查，原点 = 托盘中心)
module d1_mock() {
    color("RoyalBlue") translate([d1_bx0, -d1_w/2, d1_pcb_bot]) cube([d1_l, d1_w, d1_pcb_t]);
    color("DarkSlateBlue") translate([d1_mx0, -d1_module[1]/2, d1_pcb_top]) cube([d1_module[0], d1_module[1], d1_module_t]);   // ESP 模块板
    color("Silver") translate([d1_bx1 - d1_shield_x0 - d1_shield[0], -d1_shield[1]/2, d1_mod_top])
        cube([d1_shield[0], d1_shield[1], d1_shield_h]);                                                // WiFi 钢盖
    color("Black") translate([d1_bx0 + 12, -4, d1_pcb_bot - d1_bot_h]) cube([8, 8, d1_bot_h]);            // CH340 等下面芯片 (悬空)
    color("DimGray") translate([d1_bx0 - 0.5, usb_hole_y - 4.47, d1_pcb_bot - d1_usbc_h])
        cube([7.35, 8.94, d1_usbc_h]);                                                                   // Type-C 母座 (板子底面)
    for (s = [-1, 1], i = [0 : 7]) color("Gold")                                                          // 两排排针焊点
        translate([d1_bx0 + 8.81 + i * 2.54, s * 11.43, d1_pcb_top]) cylinder(d = 1.8, h = 1.0, $fn = 12);
}

// DS3231 模块示意模型 (芯片面朝下，仅用于预览，原点 = 托盘中心)
module rtc_module_mock() {
    translate([cav_x0 + rtc_clear, -rtc_pcb_y/2, rtc_base_z]) {
        // SOIC-16 宽体芯片 (朝下坐在盒底)
        color("Black") translate([rtc_pcb_x/2 - 3.75, rtc_pcb_y/2 - 5.2, 0]) cube([7.5, 10.4, rtc_chip_h]);
        // PCB
        color("DarkGreen") translate([0, 0, rtc_chip_h]) cube([rtc_pcb_x, rtc_pcb_y, rtc_pcb_t]);
        // CR927 电池 (朝上，顶面 = 模块总厚度 rtc_h)
        color("Gold") translate([rtc_cell_x, rtc_pcb_y/2, rtc_chip_h + rtc_pcb_t])
            cylinder(d=9.5, h=rtc_h - rtc_chip_h - rtc_pcb_t);
        // 焊盘排 (+ D C NC -) 在 -X 边
        for (i = [0 : rtc_pin_n - 1]) color("Silver")
            translate([rtc_pin_x, rtc_pcb_y/2 + (i - (rtc_pin_n - 1)/2) * 2.54, rtc_chip_h + rtc_pcb_t])
                cylinder(d=1.6, h=1.0, $fn=12);
    }
}

// =========================================================================
// 组装逻辑与输出
// =========================================================================

if (part == "none") {
    // 不渲染任何东西 (供 include / 干涉检查脚本使用)
} else if (part == "case") {
    case_body();
} else if (part == "grid") {
    grid();
} else if (part == "diffuser") {
    diffuser();
} else if (part == "back") {
    back_cover();
} else if (part == "d1_holder") {
    d1_holder();
} else if (part == "rtc_lid") {
    rtc_lid();
} else if (part == "d1_lid") {
    d1_lid();
} else if (part == "rtc_test") {
    // 试装块：DS3231 小盒下半 + 两侧一段托盘外框，约 27x32mm，配盒盖一起试装
    intersection() {
        d1_holder();
        translate([0, -inner_h/2, -holder_t/2 - leg_h - 1])
            cube([box_x1, inner_h, holder_t + leg_h + 2]);   // 截到小盒末端，不带尾部悬空的那一圈
    }
} else if (part == "d1_test") {
    // 试装块：USB 端那一段 (两颗贴边螺丝孔 + 盒底)，配 D1 压盖试拧
    intersection() {
        d1_holder();
        translate([-(inner_w - 0.4)/2 - 1, -inner_h/2, -holder_t/2 - leg_h - 1])
            cube([d1_usb_ear_x1 + lid_clr + 2.0 + (inner_w - 0.4)/2 + 1, inner_h, holder_t + leg_h + 2]);
    }
} else if (part == "usb_test") {
    // 试装块：外壳 USB 端那一截 (端墙 + Type-C 开孔 + 一小段前壁和侧壁)，正面贴床打印。
    //   把内件的 USB 端塞进去、往显示屏方向按到底，看母座是否在孔正中、数据线能否插到底
    intersection() {
        case_body();
        translate([-outer_w/2 - 1, -outer_h/2 - 1, -outer_d/2 - 1]) cube([wall + 10.0 + 1, outer_h + 2, outer_d + 2]);
    }
} else if (part == "rtc_view") {
    // 预览：托盘 + DS3231 + 盒盖 (装配状态)
    color("MediumPurple") d1_holder();
    rtc_module_mock();
    color("SteelBlue") rtc_lid_assembled();
    d1_mock();
    color("CadetBlue") d1_lid_body();
} else {
    // "all" - 组装预览模式 (带爆炸展开视图)
    // 渲染外壳主体 (半透明以便观察内部)
    %color("SlateGray", 0.3) case_body();
    
    // 1. 渲染柔光片 (最前部，贴着 1.5mm 厚的前壁)
    translate([0, 0, -outer_d/2 + 1.5 + 0.3])
        color("GhostWhite", 0.8) diffuser();
        
    // 2. 渲染遮光光栅 (紧贴柔光片后面)
    translate([0, 0, -outer_d/2 + 1.5 + 0.6 + grid_t/2])
        color("DimGray") grid();
        
    // 3. 渲染模拟 LED PCB
    translate([0, 0, -outer_d/2 + 1.5 + 0.6 + grid_t + pcb_t/2])
        color("ForestGreen") cube([pcb_w, pcb_h, pcb_t], center=true);
        
    // 4. 渲染 D1 Mini 主板夹层 (高 4mm 腿架高在灯板上，爆炸展开 10mm 以便观察)
    translate([0, 0, -outer_d/2 + 1.5 + 0.6 + grid_t + pcb_t + 4.0 + 3.5/2 + 10]) {
        color("Purple") d1_holder();
        rtc_module_mock();   // DS3231 模块 (芯片面朝下坐在小盒里)
        translate([0, 0, 6]) color("SteelBlue") rtc_lid_assembled();   // 盒盖 (再向上展开 6mm)
        translate([0, 0, 6]) color("CadetBlue") d1_lid_body();          // D1 压盖 (再向上展开 6mm)
    }
        
    // 5. 渲染后盖板 (带 5x5x5mm 卡扣柱，嵌入式安装，爆炸展开 25mm 便于查看)
    translate([0, 0, outer_d/2 - 1.0 + 25])
        rotate([180, 0, 0])
        color("DarkSlateGray") back_cover();
}
