-- Ảnh khách hàng chụp kèm đánh giá (không bắt buộc, tối đa 3 ảnh / đánh giá). Chạy lại nhiều lần vẫn an toàn.
-- (DanhGiaAnhDAO cũng tự tạo bảng này ở lần dùng đầu nếu tài khoản SQL có quyền CREATE.)
USE datn;
GO
IF OBJECT_ID('dbo.danhgia_anh', 'U') IS NULL
    CREATE TABLE dbo.danhgia_anh (
        maanh INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia_anh PRIMARY KEY,
        madanhgia INT NOT NULL,
        tenfile VARCHAR(200) NOT NULL,
        ngay DATETIME NOT NULL CONSTRAINT DF_danhgia_anh_ngay DEFAULT GETDATE(),
        CONSTRAINT FK_danhgia_anh_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE
    );
GO
