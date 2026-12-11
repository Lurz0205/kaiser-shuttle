# Kế Hoạch Nâng Cấp: Dynamic Rally Tension 2.0 & Hệ Thống Sai Số AI Chuyên Nghiệp

Tài liệu thiết kế chi tiết nhằm nâng cấp nhịp điệu trận đấu cầu lông, chuyển hóa ý tưởng "Tension động có thể tăng/giảm theo lối chơi" thành một cơ chế đỉnh cao phong cách Anime thể thao đối kháng.

---

## 1. Giải Mã: Vì Sao AI Hay Đánh Cầu Ra Ngoài Biên?

Qua kiểm tra chi tiết mã nguồn, có **3 nguyên nhân chính** cộng hưởng khiến AI liên tục đánh cầu ra ngoài biên (`OUT`):

```mermaid
flowchart TD
    A["Áp lực tích lũy quá nhanh<br/>(on_tension_step gọi mỗi hit sau cú 4)"] --> B["Chỉ số Pressure đạt đỉnh > 0.6 - 1.0"]
    C["Cú Smash Player cộng thêm 0.28 - 0.45"] --> B
    B --> D["Hàm check_unforced_error kích hoạt tỉ lệ 15% - 25% mỗi cú đánh"]
    D --> E["65% lỗi được gán cứng là 'OUT'"]
    E --> F["AI gọi _execute_unforced_out: Bắn cầu thẳng ra tọa độ X = 80px (Vạch ngoài 140px)"]
```

1. **Ngưỡng nhịp độ cũ quá ngắn (4 chạm & 7 chạm):** Cứ mỗi cú đánh sau cú thứ 4, hàm `on_tension_step` lại liên tục bơm áp lực vào AI khiến AI luôn ở trạng thái căng thẳng tột độ.
2. **Tỉ lệ lỗi tính trên từng cú đánh (Per-hit roll):** Trong một pha cầu 6–10 chạm, với xác suất lỗi 20%/cú, xác suất AI tự hủy lên tới hơn **70–80%**.
3. **Thiên lệch lỗi OUT áp đảo (65% OUT vs 35% NET):** Khi AI tự đánh hỏng, hệ thống cố tình nhắm vào tọa độ $X = 80\text{px}$ (nằm ngoài vạch biên $140\text{px}$) khiến người chơi liên tục thấy AI phông cầu ra ngoài sân một cách khó hiểu.

---

## 2. Thiết Kế Đột Phá: Dynamic Rally Tension 2.0 (Hệ Thống Nhiệt Lượng)

Thay vì dùng bộ đếm số lần chạm tĩnh thô sơ ($hits \ge 4$, $hits \ge 7$), ta nâng cấp thành **Điểm Nhiệt Lượng Trận Đấu (Rally Heat Meter)** chạy từ $0 \rightarrow 100\text{ pts}$:

```mermaid
flowchart LR
    A["Hits 0 - 10<br/><b>TEMPO TACTICAL</b><br/>Heat: 0 - 25 pts<br/>Tốc độ 1.0x"] --> B["Hits 11 - 25<br/><b>MOMENTUM SURGE</b><br/>Heat: 26 - 65 pts<br/>Tốc độ 1.08x - 1.15x"]
    B --> C["Hits 26 - 35+<br/><b>GODLY CLIMAX</b><br/>Heat: 66 - 100 pts<br/>Tốc độ 1.25x - 1.32x"]
    
    D["HẠ NHIỆT (COOLING):<br/>Drop mềm, Clear sâu thả lỏng,<br/>không có Smash"] -.->|Làm nguội -3 đến -6 pts| B
    E["KÍCH NHIỆT (IGNITION):<br/>Smash liên hoàn, Jump Drive,<br/>Scramble Lunge"] -.->|Đốt nhiệt +8 đến +15 pts| C
```

### A. 3 Giai Đoạn Nhịp Điệu (Rally Phases)

| Giai Đoạn | Số Chạm Dự Kiến | Mức Nhiệt (Heat) | Hệ Số Tốc Độ | Hiệu Ứng Hình Ảnh & Âm Thanh | Trải Nghiệm Gameplay |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Giai đoạn 1: Neutral Tactical** | 0 - 10 chạm | $0 - 25\text{ pts}$ | $1.0\times$ | Vệt gió trắng bạc thể thao, âm thanh đanh gọn | Thăm dò, dàn xếp thế trận, điều cầu góc sân. |
| **Giai đoạn 2: Rising Momentum** | 11 - 25 chạm | $26 - 65\text{ pts}$ | $1.10\times$ | Tia chớp Cyan/Neon rực sáng quanh quả cầu, tiếng rít gió bắt đầu gầm | Nhịp cầu dồn dập, tiếng giày rít liên tục, thế trận đôi công giằng co. |
| **Giai đoạn 3: Lethal Climax** | 26 - 35+ chạm | $66 - 100\text{ pts}$ | $1.25\times \rightarrow 1.32\times$ | Sấm sét vàng kim rực lửa chói lòa, màn hình rung nhịp tim đập nhẹ | Trạng thái "Vùng cực hạn" (Zone), cầu xé gió cực nhanh, bất kỳ sơ hở nào cũng trả giá bằng cả ván đấu. |

