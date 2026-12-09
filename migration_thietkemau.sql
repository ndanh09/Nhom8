-- =========================================================================
-- MIGRATION: THIẾT KẾ MÀU SẮC ÁO (chọn màu các bộ phận áo)
-- Chạy 1 lần trên database "datn" TRƯỚC khi chạy web. An toàn để chạy lại.
--
--   * KHÁCH HÀNG: menu "Thiết kế màu áo" -> /thietkemauao
--       Chọn màu từng bộ phận: THÂN, TAY, CỔ, BO TAY, VIỀN, HỌA TIẾT (kiểu + màu), nhập MÃ HEX (#RRGGBB),
--       tải LOGO (vị trí + cỡ). Xem trước trực tiếp, lưu / sửa / xóa thiết kế của mình.
--   * QUẢN TRỊ VIÊN (ADMIN): menu "Thiết kế màu áo" -> /quanlythietkemauao
--       Xem các thiết kế khách đã lưu (mã HEX từng bộ phận, logo) + duyệt / từ chối kèm ghi chú.
-- =========================================================================
USE datn
GO

IF OBJECT_ID('thietkemauao', 'U') IS NULL
BEGIN
    CREATE TABLE thietkemauao (
        mathietke    INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang  VARCHAR(100)  NOT NULL,                          -- email khách (giống giohang / yeuthich)
        tenthietke   NVARCHAR(100) NOT NULL,
        mauthan      VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu THÂN áo, dạng #RRGGBB
        mautay       VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu TAY áo
        mauco        VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu CỔ áo
        maubotay     VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu BO TAY
        mauvien      VARCHAR(7)    NOT NULL DEFAULT '#0D0D0E',        -- màu VIỀN (gấu áo, đường may vai)
        mauhoatiet   VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu HỌA TIẾT
        kieuhoatiet  VARCHAR(20)   NOT NULL DEFAULT 'none',           -- none | socdoc | socngang | chambi | cheo | caro
        logo         NVARCHAR(255) NULL,                              -- tên file logo trong thư mục upload (xem ImageStorage), NULL = không logo
        vitrilogo    VARCHAR(20)   NOT NULL DEFAULT 'nguc-trai',      -- nguc-trai | nguc-phai | giua-nguc | tay-trai
        cologo       VARCHAR(1)    NOT NULL DEFAULT 'M',              -- S | M | L
        ghichu       NVARCHAR(255) NULL,                              -- ghi chú của khách
        trangthai    TINYINT       NOT NULL DEFAULT 0,                -- 0 = Mới, 1 = Đã duyệt, 2 = Từ chối
        ghichuadmin  NVARCHAR(255) NULL,                              -- phản hồi của admin
        ngaytao      DATETIME      NOT NULL DEFAULT GETDATE(),
        ngaycapnhat  DATETIME      NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_tkmau_than   CHECK (mauthan    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_tay    CHECK (mautay     LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_co     CHECK (mauco      LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_botay  CHECK (maubotay   LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_vien   CHECK (mauvien    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_hoatiet CHECK (mauhoatiet LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_kieu   CHECK (kieuhoatiet IN ('none','socdoc','socngang','chambi','cheo','caro')),
        CONSTRAINT CK_tkmau_vitri  CHECK (vitrilogo  IN ('nguc-trai','nguc-phai','giua-nguc','tay-trai')),
        CONSTRAINT CK_tkmau_cologo CHECK (cologo     IN ('S','M','L')),
        CONSTRAINT CK_tkmau_tt     CHECK (trangthai  IN (0,1,2))
    );
    CREATE INDEX IX_tkmau_khach ON thietkemauao (makhachhang, ngaycapnhat DESC);
    CREATE INDEX IX_tkmau_trangthai ON thietkemauao (trangthai);
END
GO

SELECT * FROM thietkemauao;
GO
