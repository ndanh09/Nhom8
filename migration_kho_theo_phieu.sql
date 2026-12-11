-- =====================================================================================
-- KHO HÀNG LẤY TỪ PHIẾU NHẬP HÀNG (không còn lấy từ Quản lý sản phẩm)
--   1) Bỏ khóa ngoại khohang -> nguoiban: kho có hàng dù chưa đưa lên Quản lý sản phẩm.
--   2) Tạo dòng kho cho mọi dòng phiếu nhập (Hoàn tất) mà kho chưa có (phiếu cũ ghi vào phiếu nhưng chưa vào kho).
-- An toàn chạy nhiều lần. Chạy trên database "datn".
-- =====================================================================================

-- 1) Bỏ FK khohang.masanpham -> nguoiban (tên có thể khác nhau, nên tìm theo bảng tham chiếu)
DECLARE @fk NVARCHAR(256), @sql NVARCHAR(MAX);
DECLARE c CURSOR FOR
    SELECT fk.name
    FROM sys.foreign_keys fk
    WHERE fk.parent_object_id = OBJECT_ID('dbo.khohang')
      AND fk.referenced_object_id = OBJECT_ID('dbo.nguoiban');
OPEN c;
FETCH NEXT FROM c INTO @fk;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'ALTER TABLE dbo.khohang DROP CONSTRAINT ' + QUOTENAME(@fk);
    EXEC sp_executesql @sql;
    FETCH NEXT FROM c INTO @fk;
END
CLOSE c;
DEALLOCATE c;
GO

-- 2) Dòng kho cho các dòng phiếu nhập chưa có trong kho: SL nhập = SL tồn = tổng phiếu Hoàn tất của dòng đó.
IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL AND OBJECT_ID('dbo.phieunhap_chitiet', 'U') IS NOT NULL
BEGIN
    INSERT INTO dbo.khohang (masanpham, soluongnhap, soluongton, vitri, nhacungcap)
    SELECT c.masanpham,
           SUM(c.soluong),
           SUM(c.soluong),
           '',
           MAX(p.nhacungcap)
    FROM dbo.phieunhap_chitiet c
    JOIN dbo.phieunhap p ON p.maphieunhap = c.maphieunhap
    WHERE p.trangthai = N'Hoàn tất'
      AND NOT EXISTS (SELECT 1 FROM dbo.khohang k WHERE k.masanpham = c.masanpham)
    GROUP BY c.masanpham;
END
GO

-- Kiểm tra: dòng kho và số đang bán ở Quản lý sản phẩm (SL đang bán không được lớn hơn tồn kho)
SELECT k.masanpham, k.soluongnhap, k.soluongton, nb.soluongsanpham AS dang_ban,
       k.soluongton - ISNULL(nb.soluongsanpham, 0) AS chua_dua_len_ban
FROM dbo.khohang k
LEFT JOIN dbo.nguoiban nb ON nb.masanpham = k.masanpham
ORDER BY k.masanpham;
GO
