/*
 Quan he:
   dangky(email) 1--0..1 ShipperProfile(EmailNguoiDung)
   donhang(madonhang) 1--N PhanCongGiaoHang / LichSuGiaoHang / CODDoiSoat
   ShipperProfile(MaShipper) 1--N PhanCongGiaoHang / LichSuGiaoHang
   DonHang.TrangThaiGiaoHang la vong doi giao hang doc lap voi trangthai.tinhtrang
   (trang thai dong don hien huu) va trang thai thanh toan.
 Run once or rerun safely on SQL Server database datn.
*/
USE datn;
GO

SET XACT_ABORT ON;
GO

IF COL_LENGTH('dbo.donhang', 'phivanchuyen') IS NULL
BEGIN
    ALTER TABLE dbo.donhang ADD phivanchuyen DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_donhang_phivanchuyen_NDA DEFAULT (0);
END;
GO

IF COL_LENGTH('dbo.donhang', 'phuongthucvanchuyen') IS NULL
BEGIN
    ALTER TABLE dbo.donhang ADD phuongthucvanchuyen NVARCHAR(30) NOT NULL
        CONSTRAINT DF_donhang_phuongthucvanchuyen_NDA DEFAULT (N'STANDARD');
END;
GO

IF COL_LENGTH('dbo.donhang', 'TrangThaiGiaoHang') IS NULL
BEGIN
    ALTER TABLE dbo.donhang ADD TrangThaiGiaoHang NVARCHAR(50) NOT NULL
        CONSTRAINT DF_donhang_TrangThaiGiaoHang DEFAULT (N'PENDING_CONFIRMATION');
END;
GO

