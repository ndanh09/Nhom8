-- =========================================================================
-- MIGRATION: IN ÁO THEO YÊU CẦU (tên + số áo) + QUẢN LÝ DANH SÁCH THIẾT KẾ
-- Chạy 1 lần trên database "datn" TRƯỚC khi chạy web. An toàn để chạy lại.
--
--   * QUẢN TRỊ VIÊN (ADMIN): menu "In áo theo yêu cầu" -> /quanlyinan
--       - Tab "Danh sách thiết kế": thêm / sửa / ẩn / xóa các KIỂU IN (màu chữ, font, phí in)
--       - Tab "Đơn in theo yêu cầu": danh sách áo khách đặt in (tên, số, kiểu) + cập nhật tiến độ in
--   * KHÁCH HÀNG: ở GIỎ HÀNG (lúc chuẩn bị thanh toán, không bắt buộc) chọn phông/kiểu in, nhập tên + số áo, xem trước, phí in cộng vào giá.
--       Giỏ hàng / đơn hàng lưu đúng nội dung khách yêu cầu; đơn có in phải IN XONG mới duyệt giao được.
-- =========================================================================
USE datn
GO

-- 1) Danh sách thiết kế (kiểu in) do admin quản lý.
IF OBJECT_ID('kieuin', 'U') IS NULL
BEGIN
    CREATE TABLE kieuin (
        makieu   INT IDENTITY(1,1) PRIMARY KEY,
        tenkieu  NVARCHAR(100) NOT NULL,
        mota     NVARCHAR(255) NULL,
        phi      INT NOT NULL DEFAULT 0,                  -- phí in cho MỖI chiếc áo (đ)
        mauchu   VARCHAR(7) NOT NULL DEFAULT '#FFFFFF',   -- màu chữ in, dạng #RRGGBB
        kieuchu  VARCHAR(30) NOT NULL DEFAULT 'classic',  -- classic | block | modern | serif
        trangthai BIT NOT NULL DEFAULT 1,                 -- 1 = đang bán, 0 = ẩn
        thutu    INT NOT NULL DEFAULT 0,
        ngaytao  DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_kieuin_phi CHECK (phi >= 0),
        CONSTRAINT CK_kieuin_mau CHECK (mauchu LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]')
    );
END
GO

-- Dữ liệu mẫu (chỉ thêm khi bảng còn trống)
IF NOT EXISTS (SELECT 1 FROM kieuin)
BEGIN
    INSERT INTO kieuin (tenkieu, mota, phi, mauchu, kieuchu, thutu) VALUES
    (N'In chuẩn - Trắng',  N'Chữ trắng font cổ điển, hợp áo sẫm màu',          80000,  '#FFFFFF', 'classic', 1),
    (N'In vàng Gold',      N'Chữ vàng ánh kim, font đậm khối',                 100000, '#D4AF37', 'block',   2),
    (N'In đen',            N'Chữ đen font hiện đại, hợp áo sáng màu',          80000,  '#111111', 'modern',  3);
END
GO

-- 2) Giỏ hàng: nội dung in khách yêu cầu (NULL = không in). Mỗi bộ (tên, số, kiểu) khác nhau là 1 dòng giỏ riêng.
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'tenin')
    ALTER TABLE giohang ADD tenin NVARCHAR(30) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'soin')
    ALTER TABLE giohang ADD soin VARCHAR(2) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'mathietke')
    ALTER TABLE giohang ADD mathietke INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'phiin')
    ALTER TABLE giohang ADD phiin INT NOT NULL CONSTRAINT DF_giohang_phiin DEFAULT 0;   -- phiin đã nằm TRONG giaban
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_giohang_kieuin')
    ALTER TABLE giohang ADD CONSTRAINT FK_giohang_kieuin FOREIGN KEY (mathietke) REFERENCES kieuin(makieu);
GO

-- 3) Dòng đơn hàng: lưu NGUYÊN BẢN yêu cầu in (kể cả tên/màu/font kiểu in lúc đặt, admin sửa kiểu sau này không ảnh hưởng đơn cũ)
--    trangthaiin: 0 = Chờ in, 1 = Đang in, 2 = Đã in xong
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'tenin')
    ALTER TABLE trangthai ADD tenin NVARCHAR(30) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'soin')
    ALTER TABLE trangthai ADD soin VARCHAR(2) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'mathietke')
    ALTER TABLE trangthai ADD mathietke INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'tenkieuin')
    ALTER TABLE trangthai ADD tenkieuin NVARCHAR(100) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'mauin')
    ALTER TABLE trangthai ADD mauin VARCHAR(7) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'fontin')
    ALTER TABLE trangthai ADD fontin VARCHAR(30) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'phiin')
    ALTER TABLE trangthai ADD phiin INT NOT NULL CONSTRAINT DF_trangthai_phiin DEFAULT 0;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'trangthaiin')
    ALTER TABLE trangthai ADD trangthaiin TINYINT NOT NULL CONSTRAINT DF_trangthai_trangthaiin DEFAULT 0;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'ghichuin')
    ALTER TABLE trangthai ADD ghichuin NVARCHAR(255) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'ngaycapnhatin')
    ALTER TABLE trangthai ADD ngaycapnhatin DATETIME NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_trangthai_kieuin')
    ALTER TABLE trangthai ADD CONSTRAINT FK_trangthai_kieuin FOREIGN KEY (mathietke) REFERENCES kieuin(makieu);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_trangthai_inan' AND object_id = OBJECT_ID('trangthai'))
    CREATE INDEX IX_trangthai_inan ON trangthai(trangthaiin);
GO

SELECT * FROM kieuin;
GO
