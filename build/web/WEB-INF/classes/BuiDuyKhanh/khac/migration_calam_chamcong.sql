-- =========================================================================
-- MIGRATION: CA LÀM + CHẤM CÔNG + PHẠT ĐI MUỘN NHÂN VIÊN BÁN HÀNG (luồng ADMIN)
-- Chạy 1 lần trên database "datn", SAU migration_nhanvienbanhang.sql và
-- migration_luong_nhanvienbanhang.sql. An toàn để chạy lại.
--
-- Quy tắc:
--   * Admin chia ca (ngày + giờ bắt đầu + giờ kết thúc) cho từng nhân viên.
--   * Nhân viên đăng nhập trong ca -> hệ thống tự chấm công (ghi giờ vào).
--   * Cứ muộn đủ 30 phút bị phạt 50.000đ (muộn 30-59p = 50k, 60-89p = 100k ...).
--   * Tiền phạt cộng dồn trong tháng và được trừ vào lương khi chốt lương tháng.
-- =========================================================================
USE datn
GO

IF OBJECT_ID('calam', 'U') IS NULL
BEGIN
    CREATE TABLE calam (
        macalam     INT IDENTITY(1,1) PRIMARY KEY,
        email       NVARCHAR(100) NOT NULL,          -- nhanvienbanhang.email
        ngay        DATE          NOT NULL,          -- ngày làm
        giobatdau   TIME(0)       NOT NULL,
        gioketthuc  TIME(0)       NOT NULL,
        ghichu      NVARCHAR(200) NULL,
        ngaytao     DATETIME      NOT NULL DEFAULT GETDATE(),
        -- Chấm công (tự ghi khi nhân viên đăng nhập trong ca)
        giovao      DATETIME      NULL,              -- NULL = chưa chấm công
        phutmuon    INT           NOT NULL DEFAULT 0,
        tienphat    BIGINT        NOT NULL DEFAULT 0
    );
    CREATE INDEX IX_calam_email_ngay ON calam (email, ngay);
END
GO

-- Cột tiền phạt trong bảng lương đã chốt (số tiền bị trừ trong tháng đó).
IF COL_LENGTH('luongnhanvienbanhang', 'tienphat') IS NULL
BEGIN
    ALTER TABLE luongnhanvienbanhang ADD tienphat BIGINT NOT NULL CONSTRAINT DF_luongnvbh_tienphat DEFAULT 0;
END
GO

SELECT * FROM calam;
GO
