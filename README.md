# Slide: Xử lý và thống kê log hệ thống (C++17 + OpenMP)

Slide Beamer cho đề tài [parallel-log-analyzer](https://github.com/nguyenducbinhkm/parallel-log-analyzer), gồm 3 phần: xử lý tuần tự, xử lý song song với OpenMP, so sánh tuần tự và song song.

## Cấu trúc

| File | Nội dung |
|---|---|
| `slide.tex` | File chung: trang bìa, thành viên, mục lục, `\input` 3 phần |
| `phan1_tuan_tu.tex` | Phần 1 – Xử lý tuần tự |
| `phan2_song_song.tex` | Phần 2 – Xử lý song song với OpenMP |
| `phan3_so_sanh.tex` | Phần 3 – So sánh tuần tự và song song |
| `slide-theme.sty` | Màu, hộp nội dung, khối code, TikZ, pgfplots |
| `fami.png` | Logo trang bìa |

## Biên dịch

Dùng **XeLaTeX**, chạy 2 lần:

```
xelatex slide.tex
xelatex slide.tex
```

- Trên Prism/Overleaf: tải lên tất cả file `.tex`, `.sty`, `fami.png`, chọn trình biên dịch XeLaTeX.
- Trên VS Code (LaTeX Workshop): mở thư mục này, lưu file là tự biên dịch, PDF nằm trong `build/`. `.vscode/settings.json` gọi `xelatex_build.cmd`, script này dành cho TeX Live cài qua MSYS2 tại `C:\msys64`; máy khác cần sửa đường dẫn trong script.

Số liệu Phần 3 đo trên file `synthetic_1e6_uniform_seed42.log` (1 triệu dòng), Intel Core i5-5200U, ngày 13/12/2026.
