-- =========================================================================
-- MIGRATION: THÊM MODULE QUẢN LÝ PHỤ KIỆN
-- Chạy file này trên database "datn" ĐANG CÓ DỮ LIỆU.
-- File này CHỈ THÊM (bảng phukien_thongtin + 6 phụ kiện mẫu), không xóa gì.
-- LƯU Ý: KHÔNG chạy datn.sql để thêm phụ kiện, vì datn.sql xóa toàn bộ bảng
-- rồi tạo lại (mất hết dữ liệu hiện có).
-- =========================================================================
USE datn
GO

-- =========================================================================
-- PHẦN 12: QUẢN LÝ PHỤ KIỆN
--   Phụ kiện dùng CHUNG các bảng nguoiban / nguoidung / khohang với áo đấu:
--     danhmuc = N'Phụ kiện', kichco = 'FREE' (không có size), magoc = masanpham.
--   Nhờ vậy giỏ hàng, đặt hàng, trừ/hoàn kho, vận chuyển, doanh thu, đánh giá
--   chạy luôn cho phụ kiện mà không phải viết lại.
--   Bảng phukien_thongtin chỉ lưu thông tin RIÊNG của phụ kiện
--   (loại, thương hiệu, mô tả), nối 1-1 với nguoiban theo masanpham.
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('phukien_thongtin', 'U') IS NULL
BEGIN
    CREATE TABLE phukien_thongtin (
        masanpham  VARCHAR(50)    NOT NULL PRIMARY KEY,   -- = nguoiban.masanpham
        loai       NVARCHAR(100)  NULL,                   -- Găng tay thủ môn, Bóng, Tất - Vớ...
        thuonghieu NVARCHAR(100)  NULL,
        mota       NVARCHAR(1000) NULL,
        CONSTRAINT FK_phukien_thongtin_nguoiban FOREIGN KEY (masanpham)
            REFERENCES nguoiban(masanpham) ON DELETE CASCADE
    );
    CREATE INDEX IX_phukien_thongtin_loai ON phukien_thongtin(loai);
END
GO

-- DỮ LIỆU MẪU (6 phụ kiện để xem thử trang bán và trang quản lý).
-- Không cần thì xóa bằng:  DELETE FROM nguoiban WHERE masanpham LIKE 'PK0%';
-- (khohang và phukien_thongtin tự xóa theo, nguoidung xóa qua trigger).
-- Ảnh dùng default.png; đổi ảnh thật ở trang "Quản lý phụ kiện" > Sửa.
DECLARE @homnay DATE = CAST(GETDATE() AS DATE);
DECLARE @mau TABLE (
    ma    VARCHAR(50),
    ten   NVARCHAR(100),
    loai  NVARCHAR(100),
    hang  NVARCHAR(100),
    gia   INT,
    sl    INT,
    mota  NVARCHAR(1000),
    vitri NVARCHAR(100)
);
INSERT INTO @mau (ma, ten, loai, hang, gia, sl, mota, vitri) VALUES
('PK001', N'Găng tay thủ môn Pro Grip', N'Găng tay thủ môn', N'LODI Sport', 450000, 20,
 N'Găng tay thủ môn lòng găng latex bám tốt, có thanh nẹp ngón bảo vệ cổ tay.', N'Kệ PK-A1'),
('PK002', N'Bóng đá thi đấu size 5', N'Bóng', N'LODI Sport', 320000, 35,
 N'Bóng đá size 5 khâu máy, bề mặt PU chống thấm, dùng cho sân cỏ nhân tạo và sân cỏ tự nhiên.', N'Kệ PK-A2'),
('PK003', N'Tất bóng đá cao cổ', N'Tất - Vớ', N'LODI Sport', 90000, 80,
 N'Tất cao cổ co giãn, đế dày chống trượt, thấm hút mồ hôi tốt.', N'Kệ PK-B1'),
('PK004', N'Balo thể thao LODI', N'Balo - Túi', N'LODI', 380000, 15,
 N'Balo 2 ngăn có ngăn riêng đựng giày, chất liệu chống nước nhẹ.', N'Kệ PK-B2'),
('PK005', N'Băng đội trưởng', N'Băng đội trưởng', N'LODI', 60000, 4,
 N'Băng đội trưởng thun co giãn, dán gai cố định chắc chắn.', N'Kệ PK-C1'),
('PK006', N'Mũ lưỡi trai LODI Authentic', N'Mũ - Nón', N'LODI', 150000, 0,
 N'Mũ lưỡi trai thêu logo LODI, khóa điều chỉnh phía sau.', N'Kệ PK-C2');

INSERT INTO nguoiban (masanpham, magoc, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai, danhmuc)
SELECT m.ma, m.ma, m.ten, 'default.png', m.sl, 'FREE', m.gia, @homnay,
       CASE WHEN m.sl > 0 THEN '1' ELSE '2' END, N'Phụ kiện'
FROM @mau m
WHERE NOT EXISTS (SELECT 1 FROM nguoiban n WHERE n.masanpham = m.ma);

INSERT INTO phukien_thongtin (masanpham, loai, thuonghieu, mota)
SELECT m.ma, m.loai, m.hang, m.mota
FROM @mau m
WHERE EXISTS (SELECT 1 FROM nguoiban n WHERE n.masanpham = m.ma)
  AND NOT EXISTS (SELECT 1 FROM phukien_thongtin p WHERE p.masanpham = m.ma);

INSERT INTO khohang (masanpham, soluongnhap, soluongton, vitri, nhacungcap)
SELECT m.ma, m.sl, m.sl, m.vitri, N'Nhập mẫu'
FROM @mau m
WHERE EXISTS (SELECT 1 FROM nguoiban n WHERE n.masanpham = m.ma)
  AND NOT EXISTS (SELECT 1 FROM khohang k WHERE k.masanpham = m.ma);
GO

-- Kiểm tra nhanh
SELECT nb.masanpham, nb.tensanpham, pk.loai, pk.thuonghieu, nb.giasanpham, nb.soluongsanpham, nb.trangthai
FROM nguoiban nb
LEFT JOIN phukien_thongtin pk ON pk.masanpham = nb.masanpham
WHERE nb.danhmuc = N'Phụ kiện';
GO
