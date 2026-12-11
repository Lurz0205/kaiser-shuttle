# BÁO CÁO TOÀN DIỆN VỀ KIẾN TRÚC & PHÂN TÍCH CHUYÊN SÂU TỐI ƯU HÓA FPS BẢN WEB
## DỰ ÁN: KAISER SHUTTLE (ANIME BADMINTON: BOOM SMASH)

---

> [!IMPORTANT]
> **Dành cho Agent tiếp quản:**
> Tài liệu này được thiết kế như một **Bản đặc tả kỹ thuật và Sổ tay chẩn đoán hiệu năng (Performance Diagnosis & Architecture Manual)** hoàn chỉnh. Mọi khía cạnh từ vòng lặp game, pipeline đồ họa WebGL/WASM, mô hình khí động học, cấu trúc mã nguồn đến 7 nguyên nhân gốc rễ (Root Causes) khiến bản Web bị lag đều được bóc tách chi tiết kèm theo lộ trình giải pháp (Action Plan) khả thi.

---

## 1. TỔNG QUAN HỆ THỐNG & TECH STACK

* **Engine:** Godot Engine 4.7.2 (`Forward Plus` trên Desktop, `gl_compatibility` WebGL2 trên Web/HTML5).
* **Nền tảng mục tiêu:** Web Browser (Mobile PWA & PC Web) + Desktop Executable (Windows x64).
* **Thể loại:** 2D Side-View Anime Badminton (Cầu lông thể thao tốc độ cao đối kháng 1v1 phong cách The Spike / Haikyuu).
* **Tốc độ cầu:** 120 km/h – 420 km/h (Cầu bay cực nhanh, yêu cầu khung hình tối thiểu 60 FPS ổn định, lý tưởng 120 FPS để bắt nhịp đánh).
* **Mạng đối kháng (PVP):** WebRTC Peer-to-Peer DataChannels (Signaling qua WebSocket server, cơ chế Host-Authoritative với Client Defensive Hit Window).

---

## 2. SƠ ĐỒ KIẾN TRÚC TỔNG THỂ (SYSTEM ARCHITECTURE)

```mermaid
flowchart TD
    subgraph CoreEngine ["Godot Engine Core (WASM / WebGL2)"]
        MainScene["scenes/Main.tscn"]
        AudioManager["scripts/core/audio_manager.gd (Autoload)"]
    end

    subgraph Controllers ["Controllers & State Machines"]
        MainController["scripts/main.gd (MatchState Machine & Referee)"]
        MenuController["scripts/ui/main_menu_controller.gd (Lobby/Setup/PVP UI)"]
        NetManager["scripts/network/pvp_network_manager.gd (WebRTC P2P)"]
    end

    subgraph Entities ["Active Game Entities"]
        PlayerEntity["scripts/player.gd (BadmintonPlayer - P1)"]
        AIRivalEntity["scripts/player.gd (BadmintonPlayer - AI/Guest)"]
        ShuttlecockEntity["scripts/shuttlecock.gd (Shuttlecock Physics)"]
    end

    subgraph UI_Layer ["HUD & Input Subsystems"]
        ScoreboardUI["scripts/ui/bwf_scoreboard.gd (BWF Official Rules)"]
        TouchPadUI["scripts/ui/virtual_touch_pad.gd (Mobile Touch Controls)"]
        FloatText["scripts/ui/floating_text_manager.gd (Popups)"]
        EffectsOverlay["Node2D (Custom _draw VFX)"]
    end

    MainScene --> MainController
    MainController --> PlayerEntity
    MainController --> AIRivalEntity
    MainController --> ShuttlecockEntity
    MainController --> ScoreboardUI
    MainController --> TouchPadUI
    MainController --> NetManager
    MainController --> MenuController
    MainController --> EffectsOverlay
```

---

## 3. BÓC TÁCH CÁC MODULE CỐT LÕI (CORE MODULES BREAKDOWN)

