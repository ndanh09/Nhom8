-- =========================================================================
-- THIẾT KẾ MÀU ÁO - SQL TỔNG CỦA CHỨC NĂNG (khách hàng + QLSP)      Database: datn
-- Chạy 1 lần, chạy lại vẫn an toàn. Gồm theo thứ tự:
--   1) migration_thietkemau.sql           : bảng thietkemauao (khách lưu thiết kế màu + logo)
--   2) migration_thietkemau_muahang.sql   : mua áo thiết kế (cột giỏ / đơn + áo nền "Áo thiết kế riêng" đủ 6 size S, M, L, XL, XXL, XXXL)
--   3) migration_thietkemau_duyetdon.sql  : QTV duyệt / từ chối đơn áo thiết kế (trangthaimau, ghichumau, ngayduyetmau)
-- Yêu cầu có sẵn: migration_inan.sql (cột in của giohang / trangthai) và các bảng nguoiban, khohang, giohang, trangthai.
-- DB đã chạy bản cũ (4 size) chạy file này là tự thêm XXL, XXXL.
-- =========================================================================
-- ######## migration_thietkemau.sql ########
-- =========================================================================
-- MIGRATION: THIẾT KẾ MÀU SẮC ÁO (chọn màu các bộ phận áo)
-- Chạy 1 lần trên database "datn" TRƯỚC khi chạy web. An toàn để chạy lại.
--
--   * KHÁCH HÀNG: menu "Thiết kế màu áo" -> /thietkemauao
--       Chọn màu từng bộ phận: THÂN, TAY, CỔ, BO TAY, VIỀN, HỌA TIẾT (kiểu + màu), nhập MÃ HEX (#RRGGBB),
--       tải LOGO (vị trí + cỡ). Xem trước trực tiếp, lưu / sửa / xóa thiết kế của mình.
--   * QUẢN TRỊ VIÊN (ADMIN): menu "Thiết kế màu áo" -> /quanlythietkemauao
--       Xem các thiết kế khách đã lưu (mã HEX từng bộ phận, logo) + duyệt / từ chối kèm ghi chú.
-- =========================================================================
USE datn
GO

IF OBJECT_ID('thietkemauao', 'U') IS NULL
BEGIN
    CREATE TABLE thietkemauao (
        mathietke    INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang  VARCHAR(100)  NOT NULL,                          -- email khách (giống giohang / yeuthich)
        tenthietke   NVARCHAR(100) NOT NULL,
        mauthan      VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu THÂN áo, dạng #RRGGBB
        mautay       VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu TAY áo
        mauco        VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu CỔ áo
        maubotay     VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu BO TAY
        mauvien      VARCHAR(7)    NOT NULL DEFAULT '#0D0D0E',        -- màu VIỀN (gấu áo, đường may vai)
        mauhoatiet   VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu HỌA TIẾT
        kieuhoatiet  VARCHAR(20)   NOT NULL DEFAULT 'none',           -- none | socdoc | socngang | chambi | cheo | caro
        logo         NVARCHAR(255) NULL,                              -- tên file logo trong thư mục upload (xem ImageStorage), NULL = không logo
        vitrilogo    VARCHAR(20)   NOT NULL DEFAULT 'nguc-trai',      -- nguc-trai | nguc-phai | giua-nguc | tay-trai
        cologo       VARCHAR(1)    NOT NULL DEFAULT 'M',              -- S | M | L
        ghichu       NVARCHAR(255) NULL,                              -- ghi chú của khách
        trangthai    TINYINT       NOT NULL DEFAULT 0,                -- 0 = Mới, 1 = Đã duyệt, 2 = Từ chối
        ghichuadmin  NVARCHAR(255) NULL,                              -- phản hồi của admin
        ngaytao      DATETIME      NOT NULL DEFAULT GETDATE(),
        ngaycapnhat  DATETIME      NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_tkmau_than   CHECK (mauthan    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_tay    CHECK (mautay     LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_co     CHECK (mauco      LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_botay  CHECK (maubotay   LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_vien   CHECK (mauvien    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_hoatiet CHECK (mauhoatiet LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_kieu   CHECK (kieuhoatiet IN ('none','socdoc','socngang','chambi','cheo','caro')),
        CONSTRAINT CK_tkmau_vitri  CHECK (vitrilogo  IN ('nguc-trai','nguc-phai','giua-nguc','tay-trai')),
        CONSTRAINT CK_tkmau_cologo CHECK (cologo     IN ('S','M','L')),
        CONSTRAINT CK_tkmau_tt     CHECK (trangthai  IN (0,1,2))
    );
    CREATE INDEX IX_tkmau_khach ON thietkemauao (makhachhang, ngaycapnhat DESC);
    CREATE INDEX IX_tkmau_trangthai ON thietkemauao (trangthai);
END
GO

SELECT * FROM thietkemauao;
GO

-- ######## migration_thietkemau_muahang.sql ########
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

-- ######## migration_thietkemau_duyetdon.sql ########
-- =========================================================================
-- MIGRATION: QTV DUYỆT ĐƠN ÁO THIẾT KẾ -> mới đẩy sang Quản lý đơn hàng (cập nhật trạng thái)
-- Chạy 1 lần trên database "datn", SAU migration_thietkemau_muahang.sql. An toàn để chạy lại.
--
--   Luồng:  Khách đặt mua áo thiết kế
--             -> dòng đơn có trangthaimau = 0 (CHỜ QTV DUYỆT): chưa hiện ở trang Cập nhật trạng thái / In áo theo yêu cầu
--             -> QTV duyệt ở trang "Thiết kế màu áo"  => trangthaimau = 1: đơn hiện ở Cập nhật trạng thái như đơn thường
--             -> QTV từ chối (bắt buộc ghi lý do)     => trangthaimau = 2: đơn tự HỦY, hoàn kho / điểm / mã giảm giá, khách thấy lý do
--   trangthaimau = NULL: dòng đơn bình thường (không phải áo thiết kế), không bị ảnh hưởng.
-- =========================================================================
USE datn
GO

IF COL_LENGTH('trangthai', 'trangthaimau') IS NULL
    ALTER TABLE trangthai ADD trangthaimau INT NULL;           -- NULL: không phải áo thiết kế | 0 chờ duyệt | 1 đã duyệt | 2 từ chối
IF COL_LENGTH('trangthai', 'ghichumau') IS NULL
    ALTER TABLE trangthai ADD ghichumau NVARCHAR(255) NULL;    -- lý do QTV từ chối (khách xem được)
IF COL_LENGTH('trangthai', 'ngayduyetmau') IS NULL
    ALTER TABLE trangthai ADD ngayduyetmau DATETIME NULL;      -- lúc QTV duyệt / từ chối
GO

-- Đơn áo thiết kế đã đặt TRƯỚC khi có bước duyệt: đang "Chờ xác nhận" thì cho QTV duyệt, còn lại coi như đã duyệt.
UPDATE trangthai
SET trangthaimau = CASE WHEN ISNULL(tinhtrang, 0) = 0 THEN 0 ELSE 1 END
WHERE motamau IS NOT NULL AND trangthaimau IS NULL;
GO

SELECT trangthaimau, COUNT(*) AS so_dong FROM trangthai WHERE motamau IS NOT NULL GROUP BY trangthaimau;
GO
