/*
  BỎ CHỨC NĂNG SHIPPER - luồng mới của đơn hàng (trangthai.tinhtrang):
      0 Chờ xác nhận -> 5 Đã xác nhận (người bán xác nhận)
                     -> 1 Đang giao   (người bán xác nhận ĐÃ ĐƯA CHO ĐƠN VỊ VẬN CHUYỂN)
                     -> 4 Đã giao     (người bán xác nhận ĐÃ GIAO)
                     -> 2 Đã nhận     (KHÁCH bấm "Đã nhận hàng")      |  3 Hủy đơn (trước khi giao xong)
  Mã 5 là MỚI. Script này chạy lại nhiều lần vẫn an toàn. Chạy trên database datn (SQL Server).
  KHÔNG xóa bảng/cột nào: dữ liệu shipper cũ (ShipperProfile, PhanCongGiaoHang, LichSuGiaoHang, CODDoiSoat,
  vanchuyen, luongvanchuyen, donhang.TrangThaiGiaoHang) được giữ nguyên làm lịch sử, chỉ là web không dùng nữa.
*/
USE datn;
GO

-- 1) Nếu bảng trangthai có CHECK constraint giới hạn tinhtrang (vd chỉ 0..4) thì gỡ rồi tạo lại cho phép 0..5.
DECLARE @drop NVARCHAR(MAX) = N'';
SELECT @drop += N'ALTER TABLE dbo.trangthai DROP CONSTRAINT ' + QUOTENAME(cc.name) + N';'
FROM sys.check_constraints cc
WHERE cc.parent_object_id = OBJECT_ID(N'dbo.trangthai')
  AND cc.definition LIKE N'%tinhtrang%'
  AND cc.name <> N'CK_trangthai_tinhtrang_0_5';
IF LEN(@drop) > 0 EXEC sp_executesql @drop;

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.trangthai') AND name = N'CK_trangthai_tinhtrang_0_5')
    ALTER TABLE dbo.trangthai ADD CONSTRAINT CK_trangthai_tinhtrang_0_5 CHECK (tinhtrang IN (0,1,2,3,4,5));
GO

-- 2) Đơn cũ đang "Đang giao" nhưng CHƯA có shipper nào lấy hàng (chỉ mới được duyệt, chờ phân công)
--    => chuyển về "Đã xác nhận" (5) để người bán bấm "Đã đưa cho vận chuyển" ở bước tiếp theo.
--    Đơn shipper cũ đã thật sự lấy hàng (emailvanchuyen là email shipper, hoặc phân công IN_PROGRESS) giữ nguyên "Đang giao".
UPDATE dbo.trangthai SET tinhtrang = 5
WHERE tinhtrang = 1 AND emailvanchuyen IS NULL;
GO

-- Đơn đã được phân công cho shipper (luồng shipper mới) nhưng shipper chưa bắt đầu giao (ASSIGNED / ACCEPTED / không còn phân công)
IF OBJECT_ID(N'dbo.PhanCongGiaoHang', N'U') IS NOT NULL
BEGIN
    EXEC(N'
        UPDATE t SET t.tinhtrang = 5
        FROM dbo.trangthai t
        WHERE t.tinhtrang = 1 AND t.emailvanchuyen = N''__NDA_SHIPPER_V2__''
          AND NOT EXISTS (SELECT 1 FROM dbo.PhanCongGiaoHang p
                          WHERE p.MaDonHang = t.madonhang AND p.ThoiGianKetThuc IS NULL AND p.TrangThai = N''IN_PROGRESS'')');
END
GO

-- Xóa dấu hiệu "đơn thuộc shipper v2" còn sót lại ở dòng đơn
UPDATE dbo.trangthai SET emailvanchuyen = NULL WHERE emailvanchuyen = N'__NDA_SHIPPER_V2__';
GO

-- Kiểm tra nhanh: số dòng đơn theo từng trạng thái
SELECT tinhtrang, COUNT(*) AS so_dong FROM dbo.trangthai GROUP BY tinhtrang ORDER BY tinhtrang;
GO

/* ---------------------------------------------------------------------------
   TÙY CHỌN - chỉ chạy nếu chắc chắn không cần lại dữ liệu shipper (xóa vĩnh viễn, KHÔNG hoàn tác được).
   Bỏ dấu comment rồi chạy riêng đoạn này.

IF OBJECT_ID(N'dbo.CODDoiSoat',N'U') IS NOT NULL DROP TABLE dbo.CODDoiSoat;
IF OBJECT_ID(N'dbo.LichSuGiaoHang',N'U') IS NOT NULL DROP TABLE dbo.LichSuGiaoHang;
IF OBJECT_ID(N'dbo.PhanCongGiaoHang',N'U') IS NOT NULL DROP TABLE dbo.PhanCongGiaoHang;
IF OBJECT_ID(N'dbo.ShipperProfile',N'U') IS NOT NULL DROP TABLE dbo.ShipperProfile;
IF OBJECT_ID(N'dbo.luongvanchuyen',N'U') IS NOT NULL DROP TABLE dbo.luongvanchuyen;
IF OBJECT_ID(N'dbo.vanchuyen',N'U') IS NOT NULL DROP TABLE dbo.vanchuyen;
-- cột donhang.TrangThaiGiaoHang có DEFAULT constraint, phải gỡ constraint trước:
IF COL_LENGTH(N'dbo.donhang',N'TrangThaiGiaoHang') IS NOT NULL
BEGIN
    IF EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = N'DF_donhang_TrangThaiGiaoHang')
        ALTER TABLE dbo.donhang DROP CONSTRAINT DF_donhang_TrangThaiGiaoHang;
    ALTER TABLE dbo.donhang DROP COLUMN TrangThaiGiaoHang;
END
--------------------------------------------------------------------------- */
