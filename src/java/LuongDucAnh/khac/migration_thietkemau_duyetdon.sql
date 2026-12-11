-- =========================================================================
-- MIGRATION: QTV DUYỆT ĐƠN ÁO THIẾT KẾ -> mới đẩy sang Quản lý đơn hàng (cập nhật trạng thái)
-- Chạy 1 lần trên database "datn", SAU migration_thietkemau_muahang.sql. An toàn để chạy lại.
--
--   Luồng:  Khách đặt mua áo thiết kế
--             -> dòng đơn có trangthaimau = 0 (CHỜ QTV DUYỆT): chưa hiện ở trang Cập nhật trạng thái / In áo theo yêu cầu
--             -> QTV duyệt ở trang "Thiết kế màu áo"  => trangthaimau = 1: đơn hiện ở Cập nhật trạng thái như đơn thường
--             -> QTV từ chối (bắt buộc ghi lý do)     => trangthaimau = 2: đơn tự HỦY, hoàn kho / điểm / mã giảm giá, khách thấy lý do
--   trangthaimau = NULL: dòng đơn bình thường (không phải áo thiết kế), không bị ảnh hưởng.
-- =========================================================================
USE datn
GO

IF COL_LENGTH('trangthai', 'trangthaimau') IS NULL
    ALTER TABLE trangthai ADD trangthaimau INT NULL;           -- NULL: không phải áo thiết kế | 0 chờ duyệt | 1 đã duyệt | 2 từ chối
IF COL_LENGTH('trangthai', 'ghichumau') IS NULL
    ALTER TABLE trangthai ADD ghichumau NVARCHAR(255) NULL;    -- lý do QTV từ chối (khách xem được)
IF COL_LENGTH('trangthai', 'ngayduyetmau') IS NULL
    ALTER TABLE trangthai ADD ngayduyetmau DATETIME NULL;      -- lúc QTV duyệt / từ chối
GO

-- Đơn áo thiết kế đã đặt TRƯỚC khi có bước duyệt: đang "Chờ xác nhận" thì cho QTV duyệt, còn lại coi như đã duyệt.
UPDATE trangthai
SET trangthaimau = CASE WHEN ISNULL(tinhtrang, 0) = 0 THEN 0 ELSE 1 END
WHERE motamau IS NOT NULL AND trangthaimau IS NULL;
GO

SELECT trangthaimau, COUNT(*) AS so_dong FROM trangthai WHERE motamau IS NOT NULL GROUP BY trangthaimau;
GO
