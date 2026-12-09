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
