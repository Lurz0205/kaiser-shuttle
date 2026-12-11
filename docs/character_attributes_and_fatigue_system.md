# Thiết Kế Đột Phá: Hệ Thống Chỉ Số Nhân Vật & Cơ Sinh Học Cầu Lông (Không Dùng Thanh Máu HP)

Bản thiết kế này giải quyết triệt để 2 bài toán lớn từ người dùng:
1. **"Đập hoài không mệt hả?":** Cơ chế thể lực cơ học thực tế thay thế cho thanh máu truyền thống.
2. **"Tension cao + Timing tệ + Mất thăng bằng $\rightarrow$ Cầu mới có thể OUT":** Công thức mô phỏng vật lý đa yếu tố, biến lỗi OUT thành kết quả công bằng của kỹ năng và tình huống.
3. **Hệ thống chỉ số nhân vật (Character Attributes):** Nền tảng chuyên nghiệp để phát triển hệ thống roster, giải đấu, và phong cách thi đấu độc bản (Archetypes).

---

## 1. Cơ Chế "Kinetic Smash Torque" (Lực Đập & Quá Tải Cơ Sinh Học)

> [!IMPORTANT]
> **Nguyên tắc tối thượng:** Tuyệt đối KHÔNG làm nhân vật chạy chậm như rùa hay kiệt sức lết trên sân. Người chơi vẫn luôn giữ tốc độ di chuyển và bật nhảy thanh thoát. Sự "mệt" nằm ở **Độ Rung Cổ Tay & Lực Phát Cầu (Torque)**.

```mermaid
flowchart TD
    A["Smash Lần 1: 100% Lực Torque<br/>Vận tốc 190+ km/h • Sweet spot rộng"] -->|Nếu Smash liên tiếp không nhịp nghỉ| B["Smash Lần 2: 80% Lực Torque<br/>Vận tốc 165 km/h • Khớp vai gồng căng"]
    B -->|Tiếp tục spam Smash| C["Smash Lần 3: 65% Lực Torque (Overheat)<br/>Vận tốc 140 km/h • Sweet spot co hẹp • Recovery delay +0.15s"]
    
    B -.->|Thực hiện 1 cú Drop êm ái hoặc Clear thả lỏng| D["HỒI PHỤC TỨC THÌ 100% TORQUE!<br/>Cơ bắp nhả lực, sẵn sàng cho cú Smash sấm sét kế tiếp"]
    C -.->|Thực hiện 1 cú Drop êm ái hoặc Clear thả lỏng| D
```

### Cơ chế chi tiết:
1. **Chỉ số Smash Torque (100% $\rightarrow$ 40%):**
   * **Smash lần 1 (Đầy lực):** Tốc độ tối đa ($185 - 200\text{ km/h}$), đường cầu cắm gắt, tia sét rực lửa.
   * **Smash dồn dập lần 2:** Lực giảm còn $80\%$, tiếng nổ vợt trầm hơn.
   * **Smash liên hoàn lần 3 (Overheat):** Lực giảm còn $60\%$, vùng đánh Perfect thu nhỏ lại một nửa, thời gian thu vợt (recovery) lâu hơn $0.15\text{s}$, tạo khe hở sơ hở nếu bị đối thủ chặn kê cầu bỏ nhỏ.
2. **Cơ chế "Nhả Lực Hồi Phục" (Kinetic Reset):**
   * Trong cầu lông thực tế, vận động viên không thể smash liên tục 5 quả với cùng một uy lực. Họ cần **nhịp thở điều cầu**.
   * Chỉ cần đánh **1 cú Drop mềm mại** hoặc **1 cú Clear phông bổng sâu**, toàn bộ lực Torque hồi phục ngay lập tức $100\%$.
   * **Ý nghĩa gameplay:** Triệt tiêu hoàn toàn lối chơi spam đập vô não. Khuyến khích tư duy chiến thuật: *Điều cầu $\rightarrow$ Ép đối thủ trả cầu non $\rightarrow$ Tung đòn Smash sấm sét dứt điểm*.

