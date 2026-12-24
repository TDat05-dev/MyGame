# Quyết định thiết kế P0 – Legends of Country (Huyền Sử Việt Nam)

Trạng thái: **Đã chốt** · Cập nhật: 2026-12-25
Nguồn: Huyen_Su_Viet_Nam_Combat_GDD.docx (v1.0) và changelog v1.1.

## 1. Sửa đổi từ changelog v1.1

| # | Nội dung |
|---|---|
| 1 | Ultimate Trần Hưng Đạo: Hồn Thiêng Bạch Đằng. Ngô Quyền: Hồn Thiêng Cọc Ngầm |
| 2 | Speed Quang Trung: Base 7 |
| 3 | Trạng thái Giáp: mỗi tầng giảm 10% sát thương nhận, tối đa 3 tầng, hết hạn sau 2 lượt (số thử nghiệm) |
| 4 | Đánh số lại mục 12.3 |

## 2. Cấp độ tướng

- Người chơi tự nâng cấp tướng. Nâng cấp tốn cả **EXP** và **tiền**.
- EXP và tiền rơi khi thắng trận. Boss cho nhiều hơn quái thường. Thua trận không có thưởng.
- Cấp tối đa: **20**.
- Cấp ảnh hưởng lần tung lại đầu tiên khi Clash hòa: tỉ lệ ngửa = 50 + cấp, tối đa +10, kẹp trong 5–95%.
- Cấp tách biệt với Power Level. Power Level thuộc trang bị; cấp tăng chỉ số gốc của tướng.

## 3. Coin

- Coin của Clash **dùng riêng** với Coin gây sát thương.
- Tỉ lệ ngửa cho lần tung thường: P(Heads) = Clamp(50 + Sanity, 5, 95)%.

## 4. Clash

- **Một lần phân định**, so tổng Clash Power (Skill Power sau Coin).
- Clash được xử lý **trước** hành động thường, theo thứ tự Speed.
- Slot thứ hai **không** dùng lại cùng kỹ năng, trừ khi kỹ năng có cờ cho phép.
- Quy tắc khi Clash hòa:
  1. Tung lại một lần. Lần này tỉ lệ phụ thuộc cấp độ tướng (mục 2).
  2. Nếu vẫn hòa: thực hiện **break coin** (mục 5).
  3. Tung lại Coin theo Sanity mới, tính lại Clash Power.
  4. Lặp bước 2–3, **tối đa 10 lần break coin**.
  5. Nếu vẫn hòa sau 10 lần: chỉ kỹ năng có Clash Power cao hơn ở lần tung cuối được thực hiện. Nếu vẫn bằng nhau thì **cả hai cùng thực hiện**.
- Khi hòa, Clash **không** bị hủy.
- **Không** dùng quy tắc "bên phòng thủ thắng".

## 5. Break coin

- Mỗi lần break coin, **cả hai bên** giảm Sanity bằng 2 × số Coin của chiêu mình dùng.
- Ví dụ: chiêu 3 Coin giảm 6 điểm; chiêu 2 Coin giảm 4 điểm.
- Mức giảm tối đa mỗi bên mỗi lần: 4 Coin × 2 = 8 điểm.
- Break coin tính vào tổng thay đổi Sanity của vòng (mục 6).

## 6. Sanity

- Break coin và sự kiện đổi Sanity **ngay** trong vòng, để ảnh hưởng tỉ lệ tung Coin.
- Giới hạn tổng thay đổi **±10** áp dụng **một lần khi hết vòng**: tổng thay đổi Sanity của vòng bị kẹp trong khoảng ±10 so với đầu vòng (cần kiểm thử khi playtest).
- Sanity luôn kẹp trong khoảng -45 đến +45.

## 7. Stagger

- Khi bị Stagger: mất hành động của **lượt kế tiếp**, **không** mất Clash.

## 8. Kháng Choáng / Trói Chân của Boss

- Theo **số lần** bị khống chế. Mỗi lần bị khống chế, Boss tăng độ kháng.

## 9. Quân Khí

- Đặt lại về **0** khi bắt đầu trận mới.

## Chưa định (không chặn P1)

- Mức tăng HP và ATK gốc theo cấp độ.
- Mức tăng độ kháng của Boss mỗi lần bị khống chế.
- Lượng EXP và tiền cho từng loại trận.
- Nội tại "địa hình sông nước" của Ngô Quyền: tạm thời không có hiệu lực, chờ hệ thống địa hình.

## Định dạng dữ liệu

- Dữ liệu nhân vật, kỹ năng, Boss lưu dưới dạng **Resource `.tres`** trong Godot.
