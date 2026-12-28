# Hệ thống Đàn Piano PS/2 trên FPGA Arty A7-35T

- **Sinh viên thực hiện:** Trần Hữu Việt – DT070152 (Lớp DT7A)
- **Môn học:** Thiết kế hệ thống nhúng – Học viện Kỹ thuật Mật mã
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc

## Video Demo thực tế
- **Google Drive:** [Xem thư mục video demo PS/2 Piano](https://drive.google.com/drive/folders/1CwOscvm6ovJIUxJypPXEbUEfhaapGUpP?usp=sharing)

## Cấu trúc thư mục
- `src/`: Mã nguồn VHDL mức RTL (`ps2_rx.vhd`, `note_decoder.vhd`, `tone_generator.vhd`, `ps2_piano_top.vhd`)
- `sim/`: Mã nguồn Testbench mô phỏng (`tb_ps2_piano_top.vhd`)
- `constraints/`: Tệp ràng buộc chân phần cứng (`arty_a7_35t.xdc`)
- `report/`: Báo cáo đồ án (`Báo_Cáo_TTCS_PS2_piano`)