---

## 2. Công Thức Sai Số Đa Yếu Tố (Multi-Factor Error Formula)

Cầu bay ra ngoài biên (`OUT`) hay rúc lưới (`NET`) **không bao giờ là kết quả của sự may rủi ngẫu nhiên**, mà là sự hội tụ của 3 biến số cơ học:

$$\text{Error Spread } (\Delta X) = \text{Base Bias} \times \text{Balance Penalty} \times (1.0 - \text{Timing Quality}) \times \text{Tension Risk}$$

```mermaid
graph TD
    subgraph "3 Điều Kiện Kích Hoạt Lỗi OUT / NET"
        T["1. Tension Cao<br/>(Lethal Zone: Nhịp cầu xé gió)"]
        B["2. Mất Thăng Bằng (Balance)<br/>(Vừa bứt tốc cứu cầu sát sàn)"]
        Q["3. Timing Tệ<br/>(Bấm sớm/trễ, dính mép Hitbox thường)"]
    end
    
    T & B & Q -->|Hội tụ cả 3 yếu tố| OUT["LỖI KỸ THUẬT THỰC TẾ:<br/>• Cầu liếm mép biên bay ra ngoài 5-15px<br/>hoặc quẹt mép lưới rụng xuống"]
    
    PERF["NẾU TIMING PERFECT:<br/>Dù Tension cực đại và đang chạy với người,<br/>vẫn tung ra siêu phẩm liếm vạch biên trong sân!"]
```

### Bảng trạng thái thăng bằng (Kinetic Balance):
| Trạng Thái Di Chuyển | Hệ Số Phạt Balance | Tác Động Khi Đánh |
| :--- | :--- | :--- |
| **Đứng chân vững trên sàn (Planted)** | $1.0\times$ (Không phạt) | Cầu đi cực kỳ chuẩn xác, sai số $\approx 0$. |
| **Bật nhảy đúng đà (Clean Jump)** | $1.0\times$ (Không phạt) | Điểm chạm cao nhất, góc cắm thẳng sân. |
| **Bứt tốc với người sát đất (Scramble Lunge)** | $2.2\times$ (Mất thăng bằng) | Cổ tay bị với, nếu timing ẩu sẽ dễ bị bung cầu non hoặc chệch biên. |
| **Bị vặn sườn đổi hướng (Wrong-Foot)** | $2.8\times$ (Trọng tâm lệch) | Vung vợt bị gượng gạo, đòi hỏi timing cực chuẩn mới giữ cầu trong sân. |

---

## 3. Hệ Thống 4 Chỉ Số Vận Động Viên Cốt Lõi (Character Attributes)

Mỗi nhân vật được định danh bởi 4 chỉ số chuyên môn cầu lông (thang điểm từ $40 \rightarrow 99$):

```mermaid
quadrantChart
    title Phân Bổ Phong Cách Tuyển Thủ (Player Archetypes)
    x-axis Phòng Thủ / Phản Tạt --> Tấn Công Bùng Nổ
    y-axis Kỹ Thuật / Điều Cầu --> Thể Lực / Tốc Độ
    quadrant-1 "The Cannon (Kẻ Đập Lôi Đình)"
    quadrant-2 "The Maestro (Ảo Thuật Gia Sân Cầu)"
    quadrant-3 "The Wall (Bức Tường Băng)"
    quadrant-4 "The Speed Phantom (Bóng Ma Tốc Độ)"
```

### 1. **POWER (Uy Lực Phát Cầu & Smash)**
* Tăng tốc độ bay tối đa của quả Smash ($180 \rightarrow 220\text{ km/h}$).
* Độ sâu và uy lực của cú Clear đẩy đối phương sát vách tường.
* Tăng thời gian làm rung màn hình (Screen Shake) và uy áp âm thanh.