---

### B. Cơ Chế Hạ Nhiệt (Cooling Down) Độc Đáo

Người chơi thông minh hoàn toàn có thể **chủ động kiểm soát nhịp độ trận đấu**:
* **Khi muốn hạ nhiệt:**
  * Tung cú **Drop êm ái sát lưới** hoặc **Clear bổng sâu lơ lửng giữa sân** $\rightarrow$ Nhiệt độ giảm $-5\text{ pts}$.
  * Nếu cả 2 bên cùng điều cầu qua lại êm ái mà không ai smash trong 3 nhịp $\rightarrow$ Nhiệt độ tự phân rã nhanh về mức bình thường. Nhạc nền và hiệu ứng dịu lại, giúp người chơi làm chủ thế trận.
* **Khi muốn thổi bùng cao trào (Ignition):**
  * Tung cú **Smash** hoặc **Jump Drive dồn ép** $\rightarrow$ Nhiệt độ lập tức bùng nổ $+12\text{ pts}$.
  * Pha cứu bóng ngã người (Scramble) $\rightarrow$ Nhiệt độ tăng $+8\text{ pts}$.

---

## 3. Tái Thiết Kế Sai Số AI (Không Tự Hủy Vô Lý)

1. **Xóa bỏ hoàn toàn cơ chế tự đánh Out có chủ đích:**
   * AI sẽ không bao giờ nhắm thẳng ra ngoài biên ($X = 80\text{px}$) một cách ngớ ngẩn.
   * Tất cả cú đánh chuẩn của AI đều có mục tiêu hợp lệ trong sân ($X \in [160, 520]$).
2. **Sai số chỉ xảy ra khi "Bị Đẩy Vào Thế Khó":**
   * **Chỉ khi:** AI phải di chuyển với tốc độ tối đa, hoặc đỡ quả Smash chéo sân với thời gian phản xạ $< 0.1\text{s}$, hoặc Heat trận đấu chạm ngưỡng Climax ($> 70\text{ pts}$).
   * **Hình thức sai số tự nhiên:**
     * **Bung cầu non (Weak Return):** Cầu bị với tay nên bật bổng lơ lửng ngay giữa sân (`★ CHANCE BALL! ★`) cho người chơi dứt điểm.
     * **Lỗi sát mép (Clipping Edge):** Nếu cầu ra ngoài biên, nó chỉ chệch mép vạch trắng $5 - 15\text{px}$ do dùng lực quá đà lúc bị ép, tạo cảm giác gay cấn đến nghẹt thở chứ không phải bắn chim ra tít ngoài sân.
3. **Cơ chế Wrong-Foot (Vặn sườn khi bị lừa đòn):**
   * Nếu người chơi đang ép AI lùi sâu về đáy sân rồi bất ngờ bỏ nhỏ (Drop) sát lưới, AI sẽ khựng chân $0.12\text{s}$ vì trọng tâm quán tính bị lừa, tạo cơ hội ăn điểm chiến thuật rõ ràng.

---

## 4. Kế Hoạch Triển Khai Cụ Thể

1. **Refactor `scripts/mechanics/rally_tension.gd`:**
   * Thay biến `hits` thuần túy bằng `heat_points` ($0.0 \rightarrow 100.0$).
   * Tích hợp các hàm: `on_shot_played(shot_type, is_smash)`, `cool_down(amount)`, `get_heat_level()`, `get_speed_multiplier()`.
   * Cài đặt ngưỡng: Mức 0 ($< 26$), Mức 1 ($26 - 65$), Mức 2 ($> 65$).
2. **Cập nhật `scripts/ai/ai_pressure_model.gd` & `scripts/player.gd`:**
   * Loại bỏ `_execute_unforced_out` cố tình đánh bóng ra $80\text{px}$.
   * Thay thế bằng độ lệch lực tự nhiên (Spread error chỉ $\pm 12\text{px}$) khi bị dồn ép, và ưu tiên sinh ra **Weak Return** để người chơi được thưởng cú smash ăn điểm.
3. **Cập nhật `scripts/main.gd`:**
   * Kết nối cơ chế tăng/giảm nhiệt độ theo loại cú đánh.
   * Hiển thị thanh tiến trình nhiệt độ hoặc nhịp độ trực quan trên HUD.
4. **Kiểm thử tự động:**
   * Viết test kịch bản: Rally 10 quả đầu êm ái $\rightarrow$ Nhiệt duy trì mức 0; Rally kéo dài 25-35 quả hoặc có smash liên tục $\rightarrow$ Nhiệt leo thang; Kiểm tra AI không đánh bóng văng xa ngoài biên vô lý.