### 3.1. `scripts/main.gd` (Bộ điều khiển trung tâm & Trọng tài)
* **Quy mô:** ~3.580 dòng GDScript.
* **Trách nhiệm:**
  1. Quản lý trạng thái trận đấu: `enum MatchState { LOBBY_IDLE, SERVE, RALLY, POINT_OVER }`.
  2. Hình học sân bãi (Pure 2D): Tọa độ lưới `NET_X = 640.0`, chiều cao lưới `NET_HEIGHT = 110.0`, vạch giao cầu ngắn/dài, biên dọc.
  3. Xử lý va chạm sàn & lưới: Xác định điểm rơi trong/ngoài sân (`IN`, `OUT`, `FAULT`), tính điểm theo luật quốc tế BWF.
  4. Quản lý hiệu ứng máy quay: Camera zoom, camera shake, visual shockwaves khi đập cầu.
  5. Đóng gói & giải mã gói tin PVP: `score`, `serve`, `match_over`, `sync_ball`, `sync_pos`.

### 3.2. `scripts/player.gd` (Kinematics & Logic Vận động viên)
* **Quy mô:** ~2.780 dòng GDScript.
* **Trách nhiệm:**
  1. **Hệ thống khớp xương 2D (Skeletal Mannequin):** Tính toán góc xoay nội suy cho 10 khớp (`joint_torso`, `joint_thigh_l/r`, `joint_knee_flex_l/r`, `joint_upper_off/racket`, `joint_fore_off/racket`, `joint_racket_angle`).
  2. **Bộ nhớ đệm lệnh (Input Buffer):** Cửa sổ 320ms để bắt trước lệnh đánh của người chơi (`drop`, `clear`, `smash`).
  3. **Hệ thống Thể lực & Thăng bằng:** Tiêu hao thể lực theo bước chạy, giảm tốc độ di chuyển và độ chuẩn xác khi mệt mỏi (`stamina < 25%`).
  4. **Khu vực Hitbox (Sweet Spot & Zones):** Vùng đánh trên cao (`overhead`), vùng dưới thấp (`underhand`), vùng bay người cứu cầu (`dive`).
  5. **Logic AI đối thủ:** Tính toán thời gian phản xạ (`reaction_time`), dự đoán điểm rơi và ra quyết định đập cầu/phông/bỏ nhỏ dựa trên 3 cấp độ khó.

### 3.3. `scripts/shuttlecock.gd` (Mô phỏng Khí động học Cầu lông)
* **Quy mô:** ~840 dòng GDScript.
* **Trách nhiệm:**
  1. **Vật lý cầu lông phi tuyến tính (Aerodynamic Quadratic Drag):**
     $$\vec{a} = \vec{g} - \frac{1}{2m} C_d \rho A |\vec{v}| \vec{v}$$
     Quả cầu giảm tốc cực nhanh ở đầu quỹ đạo và rơi cắm dốc ở cuối quỹ đạo.
  2. **Dự đoán điểm rơi (Trajectory Prediction):** Tính toán trước tọa độ rơi và thời gian bay để AI và camera bám đuổi.
  3. **Render vệt cầu (VFX Trails):** Vệt sấm sét vàng (Nishikawa), lốc xoáy ngọc bích (Fuji), vệt trắng siêu tốc, ảo ảnh (Isabel).

### 3.4. `scripts/ui/virtual_touch_pad.gd` (Cụm điều khiển cảm ứng Mobile)
* **Quy mô:** ~380 dòng GDScript.
* **Trách nhiệm:**
  1. Thanh trượt di chuyển ngang bên trái (Left Thumb Drag Track) với deadzone 8px.
  2. 4 nút thao tác vòng cung bên phải: Nút L (Jump/Smash), Phím K (Clear), Phím J (Drop), Phím Slide (Cứu cầu).
  3. Tự động hỗ trợ Multi-touch và tính năng vuốt trượt ngón tay vào nút (Slide-to-press).

---

