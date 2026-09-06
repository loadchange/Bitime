// =========================================================================
// Parametric Case for Pico W + 8x4 LED Matrix Clock
// Designed by Antigravity AI
// =========================================================================

// --- 选择要渲染的部件 ---
// "case"      : 外壳主体（包含前边框和主仓体，带 USB 出线孔）
// "grid"      : 遮光光栅（用于物理隔离 LED 光线，建议用黑色耗材打印）
// "diffuser"  : 前置柔光片（厚度 0.6mm，建议用半透明或白色耗材打印）
// "back"      : 后盖板（带散热孔和固定柱）
// "d1_holder" : D1 Mini 主板定位夹层 (外尺寸与 grid.stl 相同，用于固定 D1 Mini)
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
detent_socket_r = 1.2;       // 外壳侧壁凹坑球半径 (原 1.0，放大 0.2mm 以加深咬合)
detent_ball_r = 1.0;         // 后盖侧向凸起球半径 (原 0.8，放大 0.2mm，咬合深度由 0.6mm 提升至 0.8mm)

// Type-C 出线孔参数
usb_hole_w = 10.0;           // 开孔宽度 Y 向 (原 12.0，收窄 2.0mm)
usb_hole_y = -1.6;           // 开孔 Y 向平移，对准实际装机后的母座 (显示屏朝上、正对开孔看：正=右挪，负=左挪。
                             // 实测锚点：-2.6 打印后不如 -1.6（已撤回），-1.6 为目前最佳；再调以 0.2 为步进)
usb_hole_h = 4.6;            // 开孔高度 Z 向 (原 8.0；母座壳高约 3.26mm，取 4.6 上下各余 0.67mm，吸收堆叠装配浮动)
usb_conn_z_offset = -0.5;    // 母座中心相对主板中面(board_z)的 Z 偏移，负=朝显示屏面，正=朝后盖面。
                             // 0 = 压紧装配时的理论对中；第七版用户要求再上移，但孔高4.6-壳高3.26后单边仅余0.67，
                             // 上移超过 0.67 会盖住壳下沿，故取安全值 -0.5；还想更高需连同 usb_hole_h 一起加大。
                             // 前提不变：装配时整摞内件朝显示屏方向压到底，否则堆叠有 ~1.4mm 浮动无法收敛

// 内部部件的具体尺寸计算
inner_w = pcb_w + clearance * 2;
inner_h = pcb_h + clearance * 2;
outer_w = inner_w + wall * 2;
outer_h = inner_h + wall * 2;
outer_d = case_depth + wall * 2;

// 主板中面 Z 位 = 前壁内表面 + 匀光片 + 光栅 + 灯板 + 托盘腿 + 半个托盘厚
// (原来出线孔的 Z 位是写死的 -0.8，改 case_depth 时孔不会跟着主板走，这里改为由堆叠推导)
board_z = -outer_d/2 + 1.5 + 0.6 + grid_t + pcb_t + 4.0 + 3.5/2;
usb_center_z = board_z + usb_conn_z_offset;   // 开孔 Z 对中到母座中心 (中置母座 = 主板中面)

// Pico W 尺寸参数（用于设计内部支架和出线孔）
pico_w = 51.5;
pico_h = 21.0;
pico_usb_w = 12.0;           // USB 插头宽度空间
pico_usb_h = 8.0;            // USB 插头高度空间

// =========================================================================
// 核心模块定义
// =========================================================================

// 1. 外壳主体 (Case Body)
module case_body() {
    cover_h_temp = inner_h - 0.4;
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
            
        // 侧壁卡扣凹坑 (球头定位，用于无螺丝按压式后盖固定，微调对齐至距离顶部边缘 4.14mm)
        for (x_sign = [-1, 1]) {
            for (y_sign = [-1, 1]) {
                translate([x_sign * inner_w/2, y_sign * (cover_h_temp/2 - 2.5), outer_d/2 - 4.14])
                    sphere(r=detent_socket_r, $fn=16);
            }
        }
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
            