### 2. **AGILITY (Bộ Pháp & Gia Tốc)**
* Tốc độ nước rút đoạn ngắn (Sprinting Burst) khi lao lên lưới hoặc lùi đáy sân.
* Giảm thời gian trễ khựng chân khi bị vặn sườn (Wrong-Foot Recovery).
* Khả năng tiếp đất và bật nhảy lần 2 nhanh hơn.

### 3. **CONTROL (Cảm Giác Vợt & Độ Chuẩn Cổ Tay)**
* Mở rộng kích thước vùng **Golden Sweet Spot (Perfect Hitbox)**.
* Khả năng vê cầu sát mép lưới (Net Tumble) cực hiểm.
* Giảm độ trôi lệch của cầu khi bị mất thăng bằng.

### 4. **COMPOSURE (Bản Lĩnh Trận Mạc & Độ Lì Đòn)**
* Kháng lại áp lực tâm lý trong những pha cầu giằng co trên 25–30 chạm.
* Khi trận đấu bước vào **Lethal Zone**, vùng Sweet Spot của nhân vật này không bị co hẹp.
* Tăng tốc độ hồi phục lực Smash Torque giữa các pha đánh.

---

## 4. Thiết Kế 3 Archetypes Tiêu Biểu Cho Roster Mở Rộng

| Nhân Vật | Archetype | Bộ Chỉ Số Đặc Trưng | Kỹ Năng / Cảm Giác Điều Khiển |
| :--- | :--- | :--- | :--- |
| **Kurogane (Mặc định: Player)** | **The Cannon** | Power: 92<br/>Agility: 74<br/>Control: 78<br/>Composure: 80 | Smash sấm sét cực mạnh, nổ điện vàng chói lóa. Nhưng nếu spam smash liên tục sẽ dễ bị Overheat. |
| **Aoi (Mặc định: AI Rival)** | **The Wall** | Power: 72<br/>Agility: 88<br/>Control: 85<br/>Composure: 94 | Khả năng phòng thủ lì lợm, bộ pháp di chuyển mượt mà, chuyên bỏ nhỏ điều cầu làm nguội nhịp độ để ép đối thủ nôn nóng. |
| **Ren (Nhân vật mới)** | **The Maestro** | Power: 76<br/>Agility: 82<br/>Control: 95<br/>Composure: 82 | Sweet spot cực rộng, khả năng lừa hướng (Wrong-Foot) và chém cầu sát vạch biên cực kỳ hiểm hóc. |

---

## 5. Lộ Trình Hiện Thực Hóa (Implementation Plan)

1. **Module `scripts/core/character_stats.gd` (Mới):**
   * Class `CharacterStats` chứa `power`, `agility`, `control`, `composure`, và `torque` ($0.0 \rightarrow 1.0$).
2. **Cập nhật `scripts/player.gd`:**
   * Tích hợp `stats: CharacterStats`.
   * Thêm logic `smash_torque`: Mỗi cú smash trừ bớt torque; drop/clear hồi đầy torque.
   * Tích hợp công thức sai số đa yếu tố khi đánh bóng lệch sweet-spot dưới áp lực cao.
3. **Cập nhật HUD `scripts/main.gd`:**
   * Hiển thị thanh đo nhịp thở lực đập (Torque Meter) nhỏ gọn, tinh tế ngay cạnh avatar hoặc dưới chân nhân vật (không phải thanh HP to đùng xấu xí).
4. **Kiểm thử tự động:**
   * Test đập liên hoàn 3 cú $\rightarrow$ Torque giảm, vận tốc giảm có kiểm soát.
   * Test Drop shot $\rightarrow$ Torque hồi đầy tức thì.
   * Test Perfect Timing trong thế mất thăng bằng $\rightarrow$ Vẫn trúng sân 100%.
   * Test Bad Timing + Balance xấu + High Tension $\rightarrow$ Sai số liếm mép biên hợp lý.
