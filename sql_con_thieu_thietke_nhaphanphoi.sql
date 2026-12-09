-- =========================================================================================
-- SQL CÒN THIẾU cho bản ghép: THIẾT KẾ MÀU ÁO + NHÀ PHÂN PHỐI + VIDEO + QUÀ TẶNG KÈM + KIỂM TRA BỐ CỤC + BÁO CÁO ĐÁNH GIÁ        Database: datn
-- Chạy SAU datn_final_gop.sql, chạy 1 lần trong SSMS (chạy lại vẫn an toàn - mọi lệnh đều kiểm tra tồn tại).
--
-- PHẦN 1  Thiết kế màu áo:
--   + bảng thietkemauao (khách lưu thiết kế màu + logo)
--   + cột giohang / trangthai: matkmau, phimau, motamau            (bản chụp màu khi mua)
--   + cột trangthai: trangthaimau, ghichumau, ngayduyetmau          (QTV duyệt / từ chối đơn)
--   + 6 dòng áo nền "Áo thiết kế riêng" TKMAU-S/M/L/XL/XXL/XXXL (nguoiban + khohang)
-- PHẦN 2  Nhà phân phối:
--   + bảng nhaphanphoi (+ 6 hãng mẫu), cột khohang.manhaphanphoi, phieunhap.manhaphanphoi, 2 trigger tự liên kết
-- PHẦN 3  Video giới thiệu sản phẩm: bảng videosp (+ videosp_sanpham gắn video vào sản phẩm)
-- PHẦN 4  Quà tặng kèm: bảng quatangkem (quà + điều kiện), donhang_quatangkem (quà đã tặng theo đơn)
-- PHẦN 5  Kiểm tra bố cục & vùng in: bảng kiemtrabocuc (nhật ký xử lý của quản lý sản phẩm)
-- PHẦN 6  Báo cáo đánh giá không phù hợp: bảng baocao_danhgia, lichsu_vipham, thongbao_khachhang + cột vi phạm (danhgia) / cảnh cáo (dangky)
-- Không cần SQL thêm cho: Lịch sử thiết kế (Khánh + khách), Xem áo 3D theo màu thiết kế, chuyển quyền In áo / Báo cáo font.
-- =========================================================================================

-- ################################ PHẦN 1: THIẾT KẾ MÀU ÁO ################################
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

