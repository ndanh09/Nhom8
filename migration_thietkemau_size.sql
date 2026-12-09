-- =========================================================================
-- MIGRATION: THÊM SIZE XXL, XXXL CHO ÁO THIẾT KẾ MÀU (khách chọn mua được)
-- Chạy 1 lần trên database "datn", SAU migration_thietkemau_muahang.sql. An toàn để chạy lại.
--   Size trong ô "Size" ở trang Thiết kế màu áo lấy từ các dòng áo nền (danhmuc = N'Áo thiết kế riêng'),
--   nên thêm 2 dòng TKMAU-XXL / TKMAU-XXXL là khách chọn mua được. Giá / tồn kho đổi ở trang Quản lý sản phẩm.
-- =========================================================================
USE datn
GO

DECLARE @homnay DATE = CAST(GETDATE() AS DATE);
-- Lấy giá của size XL làm giá mặc định cho 2 size mới (nếu chưa có XL thì 250.000đ)
DECLARE @gia INT = ISNULL((SELECT TOP 1 giasanpham FROM nguoiban WHERE masanpham = 'TKMAU-XL'), 250000);

INSERT INTO nguoiban (masanpham, magoc, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai, danhmuc)
SELECT v.ma, NULL, N'Áo thiết kế riêng', 'default.png', 1000, v.size, @gia, @homnay, '1', N'Áo thiết kế riêng'
FROM (VALUES ('TKMAU-XXL', 'XXL'), ('TKMAU-XXXL', 'XXXL')) AS v(ma, size)
WHERE NOT EXISTS (SELECT 1 FROM nguoiban n WHERE n.masanpham = v.ma);

INSERT INTO khohang (masanpham, soluongnhap, soluongton, vitri, nhacungcap)
SELECT n.masanpham, 1000, 1000, N'Kho áo thiết kế', N'Nhập mẫu'
FROM nguoiban n
WHERE n.masanpham IN ('TKMAU-XXL', 'TKMAU-XXXL')
  AND NOT EXISTS (SELECT 1 FROM khohang k WHERE k.masanpham = n.masanpham);
GO

SELECT masanpham, kichco, giasanpham, soluongsanpham, danhmuc FROM nguoiban WHERE danhmuc = N'Áo thiết kế riêng' ORDER BY giasanpham, kichco;
GO
