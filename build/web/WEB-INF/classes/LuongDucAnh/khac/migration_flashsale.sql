-- =========================================================================
-- MIGRATION: QUẢN LÝ CHƯƠNG TRÌNH FLASH SALE
-- Chạy 1 lần trên database "datn". An toàn để chạy lại (có kiểm tra đã tồn tại chưa).
--
-- Phân luồng chức năng:
--   * QUẢN TRỊ VIÊN (ADMIN) : menu "Quản lý Flash Sale" -> /quanlyflashsale
--       - Tạo chương trình: giảm X% cho TOÀN BỘ sản phẩm, hoặc chỉ cho các sản phẩm được chọn
--       - Đặt thời gian bắt đầu / kết thúc, bật / tắt, (tùy chọn) % riêng + số suất giới hạn cho từng sản phẩm
--   * KHÁCH HÀNG : thấy giá Flash Sale + đồng hồ đếm ngược ở trang chủ / sản phẩm / chi tiết,
--                  giỏ hàng và thanh toán tính đúng giá Flash Sale (server tự tính, không tin giá trình duyệt gửi lên)
-- =========================================================================
USE datn
GO

-- 1) Chương trình Flash Sale.
--    apdungtatca = 1 : giảm "phantram" % cho TẤT CẢ sản phẩm.
--    apdungtatca = 0 : chỉ giảm cho các sản phẩm khai báo ở bảng flashsale_sanpham.
IF OBJECT_ID('flashsale', 'U') IS NULL
BEGIN
    CREATE TABLE flashsale (
        maflash         INT IDENTITY(1,1) PRIMARY KEY,
        tenchuongtrinh  NVARCHAR(150) NOT NULL,
        mota            NVARCHAR(255) NULL,
        apdungtatca     BIT NOT NULL DEFAULT 0,
        phantram        INT NOT NULL,                   -- % giảm mặc định của chương trình (1 - 90)
        thoigianbatdau  DATETIME NOT NULL,
        thoigianketthuc DATETIME NOT NULL,
        trangthai       BIT NOT NULL DEFAULT 1,         -- 1 = bật, 0 = tắt thủ công
        ngaytao         DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_flashsale_phantram CHECK (phantram BETWEEN 1 AND 90),
        CONSTRAINT CK_flashsale_thoigian CHECK (thoigianketthuc > thoigianbatdau)
    );
END
GO

-- 2) Sản phẩm tham gia chương trình (chỉ dùng khi apdungtatca = 0). Tính theo MÃ GỐC (nguoiban.magoc), gộp mọi size.
IF OBJECT_ID('flashsale_sanpham', 'U') IS NULL
BEGIN
    CREATE TABLE flashsale_sanpham (
        id       INT IDENTITY(1,1) PRIMARY KEY,
        maflash  INT NOT NULL,
        magoc    VARCHAR(50) NOT NULL,
        phantram INT NULL,                              -- NULL = dùng % của chương trình
        soluong  INT NOT NULL DEFAULT 0,                -- số suất Flash Sale (tổng mọi size). 0 = không giới hạn
        CONSTRAINT FK_flashsale_sanpham_flashsale FOREIGN KEY (maflash)
            REFERENCES flashsale(maflash) ON DELETE CASCADE,
        CONSTRAINT UQ_flashsale_sanpham UNIQUE (maflash, magoc),
        CONSTRAINT CK_flashsale_sanpham_phantram CHECK (phantram IS NULL OR phantram BETWEEN 1 AND 90),
        CONSTRAINT CK_flashsale_sanpham_soluong CHECK (soluong >= 0)
    );
END
GO

-- 3) Ghi nhận dòng đơn hàng bán theo Flash Sale (để thống kê + đếm số suất đã bán).
--    maflash / maflashsp : chương trình / dòng sản phẩm Flash Sale đã áp dụng (NULL = bán giá thường)
--    giagoc              : đơn giá gốc trước khi giảm Flash Sale
--    Đơn bị hủy (tinhtrang = 3) tự động KHÔNG còn được tính vào số suất đã bán.
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'maflash')
BEGIN
    ALTER TABLE trangthai ADD maflash INT NULL;
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'maflashsp')
BEGIN
    ALTER TABLE trangthai ADD maflashsp INT NULL;
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'giagoc')
BEGIN
    ALTER TABLE trangthai ADD giagoc INT NULL;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_trangthai_flashsale')
BEGIN
    ALTER TABLE trangthai ADD CONSTRAINT FK_trangthai_flashsale
        FOREIGN KEY (maflash) REFERENCES flashsale(maflash);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_trangthai_flashsale_sanpham')
BEGIN
    ALTER TABLE trangthai ADD CONSTRAINT FK_trangthai_flashsale_sanpham
        FOREIGN KEY (maflashsp) REFERENCES flashsale_sanpham(id);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_trangthai_maflashsp' AND object_id = OBJECT_ID('trangthai'))
BEGIN
    CREATE INDEX IX_trangthai_maflashsp ON trangthai(maflashsp);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_trangthai_maflash' AND object_id = OBJECT_ID('trangthai'))
BEGIN
    CREATE INDEX IX_trangthai_maflash ON trangthai(maflash);
END
GO

SELECT * FROM flashsale;
SELECT * FROM flashsale_sanpham;
GO