            // 4脚紧贴4个角 (5mm x 5mm x 5mm，实心，带卡扣球头)
            for (x_sign = [-1, 1]) {
                for (y_sign = [-1, 1]) {
                    x = x_sign * (cover_w/2 - 2.5);
                    y = y_sign * (cover_h/2 - 2.5);
                    
                    // 角柱
                    translate([x, y, cover_t/2 + 5.0/2])
                        cube([5, 5, 5.0], center=true);
                        
                    // 侧向凸起球头 (X 轴指向外侧)
                    translate([x_sign * cover_w/2, y, cover_t/2 + 2.5])
                        sphere(r=detent_ball_r, $fn=16);
                }
            }
        }
        
        // 散热栅格孔 (中间掏空条纹，防止 Wemos D1 Mini 封闭过热)
        for (i = [-3 : 3]) {
            translate([i * 6, 0, 0])
                cube([2.5, cover_h - 12, cover_t + 2], center=true);
        }
    }
}

// 5. D1 Mini 主板定位夹层 (插卡式导轨设计)
module d1_holder() {
    holder_w = inner_w - 0.4;
    holder_h = inner_h - 0.4;
    holder_t = 3.5; // 夹层厚度
    leg_h = 4.0;    // 支撑腿高度 (用于避免直接盖在灯板上，保持4.0mm安全距离)
    
    pocket_w = 35.1; // D1 Mini 长度方向卡槽深度 (原34.6mm，增加0.5mm以防前面顶死)
    pocket_h = 26.2; // D1 Mini 宽度方向卡槽宽度 (25.6mm板宽 + 0.6mm间隙)
    slot_g = 1.8;    // 导轨槽的高度空间（放 1.6mm 芯片板）
    
    union() {
        difference() {
            // 夹层主平板
            cube([holder_w, holder_h, holder_t], center=true);
            
            // 1. 核心插卡导轨槽 (从最左端直接贯通切入，至右侧留出 0.1mm 的挡墙止位)
            translate([-holder_w/2 + pocket_w/2 - 0.1, 0, 0])
                cube([pocket_w + 0.2, pocket_h, slot_g], center=true);
                
            // 2. D1 Mini 底部芯片与引脚避让槽 (中间完全贯穿)
            translate([-holder_w/2 + pocket_w/2, 0, 0])
                cube([pocket_w - 5.0, pocket_h - 5.0, holder_t + 2], center=true);
                
            // 3. 入口底横梁非对称切除 (切除最左侧入口处的底横梁；上侧y>0切除6.5mm深以使左轨在6.5mm起步，下侧y<=0切除3.5mm以保持右轨头部下移至3.5mm位置)
            translate([-holder_w/2 + 3.25, pocket_h/4, 0])
                cube([6.5, pocket_h/2, holder_t + 2], center=true);
            translate([-holder_w/2 + 1.75, -pocket_h/4, 0])
                cube([3.5, pocket_h/2, holder_t + 2], center=true);
                
            // 4. 导轨内侧接线缺口 (挖掉下侧导轨内侧台阶中段，不伤外部侧壁，将右侧卡口轨道整体向下平移3.0mm，位置变为从3.5mm延伸到8.5mm，长度为5.0mm)
            translate([-holder_w/2 + 17.3, -11.6, 0])
                cube([17.6, 3.0, holder_t + 2], center=true);
                
            // 5. 右侧大面积镂空窗口（方便过线、接线与整体散热）
            translate([holder_w/2 - 25.0/2 - 3.0, 0, 0])
                cube([25.0, holder_h - 6.0, holder_t + 2], center=true);
        }
        
        // 四个支撑脚 (避开灯板 corners 1.0cm 范围内的触点，放置在 x = +/- 22mm, y = +/- 14.45mm 处的侧墙底部，高 4.0mm)
        for (x = [-22, 22]) {
            for (y = [-holder_h/2 + 1.0, holder_h/2 - 1.0]) {
                translate([x, y, -(holder_t/2 + leg_h/2)])
                    cube([4, 2, leg_h], center=true);
            }
        }
    }
}

// =========================================================================
// 组装逻辑与输出
// =========================================================================

if (part == "case") {
    case_body();
} else if (part == "grid") {
    grid();
} else if (part == "diffuser") {
    diffuser();
} else if (part == "back") {
    back_cover();
} else if (part == "d1_holder") {
    d1_holder();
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
    translate([0, 0, -outer_d/2 + 1.5 + 0.6 + grid_t + pcb_t + 4.0 + 3.5/2 + 10])
        color("Purple") d1_holder();
        
    // 5. 渲染后盖板 (带 5x5x5mm 卡扣柱，嵌入式安装，爆炸展开 25mm 便于查看)
    translate([0, 0, outer_d/2 - 1.0 + 25])
        rotate([180, 0, 0])
        color("DarkSlateGray") back_cover();
}
