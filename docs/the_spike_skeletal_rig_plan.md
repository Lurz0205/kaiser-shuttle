# Kế hoạch & Kiến trúc 2D Modular Skeletal Rigging (Phong cách The Spike)

![Nishikawa Skeletal Rig Showcase](/C:/Users/sieut/.gemini/antigravity/brain/1c65eb4a-1be9-4d1b-977b-b853216b922a/nishikawa_rig_showcase.png)

## 1. Nguyên lý: Tại sao đạt được 120 FPS - 240 FPS mượt mà?
Đúng như bạn đã nhận định, các game như *The Spike*, *Hollow Knight* hay *Guilty Gear* **không dùng Sprite Sheet từng khung hình tĩnh (12-24 FPS)**.
Họ sử dụng kỹ thuật **2D Cutout / Skeletal Rigging (Búp bê khớp nối 2D)**:
* **Bộ phận (Parts)**: Cơ thể được cắt rời thành từng mảnh đồ họa độ phân giải cao (Đầu, thân, bắp tay, cẳng tay, bàn tay, đùi, cẳng chân, giày, vợt).
* **Khung xương (Bone Hierarchy)**: Các mảnh được gắn vào cây phân cấp xương có tâm xoay (Pivot) đặt chính xác tại các khớp sinh học (khuỷu tay, khớp vai, đầu gối, hông).
* **Nội suy Transform (Interpolation)**: Khi nhân vật vung vợt, chạy hay nhảy, Godot tính toán góc xoay của các khớp theo thời gian thực ($60\text{Hz} - 240\text{Hz}$) mượt mà từng pixel mà không tốn dung lượng bộ nhớ.

---

## 2. Sơ đồ cây khung xương (Bone Hierarchy trong Godot 4)

```mermaid
classDiagram
    class RootNode {
        +Position (Feet / Ground)
    }
    class HipPelvis {
        +Shorts Texture
        +Joint: Hip Pivot
    }
    class TorsoChest {
        +Jersey Texture
        +Joint: Spine Angle
    }
    class HeadFace {
        +Blonde Hair & Face
        +Joint: Neck Pivot
    }
    class ArmBack {
        +Upper Arm
        +Forearm
        +Off-Hand
    }
    class ArmFront {
        +Upper Arm (Bicep)
        +Forearm (Wristband)
        +Hand + Racket
    }
    class LegLeft {
        +Thigh
        +Shin + Kneepad
        +Shoe
    }
    class LegRight {
        +Thigh
        +Shin + Kneepad
        +Shoe
    }

    RootNode --> HipPelvis
    HipPelvis --> TorsoChest
    HipPelvis --> LegLeft : Back Leg
    HipPelvis --> LegRight : Front Leg
    TorsoChest --> HeadFace
    TorsoChest --> ArmBack : Layer Sau (Behind Body)
    TorsoChest --> ArmFront : Layer Trước (Racket Arm)
```

---

## 3. Lợi thế cốt lõi so với Sprite Sheet truyền thống

| Tiêu chí | Sprite Sheet truyền thống (24 FPS) | 2D Modular Rigging (The Spike) |
| :--- | :--- | :--- |
| **Tốc độ khung hình (FPS)** | Bị khựng, giật ở 12 - 24 FPS | **120 FPS - 240 FPS vô hạn, mượt mà** |
| **Khả năng bám theo góc cầu** | Góc đánh chết, không chỉnh được | **Cánh tay & cây vợt tự động ngửa/gập theo góc thực tế của quả cầu** |
| **Dung lượng bộ nhớ RAM** | Rất nặng (hàng trăm ảnh cho đủ động tác) | **Cực nhẹ (chỉ cần 1 tấm Texture Atlas ~1MB cho toàn bộ chi tiết)** |
| **Hệ thống Skin / Đổi tướng** | Phải vẽ lại từ đầu hàng ngàn khung hình | **Chỉ cần thay texture áo/tóc, giữ nguyên 100% khung xương chuyển động** |

---

## 4. Các bước triển khai cho Nishikawa vào game

1. **Giai đoạn 1 (Đã hoàn thành cấu trúc)**:
   - Đã tách các bộ phận: Đầu tóc vàng, Áo đấu đen viền vàng, Quần đùi, Tay, Chân, Giày thể thao, Vợt carbon.
2. **Giai đoạn 2 (Gắn vào cây xương trong `Player.tscn`)**:
   - Thay thế các lệnh vẽ đa giác hình học trong hàm `_draw()` bằng các node `Sprite2D` tương ứng, thừa hưởng trực tiếp toàn bộ các biến góc quay hiện có (`joint_torso`, `joint_upper_racket`, `joint_fore_racket`, `joint_thigh_r`,...).
3. **Giai đoạn 3 (Fine-tuning & Đưa vào bản chạy)**:
   - Căn chỉnh tâm xoay (Pivot offsets) để khi xoay cánh tay hay co gối, các khớp nối khít hoàn hảo, không có khe hở.
