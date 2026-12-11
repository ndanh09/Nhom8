-- Sửa đơn hàng CŨ bị lưu sai donhang.tongtiensaugiam (cao hơn số tiền khách thực trả khi đơn có dùng điểm thưởng).
-- Số tiền thực trả luôn là donhang.tongtien. Chạy SELECT trước để xem các đơn sẽ bị sửa, rồi chạy UPDATE.
USE datn
GO
SELECT madonhang, tongtien, tongtiensaugiam, sotiengiam, sotiengiamdiem
FROM donhang WHERE tongtiensaugiam > 0 AND tongtiensaugiam <> tongtien;
GO
UPDATE donhang SET tongtiensaugiam = tongtien WHERE tongtiensaugiam > 0 AND tongtiensaugiam <> tongtien;
GO
