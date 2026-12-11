# Kế hoạch Siêu Tối Ưu Hóa Bản Web Game (HTML5 / WebGL2)

## 1. Phân Tích Nguyên Nhân Gốc Rễ (Root Cause Analysis)
Tại sao một máy tính chơi mượt Krunker, Venge, Survev (đều là game Web 3D/2D chạy 60-120+ FPS) nhưng lại bị **lag, giật, đơ cả máy và văng trình duyệt (crash)** khi mở bản Web của game?

Qua việc phân tích toàn diện mã nguồn và cấu hình engine, phát hiện **5 "thủ phạm" trí mạng** sau:

1. **GPU Pipeline Stall do sao chép Framebuffer mỗi khung hình (`hint_screen_texture`)**:
   - Node `FloorReflection` (Polygon 1280x175px) chạy shader `floor_reflection.gdshader` gọi `sampler2D screen_texture : hint_screen_texture` và sample 4 lần (lấy mẫu làm mờ).
   - Trong Godot WebGL2 (Compatibility Mode), việc đọc `screen_texture` ép card đồ họa phải dừng toàn bộ luồng xử lý (pipeline stall) để sao chép toàn bộ màn hình vào một texture phụ (`glCopyTexSubImage2D`) **60 lần/giây**.
   - Trên GPU tích hợp (Intel HD, Iris, card laptop phổ thông), điều này làm nghẽn bus bộ nhớ GPU, dẫn đến hiện tượng **treo GPU Driver (TDR timeout)**, đứng hình toàn bộ máy tính trong vài giây và trình duyệt báo mất ngữ cảnh WebGL (`WEBGL_context_lost`) rồi văng ("crack").
   - *Krunker/Venge/Survev tuyệt đối không bao giờ dùng screen-reading shader cho các hiệu ứng mặt sàn.*

2. **Đoạn mã nguy hiểm trong `pwa_fullscreen.js` đè bẹp `requestAnimationFrame`**:
   - `pwa_fullscreen.js` đã monkey-patch `window.requestAnimationFrame` bằng một Web Worker chạy `setInterval(16ms)`.
   - Khi tab bị ẩn hoặc đổi tab, nó cố tình ép Emscripten tiếp tục render vào WebGL context ẩn. Khi người dùng quay lại tab, hàng loạt lệnh WebGL tồn đọng bùng nổ cùng lúc, gây tràn bộ nhớ đệm (buffer overflow) và làm tê liệt trình duyệt.
   - Việc can thiệp vào `requestAnimationFrame` phá hủy bộ điều phối nhịp quét tự nhiên của trình duyệt (144Hz/120Hz/60Hz), gây xé hình và drop FPS nghiêm trọng.

3. **Cấu hình Renderer & Post-Processing Desktop đang bật trên Web**:
   - `project.godot` đang mang cờ `"Forward Plus"` (Renderer Vulkan Desktop) thay vì `gl_compatibility`.
   - Các tính năng khử răng cưa và lọc màu nặng vẫn đang bật trên Web:
     - `anti_aliasing/quality/msaa_2d.web=2`: Ép WebGL2 tạo buffer MSAA đa mẫu, nhân 4x lượng VRAM tiêu thụ.
     - `anti_aliasing/quality/use_debanding.web=true`: Chạy thuật toán tạo nhiễu khử dải màu trên từng pixel mỗi khung hình.
     - `anti_aliasing/quality/screen_space_aa=1`: Chạy thêm 1 lượt FXAA toàn màn hình.
     - `window/vsync/vsync_mode.web=0` (Tắt VSync trên Web): Khiến vòng lặp game chạy không kiểm soát hoặc giật cục do lệch pha với màn hình.

4. **Nạp các thư viện rác và Service Worker không cần thiết**:
   - `export_presets.cfg` nạp `coi-serviceworker.js`: Chỉ cần thiết khi chạy Web đa luồng (`SharedArrayBuffer`), trong khi game đang xuất bản đơn luồng (`variant/thread_support=false`). Service Worker này chặn mọi lượt tải mạng, gây lỗi cache và reload lặp.
   - Vẫn nạp `peerjs.min.js` từ unpkg CDN và `kaiser_pvp.js` (WebRTC cũ) dù game đã chuyển sang WebSocket server trên Render.

5. **Tràn độ phân giải màn hình (High-DPI / Retina Canvas Overflow)**:
   - Trên màn hình 2K, 4K hoặc điện thoại Retina (DPI 2x - 3x), WebGL Canvas tự động nhân kích thước lên 2560x1440 hoặc 3840x2160 pixels, khiến số pixel phải xử lý tăng gấp 4x đến 9x.

---

## 2. Kế Hoạch Đổi Mới Kiến Trúc (Architecture & Implementation)

```mermaid
flowchart TD
    subgraph Client_Web_Runtime [Web Browser Runtime]
        Canvas[HTML5 WebGL2 Canvas] --> PureRAF[Native requestAnimationFrame - Không can thiệp]
        PureRAF --> GodotCore[Godot 4.7 WebGL2 Compatibility]
    end

    subgraph Rendering_Pipeline [Rendering Tối Giản Như Krunker/Survev]
        GodotCore --> Court[2D Stadium Sprite - Tối ưu VRAM]
        GodotCore --> DynamicCourt[Sàn đấu: Gradient tĩnh - KHÔNG SCREEN_TEXTURE]
        GodotCore --> Sprites[Nhân vật & Cầu: Batch CanvasItem]
        GodotCore --> Particles[CPU Dynamic Effects Nhẹ]
    end

    subgraph Web_Configuration [Cấu hình Engine Chuẩn Hóa]
        ProjSettings[project.godot: gl_compatibility, MSAA=0, Debanding=OFF]
        Presets[export_presets.cfg: Xóa bỏ PeerJS, coi-worker, kaiser_pvp]
    end
```

