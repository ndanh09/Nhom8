-- =========================================================================
-- TỰ ĐỘNG "ĐÃ NHẬN" SAU KHI GIAO: đơn ở trạng thái Đã giao (4) quá N ngày mà khách không bấm
-- "Đã nhận" thì hệ thống tự chuyển sang Đã nhận (2) để ghi nhận doanh thu + hoa hồng + điểm thưởng.
-- Chạy 1 lần trên database datn. An toàn để chạy lại.
-- Chưa chạy thì mọi thứ hoạt động như cũ (job tự động không chạy).
-- =========================================================================
USE datn;
GO
IF COL_LENGTH('trangthai', 'ngaygiao') IS NULL
BEGIN
    ALTER TABLE trangthai ADD ngaygiao DATETIME NULL;   -- thời điểm đơn được chuyển sang Đã giao (4)
END
GO
-- Các đơn đang ở "Đã giao" từ trước: bắt đầu đếm ngày kể từ lúc chạy file này (không tự nhận hàng loạt ngay).
UPDATE trangthai SET ngaygiao = GETDATE() WHERE tinhtrang = 4 AND ngaygiao IS NULL;
GO
