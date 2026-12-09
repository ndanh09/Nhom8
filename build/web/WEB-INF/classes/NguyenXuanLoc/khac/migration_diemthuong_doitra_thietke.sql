-- Migration cho 3 chức năng của NguyenXuanLoc: ĐIỂM THƯỞNG, ĐỔI TRẢ HÀNG, THIẾT KẾ IN.
-- Chạy trên database "datn" ĐÃ CÓ SẴN. Chạy lại nhiều lần vẫn an toàn (chỉ tạo cái còn thiếu).
--
-- LƯU Ý: file này được VIẾT LẠI dựa trên cách code (DiemThuongDao, DoiTraDAO, ThietKeInDAO)
-- đọc/ghi các bảng, vì file SQL gốc của 3 chức năng này (vd migration_doitra_loi.sql) không nằm
-- trong 2 file zip đã gộp. Nếu database của bạn ĐÃ chạy các file gốc rồi thì không cần chạy file này
-- (chạy cũng không sao vì có kiểm tra "chưa có mới tạo").
USE datn;
GO

-------------------------------------------------------------------------------
-- 1) ĐIỂM THƯỞNG
-------------------------------------------------------------------------------
-- Số dư điểm của khách
IF COL_LENGTH('dbo.dangky', 'diem') IS NULL
    ALTER TABLE dbo.dangky ADD diem INT NOT NULL CONSTRAINT DF_dangky_diem DEFAULT 0;
GO

-- Đơn hàng: số điểm đã dùng và số tiền được giảm nhờ điểm
IF COL_LENGTH('dbo.donhang', 'diemdung') IS NULL
    ALTER TABLE dbo.donhang ADD diemdung INT NOT NULL CONSTRAINT DF_donhang_diemdung DEFAULT 0;
GO
IF COL_LENGTH('dbo.donhang', 'sotiengiamdiem') IS NULL
    ALTER TABLE dbo.donhang ADD sotiengiamdiem INT NOT NULL CONSTRAINT DF_donhang_sotiengiamdiem DEFAULT 0;
GO

-- Dòng đơn: số điểm đã cộng cho dòng này (để thu hồi đúng số điểm khi hủy / hoàn trả)
IF COL_LENGTH('dbo.trangthai', 'diemduoccong') IS NULL
    ALTER TABLE dbo.trangthai ADD diemduoccong INT NOT NULL CONSTRAINT DF_trangthai_diemduoccong DEFAULT 0;
GO

-- Lịch sử cộng / trừ điểm (loai = 'CONG' hoặc 'TRU')
IF OBJECT_ID('dbo.lichsudiem', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.lichsudiem (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_lichsudiem PRIMARY KEY,
        makhachhang NVARCHAR(100) NOT NULL,          -- email khách hàng
        madonhang INT NULL,
        matrangthai INT NULL,
        loai VARCHAR(10) NOT NULL,                   -- CONG | TRU
        sodiem INT NOT NULL,
        ngay DATETIME NOT NULL CONSTRAINT DF_lichsudiem_ngay DEFAULT GETDATE(),
        ghichu NVARCHAR(255) NULL
    );
END
GO


-------------------------------------------------------------------------------
-- 2) ĐỔI TRẢ HÀNG
-------------------------------------------------------------------------------
-- Ngày khách nhận hàng: cơ sở để tính hạn đổi trả (7 ngày kể từ khi nhận)
IF COL_LENGTH('dbo.trangthai', 'ngaynhan') IS NULL
    ALTER TABLE dbo.trangthai ADD ngaynhan DATETIME NULL;
GO

-- Tự ghi ngaynhan khi dòng đơn chuyển sang tinhtrang = 2 (Đã nhận)
IF OBJECT_ID('dbo.trg_trangthai_ngaynhan', 'TR') IS NULL
    EXEC('CREATE TRIGGER dbo.trg_trangthai_ngaynhan ON dbo.trangthai AFTER UPDATE AS
    BEGIN
        SET NOCOUNT ON;
        IF UPDATE(tinhtrang)
            UPDATE t SET ngaynhan = GETDATE()
            FROM dbo.trangthai t
            JOIN inserted i ON i.matrangthai = t.matrangthai
            JOIN deleted  d ON d.matrangthai = i.matrangthai
            WHERE i.tinhtrang = 2 AND d.tinhtrang <> 2 AND t.ngaynhan IS NULL;
    END');
GO

-- (Tuỳ chọn) Đơn ĐÃ nhận từ trước khi có cột ngaynhan sẽ không đổi trả được vì ngaynhan = NULL.
-- Muốn cho phép, bỏ comment dòng dưới để tính hạn đổi trả từ NGÀY CHẠY SCRIPT này:
-- UPDATE dbo.trangthai SET ngaynhan = GETDATE() WHERE tinhtrang = 2 AND ngaynhan IS NULL;
-- GO

-- Yêu cầu đổi trả
--   hinhthuc : HOAN_TIEN | DOI_SAN_PHAM
--   trangthai: CHO_DUYET | DA_DUYET | TU_CHOI
IF OBJECT_ID('dbo.doitra', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.doitra (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_doitra PRIMARY KEY,
        madonhang INT NOT NULL,
        matrangthai INT NOT NULL,
        makhachhang NVARCHAR(100) NOT NULL,          -- email khách hàng
        lydo NVARCHAR(500) NULL,
        hinhthuc VARCHAR(20) NOT NULL CONSTRAINT DF_doitra_hinhthuc DEFAULT 'HOAN_TIEN',
        masanphammoi NVARCHAR(100) NULL,             -- mã sản phẩm (đã gồm size) khách muốn đổi sang
        trangthai VARCHAR(20) NOT NULL CONSTRAINT DF_doitra_trangthai DEFAULT 'CHO_DUYET',
        phanhoi NVARCHAR(500) NULL,                  -- lý do từ chối / phản hồi của quản lý
        ngaytao DATETIME NOT NULL CONSTRAINT DF_doitra_ngaytao DEFAULT GETDATE(),
        ngayxuly DATETIME NULL
    );
END
GO

-------------------------------------------------------------------------------
-- 3) THIẾT KẾ IN (quản lý thiết kế áo in tên / số)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.thietkein', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.thietkein (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_thietkein PRIMARY KEY,
        clb NVARCHAR(100) NOT NULL,
        tencauthu NVARCHAR(100) NOT NULL,
        soao INT NOT NULL,
        mua NVARCHAR(20) NOT NULL,
        giain INT NOT NULL CONSTRAINT DF_thietkein_giain DEFAULT 0,
        trangthai NVARCHAR(20) NOT NULL CONSTRAINT DF_thietkein_trangthai DEFAULT N'Đang bán',   -- Đang bán | Ngừng bán
        ngaytao DATETIME NOT NULL CONSTRAINT DF_thietkein_ngaytao DEFAULT GETDATE()
    );
END
GO

-- Mau ao va mau chu mac dinh cho mau in theo CLB (giu nguyen cac ban ghi cu).
IF COL_LENGTH('dbo.thietkein', 'mauao') IS NULL
    ALTER TABLE dbo.thietkein ADD mauao CHAR(7) NOT NULL CONSTRAINT DF_thietkein_mauao DEFAULT '#C8102E' WITH VALUES;
GO
IF COL_LENGTH('dbo.thietkein', 'mauchu') IS NULL
    ALTER TABLE dbo.thietkein ADD mauchu CHAR(7) NOT NULL CONSTRAINT DF_thietkein_mauchu DEFAULT '#FFFFFF' WITH VALUES;
GO