IF OBJECT_ID('dbo.ShipperProfile', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ShipperProfile (
        MaShipper INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ShipperProfile PRIMARY KEY,
        EmailNguoiDung NVARCHAR(100) NOT NULL,
        KhuVuc NVARCHAR(100) NOT NULL,
        TrangThai NVARCHAR(20) NOT NULL CONSTRAINT DF_ShipperProfile_TrangThai DEFAULT (N'ACTIVE'),
        NgayTao DATETIME2 NOT NULL CONSTRAINT DF_ShipperProfile_NgayTao DEFAULT (SYSUTCDATETIME()),
        NguoiTao NVARCHAR(100) NOT NULL,
        CONSTRAINT UQ_ShipperProfile_Email UNIQUE (EmailNguoiDung),
        CONSTRAINT FK_ShipperProfile_dangky FOREIGN KEY (EmailNguoiDung) REFERENCES dbo.dangky(email),
        CONSTRAINT CK_ShipperProfile_TrangThai CHECK (TrangThai IN (N'ACTIVE', N'LOCKED'))
    );
END;
GO

IF COL_LENGTH('dbo.ShipperProfile', 'KhuVuc') IS NULL
BEGIN
    ALTER TABLE dbo.ShipperProfile ADD KhuVuc NVARCHAR(100) NULL;
END;
GO

IF OBJECT_ID('dbo.PhanCongGiaoHang', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.PhanCongGiaoHang (
        MaPhanCong BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PhanCongGiaoHang PRIMARY KEY,
        MaDonHang INT NOT NULL,
        MaShipper INT NOT NULL,
        NguoiPhanCong NVARCHAR(100) NOT NULL,
        ThoiGianPhanCong DATETIME2 NOT NULL CONSTRAINT DF_PhanCong_ThoiGian DEFAULT (SYSUTCDATETIME()),
        ThoiGianNhanDon DATETIME2 NULL,
        ThoiGianKetThuc DATETIME2 NULL,
        TrangThai NVARCHAR(30) NOT NULL,
        LyDoDieuChuyen NVARCHAR(500) NULL,
        CONSTRAINT FK_PhanCong_donhang FOREIGN KEY (MaDonHang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT FK_PhanCong_shipper FOREIGN KEY (MaShipper) REFERENCES dbo.ShipperProfile(MaShipper),
        CONSTRAINT CK_PhanCong_TrangThai CHECK (TrangThai IN (N'ASSIGNED', N'ACCEPTED', N'IN_PROGRESS', N'COMPLETED', N'FAILED', N'REASSIGNED', N'CANCELLED'))
    );
    CREATE UNIQUE INDEX UX_PhanCong_DonDangHieuLuc ON dbo.PhanCongGiaoHang(MaDonHang)
        WHERE ThoiGianKetThuc IS NULL;
    CREATE INDEX IX_PhanCong_Shipper ON dbo.PhanCongGiaoHang(MaShipper, ThoiGianPhanCong DESC);
END;
GO

IF OBJECT_ID('dbo.LichSuGiaoHang', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.LichSuGiaoHang (
        MaLichSu BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_LichSuGiaoHang PRIMARY KEY,
        MaDonHang INT NOT NULL,
        MaShipper INT NULL,
        NguoiCapNhat NVARCHAR(100) NOT NULL,
        TrangThaiCu NVARCHAR(50) NULL,
        TrangThaiMoi NVARCHAR(50) NOT NULL,
        LyDo NVARCHAR(500) NULL,
        ThoiGian DATETIME2 NOT NULL CONSTRAINT DF_LichSuGiaoHang_ThoiGian DEFAULT (SYSUTCDATETIME()),
        MaPhanCong BIGINT NULL,
        CONSTRAINT FK_LichSuGiaoHang_donhang FOREIGN KEY (MaDonHang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT FK_LichSuGiaoHang_shipper FOREIGN KEY (MaShipper) REFERENCES dbo.ShipperProfile(MaShipper),
        CONSTRAINT FK_LichSuGiaoHang_phancong FOREIGN KEY (MaPhanCong) REFERENCES dbo.PhanCongGiaoHang(MaPhanCong)
    );
    CREATE INDEX IX_LichSuGiaoHang_Don ON dbo.LichSuGiaoHang(MaDonHang, ThoiGian DESC);
END;
GO

IF OBJECT_ID('dbo.CODDoiSoat', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.CODDoiSoat (
        MaDonHang INT NOT NULL CONSTRAINT PK_CODDoiSoat PRIMARY KEY,
        MaShipper INT NOT NULL,
        TienCanThu DECIMAL(18,2) NOT NULL,
        TienThucThu DECIMAL(18,2) NOT NULL,
        ThoiGianThu DATETIME2 NOT NULL CONSTRAINT DF_CODDoiSoat_ThoiGianThu DEFAULT (SYSUTCDATETIME()),
        TienBanGiao DECIMAL(18,2) NULL,
        LyDoChenhLech NVARCHAR(500) NULL,
        LyDoBanGiao NVARCHAR(500) NULL,
        NguoiXacNhan NVARCHAR(100) NULL,
        ThoiGianXacNhan DATETIME2 NULL,
        CONSTRAINT FK_CODDoiSoat_donhang FOREIGN KEY (MaDonHang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT FK_CODDoiSoat_shipper FOREIGN KEY (MaShipper) REFERENCES dbo.ShipperProfile(MaShipper),
        CONSTRAINT CK_CODDoiSoat_Tien CHECK (TienCanThu >= 0 AND TienThucThu >= 0 AND (TienBanGiao IS NULL OR TienBanGiao >= 0))
    );
END;
GO

-- =========================================================================
-- ĐƠN CŨ (đặt trước khi có luồng giao hàng): cột TrangThaiGiaoHang vừa thêm có mặc định PENDING_CONFIRMATION,
-- nên đơn đã hủy / đã giao từ trước sẽ hiện là "chờ xác nhận" và có thể bị phân công shipper nhầm.
-- Đồng bộ lại theo trạng thái các dòng hàng. Chỉ đụng tới đơn còn đang ở trạng thái mặc định và chưa từng
-- được phân công shipper, nên chạy lại nhiều lần vẫn an toàn.
--   tinhtrang của dòng: 0 chờ xác nhận, 1 sẵn sàng/đang giao, 2 đã giao, 3 đã hủy, 4 đã nhận.
--   Đơn còn dòng ở trạng thái 0/1 giữ nguyên PENDING_CONFIRMATION để quản lý xác nhận như bình thường.
-- =========================================================================
UPDATE d SET d.TrangThaiGiaoHang = N'CANCELLED'
FROM dbo.donhang d
WHERE d.TrangThaiGiaoHang = N'PENDING_CONFIRMATION'
  AND NOT EXISTS (SELECT 1 FROM dbo.PhanCongGiaoHang p WHERE p.MaDonHang = d.madonhang)
  AND EXISTS (SELECT 1 FROM dbo.trangthai t WHERE t.madonhang = d.madonhang)
  AND NOT EXISTS (SELECT 1 FROM dbo.trangthai t WHERE t.madonhang = d.madonhang AND t.tinhtrang <> 3);
GO

UPDATE d SET d.TrangThaiGiaoHang = N'DELIVERED'
FROM dbo.donhang d
WHERE d.TrangThaiGiaoHang = N'PENDING_CONFIRMATION'
  AND NOT EXISTS (SELECT 1 FROM dbo.PhanCongGiaoHang p WHERE p.MaDonHang = d.madonhang)
  AND EXISTS (SELECT 1 FROM dbo.trangthai t WHERE t.madonhang = d.madonhang AND t.tinhtrang IN (2, 4))
  AND NOT EXISTS (SELECT 1 FROM dbo.trangthai t WHERE t.madonhang = d.madonhang AND t.tinhtrang NOT IN (2, 3, 4));
GO
