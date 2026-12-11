# Đề Xuất Nâng Cấp Toàn Diện Gameplay & Kiến Trúc Dự Án: Anime Badminton

---

## I. Giải Quyết Bài Toán "Rally Kéo Dài Vô Hạn" (Không Dùng Thanh HP/Thể Lực)

### 1. Vì sao cơ chế "Hết thể lực = Chạy chậm/Mất điểm" lại thất bại?
- **Triệt tiêu cảm xúc (Anti-Juice):** Người chơi cảm thấy bị "phạt" và nhân vật trở nên nặng nề, mất đi sự thanh thoát, tốc độ của một anime thể thao.
- **Biến thành Pay-to-Win / Stat-Check:** Trận đấu bị quyết định bởi ai có chỉ số thể lực cao hơn thay vì phản xạ, đọc tình huống, và kỹ năng căn nhịp.

---

### 2. Bộ 3 Cơ Chế Đột Phá Tạo Điểm Kết Thúc Rally (Anime Game Feel)

```mermaid
flowchart LR
    A["Rally Bắt Đầu"] --> B["Cơ chế 1: Escalating Tension<br>(Gia tốc & Áp lực nhịp cầu)"]
    B --> C["Cơ chế 2: Off-Balance & Weak Return<br>(Cầu non bung cao tạo cơ hội)"]
    C --> D["Cơ chế 3: Flow / Momentum Spike<br>(Kích hoạt Tuyệt kỹ dứt điểm)"]
    D --> E["Kết Thúc Pha Cầu Đẹp Mắt!"]
```

#### Cơ chế 1: "Escalating Rally Tension" (Cầu Tích Điện & Gia Tốc Nhịp Cầu)
- **Quy tắc:** Cứ sau mỗi lần vợt chạm cầu qua lại trong 1 pha bóng, quả cầu tích tụ **Điện áp (Tension Level: 1 $\to$ 5)**:
  - *Chạm 1-3:* Tốc độ tiêu chuẩn, nhịp thăm dò.
  - *Chạm 4-6:* Quả cầu bắt đầu phát sáng tia điện, vận tốc bay tăng thêm 12%, thời gian dừng trên không rút ngắn lại.
  - *Chạm 7+ (Lethal Phase):* Quả cầu rít gió cực đại, vùng Sweet Spot Perfect co hẹp lại. Ai không căn được Perfect sẽ không thể kiểm soát lực, lập tức bung ra **Cầu Non (Weak Return)**.
- **Tác dụng:** Trận đấu tự động đẩy đến cao trào mà không kéo dài vô tận; người chơi càng giằng co càng phải tập trung cao độ để dứt điểm.

#### Cơ chế 2: "Off-Balance & Weak Return" (Trọng Tâm & Phạt Vị Trí)
- Thay vì trừ thể lực, game phạt vào **Chất Lượng Đòn Đánh (Shot Quality)** dựa trên bộ pháp:
  - Nếu vừa chạy nước rút từ đáy sân lên sát lưới mà phải đánh ngay khi cầu sắp chạm đất $\rightarrow$ **Tư thế Mất Thăng Bằng (Off-Balance)**.
  - Đánh trong trạng thái Off-Balance sẽ bung ra quả **Cầu Non Bổng Nhẹ (Pop-Up Float)** rơi lơ lửng ngay giữa sân đối phương.
  - Đối thủ ngay lập tức nhận được tín hiệu âm thanh và ánh sáng "CHANCE BALL!" để bật nhảy đập cắm sàn kết liễu.
- **Tác dụng:** Điểm số được ghi thông qua **chiến thuật ép góc** (ép đối thủ chạy ra sau rồi bỏ nhỏ sát lưới) chứ không phải đập nhau đến kiệt sức.

#### Cơ chế 3: "Momentum / Flow Gauge" (Thanh Hưng Phấn Đổi Đòn)
- **Tích lũy:** 
  - Đánh trúng Perfect: $+25\%$ Flow.
  - Đọc đúng hướng cầu đập của đối phương: $+15\%$ Flow.
- **Kích hoạt khi đầy (Burst / Special Shot):**
  - **Player:** Có thể tung ra *Tsubame Gaeshi* (cú cắt cầu bẻ góc hiểm sát góc chết) hoặc *Nishikawa Golden Smash* (đập cầu gập vuông góc).
  - Cú đánh này có vận tốc xé gió và quỹ đạo đặc biệt, đối thủ chỉ có thể đỡ nếu đã đoán trước vị trí và vào thế thủ sẵn.

---

### 3. Cân Bằng Lại AI (Hệ Thống Sai Số Tâm Lý - Pressure Model)