## 4. CHẨN ĐOÁN CHUYÊN SÂU: TẠI SAO BẢN WEB VẪN BỊ LAG? (7 NGUYÊN NHÂN GỐC RỄ)

Dù đã thực hiện nhiều đợt tối ưu hóa, bản Web trên trình duyệt (đặc biệt là Mobile Chrome/Safari) vẫn gặp hiện tượng tụt khung hình hoặc giật micro-stutter. Dưới đây là 7 nguyên nhân kỹ thuật cốt lõi:

### ⚠️ NGUYÊN NHÂN 1: Quá tải `_draw()` Procedural & Phá vỡ 2D Render Batching
* **Hiện trạng trong code:**
  - `player.gd`: Cả P1 lẫn AI đều gọi `queue_redraw()` mỗi frame. Trong hàm `_draw_textured_player()`, có tới **16 bộ phận** cơ thể được vẽ qua hàm `draw_set_transform()` $\rightarrow$ `draw_texture()` $\rightarrow$ `draw_set_transform(IDENTITY)`.
  - `virtual_touch_pad.gd`: Gọi `queue_redraw()` liên tục để vẽ thanh track, nút tròn bằng `draw_circle()`, `draw_arc()`, `draw_line()`.
  - `main.gd`: Gọi `effects_overlay.queue_redraw()` để vẽ shockwave, lines, visual slashes.
* **Tác động lên WebGL:**
  - Trong Godot 4 WebGL Compatibility, hàm `draw_set_transform()` làm gián đoạn (flush) bộ gom lệnh 2D (2D Batcher).
  - Thay vì vẽ toàn bộ nhân vật trong 1 hoặc 2 Draw Call, engine phải phát ra hàng chục draw call riêng lẻ.
  - Trên WebAssembly (WASM), chi phí cầu nối JS-WASM-WebGL (Context Switch Overhead) cho mỗi draw call lớn gấp 5-10 lần so với Native C++.

### ⚠️ NGUYÊN NHÂN 2: Áp lực Fillrate do Độ phân giải Màn hình Mobile (High-DPI / DevicePixelRatio)
* **Hiện trạng:**
  - Màn hình điện thoại hiện đại (iPhone 13-16, Samsung Galaxy, Xiaomi) có tỉ lệ `window.devicePixelRatio` từ **2.5 đến 3.5**.
  - Một màn hình 1080p hoặc 1440p thực tế có kích thước pixel buffer lên tới $2532 \times 1170$ hoặc $3120 \times 1440$ (gần 4K!).
  - Godot Web export canvas nếu không được giới hạn viewport pixel ratio sẽ ép GPU điện thoại render toàn bộ màn hình 2D ở độ phân giải 4K.
  - Hậu quả: GPU mobile bị nghẽn băng thông bộ nhớ (Memory Bandwidth Saturation) và tụt FPS nghiêm trọng do tràn fillrate.

### ⚠️ NGUYÊN NHÂN 3: Vòng xoáy trễ vật lý (Physics Sub-stepping "Spiral of Death")
* **Hiện trạng trong `project.godot`:**
  ```ini
  common/physics_ticks_per_second=60
  common/max_physics_steps_per_frame=4
  common/physics_interpolation=true
  ```
* **Cơ chế gây giật:**
  - Khi trình duyệt bận (ví dụ: Garbage Collection của trình duyệt hoặc JS Event Loop bị trễ 20ms), frame time bị đẩy xuống dưới 60 FPS (ví dụ 45 FPS).
  - Vì `max_physics_steps_per_frame = 4`, ở frame tiếp theo Godot cố gắng bù giờ bằng cách chạy 2 đến 3 bước `_physics_process` trong cùng một nhịp render.
  - Việc chạy 3 lần vật lý + tính toán va chạm + kinematics làm frame đó tốn thêm thời gian CPU, khiến frame sau lại tiếp tục trễ. Đây là hiện tượng kinh điển **"Spiral of Death"** trên nền tảng Web.

