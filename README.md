# Bộ Báo cáo Chuyên đề – Đề tài CAMS

Thư mục này gom toàn bộ mã nguồn, khuôn mẫu, tài liệu tham khảo và hình ảnh của các **Báo cáo Chuyên đề** thuộc đề tài NCKH sinh viên:
> **NGHIÊN CỨU VÀ XÂY DỰNG HỆ THỐNG QUẢN LÝ TẬP TRUNG, TỰ ĐỘNG HÓA CẤU HÌNH VÀ GIÁM SÁT AN NINH MẠNG** (Sản phẩm: **CAMS – Centralized Automation and Monitoring System**).

Thư mục được tổ chức độc lập để bạn có thể khởi tạo trực tiếp một Git repository (`git init`) ngay bên trong `chuyen_de/`.

## Cấu trúc thư mục

```text
chuyen_de/
├── README.md            # Hướng dẫn biên dịch và tổ chức thư mục
├── template.typ         # Khuôn mẫu trình bày bám sát các Chuyên đề mẫu PTIT
├── references.bib       # Tài liệu tham khảo chuẩn BibTeX (định dạng IEEE)
├── figures/             # Thư mục lưu sơ đồ/hình ảnh dùng cho Chuyên đề 2
├── chuyen_de_1.typ      # Chuyên đề 1: Tổng quan về quản lý tập trung, tự động hóa cấu hình và giám sát an ninh mạng
└── chuyen_de_2.typ      # Chuyên đề 2: Phân tích và thiết kế kiến trúc hệ thống CAMS
```

## Biên dịch sang PDF bằng Typst

Chạy lệnh từ bên trong thư mục `chuyen_de/`:

```bash
typst compile chuyen_de_1.typ chuyen_de_1.pdf
typst compile chuyen_de_2.typ chuyen_de_2.pdf
```

