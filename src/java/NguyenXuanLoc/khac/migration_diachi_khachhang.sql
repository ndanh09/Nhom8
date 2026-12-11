-- =========================================================================
-- SỔ ĐỊA CHỈ KHÁCH HÀNG (giống Shopee): 1 địa chỉ MẶC ĐỊNH + nhiều địa chỉ phụ.
-- Chạy 1 lần trên database datn. Chưa chạy thì trang thanh toán hoạt động như cũ (không hiện sổ địa chỉ).
-- =========================================================================
USE datn;
GO
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
IF OBJECT_ID('dbo.diachi_khachhang','U') IS NULL
BEGIN
    CREATE TABLE dbo.diachi_khachhang (
        id            INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang   VARCHAR(100)  NOT NULL,      -- email khách hàng (giống giohang.makhachhang)
        hoten         NVARCHAR(100) NOT NULL,
        sodienthoai   VARCHAR(20)   NOT NULL,
        diachi        NVARCHAR(255) NOT NULL,      -- số nhà, tên đường (chưa kèm phường/quận)
        tinh_id       INT           NULL,          -- ProvinceID của GHN (NULL nếu GHN không dùng được)
        tinh_ten      NVARCHAR(100) NOT NULL,
        quan_id       INT           NULL,          -- DistrictID của GHN
        quan_ten      NVARCHAR(100) NULL,
        phuong_ma     VARCHAR(20)   NULL,          -- WardCode của GHN
        phuong_ten    NVARCHAR(100) NULL,
        macdinh       BIT           NOT NULL DEFAULT 0,
        ngaytao       DATETIME      NOT NULL DEFAULT GETDATE()
    );
    CREATE INDEX ix_dckh_khach ON dbo.diachi_khachhang(makhachhang);
    -- mỗi khách chỉ có TỐI ĐA 1 địa chỉ mặc định
    CREATE UNIQUE INDEX ux_dckh_macdinh ON dbo.diachi_khachhang(makhachhang) WHERE macdinh = 1;
END
GO
