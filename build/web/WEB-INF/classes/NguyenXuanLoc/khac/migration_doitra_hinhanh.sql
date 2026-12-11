-- =========================================================================
-- DATABASE: THÊM CỘT ẢNH SẢN PHẨM LỖI CHO ĐỔI TRẢ HÀNG
-- Cần cho DoiTraDAO / DoiTraServlet bản mới (khách bắt buộc đính kèm ảnh lỗi khi gửi yêu cầu).
-- Chạy SAU migration_diemthuong_doitra_thietke.sql, trên database "datn". An toàn để chạy lại nhiều lần.
--   hinhanh : tên file ảnh khách tải lên (lưu bằng util.ImageStorage, xem qua /image/<tên file>);
--             NULL với các yêu cầu đổi trả cũ gửi trước khi có tính năng này.
-- =========================================================================
USE datn
GO

IF OBJECT_ID('dbo.doitra', 'U') IS NOT NULL AND COL_LENGTH('dbo.doitra', 'hinhanh') IS NULL
    ALTER TABLE dbo.doitra ADD hinhanh NVARCHAR(255) NULL;
GO
