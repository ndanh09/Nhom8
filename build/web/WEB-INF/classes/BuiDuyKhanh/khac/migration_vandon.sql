/*
  QUẢN LÝ ĐƠN HÀNG VẬN CHUYỂN (Bùi Duy Khánh) - vai trò QUANLY.
  Mỗi đơn hàng có tối đa 1 vận đơn, mỗi vận đơn có:
    - mavandon  : mã riêng của hệ thống (VD2612040007), tự sinh, không trùng
    - magiaohang: mã vận đơn do đơn vị vận chuyển cấp (GHN/GHTK/...), có thể nhập và sửa sau
    - thông tin giao nhận, COD, ngày gửi / dự kiến, ghi chú, trạng thái + lịch sử cập nhật
  Chạy lại nhiều lần vẫn an toàn. KHÔNG sửa / xóa dữ liệu cũ. Chạy trên database datn (SQL Server).
*/
USE datn;
GO

IF OBJECT_ID('dbo.vandon', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.vandon (
        mavd            INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_vandon PRIMARY KEY,
        mavandon        NVARCHAR(40)  NOT NULL,                       -- mã riêng của hệ thống
        madonhang       INT           NOT NULL,
        donvivanchuyen  NVARCHAR(50)  NOT NULL,
        magiaohang      NVARCHAR(60)  NULL,                           -- mã vận đơn của đơn vị vận chuyển
        tennguoinhan    NVARCHAR(100) NOT NULL,
        sdtnguoinhan    NVARCHAR(20)  NOT NULL,
        diachinhan      NVARCHAR(300) NOT NULL,
        khoiluong       DECIMAL(9,2)  NULL,                           -- kg
        tienthuho       INT           NOT NULL CONSTRAINT DF_vandon_tienthuho DEFAULT (0),   -- COD
        ngaygui         DATETIME2     NULL,
        ngaydukien      DATE          NULL,
        ghichu          NVARCHAR(500) NULL,
        trangthai       NVARCHAR(20)  NOT NULL CONSTRAINT DF_vandon_trangthai DEFAULT (N'CHOLAY'),
        nguoitao        NVARCHAR(100) NULL,
        ngaytao         DATETIME2     NOT NULL CONSTRAINT DF_vandon_ngaytao DEFAULT (SYSDATETIME()),
        nguoicapnhat    NVARCHAR(100) NULL,
        ngaycapnhat     DATETIME2     NULL,
        CONSTRAINT UQ_vandon_mavandon  UNIQUE (mavandon),
        CONSTRAINT UQ_vandon_madonhang UNIQUE (madonhang),
        CONSTRAINT FK_vandon_donhang   FOREIGN KEY (madonhang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT CK_vandon_trangthai CHECK (trangthai IN (N'CHOLAY', N'DABANGIAO', N'DANGVC', N'DAGIAO', N'THATBAI', N'HUY'))
    );
END
GO

-- Một mã của cùng đơn vị vận chuyển chỉ được gắn cho 1 đơn (bỏ qua vận đơn chưa có mã).
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_vandon_donvi_magiaohang' AND object_id = OBJECT_ID(N'dbo.vandon'))
    CREATE UNIQUE INDEX UX_vandon_donvi_magiaohang ON dbo.vandon (donvivanchuyen, magiaohang) WHERE magiaohang IS NOT NULL;
GO

IF OBJECT_ID('dbo.vandon_lichsu', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.vandon_lichsu (
        id        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_vandon_lichsu PRIMARY KEY,
        mavd      INT           NOT NULL CONSTRAINT FK_vandon_lichsu_vandon FOREIGN KEY REFERENCES dbo.vandon(mavd),
        trangthai NVARCHAR(20)  NOT NULL,
        ghichu    NVARCHAR(300) NULL,
        thoigian  DATETIME2     NOT NULL CONSTRAINT DF_vandon_lichsu_tg DEFAULT (SYSDATETIME()),
        nguoi     NVARCHAR(100) NULL
    );
    CREATE INDEX IX_vandon_lichsu_mavd ON dbo.vandon_lichsu (mavd, thoigian DESC);
END
GO

-- Kiểm tra: 2 câu đầu phải trả về 1, câu 3 trả về số vận đơn hiện có.
SELECT CASE WHEN OBJECT_ID('dbo.vandon','U') IS NOT NULL THEN 1 ELSE 0 END AS co_bang_vandon;
SELECT CASE WHEN OBJECT_ID('dbo.vandon_lichsu','U') IS NOT NULL THEN 1 ELSE 0 END AS co_bang_lichsu;
SELECT COUNT(*) AS so_vandon FROM dbo.vandon;
GO