### Chi Tiết Triển Khai Từng Hạng Mục:

#### A. Triệt tiêu hoàn toàn GPU Stall & Framebuffer Blit (`main.gd` & Shaders)
- Trên Web (`OS.has_feature("web")`), tự động ẩn hoặc vô hiệu hóa `FloorReflection` dùng `hint_screen_texture`.
- Thay thế vùng thảm sàn phản chiếu bằng một Polygon đổ bóng chuyển sắc tĩnh nhẹ nhàng (gradient bóng mờ tự nhiên), không tốn dù chỉ 0.01% GPU.
- Chế độ đồ họa mặc định trên Web được gán sang mức tối ưu cao nhất (mượt mà 60 FPS cố định).

#### B. Dọn dẹp sạch sẽ `pwa_fullscreen.js` và HTML Head
- Xóa bỏ 100% đoạn mã can thiệp `window.requestAnimationFrame`, `window.cancelAnimationFrame` và background Web Worker ticker. Để trình duyệt tự do điều phối nhịp vẽ khung hình tối ưu nhất.
- Giữ lại các chức năng an toàn: Fullscreen Toggle, PWA prompt, Clipboard Copy/Paste helper cho PC & Mobile.
- Trong `export_presets.cfg`, gỡ bỏ hoàn toàn:
  - `<script src="coi-serviceworker.js"></script>`
  - `<script src="https://unpkg.com/peerjs@1.5.4/dist/peerjs.min.js"></script>`
  - `<script src="kaiser_pvp.js"></script>`

#### C. Thiết lập thông số Engine chuẩn Web Game trong `project.godot`
- Thiết lập `rendering_method="gl_compatibility"` và `rendering_method.web="gl_compatibility"`.
- Bật đồng bộ khung hình Web: `window/vsync/vsync_mode.web=1` (VSync chuẩn giúp GPU nghỉ ngơi giữa các khung hình, không bị nóng máy hay tụt pin).
- Tắt các bộ lọc gây nghẽn băng thông trên Web:
  - `anti_aliasing/quality/msaa_2d.web=0`
  - `anti_aliasing/quality/use_debanding.web=false`
  - `anti_aliasing/quality/screen_space_aa.web=0`
- Cấu hình âm thanh:
  - `audio/general/output_latency.web=50` (Tăng buffer âm thanh lên 50ms để loại bỏ hoàn toàn hiện tượng rè tiếng, giật tiếng khi CPU bận).
- Cố định tỷ lệ khung hình:
  - `window/stretch/aspect="keep"` (Giữ nguyên tỉ lệ 16:9 sắc nét, tránh méo hình).

#### D. Giới hạn độ phân giải trên màn hình 2K/4K/Retina
- Thiết lập giới hạn tỷ lệ DPI của Canvas WebGL không vượt quá tỉ lệ chuẩn 1.25x hoặc 1.0x, đảm bảo người dùng cắm màn hình 4K hay dùng iPhone 3x Retina vẫn render ở độ phân giải 720p siêu mượt mà không bị ép render hàng triệu pixel vô ích.

---

## 3. Danh Sách Tệp Sẽ Thay Đổi

1. **[MODIFY] `pwa_fullscreen.js`**:
   - Xóa bỏ Web Worker ticker, xóa bỏ monkey-patch `requestAnimationFrame`.
   - Giữ lại bộ xử lý fullscreen, PWA install và clipboard.
2. **[MODIFY] `project.godot`**:
   - Cập nhật các cờ tối ưu WebGL2, vô hiệu hóa MSAA/Debanding/ScreenAA trên web, kích hoạt VSync Web.
3. **[MODIFY] `export_presets.cfg`**:
   - Gỡ bỏ `coi-serviceworker.js`, `peerjs.min.js`, `kaiser_pvp.js` khỏi thẻ `head_include`.
4. **[MODIFY] `scripts/main.gd`**:
   - Thêm kiểm tra `OS.has_feature("web")` để tắt bỏ shader phản chiếu mặt sàn `FloorReflection` gây nghẽn GPU, thay bằng lớp màu phủ tối giản.
5. **[MODIFY] `.github/workflows/deploy.yml`**:
   - Loại bỏ việc sao chép các tệp rác không còn sử dụng (`coi-serviceworker.js`, `kaiser_pvp.js`).

---

## 4. Kế Hoạch Xác Minh (Verification Plan)

### Automated Tests
1. Chạy bộ kiểm thử headless trong Godot Console để đảm bảo logic game không bị ảnh hưởng:
   ```powershell
   & "C:\Users\sieut\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless -s tests/test_pvp_fixes_and_audio.gd
   & "C:\Users\sieut\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless -s tests/test_guest_serve_unlock.gd
   ```

### Manual Verification
1. Xuất bản và đẩy code lên GitHub Pages thông qua `scripts/publish_github.py`.
2. Kiểm tra web build thực tế:
   - Tốc độ tải trang ban đầu (không bị Service Worker tải lại trang 2 lần).
   - Đo FPS đạt 60 FPS ổn định, mượt mà, không bị khựng (stutter) khi nhân vật di chuyển hoặc đập cầu.
   - Thử nghiệm ẩn tab / chuyển tab rồi mở lại: game tiếp tục mượt mà, không bị đóng băng máy hoặc crash WebGL context.
   - Thử nghiệm trên máy cấu hình yếu / card tích hợp không bị tình trạng đơ chuột hay đứng máy.
