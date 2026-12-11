-- =========================================================================
-- DATABASE: CHỌN THANH TOÁN TOÀN BỘ HOẶC ĐẶT CỌC ĐƠN HÀNG (khi chuyển khoản qua QR ngân hàng)
-- Người làm: Bùi Duy Khánh
-- Chạy SAU migration_thanhtoan_online.sql, trên database "datn". An toàn để chạy lại nhiều lần.
--
-- Thêm 2 cột vào bảng thanhtoan_online:
--   hinhthuc   : 'TOANBO' (chuyển 100% giá trị đơn, mặc định) | 'DATCOC' (chỉ chuyển tiền cọc)
--   tiledatcoc : % cọc đã áp dụng lúc tạo giao dịch (chỉ có khi DATCOC; NULL khi TOANBO)
--
-- Quy tắc:
--   * thanhtoan_online.sotien = số tiền KHÁCH PHẢI CHUYỂN: toàn bộ đơn, hoặc đúng phần cọc
--   * tiền cọc = tổng đơn x tiledatcoc / 100 (làm tròn xuống đồng); phần còn lại = tổng đơn - sotien,
--     khách trả khi nhận hàng (không lưu riêng, luôn tính lại từ tổng đơn)
--   * tỉ lệ cọc mặc định 30%: đổi ở hằng số ThanhToanOnline.TI_LE_COC trong code Java
--   * giao dịch cũ (trước khi chạy file này) tự thành 'TOANBO'
--   * đơn COD (thanh toán khi nhận hàng) không có giao dịch nên không bị ảnh hưởng
-- =========================================================================
USE datn
GO

IF COL_LENGTH('thanhtoan_online', 'hinhthuc') IS NULL
    ALTER TABLE thanhtoan_online ADD hinhthuc VARCHAR(10) NOT NULL
        CONSTRAINT DF_thanhtoan_hinhthuc DEFAULT 'TOANBO';
GO

IF COL_LENGTH('thanhtoan_online', 'tiledatcoc') IS NULL
    ALTER TABLE thanhtoan_online ADD tiledatcoc INT NULL;
GO

-- hinhthuc chỉ nhận 2 giá trị; đặt cọc bắt buộc có tỉ lệ cọc từ 1 đến 99 (%)
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_thanhtoan_hinhthuc')
    ALTER TABLE thanhtoan_online ADD CONSTRAINT CK_thanhtoan_hinhthuc
        CHECK (hinhthuc = 'TOANBO' OR (hinhthuc = 'DATCOC' AND tiledatcoc BETWEEN 1 AND 99));
GO

-- Xem kết quả
SELECT TOP 20 mathanhtoan, madonhang, hinhthuc, tiledatcoc, sotien, trangthai
FROM thanhtoan_online ORDER BY mathanhtoan DESC;
GO