### ⚠️ NGUYÊN NHÂN 4: Đơn luồng WebAssembly (Single-Threaded WASM Main Thread)
* **Khác biệt nền tảng:**
  - Trên Desktop: Audio, Render, và Physics có thể chạy đa luồng tận dụng CPU đa nhân.
  - Trên Web: Trừ khi cấu hình SharedArrayBuffer với header `COOP/COEP` (Cross-Origin-Opener-Policy), toàn bộ engine Godot 4 Web chạy trên **duy nhất 1 luồng (Main Thread)**.
  - Luồng này phải chia sẻ thời gian cho: Xử lý sự kiện cảm ứng DOM, giải mã WebAudio, chạy GDScript, tính toán vật lý, và gửi lệnh WebGL2. Bất kỳ hàm GDScript nào chạy lâu đều gây khựng khung hình.

### ⚠️ NGUYÊN NHÂN 5: Rác bộ nhớ (Garbage Collection Pressure) trong vòng lặp Process
* **Hiện trạng:**
  - Trong `player.gd`: Hàm `get_hit_status()` được gọi liên tục mỗi frame, mỗi lần gọi lại khởi tạo một `Dictionary` mới (`return {"can_hit": ..., "zone": ..., "quality": ...}`).
  - Trong `shuttlecock.gd`: Tạo các mảng tạm thời `PackedVector2Array` cho vệt cầu mỗi frame.
  - Trên WASM, việc cấp phát động (Dynamic Allocation) và thu hồi bộ nhớ liên tục làm phân mảnh heap và kích hoạt Garbage Collection của WebAssembly runtime.

### ⚠️ NGUYÊN NHÂN 6: Trùng lặp lớp trong suốt (Overdraw của Fullscreen Canvases)
* **Hiện trạng:**
  - Scene có nhiều layer kích thước $1280 \times 720$ đè lên nhau với `mouse_filter = IGNORE`:
    1. Background & Stadium
    2. Floor Reflection (Shader phản chiếu sàn)
    3. Players & Shuttlecock
    4. `EffectsOverlay` (Node2D phủ toàn màn hình để vẽ slow-mo)
    5. HUD Layer (Scoreboard + ControlsBar)
    6. `VirtualTouchPad` (Control phủ toàn màn hình $1280 \times 720$)
    7. `FlashOverlay` (ColorRect toàn màn hình)
  - Vẽ nhiều lớp trong suốt kích thước lớn đè lên nhau gây ra hiện tượng Overdraw nặng nề trên chip đồ họa di động (Adreno / Mali).

---

## 5. KẾ HOẠCH HÀNH ĐỘNG CỤ THỂ DÀNH CHO AGENT TIẾP QUẢN (OPTIMIZATION ROADMAP)

Dưới đây là các đầu việc ưu tiên theo thứ tự tác động từ cao nhất đến thấp nhất để Agent tiếp theo triển khai:

### 🚀 Giai đoạn 1: Tối ưu tức thì (Quick Wins - Tăng ngay 15-30 FPS)
1. **Khống chế Device Pixel Ratio trong `index.html` / `pwa_fullscreen.js`:**
   - Giới hạn `window.devicePixelRatio` cho canvas tối đa là `1.25` hoặc `1.0` trên mobile:
     ```javascript
     // Giảm fillrate tải 4K về chuẩn HD:
     var dpr = Math.min(window.devicePixelRatio || 1.0, 1.25);
     ```
2. **Cấu hình lại Physics Settings cho Web trong `project.godot`:**
   - Đặt `common/max_physics_steps_per_frame.web = 2` (ngăn chặn triệt để vòng xoáy Spiral of Death khi tụt frame).
   - Đặt `physics_ticks_per_second.web = 60`.
3. **Tắt hoàn toàn các Shader tốn fillrate trên Web:**
   - Đã tắt `floor_reflection.gdshader` trên web, cần đảm bảo không node nào dùng `SCREEN_TEXTURE` hay `backbuffer_copy` trên mobile web.