Hiện tại AI mạnh vì AI là máy tính tính toán quỹ đạo 100% chuẩn xác. Để AI giống tuyển thủ thực tế:
1. **Chỉ số Tâm Lý (Mental Pressure):**
   - Khi bị ép chạy liên tục trái - phải hoặc sau chuỗi 2 cú Smash mạnh của Player, chỉ số áp lực của AI tăng lên.
   - Khi áp lực cao, AI có tỉ lệ:
     - Đánh rúc lưới (12%).
     - Phông cầu quá tay ra ngoài vạch cuối sân (15%).
     - Đứng sững 0.15s vì bị lừa hướng (Wrong-foot delay).
2. **AI có thói quen & nhược điểm riêng:**
   - *AI Thủ dai (Defender):* Thích lùi sâu lốp cầu, yếu khi bị kéo lên sát lưới.
   - *AI Tấn công (Attacker):* Thích áp sát nhảy đập, dễ bị hở lưng khi dính phông sâu cuối sân.

---

## II. Phân Luồng & Kiến Trúc Dự Án Cho Quy Mô Lớn (Scalable Clean Architecture)

Để sau này game mở rộng ra: **Nhiều nhân vật (Roster), Kỹ năng riêng, Trang bị vợt/giày, Chế độ cốt truyện (Career), Đấu giải (Tournament), Online Multiplayer** mà không bị rối loạn code, cần tái cấu trúc theo mô hình **Component & State-Driven**:

```
GameCauLong/
├── core/                        # Hệ thống lõi điều phối trận đấu
│   ├── match_manager.gd         # Trọng tài, trạng thái hiệp đấu (Serve, Rally, PointOver)
│   ├── score_system.gd          # Tính điểm, set đấu, match point
│   ├── rules_referee.gd         # Bắt lỗi out, chạm lưới, 1-hit rule
│   └── camera_director.gd       # Shake, Zoom, Impact Slow-mo, Cinematic
│
├── entities/                    # Thực thể trong sân
│   ├── characters/              # Vận động viên
│   │   ├── base_athlete.gd      # Base class: bộ pháp, khớp xoay, hitbox, swing
│   │   ├── athlete_controller.gd# Input mapping cho Player
│   │   ├── ai_brain.gd          # Logic AI, cá tính, mô hình tâm lý (Pressure)
│   │   └── athlete_visual.gd    # Vẽ nhân vật, animation, phục trang
│   └── shuttlecock/             # Quả cầu
│       ├── shuttle_physics.gd   # Quỹ đạo bay, giảm tốc không khí, xoay góc
│       ├── shuttle_trajectory.gd# Thuật toán dự đoán điểm rơi và vòng cung
│       └── shuttle_effects.gd   # Trail sét, khói tốc độ, bóng đổ mặt sàn
│
├── mechanics/                   # Các hệ thống gameplay mở rộng
│   ├── tension_system.gd        # Cầu tích điện tăng tốc theo số lượt rally
│   ├── flow_momentum.gd         # Thanh hưng phấn, tuyệt kỹ đặc biệt
│   └── stance_balance.gd        # Trọng tâm thăng bằng, Weak Return (cầu non)
│
├── data/                        # Tài nguyên & Cấu hình dữ liệu
│   ├── athletes/                # Roster nhân vật (Chỉ số: tốc độ, lực đập, tầm với, skill)
│   ├── rackets/                 # Các loại vợt (Vợt công, vợt thủ, vợt điều cầu)
│   ├── courts/                  # Sân thi đấu (Sàn gỗ, thảm BWF, sân ngoài trời)
│   └── game_tuning.gd           # Hằng số vật lý toàn cục
│
├── ui/                          # Giao diện người dùng
│   ├── hud/                     # Điểm số, thanh Tension, tốc độ đập, Banner
│   ├── menus/                   # Chọn nhân vật, chọn độ khó, cài đặt
│   └── widgets/                 # Nút bấm, thanh trượt
│
└── vfx_audio/                   # Âm thanh & Shader hiệu ứng
    ├── audio_manager.gd         # Tiếng rít giày, tiếng chạm vợt, tiếng sấm sét
    └── shaders/                 # Grayscale manga, phản chiếu sàn, shockwave
```

---

## III. Lộ Trình Triển Khai (Roadmap)

1. **Giai đoạn 1 (Gameplay Tức thì):**
   - Áp dụng hệ thống **Tension Level** (cầu gia tốc theo rally) và **Weak Return** (bung cầu non khi bị ép góc) vào gameplay hiện tại.
   - Thêm tỉ lệ tâm lý lỗi (Pressure Error) cho AI để kết liễu rally tự nhiên.
2. **Giai đoạn 2 (Tái cấu trúc Modular):**
   - Tách `main.gd` thành `MatchManager` và `CameraDirector`.
   - Tách logic AI từ `player.gd` sang module riêng `AIBrain.gd`.
3. **Giai đoạn 3 (Mở rộng Roster & Kỹ năng):**
   - Tạo `AthleteData.tres` cho phép tạo nhiều nhân vật với phong cách chơi khác nhau.
