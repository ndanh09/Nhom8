-- =========================================================================
-- KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN
--   Luồng QUẢN LÝ SẢN PHẨM (vai trò QUANLY) - phần của Lương Đức Anh.
--   Chạy SAU khi đã có các bảng thietkemauao, trangthai, donhang, dangky (datn_final_gop.sql PHẦN 1-20).
--   File này giống hệt PHẦN 22 của datn_final_gop.sql (chỉ khác phần đầu USE datn); chạy 1 trong 2 là đủ.
-- =========================================================================
USE datn;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- =========================================================================
-- PHẦN 22: KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN (luồng Quản lý sản phẩm - Lương Đức Anh)
--   Trang: /kiemtrabocuc (sidebar + tab "Kiểm tra bố cục & vùng in", vai trò QUANLY).
--
--   Trang này KIỂM TRA LẠI TỪ DỮ LIỆU HIỆN TẠI mỗi lần mở (thietkemauao + trangthai), nên KHÔNG lưu kết quả kiểm tra.
--   Bảng kiemtrabocuc CHỈ LÀ NHẬT KÝ XỬ LÝ của quản lý sản phẩm: mỗi lần "Cho phép in" / "Từ chối vì lỗi" / "Hoàn tác"
--   ghi thêm 1 dòng (không sửa dòng cũ). Trạng thái hiện tại của 1 thiết kế / dòng đơn = dòng MỚI NHẤT của nó.
--
--     loainguon : 'THIETKE' (manguon = thietkemauao.mathietke) | 'DONHANG' (manguon = trangthai.matrangthai)
--     mucdo     : mức nặng nhất lúc xử lý - 0 hợp lệ, 1 có cảnh báo, 2 có lỗi
--     tomtat / chitiet : các phát hiện lúc xử lý (chitiet: mỗi dòng "MÃ_LỖI|mức|nội dung")
--     dauvan    : dấu vân tay (SHA-256) của nội dung thiết kế / đơn lúc xử lý. Khách sửa thiết kế (hoặc dòng đơn đổi)
--                 thì dấu đổi và lần xử lý cũ KHÔNG còn hiệu lực -> mục quay về "cần xem lại".
--     xuly      : 0 = mở lại / chưa xử lý, 1 = xác nhận cho phép in, 2 = đã từ chối vì lỗi
--
--   Không có khóa ngoại (nguồn có 2 loại); nhật ký vẫn giữ nguyên khi thiết kế / đơn bị xóa hay hủy.
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('dbo.kiemtrabocuc', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.kiemtrabocuc (
        makiemtra   INT IDENTITY(1,1) PRIMARY KEY,
        loainguon   VARCHAR(10)   NOT NULL,
        manguon     INT           NOT NULL,
        mucdo       TINYINT       NOT NULL CONSTRAINT DF_kiemtrabocuc_mucdo DEFAULT 0,
        soloi       INT           NOT NULL CONSTRAINT DF_kiemtrabocuc_soloi DEFAULT 0,
        socanhbao   INT           NOT NULL CONSTRAINT DF_kiemtrabocuc_socanhbao DEFAULT 0,
        tomtat      NVARCHAR(500) NULL,
        chitiet     NVARCHAR(MAX) NULL,
        dauvan      VARCHAR(64)   NOT NULL,
        xuly        TINYINT       NOT NULL CONSTRAINT DF_kiemtrabocuc_xuly DEFAULT 0,
        ghichuxuly  NVARCHAR(255) NULL,
        nguoixuly   NVARCHAR(100) NULL,
        ngayxuly    DATETIME      NOT NULL CONSTRAINT DF_kiemtrabocuc_ngayxuly DEFAULT GETDATE(),
        CONSTRAINT CK_kiemtrabocuc_loainguon CHECK (loainguon IN ('THIETKE', 'DONHANG')),
        CONSTRAINT CK_kiemtrabocuc_mucdo     CHECK (mucdo IN (0, 1, 2)),
        CONSTRAINT CK_kiemtrabocuc_xuly      CHECK (xuly IN (0, 1, 2))
    );
END
GO

-- Tra "xử lý mới nhất của 1 nguồn" (ROW_NUMBER ... PARTITION BY loainguon, manguon ORDER BY makiemtra DESC)
IF OBJECT_ID('dbo.kiemtrabocuc', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_kiemtrabocuc_nguon' AND object_id = OBJECT_ID('dbo.kiemtrabocuc'))
BEGIN
    CREATE INDEX IX_kiemtrabocuc_nguon ON dbo.kiemtrabocuc (loainguon, manguon, makiemtra DESC);
END
GO

-- Kiểm tra nhanh: kết quả RỖNG ở 2 câu đầu = đủ bảng / cột cho trang /kiemtrabocuc; câu cuối = số dòng nhật ký.
SELECT 'BANG THIEU' AS loai, t.ten AS chi_tiet
FROM (VALUES ('kiemtrabocuc'), ('thietkemauao'), ('trangthai'), ('donhang'), ('dangky')) t(ten)
WHERE OBJECT_ID('dbo.' + t.ten, 'U') IS NULL;
GO
SELECT 'COT THIEU' AS loai, c.bang + '.' + c.cot AS chi_tiet
FROM (VALUES ('thietkemauao','mauthan'),('thietkemauao','mautay'),('thietkemauao','mauhoatiet'),('thietkemauao','kieuhoatiet'),
             ('thietkemauao','logo'),('thietkemauao','vitrilogo'),('thietkemauao','cologo'),('thietkemauao','trangthai'),
             ('trangthai','motamau'),('trangthai','trangthaimau'),('trangthai','tenin'),('trangthai','soin'),
             ('trangthai','fontin'),('trangthai','mauin'),('trangthai','trangthaiin'),('trangthai','tinhtrang')) c(bang, cot)
WHERE OBJECT_ID('dbo.' + c.bang, 'U') IS NOT NULL AND COL_LENGTH('dbo.' + c.bang, c.cot) IS NULL;
GO
SELECT COUNT(*) AS so_dong_nhat_ky_kiemtrabocuc FROM dbo.kiemtrabocuc;
GO