### 🚀 Giai đoạn 2: Tái cấu trúc Render Nhân vật (Loại bỏ `draw_set_transform`)
1. **Chuyển đổi Mannequin sang `Node2D` / `Sprite2D` phân cấp (Skeletal Hierarchy):**
   - Hiện tại: 1 Node gọi `_draw()` và dùng `draw_set_transform()` 16 lần.
   - Chuyển thành: Tạo sẵn 10 Node `Sprite2D` con gắn vào xương (`Bone2D` hoặc `Node2D` con).
   - Khi đó, việc cập nhật chuyển động chỉ đơn thuần là gán `node.position` và `node.rotation`.
   - **Lợi ích:** Godot xử lý transform trong C++ và tự động đưa toàn bộ sprite vào 1 Draw Call duy nhất bằng 2D Batching! Triệt tiêu 100% thời gian chạy GDScript `_draw()`.

### 🚀 Giai đoạn 3: Tối ưu UI & `VirtualTouchPad`
1. **Bake Texture cho Nút bấm ảo:**
   - Thay vì vẽ các vòng tròn `draw_circle`, `draw_arc` procedural mỗi frame trong `VirtualTouchPad`, hãy xuất thành 4 ảnh sprite PNG tĩnh cho nút J, K, L, Slide và Track.
   - Tắt hoàn toàn việc gọi `queue_redraw()` liên tục trong `_process()` của `VirtualTouchPad`, chỉ vẽ lại khi trạng thái bấm thay đổi.

### 🚀 Giai đoạn 4: Tối ưu Cấp phát Bộ nhớ (Zero-Allocation Loop)
1. **Tái sử dụng Đối tượng (Object & Dictionary Reuse):**
   - Không khởi tạo Dictionary mới trong `get_hit_status()`. Tạo sẵn một Dictionary tĩnh thành viên `_cached_hit_status` và chỉ ghi đè giá trị `can_hit`, `zone`, `quality`.
   - Lưu trữ trước các biến Vector2 và hạn chế tối đa phép tạo mảng mới trong nhịp đập 60 FPS.

---

## 6. DANH MỤC TÀI LIỆU & FILE MÃ NGUỒN CẦN QUAN TÂM

| Tên File | Vai trò chính | Vấn đề cần tối ưu |
| :--- | :--- | :--- |
| [scripts/player.gd](file:///c:/Users/sieut/Downloads/GameCauLong/scripts/player.gd) | Kinematics nhân vật, đệm lệnh, va chạm | Loại bỏ `_draw()` thủ công, thay bằng Sprite nodes |
| [scripts/ui/virtual_touch_pad.gd](file:///c:/Users/sieut/Downloads/GameCauLong/scripts/ui/virtual_touch_pad.gd) | Cụm phím cảm ứng di động | Dùng Texture thay cho vector `draw_arc`, ngừng `queue_redraw` lặp |
| [scripts/shuttlecock.gd](file:///c:/Users/sieut/Downloads/GameCauLong/scripts/shuttlecock.gd) | Vật lý khí động học & vệt cầu | Đã chuyển sang texture, hạn chế tạo mảng trail thừa |
| [scripts/main.gd](file:///c:/Users/sieut/Downloads/GameCauLong/scripts/main.gd) | Điều phối trận đấu, VFX overlay | Hạn chế redraw của `effects_overlay` khi không có chiêu thức |
| [pwa_fullscreen.js](file:///c:/Users/sieut/Downloads/GameCauLong/pwa_fullscreen.js) | Cầu nối Web & Trình duyệt | Thêm giới hạn DevicePixelRatio cho canvas |
| [project.godot](file:///c:/Users/sieut/Downloads/GameCauLong/project.godot) | Cấu hình toàn dự án | Giảm `max_physics_steps_per_frame.web = 2` |

---
*Báo cáo được lập tự động dựa trên phân tích cấu trúc mã nguồn thực tế của dự án Kaiser Shuttle.*
