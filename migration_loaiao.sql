-- =========================================================================
-- LOẠI ÁO KHI ĐẶT: Dự phòng / Thủ môn / Đội trưởng / Ban huấn luyện / Không in tên và số
-- Chạy 1 lần trên database "datn". Chạy lại nhiều lần vẫn an toàn.
--
--   * Bảng loaiao        : cấu hình các loại áo (tên hiển thị, PHỤ THU mỗi áo, bật / tắt, thứ tự).
--   * giohang.loaiao     : mã loại áo của dòng giỏ (NULL = áo cầu thủ thường).
--   * giohang.phuthuloai : phụ thu theo loại, ĐÃ NẰM TRONG giaban (giống phiin / phimau).
--   * giohang.chucdanh   : chức danh in kèm tên (chỉ dùng cho loại BANHUANLUYEN).
--   * trangthai.*        : 3 cột trên được sao nguyên bản sang dòng đơn hàng lúc đặt.
--
--   Mã loại: DUBI, THUMON, DOITRUONG, BANHUANLUYEN, KHONGIN.
--   Muốn đổi phụ thu: UPDATE loaiao SET phuthu = ... WHERE ma = 'DOITRUONG';
--   Muốn tắt 1 loại:  UPDATE loaiao SET trangthai = 0 WHERE ma = '...';
-- =========================================================================
USE datn;
GO

IF OBJECT_ID(N'dbo.loaiao', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.loaiao (
        ma        VARCHAR(20)   NOT NULL CONSTRAINT PK_loaiao PRIMARY KEY,
        ten       NVARCHAR(60)  NOT NULL,
        mota      NVARCHAR(255) NULL,
        phuthu    INT           NOT NULL CONSTRAINT DF_loaiao_phuthu DEFAULT 0,   -- phụ thu cho MỖI áo (đ)
        trangthai BIT           NOT NULL CONSTRAINT DF_loaiao_trangthai DEFAULT 1,
        thutu     INT           NOT NULL CONSTRAINT DF_loaiao_thutu DEFAULT 0,
        CONSTRAINT CK_loaiao_phuthu CHECK (phuthu >= 0)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'DUBI')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('DUBI', N'Áo dự phòng', N'Áo đặt thêm để dự phòng, có thể in giống áo chính (được trùng số).', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'THUMON')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('THUMON', N'Áo thủ môn', N'Áo dành cho thủ môn, có tên và số.', 0, 2);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'DOITRUONG')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('DOITRUONG', N'Áo đội trưởng', N'Áo đội trưởng, kèm băng đội trưởng.', 60000, 3);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'BANHUANLUYEN')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('BANHUANLUYEN', N'Áo ban huấn luyện', N'In tên và chức danh (HLV, trợ lý...), không in số.', 0, 4);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'KHONGIN')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('KHONGIN', N'Áo không in tên và số', N'Áo trơn, không in gì.', 0, 5);
GO

IF COL_LENGTH('dbo.giohang', 'loaiao') IS NULL
    ALTER TABLE dbo.giohang ADD loaiao VARCHAR(20) NULL;
GO
IF COL_LENGTH('dbo.giohang', 'phuthuloai') IS NULL
    ALTER TABLE dbo.giohang ADD phuthuloai INT NOT NULL CONSTRAINT DF_giohang_phuthuloai DEFAULT 0;
GO
IF COL_LENGTH('dbo.giohang', 'chucdanh') IS NULL
    ALTER TABLE dbo.giohang ADD chucdanh NVARCHAR(30) NULL;
GO
IF COL_LENGTH('dbo.trangthai', 'loaiao') IS NULL
    ALTER TABLE dbo.trangthai ADD loaiao VARCHAR(20) NULL;
GO
IF COL_LENGTH('dbo.trangthai', 'phuthuloai') IS NULL
    ALTER TABLE dbo.trangthai ADD phuthuloai INT NOT NULL CONSTRAINT DF_trangthai_phuthuloai DEFAULT 0;
GO
IF COL_LENGTH('dbo.trangthai', 'chucdanh') IS NULL
    ALTER TABLE dbo.trangthai ADD chucdanh NVARCHAR(30) NULL;
GO
PRINT N'Đã thêm chức năng loại áo (loaiao, phuthuloai, chucdanh).';
GO