-- ################################ PHẦN 2: NHÀ PHÂN PHỐI ################################
-- =========================================================================
-- QUẢN LÝ NHÀ PHÂN PHỐI ÁO (hãng: Nike, Adidas, Puma, ...)
--   Luồng QUẢN LÝ SẢN PHẨM (vai trò QUANLY) - phần của Lương Đức Anh.
--   Trang: /quanlynhaphanphoi  (sidebar + tab "Nhà phân phối" cạnh tab "Nhập hàng").
--
--   LIÊN KẾT VỚI KHO HÀNG:
--     - khohang.manhaphanphoi    : dòng kho do nhà phân phối nào cung cấp  (khóa ngoại, xóa NPP -> về NULL)
--     - phieunhap.manhaphanphoi  : phiếu nhập hàng của nhà phân phối nào    (khóa ngoại, xóa NPP -> về NULL)
--     - Cột chữ khohang.nhacungcap / phieunhap.nhacungcap VẪN GIỮ NGUYÊN để các trang cũ
--       (Kho hàng, Nhập hàng, Quản lý size, Phụ kiện) chạy như trước.
--     - 2 trigger tự gắn manhaphanphoi khi tên nhà cung cấp gõ vào TRÙNG tên một nhà phân phối
--       (không phân biệt hoa thường) -> Kho hàng / Nhập hàng không phải sửa code vẫn liên kết được.
--       Trigger KHÔNG đụng tới số lượng nên không gây lỗi cộng đôi tồn kho.
--
--   An toàn để chạy nhiều lần. Chạy SAU khi đã có bảng khohang (và phieunhap nếu có).
-- =========================================================================
USE datn;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF OBJECT_ID('dbo.nhaphanphoi', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.nhaphanphoi (
        manhaphanphoi   INT IDENTITY(1,1) PRIMARY KEY,
        tennhaphanphoi  NVARCHAR(100) NOT NULL,                 -- tên hiển thị, vd "Nike Vietnam"; TRÙNG với khohang.nhacungcap
        thuonghieu      NVARCHAR(100) NOT NULL,                 -- hãng áo: Nike, Adidas, Puma...
        quocgia         NVARCHAR(100) NULL,
        nguoilienhe     NVARCHAR(100) NULL,
        sodienthoai     VARCHAR(20)   NULL,
        email           NVARCHAR(100) NULL,
        diachi          NVARCHAR(255) NULL,
        website         NVARCHAR(150) NULL,
        ghichu          NVARCHAR(500) NULL,
        trangthai       NVARCHAR(20)  NOT NULL CONSTRAINT DF_nhaphanphoi_trangthai DEFAULT N'Hợp tác',   -- Hợp tác | Tạm ngừng
        ngaytao         DATETIME      NOT NULL CONSTRAINT DF_nhaphanphoi_ngaytao DEFAULT GETDATE(),
        ngaycapnhat     DATETIME      NULL,
        CONSTRAINT UQ_nhaphanphoi_ten UNIQUE (tennhaphanphoi),
        CONSTRAINT CK_nhaphanphoi_trangthai CHECK (trangthai IN (N'Hợp tác', N'Tạm ngừng'))
    );
    CREATE INDEX IX_nhaphanphoi_thuonghieu ON dbo.nhaphanphoi(thuonghieu);
END
GO

-- Dữ liệu mẫu: chỉ ghi thông tin công khai của hãng, các ô liên hệ để trống cho cửa hàng tự điền.
INSERT INTO dbo.nhaphanphoi (tennhaphanphoi, thuonghieu, quocgia, website, ghichu)
SELECT v.ten, v.hang, v.quocgia, v.web, v.ghichu
FROM (VALUES
    (N'Nike',        N'Nike',        N'Hoa Kỳ',   N'https://www.nike.com',       N'Áo đấu, áo tập, áo thun thể thao'),
    (N'Adidas',      N'Adidas',      N'Đức',      N'https://www.adidas.com',     N'Áo đấu CLB và đội tuyển'),
    (N'Puma',        N'Puma',        N'Đức',      N'https://www.puma.com',       N'Áo đấu, áo tập'),
    (N'Umbro',       N'Umbro',       N'Anh',      N'https://www.umbro.com',      NULL),
    (N'New Balance', N'New Balance', N'Hoa Kỳ',   N'https://www.newbalance.com', NULL),
    (N'Kappa',       N'Kappa',       N'Ý',        N'https://www.kappa.com',      NULL)
) AS v(ten, hang, quocgia, web, ghichu)
WHERE NOT EXISTS (SELECT 1 FROM dbo.nhaphanphoi n WHERE n.tennhaphanphoi = v.ten);
GO

-- ---------- Liên kết KHO HÀNG ----------
IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL AND COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NULL
BEGIN
    ALTER TABLE dbo.khohang ADD manhaphanphoi INT NULL;
END
GO

IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_khohang_nhaphanphoi')
BEGIN
    ALTER TABLE dbo.khohang ADD CONSTRAINT FK_khohang_nhaphanphoi
        FOREIGN KEY (manhaphanphoi) REFERENCES dbo.nhaphanphoi(manhaphanphoi) ON DELETE SET NULL;
END
GO

IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_khohang_nhaphanphoi' AND object_id = OBJECT_ID('dbo.khohang'))
BEGIN
    CREATE INDEX IX_khohang_nhaphanphoi ON dbo.khohang(manhaphanphoi);
END
GO

-- ---------- Liên kết PHIẾU NHẬP (nếu đã có bảng phieunhap) ----------
IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL AND COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NULL
BEGIN
    ALTER TABLE dbo.phieunhap ADD manhaphanphoi INT NULL;
END
GO

IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_phieunhap_nhaphanphoi')
BEGIN
    ALTER TABLE dbo.phieunhap ADD CONSTRAINT FK_phieunhap_nhaphanphoi
        FOREIGN KEY (manhaphanphoi) REFERENCES dbo.nhaphanphoi(manhaphanphoi) ON DELETE SET NULL;
END
GO

IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_phieunhap_nhaphanphoi' AND object_id = OBJECT_ID('dbo.phieunhap'))
BEGIN
    CREATE INDEX IX_phieunhap_nhaphanphoi ON dbo.phieunhap(manhaphanphoi);
END
GO

-- ---------- Gắn dữ liệu CŨ: tên nhà cung cấp trùng tên nhà phân phối ----------
-- (dùng EXEC để cột manhaphanphoi vừa thêm ở batch trên được biên dịch đúng)
IF COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NOT NULL
    EXEC(N'UPDATE k SET k.manhaphanphoi = n.manhaphanphoi
           FROM dbo.khohang k JOIN dbo.nhaphanphoi n ON LOWER(LTRIM(RTRIM(k.nhacungcap))) = LOWER(n.tennhaphanphoi)
           WHERE k.manhaphanphoi IS NULL');
GO
IF COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NOT NULL
    EXEC(N'UPDATE p SET p.manhaphanphoi = n.manhaphanphoi
           FROM dbo.phieunhap p JOIN dbo.nhaphanphoi n ON LOWER(LTRIM(RTRIM(p.nhacungcap))) = LOWER(n.tennhaphanphoi)
           WHERE p.manhaphanphoi IS NULL');
GO

-- ---------- Trigger tự liên kết khi gõ tên nhà cung cấp ở Kho hàng / Nhập hàng ----------
IF COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NOT NULL
BEGIN
    IF OBJECT_ID('dbo.trg_khohang_nhaphanphoi', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_khohang_nhaphanphoi;
    EXEC(N'
    CREATE TRIGGER dbo.trg_khohang_nhaphanphoi ON dbo.khohang AFTER INSERT, UPDATE AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL(OBJECT_ID(''dbo.trg_khohang_nhaphanphoi'')) > 1 RETURN;
        -- Chỉ xử lý khi tên nhà cung cấp được ghi/sửa; nếu người dùng đã chọn sẵn mã NPP thì giữ nguyên.
        IF NOT UPDATE(nhacungcap) RETURN;
        IF UPDATE(manhaphanphoi)
            AND EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON d.makho = i.makho
                        WHERE ISNULL(i.manhaphanphoi, 0) <> ISNULL(d.manhaphanphoi, 0)) RETURN;
        UPDATE k SET k.manhaphanphoi = (SELECT TOP 1 n.manhaphanphoi FROM dbo.nhaphanphoi n
                                        WHERE LOWER(n.tennhaphanphoi) = LOWER(LTRIM(RTRIM(i.nhacungcap))))
        FROM dbo.khohang k JOIN inserted i ON i.makho = k.makho;
    END');
END
GO

IF COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NOT NULL
BEGIN
    IF OBJECT_ID('dbo.trg_phieunhap_nhaphanphoi', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_phieunhap_nhaphanphoi;
    EXEC(N'
    CREATE TRIGGER dbo.trg_phieunhap_nhaphanphoi ON dbo.phieunhap AFTER INSERT AS
    BEGIN
        SET NOCOUNT ON;
        UPDATE p SET p.manhaphanphoi = (SELECT TOP 1 n.manhaphanphoi FROM dbo.nhaphanphoi n
                                        WHERE LOWER(n.tennhaphanphoi) = LOWER(LTRIM(RTRIM(i.nhacungcap))))
        FROM dbo.phieunhap p JOIN inserted i ON i.maphieunhap = p.maphieunhap
        WHERE p.manhaphanphoi IS NULL;
    END');
END
GO

-- Kiểm tra nhanh
SELECT n.manhaphanphoi, n.tennhaphanphoi, n.thuonghieu, n.trangthai,
       (SELECT COUNT(*) FROM dbo.khohang k WHERE k.manhaphanphoi = n.manhaphanphoi) AS so_dong_kho
FROM dbo.nhaphanphoi n ORDER BY n.manhaphanphoi;
GO

-- ################################ PHẦN 3: VIDEO GIỚI THIỆU SẢN PHẨM (Khánh) ################################
-- =========================================================================
-- MIGRATION: VIDEO GIỚI THIỆU SẢN PHẨM (luồng ADMIN - Bùi Duy Khánh)
-- Chạy 1 lần trên database "datn" TRƯỚC khi dùng chức năng. An toàn để chạy lại.
--
--   * ADMIN: menu "Video giới thiệu" -> /quanlyvideo
--       Thêm video bằng LINK YOUTUBE hoặc TẢI FILE (mp4 / webm / ogv), tiêu đề, mô tả, ảnh bìa (không bắt buộc).
--       Tick nơi hiện: trang chủ / trang sản phẩm / gắn vào sản phẩm cụ thể (trang chi tiết). Đăng ngay hoặc lưu nháp.
--   * KHÁCH: khối "Video giới thiệu" ở trang chủ / sản phẩm / chi tiết sản phẩm + trang /video (không cần đăng nhập).
--   Chưa chạy SQL này thì các trang cũ VẪN CHẠY BÌNH THƯỜNG, chỉ chưa có video nào.
-- =========================================================================
USE datn;
GO

IF OBJECT_ID('dbo.videosp', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.videosp (
        id             INT IDENTITY(1,1) PRIMARY KEY,
        tieude         NVARCHAR(200) NOT NULL,
        mota           NVARCHAR(500) NULL,
        loai           VARCHAR(10)   NOT NULL,                 -- youtube | file
        nguon          VARCHAR(255)  NOT NULL,                 -- youtube: ID 11 ký tự | file: tên file trong thư mục upload video
        hinhanh        NVARCHAR(255) NULL,                     -- ảnh bìa (tên file trong thư mục ảnh), NULL = dùng ảnh mặc định
        dang           BIT           NOT NULL CONSTRAINT DF_videosp_dang DEFAULT 1,           -- 1 = đã đăng, 0 = nháp
        hien_trangchu  BIT           NOT NULL CONSTRAINT DF_videosp_trangchu DEFAULT 0,
        hien_sanpham   BIT           NOT NULL CONSTRAINT DF_videosp_sanpham DEFAULT 0,
        thutu          INT           NOT NULL CONSTRAINT DF_videosp_thutu DEFAULT 0,
        ngaytao        DATETIME      NOT NULL CONSTRAINT DF_videosp_ngaytao DEFAULT GETDATE(),
        ngaycapnhat    DATETIME      NOT NULL CONSTRAINT DF_videosp_ngaycapnhat DEFAULT GETDATE(),
        CONSTRAINT CK_videosp_loai CHECK (loai IN ('youtube', 'file'))
    );
    CREATE INDEX IX_videosp_dang ON dbo.videosp(dang, thutu);
END
GO

IF OBJECT_ID('dbo.videosp_sanpham', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.videosp_sanpham (
        videosp_id  INT           NOT NULL,
        tensanpham  NVARCHAR(100) NOT NULL,                    -- theo TÊN sản phẩm (nguoidung.tensanpham) nên hiện ở mọi size
        CONSTRAINT PK_videosp_sanpham PRIMARY KEY (videosp_id, tensanpham),
        CONSTRAINT FK_videosp_sanpham_video FOREIGN KEY (videosp_id) REFERENCES dbo.videosp(id) ON DELETE CASCADE
    );
    CREATE INDEX IX_videosp_sanpham_ten ON dbo.videosp_sanpham(tensanpham);
END
GO

SELECT COUNT(*) AS so_video FROM dbo.videosp;
GO

-- ################################ PHẦN 4: QUÀ TẶNG KÈM (Nguyễn Xuân Lộc) ################################
USE datn;
GO

IF OBJECT_ID(N'dbo.quatangkem', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.quatangkem (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_quatangkem PRIMARY KEY,
        tenqua NVARCHAR(150) NOT NULL,
        mota NVARCHAR(500) NULL,
        soluongton INT NOT NULL CONSTRAINT DF_quatangkem_soluongton DEFAULT (0),
        giatri INT NOT NULL CONSTRAINT DF_quatangkem_giatri DEFAULT (0),
        donhangtoithieu INT NOT NULL CONSTRAINT DF_quatangkem_donhangtoithieu DEFAULT (0),
        soluongmuatoithieu INT NOT NULL CONSTRAINT DF_quatangkem_soluongmuatoithieu DEFAULT (0),
        ngaybatdau DATE NULL,
        ngayketthuc DATE NULL,
        trangthai BIT NOT NULL CONSTRAINT DF_quatangkem_trangthai DEFAULT (1),
        ngaytao DATETIME NOT NULL CONSTRAINT DF_quatangkem_ngaytao DEFAULT (GETDATE()),
        CONSTRAINT CK_quatangkem_soluongton CHECK (soluongton >= 0),
        CONSTRAINT CK_quatangkem_giatri CHECK (giatri >= 0),
        CONSTRAINT CK_quatangkem_donhangtoithieu CHECK (donhangtoithieu >= 0),
        CONSTRAINT CK_quatangkem_soluongmuatoithieu CHECK (soluongmuatoithieu >= 0),
        CONSTRAINT CK_quatangkem_ngay CHECK (ngaybatdau IS NULL OR ngayketthuc IS NULL OR ngaybatdau <= ngayketthuc)
    );
END;
GO

IF COL_LENGTH(N'dbo.quatangkem', N'soluongmuatoithieu') IS NULL
BEGIN
    ALTER TABLE dbo.quatangkem ADD soluongmuatoithieu INT NOT NULL
        CONSTRAINT DF_quatangkem_soluongmuatoithieu DEFAULT (0);
    ALTER TABLE dbo.quatangkem ADD CONSTRAINT CK_quatangkem_soluongmuatoithieu
        CHECK (soluongmuatoithieu >= 0);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_quatangkem_trangthai_ngay' AND object_id = OBJECT_ID(N'dbo.quatangkem'))
    CREATE INDEX IX_quatangkem_trangthai_ngay ON dbo.quatangkem (trangthai, ngaybatdau, ngayketthuc);
GO

IF OBJECT_ID(N'dbo.donhang_quatangkem', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.donhang_quatangkem (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_donhang_quatangkem PRIMARY KEY,
        madonhang INT NOT NULL,
        idquatang INT NOT NULL,
        tenqua NVARCHAR(150) NOT NULL,
        giatri INT NOT NULL CONSTRAINT DF_donhang_quatangkem_giatri DEFAULT (0),
        ngayxacnhan DATETIME NOT NULL CONSTRAINT DF_donhang_quatangkem_ngayxacnhan DEFAULT (GETDATE()),
        CONSTRAINT UQ_donhang_quatangkem_madonhang UNIQUE (madonhang),
        CONSTRAINT FK_donhang_quatangkem_donhang FOREIGN KEY (madonhang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT FK_donhang_quatangkem_quatang FOREIGN KEY (idquatang) REFERENCES dbo.quatangkem(id)
    );
END;
GO

-- ################################ PHẦN 5: KIỂM TRA BỐ CỤC & VÙNG IN (Lương Đức Anh) ################################
-- =========================================================================
-- KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN
--   Luồng QUẢN LÝ SẢN PHẨM (vai trò QUANLY) - phần của Lương Đức Anh.
--   Chạy SAU khi đã có các bảng thietkemauao, trangthai, donhang, dangky (datn_final_gop.sql PHẦN 1-20).
--   File này giống hệt PHẦN 22 của datn_final_gop.sql (chỉ khác phần đầu USE datn); chạy 1 trong 2 là đủ.
-- =========================================================================
USE datn;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- =========================================================================
-- PHẦN 22: KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN (luồng Quản lý sản phẩm - Lương Đức Anh)
--   Trang: /kiemtrabocuc (sidebar + tab "Kiểm tra bố cục & vùng in", vai trò QUANLY).
--
--   Trang này KIỂM TRA LẠI TỪ DỮ LIỆU HIỆN TẠI mỗi lần mở (thietkemauao + trangthai), nên KHÔNG lưu kết quả kiểm tra.
--   Bảng kiemtrabocuc CHỈ LÀ NHẬT KÝ XỬ LÝ của quản lý sản phẩm: mỗi lần "Cho phép in" / "Từ chối vì lỗi" / "Hoàn tác"
--   ghi thêm 1 dòng (không sửa dòng cũ). Trạng thái hiện tại của 1 thiết kế / dòng đơn = dòng MỚI NHẤT của nó.
--
--     loainguon : 'THIETKE' (manguon = thietkemauao.mathietke) | 'DONHANG' (manguon = trangthai.matrangthai)
--     mucdo     : mức nặng nhất lúc xử lý - 0 hợp lệ, 1 có cảnh báo, 2 có lỗi
--     tomtat / chitiet : các phát hiện lúc xử lý (chitiet: mỗi dòng "MÃ_LỖI|mức|nội dung")
--     dauvan    : dấu vân tay (SHA-256) của nội dung thiết kế / đơn lúc xử lý. Khách sửa thiết kế (hoặc dòng đơn đổi)
--                 thì dấu đổi và lần xử lý cũ KHÔNG còn hiệu lực -> mục quay về "cần xem lại".
--     xuly      : 0 = mở lại / chưa xử lý, 1 = xác nhận cho phép in, 2 = đã từ chối vì lỗi
--
--   Không có khóa ngoại (nguồn có 2 loại); nhật ký vẫn giữ nguyên khi thiết kế / đơn bị xóa hay hủy.
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('dbo.kiemtrabocuc', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.kiemtrabocuc (
        makiemtra   INT IDENTITY(1,1) PRIMARY KEY,
        loainguon   VARCHAR(10)   NOT NULL,
        manguon     INT           NOT NULL,
        mucdo       TINYINT       NOT NULL CONSTRAINT DF_kiemtrabocuc_mucdo DEFAULT 0,
        soloi       INT           NOT NULL CONSTRAINT DF_kiemtrabocuc_soloi DEFAULT 0,
        socanhbao   INT           NOT NULL CONSTRAINT DF_kiemtrabocuc_socanhbao DEFAULT 0,
        tomtat      NVARCHAR(500) NULL,
        chitiet     NVARCHAR(MAX) NULL,
        dauvan      VARCHAR(64)   NOT NULL,
        xuly        TINYINT       NOT NULL CONSTRAINT DF_kiemtrabocuc_xuly DEFAULT 0,
        ghichuxuly  NVARCHAR(255) NULL,
        nguoixuly   NVARCHAR(100) NULL,
        ngayxuly    DATETIME      NOT NULL CONSTRAINT DF_kiemtrabocuc_ngayxuly DEFAULT GETDATE(),
        CONSTRAINT CK_kiemtrabocuc_loainguon CHECK (loainguon IN ('THIETKE', 'DONHANG')),
        CONSTRAINT CK_kiemtrabocuc_mucdo     CHECK (mucdo IN (0, 1, 2)),
        CONSTRAINT CK_kiemtrabocuc_xuly      CHECK (xuly IN (0, 1, 2))
    );
END
GO

-- Tra "xử lý mới nhất của 1 nguồn" (ROW_NUMBER ... PARTITION BY loainguon, manguon ORDER BY makiemtra DESC)
IF OBJECT_ID('dbo.kiemtrabocuc', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_kiemtrabocuc_nguon' AND object_id = OBJECT_ID('dbo.kiemtrabocuc'))
BEGIN
    CREATE INDEX IX_kiemtrabocuc_nguon ON dbo.kiemtrabocuc (loainguon, manguon, makiemtra DESC);
END
GO

-- Kiểm tra nhanh: kết quả RỖNG ở 2 câu đầu = đủ bảng / cột cho trang /kiemtrabocuc; câu cuối = số dòng nhật ký.
SELECT 'BANG THIEU' AS loai, t.ten AS chi_tiet
FROM (VALUES ('kiemtrabocuc'), ('thietkemauao'), ('trangthai'), ('donhang'), ('dangky')) t(ten)
WHERE OBJECT_ID('dbo.' + t.ten, 'U') IS NULL;
GO
SELECT 'COT THIEU' AS loai, c.bang + '.' + c.cot AS chi_tiet
FROM (VALUES ('thietkemauao','mauthan'),('thietkemauao','mautay'),('thietkemauao','mauhoatiet'),('thietkemauao','kieuhoatiet'),
             ('thietkemauao','logo'),('thietkemauao','vitrilogo'),('thietkemauao','cologo'),('thietkemauao','trangthai'),
             ('trangthai','motamau'),('trangthai','trangthaimau'),('trangthai','tenin'),('trangthai','soin'),
             ('trangthai','fontin'),('trangthai','mauin'),('trangthai','trangthaiin'),('trangthai','tinhtrang')) c(bang, cot)
WHERE OBJECT_ID('dbo.' + c.bang, 'U') IS NOT NULL AND COL_LENGTH('dbo.' + c.bang, c.cot) IS NULL;
GO
SELECT COUNT(*) AS so_dong_nhat_ky_kiemtrabocuc FROM dbo.kiemtrabocuc;
GO

-- ################################ PHẦN 6: BÁO CÁO ĐÁNH GIÁ KHÔNG PHÙ HỢP + CẢNH CÁO / KHÓA TÀI KHOẢN (Nguyễn Đức Anh) ################################
/* ============================================================================
   MIGRATION: BÁO CÁO ĐÁNH GIÁ KHÔNG PHÙ HỢP  +  CẢNH CÁO 3 LẦN  +  KHÓA TÀI KHOẢN

   Luồng nghiệp vụ:
     Khách báo cáo 1 đánh giá (kèm lý do)  ->  Admin xem chi tiết đánh giá + tài khoản người viết
     ->  XÁC NHẬN VI PHẠM  (đánh giá hiện nhãn đỏ, không tính vào điểm sao; người viết +1 cảnh cáo;
                            gửi thông báo trong tài khoản; đủ 3 lần thì tự khóa tài khoản)
     hoặc TỪ CHỐI báo cáo.

   File này CHỈ THÊM cột / bảng mới. Không xóa, không sửa dữ liệu đánh giá, đơn hàng, tài khoản.
   Chạy lại nhiều lần vẫn an toàn (có kiểm tra tồn tại trước khi tạo).

   Cách chạy: mở SQL Server Management Studio, chọn database "datn", chạy cả file.
   (File datn_final_gop.sql đã có sẵn nội dung này ở PHẦN 21 - nếu đã chạy PHẦN 21 thì không cần chạy file này.)
   ============================================================================ */
USE datn;
GO

/* ---------------------------------------------------------------------------
   1) danhgia: cờ "đã xác nhận vi phạm".
      vipham = 1  -> đánh giá VẪN hiển thị nhưng màu đỏ + nhãn cảnh báo, KHÔNG tính vào điểm sao trung bình.
      (cột trangthai cũ - 1 hiện / 0 admin ẩn - giữ nguyên ý nghĩa)
   --------------------------------------------------------------------------- */
IF COL_LENGTH('dbo.danhgia', 'vipham') IS NULL
    ALTER TABLE dbo.danhgia ADD vipham BIT NOT NULL CONSTRAINT DF_danhgia_vipham DEFAULT 0;
GO
IF COL_LENGTH('dbo.danhgia', 'ngayvipham') IS NULL
    ALTER TABLE dbo.danhgia ADD ngayvipham DATETIME NULL;
GO

/* ---------------------------------------------------------------------------
   2) dangky: số lần cảnh cáo tích lũy + thông tin khóa.
      Khóa tài khoản dùng lại cột dangky.trangthai = N'Đã khóa' sẵn có
      (đăng nhập đã chặn tài khoản này từ trước) nên không cần cơ chế khóa mới.
   --------------------------------------------------------------------------- */
IF COL_LENGTH('dbo.dangky', 'socanhcao') IS NULL
    ALTER TABLE dbo.dangky ADD socanhcao INT NOT NULL CONSTRAINT DF_dangky_socanhcao DEFAULT 0;
GO
IF COL_LENGTH('dbo.dangky', 'ngaykhoa') IS NULL
    ALTER TABLE dbo.dangky ADD ngaykhoa DATETIME NULL;
GO
IF COL_LENGTH('dbo.dangky', 'lydokhoa') IS NULL
    ALTER TABLE dbo.dangky ADD lydokhoa NVARCHAR(255) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_dangky_socanhcao' AND parent_object_id = OBJECT_ID('dbo.dangky'))
    ALTER TABLE dbo.dangky ADD CONSTRAINT CK_dangky_socanhcao CHECK (socanhcao >= 0);
GO

/* ---------------------------------------------------------------------------
   3) baocao_danhgia: mỗi dòng = 1 báo cáo của 1 khách về 1 đánh giá.
      - Mỗi khách chỉ báo cáo 1 đánh giá 1 lần (UNIQUE madanhgia + emailnguoibaocao).
      - emailnguoiviet: email người viết đánh giá, LƯU LẠI lúc báo cáo để đối chiếu khi admin xử lý.
      - trangthai chỉ đi 1 chiều: Chờ xử lý -> Đã xác nhận vi phạm | Đã từ chối.
      - solancanhcao: lần cảnh cáo (1..3) mà báo cáo này đã cộng; NULL = không cộng.
      - emailnguoibaocao / emailnguoiviet KHÔNG đặt khóa ngoại: dangky -> danhgia -> baocao_danhgia đã là 1 chuỗi
        xóa dây chuyền (CASCADE), thêm khóa ngoại thứ 2 tới dangky sẽ bị SQL Server từ chối (multiple cascade paths).
        Nhờ đó các chức năng cũ như xóa sản phẩm / xóa tài khoản vẫn chạy bình thường.
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.baocao_danhgia', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.baocao_danhgia (
        mabaocao         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_baocao_danhgia PRIMARY KEY,
        madanhgia        INT           NOT NULL,
        emailnguoibaocao NVARCHAR(100) NOT NULL,
        emailnguoiviet   NVARCHAR(100) NOT NULL,
        lydo             NVARCHAR(100) NOT NULL,
        motathem         NVARCHAR(500) NULL,
        trangthai        NVARCHAR(30)  NOT NULL CONSTRAINT DF_baocao_danhgia_tt DEFAULT N'Chờ xử lý',
        ngaybaocao       DATETIME      NOT NULL CONSTRAINT DF_baocao_danhgia_ngay DEFAULT GETDATE(),
        ngayxuly         DATETIME      NULL,
        nguoixuly        NVARCHAR(100) NULL,
        ghichuxuly       NVARCHAR(500) NULL,
        solancanhcao     INT           NULL,
        CONSTRAINT CK_baocao_danhgia_tt CHECK (trangthai IN (N'Chờ xử lý', N'Đã xác nhận vi phạm', N'Đã từ chối')),
        CONSTRAINT FK_baocao_danhgia_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_baocao_danhgia_khach' AND object_id = OBJECT_ID('dbo.baocao_danhgia'))
    CREATE UNIQUE INDEX UX_baocao_danhgia_khach ON dbo.baocao_danhgia(madanhgia, emailnguoibaocao);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_baocao_danhgia_tt' AND object_id = OBJECT_ID('dbo.baocao_danhgia'))
    CREATE INDEX IX_baocao_danhgia_tt ON dbo.baocao_danhgia(trangthai, ngaybaocao DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_baocao_danhgia_viet' AND object_id = OBJECT_ID('dbo.baocao_danhgia'))
    CREATE INDEX IX_baocao_danhgia_viet ON dbo.baocao_danhgia(emailnguoiviet);
GO

/* ---------------------------------------------------------------------------
   4) lichsu_vipham: lịch sử vi phạm của từng tài khoản (cảnh cáo / khóa / mở khóa).
      - 2 chỉ mục UNIQUE có điều kiện bên dưới là chốt chặn CUỐI CÙNG ở mức database:
        mỗi báo cáo và mỗi đánh giá chỉ được ghi 1 lần cảnh cáo, dù code bị gọi trùng.
      - madanhgia / mabaocao KHÔNG đặt khóa ngoại và có lưu bản chụp nội dung, để lịch sử vẫn còn
        khi đánh giá bị xóa theo sản phẩm (chức năng cũ của module Yêu thích).
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.lichsu_vipham', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.lichsu_vipham (
        malichsu       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_lichsu_vipham PRIMARY KEY,
        email          NVARCHAR(100)  NOT NULL,
        loai           VARCHAR(20)    NOT NULL,
        lancanhcao     INT            NULL,
        madanhgia      INT            NULL,
        mabaocao       INT            NULL,
        lydo           NVARCHAR(100)  NULL,
        noidungdanhgia NVARCHAR(1000) NULL,
        tensanpham     NVARCHAR(200)  NULL,
        nguoixuly      NVARCHAR(100)  NULL,
        ghichu         NVARCHAR(500)  NULL,
        ngaytao        DATETIME       NOT NULL CONSTRAINT DF_lichsu_vipham_ngay DEFAULT GETDATE(),
        CONSTRAINT CK_lichsu_vipham_loai CHECK (loai IN ('CANH_CAO', 'KHOA', 'MO_KHOA')),
        CONSTRAINT FK_lichsu_vipham_dangky FOREIGN KEY (email) REFERENCES dbo.dangky(email) ON DELETE CASCADE
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_lichsu_vipham_canhcao_baocao' AND object_id = OBJECT_ID('dbo.lichsu_vipham'))
    CREATE UNIQUE INDEX UX_lichsu_vipham_canhcao_baocao ON dbo.lichsu_vipham(mabaocao)
        WHERE loai = 'CANH_CAO' AND mabaocao IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_lichsu_vipham_canhcao_danhgia' AND object_id = OBJECT_ID('dbo.lichsu_vipham'))
    CREATE UNIQUE INDEX UX_lichsu_vipham_canhcao_danhgia ON dbo.lichsu_vipham(madanhgia)
        WHERE loai = 'CANH_CAO' AND madanhgia IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_lichsu_vipham_email' AND object_id = OBJECT_ID('dbo.lichsu_vipham'))
    CREATE INDEX IX_lichsu_vipham_email ON dbo.lichsu_vipham(email, ngaytao DESC);
GO

/* ---------------------------------------------------------------------------
   5) thongbao_khachhang: thông báo hiển thị TRỰC TIẾP trong tài khoản khách hàng trên website
      (chuông thông báo ở thanh menu + trang /thongbao).
      loai: CANH_CAO | KHOA_TAI_KHOAN | MO_KHOA | HE_THONG
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.thongbao_khachhang', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.thongbao_khachhang (
        mathongbao INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_thongbao_khachhang PRIMARY KEY,
        email      NVARCHAR(100)  NOT NULL,
        loai       VARCHAR(20)    NOT NULL,
        tieude     NVARCHAR(200)  NOT NULL,
        noidung    NVARCHAR(1000) NOT NULL,
        madanhgia  INT            NULL,
        dadoc      BIT            NOT NULL CONSTRAINT DF_thongbao_khachhang_dadoc DEFAULT 0,
        ngaytao    DATETIME       NOT NULL CONSTRAINT DF_thongbao_khachhang_ngay DEFAULT GETDATE(),
        CONSTRAINT CK_thongbao_khachhang_loai CHECK (loai IN ('CANH_CAO', 'KHOA_TAI_KHOAN', 'MO_KHOA', 'HE_THONG')),
        CONSTRAINT FK_thongbao_khachhang_dangky FOREIGN KEY (email) REFERENCES dbo.dangky(email) ON DELETE CASCADE
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_thongbao_khachhang_email' AND object_id = OBJECT_ID('dbo.thongbao_khachhang'))
    CREATE INDEX IX_thongbao_khachhang_email ON dbo.thongbao_khachhang(email, dadoc, ngaytao DESC);
GO

/* ---------------------------------------------------------------------------
   6) KIỂM TRA: 5 dòng dưới đây phải trả về cột "da_co" = 1 hết.
   --------------------------------------------------------------------------- */
SELECT N'danhgia.vipham, ngayvipham' AS thanh_phan,
       CASE WHEN COL_LENGTH('dbo.danhgia', 'vipham') IS NOT NULL AND COL_LENGTH('dbo.danhgia', 'ngayvipham') IS NOT NULL THEN 1 ELSE 0 END AS da_co
UNION ALL SELECT N'dangky.socanhcao, ngaykhoa, lydokhoa',
       CASE WHEN COL_LENGTH('dbo.dangky', 'socanhcao') IS NOT NULL AND COL_LENGTH('dbo.dangky', 'ngaykhoa') IS NOT NULL
             AND COL_LENGTH('dbo.dangky', 'lydokhoa') IS NOT NULL THEN 1 ELSE 0 END
UNION ALL SELECT N'bảng baocao_danhgia',      CASE WHEN OBJECT_ID('dbo.baocao_danhgia', 'U')     IS NOT NULL THEN 1 ELSE 0 END
UNION ALL SELECT N'bảng lichsu_vipham',       CASE WHEN OBJECT_ID('dbo.lichsu_vipham', 'U')      IS NOT NULL THEN 1 ELSE 0 END
UNION ALL SELECT N'bảng thongbao_khachhang',  CASE WHEN OBJECT_ID('dbo.thongbao_khachhang', 'U') IS NOT NULL THEN 1 ELSE 0 END;
GO

-- ======================== KIỂM TRA SAU KHI CHẠY (đều phải ra kết quả) ========================
SELECT 'thietkemauao' AS doi_tuong, CASE WHEN OBJECT_ID('dbo.thietkemauao','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END AS ket_qua
UNION ALL SELECT 'nhaphanphoi', CASE WHEN OBJECT_ID('dbo.nhaphanphoi','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'giohang.matkmau/phimau/motamau', CASE WHEN COL_LENGTH('giohang','matkmau') IS NOT NULL AND COL_LENGTH('giohang','phimau') IS NOT NULL AND COL_LENGTH('giohang','motamau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'trangthai.matkmau/phimau/motamau', CASE WHEN COL_LENGTH('trangthai','matkmau') IS NOT NULL AND COL_LENGTH('trangthai','phimau') IS NOT NULL AND COL_LENGTH('trangthai','motamau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'trangthai.trangthaimau/ghichumau/ngayduyetmau', CASE WHEN COL_LENGTH('trangthai','trangthaimau') IS NOT NULL AND COL_LENGTH('trangthai','ghichumau') IS NOT NULL AND COL_LENGTH('trangthai','ngayduyetmau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'khohang.manhaphanphoi', CASE WHEN COL_LENGTH('khohang','manhaphanphoi') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'phieunhap.manhaphanphoi', CASE WHEN COL_LENGTH('phieunhap','manhaphanphoi') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'videosp + videosp_sanpham', CASE WHEN OBJECT_ID('dbo.videosp','U') IS NOT NULL AND OBJECT_ID('dbo.videosp_sanpham','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'quatangkem + donhang_quatangkem', CASE WHEN OBJECT_ID('dbo.quatangkem','U') IS NOT NULL AND OBJECT_ID('dbo.donhang_quatangkem','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'kiemtrabocuc', CASE WHEN OBJECT_ID('dbo.kiemtrabocuc','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'baocao_danhgia + lichsu_vipham + thongbao_khachhang', CASE WHEN OBJECT_ID('dbo.baocao_danhgia','U') IS NOT NULL AND OBJECT_ID('dbo.lichsu_vipham','U') IS NOT NULL AND OBJECT_ID('dbo.thongbao_khachhang','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'ao nen TKMAU (can 6 dong)', CAST((SELECT COUNT(*) FROM nguoiban WHERE masanpham LIKE 'TKMAU-%') AS NVARCHAR(10));
GO
