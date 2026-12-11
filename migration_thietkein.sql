-- Tạo bảng dữ liệu riêng cho chức năng thiết kế áo theo CLB.
-- Chạy trên database mà ứng dụng LODI đang sử dụng nếu dbo.thietkein chưa tồn tại.
IF OBJECT_ID(N'dbo.thietkein', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.thietkein (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_thietkein PRIMARY KEY,
        clb NVARCHAR(100) NOT NULL,
        tencauthu NVARCHAR(100) NOT NULL,
        soao INT NOT NULL,
        mua NVARCHAR(20) NOT NULL,
        giain INT NOT NULL CONSTRAINT DF_thietkein_giain DEFAULT 0,
        trangthai NVARCHAR(20) NOT NULL CONSTRAINT DF_thietkein_trangthai DEFAULT N'Đang bán',
        ngaytao DATETIME NOT NULL CONSTRAINT DF_thietkein_ngaytao DEFAULT GETDATE()
    );
END;
GO