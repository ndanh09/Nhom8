-- =========================================================================
-- MIGRATION: HỒ SƠ KHÁCH HÀNG (avatar + thời điểm cập nhật) - Hoàng Thanh Sơn
-- Dùng cho: Trang cá nhân / Tùy chỉnh thông tin (khách) và
--           Quản lý thông tin khách hàng (Admin, chỉ xem).
--
-- AN TOÀN:
--   * CHỈ thêm 2 cột vào bảng dangky nếu cột đó CHƯA có. Không DROP, không xóa dữ liệu,
--     không tạo lại database, không đụng tới các bảng khác.
--   * Chạy lại nhiều lần được (kiểm tra COL_LENGTH trước khi thêm).
--   * KHÔNG chạy lại cả file datn_final_gop.sql trên database đang dùng (file đó có lệnh DROP TABLE).
--
-- Cách chạy: mở file này trong SSMS / Azure Data Studio, chọn đúng database "datn" rồi Execute.
-- =========================================================================
USE datn;
GO

-- avatar: TÊN FILE ảnh đại diện (vd: avatar_3f9c...e1.jpg). File thật nằm trong thư mục upload
--         lodi_uploads/image (cùng nơi lưu ảnh sản phẩm) và được phục vụ qua /image/<tên file>.
--         NULL = chưa có ảnh -> dùng ảnh mặc định.
IF COL_LENGTH('dbo.dangky', 'avatar') IS NULL
    ALTER TABLE dbo.dangky ADD avatar NVARCHAR(255) NULL;
GO

-- updated_at: thời điểm khách cập nhật hồ sơ gần nhất (NULL = chưa từng cập nhật từ trang cá nhân).
IF COL_LENGTH('dbo.dangky', 'updated_at') IS NULL
    ALTER TABLE dbo.dangky ADD updated_at DATETIME2 NULL;
GO

-- Kiểm tra kết quả (KHÔNG chọn cột matkhau):
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'dangky' AND COLUMN_NAME IN ('avatar', 'updated_at');
GO

SELECT email, hoten, sodienthoai, diachi, trangthai, avatar, updated_at FROM dbo.dangky;
GO
