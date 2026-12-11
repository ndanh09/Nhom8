-- =========================================================================
-- MIGRATION: MUA ÁO THIẾT KẾ MÀU (khách đặt mua áo đã thiết kế ở /thietkemauao)
-- Chạy 1 lần trên database "datn" TRƯỚC khi chạy web. An toàn để chạy lại.
-- Yêu cầu: đã chạy migration_thietkemau.sql (bảng thietkemauao) và migration_inan.sql (cột in của giohang / trangthai).
--
--   Cách hoạt động:
--     * Áo thiết kế riêng là hàng "áo nền" (danhmuc = N'Áo thiết kế riêng', mã TKMAU-S / M / L / XL / XXL / XXXL) trong nguoiban:
--       có giá, có tồn kho, có size => giỏ hàng, đặt hàng, trừ / hoàn kho, vận chuyển, doanh thu chạy luôn.
--       Áo nền KHÔNG hiện ở trang bán hàng (nguoidungdao.sp() đã loại), chỉ hiện ở trang Quản lý sản phẩm / kho để nhập thêm hàng.
--     * Màu / logo khách chọn được CHỤP LẠI (motamau) ngay lúc bỏ vào giỏ và lúc đặt đơn,
--       nên khách sửa / xóa thiết kế sau đó cũng không làm đổi đơn đã đặt.
-- =========================================================================
USE datn
GO

-- 1) Giỏ hàng + dòng đơn hàng: thêm thông tin thiết kế màu
IF COL_LENGTH('giohang', 'matkmau') IS NULL
    ALTER TABLE giohang ADD matkmau INT NULL;            -- thietkemauao.mathietke (KHÔNG khóa ngoại: xóa thiết kế không được làm mất đơn)
IF COL_LENGTH('giohang', 'phimau') IS NULL
    ALTER TABLE giohang ADD phimau INT NOT NULL CONSTRAINT DF_giohang_phimau DEFAULT 0;   -- phí thiết kế / áo, ĐÃ nằm trong giaban
IF COL_LENGTH('giohang', 'motamau') IS NULL
    ALTER TABLE giohang ADD motamau NVARCHAR(600) NULL;  -- bản chụp màu từng bộ phận + họa tiết + logo (xem model.MauAoChup)
GO

IF COL_LENGTH('trangthai', 'matkmau') IS NULL
    ALTER TABLE trangthai ADD matkmau INT NULL;
IF COL_LENGTH('trangthai', 'phimau') IS NULL
    ALTER TABLE trangthai ADD phimau INT NOT NULL CONSTRAINT DF_trangthai_phimau DEFAULT 0;
IF COL_LENGTH('trangthai', 'motamau') IS NULL
    ALTER TABLE trangthai ADD motamau NVARCHAR(600) NULL;
GO

-- 2) Áo nền "Áo thiết kế riêng" (6 size: S, M, L, XL, XXL, XXXL). Giá nền 250.000đ, tồn 1000 / size: đổi ở trang Quản lý sản phẩm.
--    magoc = NULL để áo nền không lọt vào Flash Sale / Top yêu thích / báo cáo mẫu áo.
DECLARE @homnay DATE = CAST(GETDATE() AS DATE);
INSERT INTO nguoiban (masanpham, magoc, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai, danhmuc)
SELECT v.ma, NULL, N'Áo thiết kế riêng', 'default.png', 1000, v.size, 250000, @homnay, '1', N'Áo thiết kế riêng'
FROM (VALUES ('TKMAU-S', 'S'), ('TKMAU-M', 'M'), ('TKMAU-L', 'L'), ('TKMAU-XL', 'XL'), ('TKMAU-XXL', 'XXL'), ('TKMAU-XXXL', 'XXXL')) AS v(ma, size)
WHERE NOT EXISTS (SELECT 1 FROM nguoiban n WHERE n.masanpham = v.ma);

INSERT INTO khohang (masanpham, soluongnhap, soluongton, vitri, nhacungcap)
SELECT n.masanpham, 1000, 1000, N'Kho áo thiết kế', N'Nhập mẫu'
FROM nguoiban n
WHERE n.masanpham IN ('TKMAU-S', 'TKMAU-M', 'TKMAU-L', 'TKMAU-XL', 'TKMAU-XXL', 'TKMAU-XXXL')
  AND NOT EXISTS (SELECT 1 FROM khohang k WHERE k.masanpham = n.masanpham);
GO

-- Kiểm tra nhanh
SELECT masanpham, tensanpham, kichco, giasanpham, soluongsanpham, danhmuc FROM nguoiban WHERE danhmuc = N'Áo thiết kế riêng';
SELECT 'giohang' AS bang, COL_LENGTH('giohang', 'motamau') AS cot_motamau, 'trangthai' AS bang2, COL_LENGTH('trangthai', 'motamau') AS cot_motamau2;
GO
