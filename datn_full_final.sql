-- =========================================================================
-- SCRIPT TẠO LẠI TOÀN BỘ DATABASE "datn"  (SQL Server 2016 trở lên)
-- BẢN GỘP: datn_final.sql  +  datn__3_.sql  +  (file thứ 2: hồ sơ khách hàng / đối chiếu số liệu)
-- BẢN ĐÃ BỎ CHỨC NĂNG SHIPPER (không còn bảng vanchuyen, luongvanchuyen, ShipperProfile,
--   PhanCongGiaoHang, LichSuGiaoHang, CODDoiSoat, cột trangthai.emailvanchuyen, donhang.TrangThaiGiaoHang).
--   Vẫn GIỮ donhang.phivanchuyen / phuongthucvanchuyen (phí + kiểu giao hàng, code Java còn ghi).
--
-- CẢNH BÁO: script này XÓA SẠCH mọi view / function / bảng đang có trong
-- database "datn" rồi tạo lại từ đầu  =>  MẤT TOÀN BỘ DỮ LIỆU CŨ.
-- Nếu muốn giữ dữ liệu, hãy xóa khối "DROP ..." ngay bên dưới (từ
-- "DROP TRIGGER" đến hết "DROP TABLE") rồi mới chạy.
--
-- Chạy bằng SSMS / Azure Data Studio / sqlcmd (script có dùng lệnh GO). Chạy lại nhiều lần được.
-- File lưu UTF-8 có BOM để SSMS đọc đúng tiếng Việt (N'...').
--
-- NGUỒN GỘP:
--   * datn_final.sql : nền (thành viên, sản phẩm, giỏ hàng/đơn hàng, kho, mã giảm giá, lương,
--                      chat, banner, yêu thích, đánh giá, Flash Sale, in áo, phụ kiện, nhập hàng, khiếu nại,
--                      kiểm tra chất lượng, thanh toán online, OTP, ca làm).
--   * datn__3_.sql   : PHẦN 14 (tích điểm), PHẦN 15 (đổi trả + ngày nhận hàng + trigger), PHẦN 16 (thiết kế in).
--   * file thứ 2     : PHẦN 18 (hồ sơ khách hàng), PHẦN 19 (đối chiếu "Báo cáo tỷ lệ đơn hàng"),
--                      PHẦN 20 (đối chiếu "Tổng hợp đồng phục theo size").
--   (FILE GỐC LÀ FILE 1: khi 2 file khác nhau thì lấy theo file 1.)
--
-- CÁC LỖI ĐÃ XỬ LÝ KHI GỘP:
--   1. Chỉ giữ MỘT khối CREATE DATABASE (có kiểm tra DB_ID).
--   2. (đã bỏ cùng chức năng shipper) kiểu dữ liệu trangthai.emailvanchuyen.
--   3. SET QUOTED_IDENTIFIER ON / ANSI_NULLS ON ở đầu file: bắt buộc cho các filtered index
--      (doitra, danhgia, thanhtoan_online, OTPLogin); sqlcmd mặc định đang OFF nên sẽ lỗi 1934 nếu thiếu.
--   4. Bỏ các khối lặp: THANH TOÁN ONLINE (3 lần) và bảng khieunai (3 lần).
--   5. sp_ThanhToanGioHang: trừ kho theo SUM(soluong) từng sản phẩm.
--   6. Thêm trg_TrangThai_NgayNhan vào danh sách DROP TRIGGER ở đầu file.
--   7. PHẦN 17: donhang.phivanchuyen / phuongthucvanchuyen, doitra.hinhanh, thanhtoan_online.hinhthuc / tiledatcoc;
--      nới donhang.phuongthucthanhtoan lên NVARCHAR(200). Thiếu phivanchuyen / phuongthucvanchuyen
--      chính là nguyên nhân báo "Đặt hàng thất bại" khi thanh toán.
--   8. PHẦN 17 của file thứ 2 (hồ sơ khách hàng) đổi thành PHẦN 18; 2 phần đối chiếu đổi thành PHẦN 19 và 20.
--   9. donhang.phuongthucthanhtoan dùng NVARCHAR(200) theo file gốc.
--  10. Khối "KIỂM TRA CUỐI" dời xuống ngay sau PHẦN 18, có thêm dangky.avatar / dangky.updated_at.
--  11. Chú thích trạng thái trangthai.tinhtrang: 2 = Đã nhận (khách xác nhận), 4 = Đã giao (chờ khách xác nhận).
--  12. Khối thietkeao_luu / lichsuthietke: thêm lại tiêu đề chú thích.
--  13. BỎ SHIPPER: xóa các bảng/cột giao hàng - shipper (xem dòng đầu file).
-- =========================================================================
IF DB_ID('datn') IS NULL
    CREATE DATABASE datn;
GO
USE datn;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

DROP TRIGGER IF EXISTS trg_DongBoThanhVien;
DROP TRIGGER IF EXISTS trg_Nguoiban_Insert_Nguoidung;
DROP TRIGGER IF EXISTS trg_Nguoiban_Update_Nguoidung;
DROP TRIGGER IF EXISTS trg_Nguoiban_Delete_Nguoidung;
DROP TRIGGER IF EXISTS trg_Nguoiban_Khohang;
DROP TRIGGER IF EXISTS trg_TrangThai_NgayNhan;
GO

/* ============================
   DROP PROCEDURE
============================ */
DROP PROCEDURE IF EXISTS sp_ThanhToanGioHang;
DROP PROCEDURE IF EXISTS sp_CapNhatTrangThaiDonHang;
GO

/* ============================
   DROP VIEW (nếu có)
============================ */
DECLARE @sql NVARCHAR(MAX)='';

SELECT @sql += 'DROP VIEW [' + SCHEMA_NAME(schema_id) + '].[' + name + '];' + CHAR(13)
FROM sys.views;

EXEC(@sql);
GO

/* ============================
   DROP FUNCTION
============================ */
DECLARE @sql NVARCHAR(MAX)='';

SELECT @sql +=
'DROP FUNCTION ['+SCHEMA_NAME(schema_id)+'].['+name+'];'+CHAR(13)
FROM sys.objects
WHERE type IN ('FN','IF','TF');

EXEC(@sql);
GO

/* ============================
   DROP FOREIGN KEY
============================ */
DECLARE @sql NVARCHAR(MAX)='';

SELECT @sql +=
'ALTER TABLE ['+OBJECT_SCHEMA_NAME(parent_object_id)+'].['+
OBJECT_NAME(parent_object_id)+'] DROP CONSTRAINT ['+name+'];'+CHAR(13)
FROM sys.foreign_keys;

EXEC(@sql);
GO

/* ============================
   DROP DEFAULT CONSTRAINT
============================ */
DECLARE @sql NVARCHAR(MAX)='';

SELECT @sql +=
'ALTER TABLE ['+OBJECT_SCHEMA_NAME(parent_object_id)+'].['+
OBJECT_NAME(parent_object_id)+'] DROP CONSTRAINT ['+name+'];'+CHAR(13)
FROM sys.default_constraints;

EXEC(@sql);
GO

/* ============================
   DROP CHECK CONSTRAINT
============================ */
DECLARE @sql NVARCHAR(MAX)='';

SELECT @sql +=
'ALTER TABLE ['+OBJECT_SCHEMA_NAME(parent_object_id)+'].['+
OBJECT_NAME(parent_object_id)+'] DROP CONSTRAINT ['+name+'];'+CHAR(13)
FROM sys.check_constraints;

EXEC(@sql);
GO

/* ============================
   DROP TABLE
============================ */
DECLARE @sql NVARCHAR(MAX)='';

SELECT @sql +=
'DROP TABLE ['+SCHEMA_NAME(schema_id)+'].['+name+'];'+CHAR(13)
FROM sys.tables;

EXEC(@sql);
GO

-- =========================================================================
-- PHẦN 1: QUẢN LÝ THÀNH VIÊN VÀ TÀI KHOẢN
-- =========================================================================
CREATE TABLE dangky (
    email NVARCHAR(100) PRIMARY KEY,
    hoten NVARCHAR(100) NOT NULL,
    matkhau NVARCHAR(100) NOT NULL,
    sodienthoai VARCHAR(100) NOT NULL
);
GO

CREATE TABLE quantrivien (
    hoten NVARCHAR(100),
    email NVARCHAR(100) PRIMARY KEY,
    sodienthoai VARCHAR(100),
    ngaydangky VARCHAR(100),
    matkhau NVARCHAR(100) NOT NULL 
);
GO

-- ĐÃ BỎ trigger trg_DongBoThanhVien: trước đây trigger này tự động copy
-- MỌI tài khoản đăng ký ở bảng "dangky" (khách hàng) sang bảng
-- "quantrivien" (admin). Bảng quantrivien giờ chỉ được thêm
-- thủ công (qua trang "Quản trị viên" -> Thêm tài khoản) hoặc bằng
-- INSERT trực tiếp như bên dưới.

INSERT INTO quantrivien (hoten, email, sodienthoai, ngaydangky, matkhau) VALUES 
(N'Lương Đức Anh', 'anhldth08719@gmail.com', '035238899', '2026-05-12', N'admin123'),
(N'Bùi Duy Khánh', 'khanhbdth08636@gmail.com', '0987664321', '2026-06-30', N'admin123');
GO

-- =========================================================================
-- PHẦN 2: QUẢN LÝ SẢN PHẨM (ĐÃ THÊM CỘT HINHANH)
-- =========================================================================
CREATE TABLE nguoiban (
    masanpham VARCHAR(50) PRIMARY KEY,
    tensanpham NVARCHAR(100),
    hinhanh NVARCHAR(255), -- Lưu tên file ảnh (Ví dụ: real_madrid.png)
    soluongsanpham INT,
    kichco VARCHAR(10),
    giasanpham INT,
    ngayban DATE,
    trangthai NVARCHAR(50) DEFAULT N'Còn hàng' 
);
GO

CREATE TABLE nguoidung (
    masanpham VARCHAR(50) PRIMARY KEY,       
    ngayban DATE, 
    tensanpham NVARCHAR(100),
    hinhanh NVARCHAR(255), -- Đồng bộ cột lưu tên file ảnh
    soluongsanpham INT,
    kichco VARCHAR(10),
    giasanpham INT,
    trangthai NVARCHAR(50)
);
GO

-- TRIGGER ĐỒNG BỘ DỮ LIỆU KÈM HÌNH ẢNH
CREATE TRIGGER trg_Nguoiban_Insert_Nguoidung
ON nguoiban
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO nguoidung (masanpham, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai)
    SELECT masanpham, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai
    FROM inserted;
END;
GO

CREATE TRIGGER trg_Nguoiban_Update_Nguoidung
ON nguoiban
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE nd
    SET 
        nd.tensanpham = i.tensanpham,
        nd.hinhanh = i.hinhanh,
        nd.soluongsanpham = i.soluongsanpham,
        nd.kichco = i.kichco,
        nd.giasanpham = i.giasanpham,
        nd.ngayban = i.ngayban,
        nd.trangthai = i.trangthai
    FROM nguoidung nd
    JOIN inserted i ON nd.masanpham = i.masanpham;
END;
GO

CREATE TRIGGER trg_Nguoiban_Delete_Nguoidung
ON nguoiban
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE nd
    FROM nguoidung nd
    JOIN deleted d ON nd.masanpham = d.masanpham;
END;
GO


-- =========================================================================
-- PHẦN 3: GIỎ HÀNG VÀ TRẠNG THÁI ĐƠN HÀNG
-- =========================================================================
CREATE TABLE giohang (
    magiohang INT IDENTITY(1,1) PRIMARY KEY,
    makhachhang VARCHAR(100) NOT NULL,
    masanpham VARCHAR(50) NOT NULL,
    soluong INT NOT NULL DEFAULT 1,
    kichco VARCHAR(10),
    giaban INT NOT NULL,
    ngaythem DATETIME DEFAULT GETDATE(),

    CONSTRAINT FK_giohang_nguoidung
        FOREIGN KEY (masanpham)
        REFERENCES nguoidung(masanpham)
        ON DELETE CASCADE
);
GO

CREATE INDEX IX_GioHang_MaKhachHang
ON giohang(makhachhang);
GO

CREATE INDEX IX_GioHang_MaSanPham
ON giohang(masanpham);
GO

ALTER TABLE giohang
ADD CONSTRAINT CK_GioHang_SoLuong
CHECK(soluong>0);
GO

CREATE TABLE trangthai (
    matrangthai INT IDENTITY(1,1) PRIMARY KEY,
    magiohang INT,
    makhachhang VARCHAR(100) NOT NULL,
    masanpham VARCHAR(50) NOT NULL,
    soluong INT NOT NULL,
    kichco VARCHAR(10),
    giaban INT NOT NULL,
    ngaymua DATETIME DEFAULT GETDATE(),
    tinhtrang INT DEFAULT 0,

    CONSTRAINT FK_trangthai_nguoidung
        FOREIGN KEY (masanpham)
        REFERENCES nguoidung(masanpham)
        ON DELETE CASCADE
);
GO

CREATE INDEX IX_TrangThai_MaKhachHang
ON trangthai(makhachhang);
GO

CREATE INDEX IX_TrangThai_MaSanPham
ON trangthai(masanpham);
GO

ALTER TABLE trangthai
ADD CONSTRAINT CK_TrangThai_SoLuong
CHECK(soluong>0);
GO

ALTER TABLE trangthai
ADD CONSTRAINT CK_TrangThai_Gia
CHECK(giaban>=0);
GO

-- =========================================================================
-- PHẦN 4: STORED PROCEDURES XỬ LÝ NGHIỆP VỤ
-- =========================================================================
CREATE PROCEDURE sp_ThanhToanGioHang
    @MaKH VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRANSACTION;

    BEGIN TRY

        -- FIX: gộp SUM theo từng sản phẩm (cùng 1 sản phẩm có thể có nhiều dòng giỏ, vd in tên/số khác nhau).
        UPDATE nd
        SET nd.soluongsanpham = nd.soluongsanpham - g.tong
        FROM nguoidung nd
        INNER JOIN (
            SELECT masanpham, SUM(soluong) AS tong
            FROM giohang
            WHERE makhachhang = @MaKH
            GROUP BY masanpham
        ) g ON nd.masanpham = g.masanpham;

        INSERT INTO trangthai
        (
            magiohang,
            makhachhang,
            masanpham,
            soluong,
            kichco,
            giaban
        )
        SELECT
            magiohang,
            makhachhang,
            masanpham,
            soluong,
            kichco,
            giaban
        FROM giohang
        WHERE makhachhang=@MaKH;

        DELETE
        FROM giohang
        WHERE makhachhang=@MaKH;

        COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;

    END CATCH

END;
GO

CREATE PROCEDURE sp_CapNhatTrangThaiDonHang
    @MaTrangThai INT,
    @TinhTrangMoi INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE trangthai
    SET tinhtrang = @TinhTrangMoi
    WHERE matrangthai = @MaTrangThai;
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('nguoiban') AND name = 'magoc'
)
BEGIN
    ALTER TABLE nguoiban ADD magoc VARCHAR(50);
END
GO

-- Tự backfill mã gốc cho dữ liệu cũ (tách theo hậu tố -KICHCO)
UPDATE nguoiban
SET magoc = CASE
    WHEN masanpham LIKE '%-' + kichco
    THEN LEFT(masanpham, LEN(masanpham) - LEN(kichco) - 1)
    ELSE masanpham
END;
GO

-- =========================================================================
-- PHẦN 5: HIỂN THỊ TRUY VẤN KIỂM TRA HỆ THỐNG
-- =========================================================================
SELECT * FROM nguoiban;
SELECT * FROM nguoidung;
SELECT * FROM giohang;
SELECT * FROM trangthai;
SELECT * FROM dangky;
SELECT * FROM quantrivien;
GO

CREATE TABLE donhang (
    madonhang INT IDENTITY(1,1) PRIMARY KEY,
    makhachhang VARCHAR(100) NOT NULL,
    hoten NVARCHAR(100) NOT NULL,
    sodienthoai VARCHAR(20) NOT NULL,
    diachi NVARCHAR(255) NOT NULL,
    email VARCHAR(100),
    ghichu NVARCHAR(255),
    phuongthucthanhtoan NVARCHAR(200),  -- (sửa: 50 -> 200 để chứa "Chuyển khoản <ngân hàng> (đặt cọc 30%)")
    ngaydat DATETIME DEFAULT GETDATE()
);
GO

ALTER TABLE trangthai
ADD madonhang INT;
GO

ALTER TABLE trangthai
ADD CONSTRAINT FK_trangthai_donhang
FOREIGN KEY(madonhang)
REFERENCES donhang(madonhang);
GO

ALTER TABLE donhang
ADD tongtien INT;
GO

ALTER TABLE donhang
ADD masanpham VARCHAR(50);
GO

SELECT * FROM donhang;
GO

ALTER TABLE donhang
ADD CONSTRAINT DF_donhang_phuongthucthanhtoan 
DEFAULT N'Thanh toán khi giao' FOR phuongthucthanhtoan;
GO

-- =========================================================================
-- BỔ SUNG: QUẢN LÝ KHO HÀNG
-- =========================================================================

CREATE TABLE khohang (
    makho INT IDENTITY(1,1) PRIMARY KEY,
    masanpham VARCHAR(50) NOT NULL,
    soluongnhap INT DEFAULT 0,
    soluongton INT DEFAULT 0,
    vitri NVARCHAR(100), -- Ví dụ: "Kệ A1", "Kho tầng 2"
    ngaynhapkho DATETIME DEFAULT GETDATE(),
    nhacungcap NVARCHAR(100)
    -- Kho hàng LẤY TỪ PHIẾU NHẬP nên KHÔNG có khóa ngoại tới nguoiban: hàng có trong kho dù chưa đưa lên Quản lý sản phẩm.
);
GO

-- FIX: KHÔNG tạo trigger trg_Nguoiban_Khohang. Code Java (nguoibanservlet ->
-- quanlykhohangdao.themHoacCongDon) đã tự tạo/cộng dồn dòng khohang; nếu DB cũng có trigger
-- thì soluongton bị cộng 2 lần. Code Java là nơi DUY NHẤT ghi vào khohang.

SELECT * FROM khohang;
GO

-- phiếu giảm giá 
CREATE TABLE phieugiamgia (
    magiamgia VARCHAR(30) PRIMARY KEY,
    tenphieu NVARCHAR(100),
    loaigiam INT NOT NULL,      -- 0 = giảm theo tiền, 1 = giảm theo %
    giatrigiam INT NOT NULL,    -- Ví dụ: 50000 hoặc 10 (%)
    giamtoida INT NULL,         -- Nếu giảm %, giới hạn tối đa
    dieukien INT DEFAULT 0,     -- Đơn tối thiểu
    soluong INT DEFAULT 0,      -- Số lượt sử dụng
    ngaybatdau DATE,
    ngayketthuc DATE,
    trangthai BIT DEFAULT 1
);
GO

ALTER TABLE donhang
ADD magiamgia VARCHAR(30);
GO

ALTER TABLE donhang
ADD CONSTRAINT FK_donhang_magiamgia
FOREIGN KEY(magiamgia)
REFERENCES phieugiamgia(magiamgia);
GO

ALTER TABLE donhang
ADD sotiengiam INT DEFAULT 0;
GO

ALTER TABLE donhang
ADD tongtiensaugiam INT DEFAULT 0;
GO

SELECT * FROM phieugiamgia;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dangky') AND name = 'diachi'
)
BEGIN
    ALTER TABLE dangky ADD diachi NVARCHAR(255) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('nguoiban') AND name = 'danhmuc'
)
BEGIN
    ALTER TABLE nguoiban ADD danhmuc NVARCHAR(100) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('nguoidung') AND name = 'danhmuc'
)
BEGIN
    ALTER TABLE nguoidung ADD danhmuc NVARCHAR(100) NULL;
END
GO

-- Cập nhật lại trigger đồng bộ khi THÊM sản phẩm (nguoiban -> nguoidung)
DROP TRIGGER IF EXISTS trg_Nguoiban_Insert_Nguoidung;
GO
CREATE TRIGGER trg_Nguoiban_Insert_Nguoidung
ON nguoiban
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO nguoidung (masanpham, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai, danhmuc)
    SELECT masanpham, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai, danhmuc
    FROM inserted;
END;
GO

-- Cập nhật lại trigger đồng bộ khi SỬA sản phẩm (nguoiban -> nguoidung)
DROP TRIGGER IF EXISTS trg_Nguoiban_Update_Nguoidung;
GO
CREATE TRIGGER trg_Nguoiban_Update_Nguoidung
ON nguoiban
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE nd
    SET 
        nd.tensanpham = i.tensanpham,
        nd.hinhanh = i.hinhanh,
        nd.soluongsanpham = i.soluongsanpham,
        nd.kichco = i.kichco,
        nd.giasanpham = i.giasanpham,
        nd.ngayban = i.ngayban,
        nd.trangthai = i.trangthai,
        nd.danhmuc = i.danhmuc
    FROM nguoidung nd
    JOIN inserted i ON nd.masanpham = i.masanpham;
END;
GO

-- (Trigger DELETE giữ nguyên)

-- Gán danh mục mặc định cho các sản phẩm cũ (sửa lại cho đúng từng sản phẩm sau).
UPDATE nguoiban SET danhmuc = N'Áo CLB' WHERE danhmuc IS NULL;
UPDATE nguoidung SET danhmuc = N'Áo CLB' WHERE danhmuc IS NULL;
GO

-- =========================================================================
-- PHẦN 6: FIX LỖI TỒN KHO BỊ NHÂN ĐÔI (trg_Nguoiban_Khohang gây trùng)
-- =========================================================================
DROP TRIGGER IF EXISTS trg_Nguoiban_Khohang;
GO

-- Đưa soluongton về bằng soluongnhap cho các dòng đang bị nhân đôi (soluongton = 2 * soluongnhap).
UPDATE khohang
SET soluongton = soluongnhap
WHERE soluongton = 2 * soluongnhap
  AND soluongnhap > 0;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_nguoiban_magoc' AND object_id = OBJECT_ID('nguoiban')
)
BEGIN
    CREATE INDEX IX_nguoiban_magoc ON nguoiban(magoc);
END
GO

-- (ĐÃ BỎ khối tài khoản người vận chuyển: bảng vanchuyen, cột trangthai.emailvanchuyen,
--  FK_trangthai_vanchuyen, 31 tài khoản mẫu và bảng luongvanchuyen.)

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('donhang') AND name = 'tinhthanh'
)
BEGIN
    ALTER TABLE donhang ADD tinhthanh NVARCHAR(100) NULL;
END
GO

SELECT madonhang, hoten, diachi, tinhthanh FROM donhang;
GO

UPDATE nguoiban  SET danhmuc = N'Áo ĐTQG' WHERE danhmuc = N'Áo đội tuyển quốc gia';
UPDATE nguoidung SET danhmuc = N'Áo ĐTQG' WHERE danhmuc = N'Áo đội tuyển quốc gia';
UPDATE nguoiban  SET danhmuc = N'Áo Retro ĐTQG & CLB' WHERE danhmuc = N'Áo Retro đội tuyển quốc gia';
UPDATE nguoidung SET danhmuc = N'Áo Retro ĐTQG & CLB' WHERE danhmuc = N'Áo Retro đội tuyển quốc gia';
GO

ALTER TABLE donhang
ALTER COLUMN masanpham NVARCHAR(MAX);
GO

-- =========================================================================
-- PHẦN 7: KHÓA / MỞ KHÓA TÀI KHOẢN (thay cho xóa hẳn dữ liệu)
--   Quản lý khách hàng (donhang) - Quản trị viên (quantrivien, dangky)
--   An toàn để chạy nhiều lần (có kiểm tra cột đã tồn tại chưa).
--   Bảng "phieugiamgia" đã có sẵn cột trangthai nên KHÔNG cần migration gì thêm.
-- =========================================================================
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('donhang') AND name = 'trangthai'
)
BEGIN
    ALTER TABLE donhang ADD trangthai NVARCHAR(20) NOT NULL DEFAULT N'Đang hoạt động';
END

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('quantrivien') AND name = 'trangthai'
)
BEGIN
    ALTER TABLE quantrivien ADD trangthai NVARCHAR(20) NOT NULL DEFAULT N'Đang hoạt động';
END

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dangky') AND name = 'trangthai'
)
BEGIN
    ALTER TABLE dangky ADD trangthai NVARCHAR(20) NOT NULL DEFAULT N'Đang hoạt động';
END
GO

-- FIX: INSERT INTO dangky phải nằm SAU lệnh GO của ALTER TABLE ở trên (nếu chung batch sẽ lỗi 213).
INSERT INTO dangky (email, hoten, matkhau, sodienthoai, diachi, trangthai) VALUES
('khanh123@gmail.com', N'Bùi Duy Khánh', N'123', '123456789', N'HÀ NỘI', N'Đang hoạt động'),
('danh123@gmail.com',  N'Lương Đức Anh', N'123', '123456789', N'HÀ NỘI', N'Đang hoạt động');
GO

IF OBJECT_ID('chat_hoithoai', 'U') IS NULL
BEGIN
    CREATE TABLE chat_hoithoai (
        id            INT IDENTITY(1,1) PRIMARY KEY,
        khoa          NVARCHAR(150) NOT NULL UNIQUE,   -- email khách (viết thường) hoặc 'khach:<mã phiên>' nếu chưa đăng nhập
        email         NVARCHAR(100) NULL,
        tenkhach      NVARCHAR(100) NOT NULL,
        bot_bat       BIT NOT NULL DEFAULT 1,          -- 1 = chatbot tự trả lời, 0 = chỉ admin trả lời
        chua_doc      INT NOT NULL DEFAULT 0,          -- số tin của khách mà admin chưa xem
        tin_cuoi      NVARCHAR(200) NULL,              -- tóm tắt tin nhắn cuối (hiện ở danh sách)
        thoigian_cuoi DATETIME NOT NULL DEFAULT GETDATE(),
        ngaytao       DATETIME NOT NULL DEFAULT GETDATE(),
        khach_tu_id   BIGINT NOT NULL DEFAULT 0        -- khách bấm "Cuộc trò chuyện mới": chỉ hiện tin có id lớn hơn mốc này (admin vẫn thấy hết)
    );
END
GO

-- Các tin nhắn của từng cuộc trò chuyện
IF OBJECT_ID('chat_tinnhan', 'U') IS NULL
BEGIN
    CREATE TABLE chat_tinnhan (
        id          BIGINT IDENTITY(1,1) PRIMARY KEY,
        hoithoai_id INT NOT NULL,
        nguoigui    VARCHAR(10) NOT NULL,              -- 'khach' | 'bot' | 'admin'
        noidung     NVARCHAR(MAX) NOT NULL,            -- HTML đã được escape an toàn
        thoigian    DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT FK_chat_tinnhan_hoithoai FOREIGN KEY (hoithoai_id)
            REFERENCES chat_hoithoai(id) ON DELETE CASCADE,
        CONSTRAINT CK_chat_tinnhan_nguoigui CHECK (nguoigui IN ('khach', 'bot', 'admin'))
    );
    CREATE INDEX IX_chat_tinnhan_hoithoai ON chat_tinnhan(hoithoai_id, id);
END
GO

SELECT 'chat_hoithoai' AS bang, COUNT(*) AS sodong FROM chat_hoithoai
UNION ALL
SELECT 'chat_tinnhan', COUNT(*) FROM chat_tinnhan;
GO

/* ============================
   BANNER TRANG CHỦ / TRANG SẢN PHẨM (Quản lý banner - admin)
============================ */
IF OBJECT_ID('banner', 'U') IS NULL
BEGIN
    CREATE TABLE banner (
        id        INT IDENTITY(1,1) PRIMARY KEY,
        vitri     VARCHAR(20)   NOT NULL,              -- 'TRANGCHU' | 'SANPHAM'
        nhan      NVARCHAR(100) NULL,                  -- dòng nhỏ phía trên tiêu đề (VD: PREMIER LEAGUE · 2026-27)
        tieude    NVARCHAR(150) NULL,
        mota      NVARCHAR(300) NULL,
        hinhanh   NVARCHAR(200) NOT NULL,              -- tên file ảnh (ImageStorage / web/image)
        lienket   NVARCHAR(300) NULL,                  -- đường dẫn nội bộ (nguoidungservlet) hoặc http(s)://...
        nuttext   NVARCHAR(50)  NULL,                  -- chữ trên nút (VD: XEM NGAY)
        thutu     INT NOT NULL DEFAULT 0,              -- nhỏ hiện trước
        hienthi   BIT NOT NULL DEFAULT 1,              -- 1 = hiện, 0 = ẩn
        ngaytao   DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_banner_vitri CHECK (vitri IN ('TRANGCHU', 'SANPHAM'))
    );
    CREATE INDEX IX_banner_vitri ON banner(vitri, hienthi, thutu);

    -- Dữ liệu mẫu = 5 banner đang dùng ở trang chủ
    INSERT INTO banner (vitri, nhan, tieude, mota, hinhanh, lienket, nuttext, thutu) VALUES
    ('TRANGCHU', N'LA LIGA · 2026-27', N'Real Madrid · Barcelona', N'Real Madrid sân nhà, sân khách cùng FC Barcelona - 4 mẫu áo đấu của bóng đá Tây Ban Nha.', 'banner-laliga.jpg', 'nguoidungservlet', N'XEM LA LIGA', 1),
    ('TRANGCHU', N'PREMIER LEAGUE · 2026-27', N'Man United · Man City', N'Quỷ đỏ Manchester United cùng Manchester City và Arsenal - 6 mẫu áo đấu Ngoại hạng Anh.', 'banner-premier.jpg', 'nguoidungservlet', N'XEM PREMIER LEAGUE', 2),
    ('TRANGCHU', N'SERIE A · 2026-27', N'AC Milan · Inter · Juventus', N'Những ông lớn của bóng đá Ý - 6 mẫu áo đấu Serie A mùa giải mới.', 'banner-seriea.jpg', 'nguoidungservlet', N'XEM SERIE A', 3),
    ('TRANGCHU', N'BUNDESLIGA · 2026-27', N'Bayern · Dortmund', N'Bayern Munich và Borussia Dortmund - 4 mẫu áo đấu Bundesliga mùa giải mới.', 'banner-bundes.jpg', 'nguoidungservlet', N'XEM BUNDESLIGA', 4),
    ('TRANGCHU', N'LIGUE 1 · 2026-27', N'Paris Saint-Germain', N'Sân nhà và sân khách của PSG - 2 mẫu áo đấu Ligue 1 mùa giải mới.', 'banner-ligue1.jpg', 'nguoidungservlet', N'XEM LIGUE 1', 5);
END
GO


IF OBJECT_ID('nhanvienbanhang', 'U') IS NULL
BEGIN
    CREATE TABLE nhanvienbanhang (
        email       NVARCHAR(100) PRIMARY KEY,
        hoten       NVARCHAR(100) NOT NULL,
        matkhau     NVARCHAR(100) NOT NULL,
        sodienthoai VARCHAR(20)   NOT NULL,
        ngaydangky  VARCHAR(20),
        trangthai   NVARCHAR(50)  NOT NULL DEFAULT N'Đang hoạt động',
        anhcccd     VARCHAR(255)  NULL   -- tên file ảnh CCCD (lưu qua ImageStorage)
    );
END
GO

SELECT * FROM nhanvienbanhang;
GO


-- =========================================================================
-- BỔ SUNG: QUẢN LÝ DANH SÁCH TOP SẢN PHẨM (ÁO) YÊU THÍCH (phần của LuongDucAnh)
--  * Khách hàng : bấm tim, trang "Yêu thích", mục Top ở trang chủ
--  * Quản lý (luồng sản phẩm)  : /quanlytopyeuthich
--  * Quản trị viên (tài khoản) : /quanlyyeuthichtaikhoan
-- =========================================================================
-- 1) Mỗi dòng = 1 tài khoản khách hàng yêu thích 1 sản phẩm (tính theo MÃ GỐC, gộp mọi size).
IF OBJECT_ID('yeuthich', 'U') IS NULL
BEGIN
    CREATE TABLE yeuthich (
        makhachhang VARCHAR(100) NOT NULL,           -- email khách hàng (giống giohang.makhachhang)
        magoc       VARCHAR(50)  NOT NULL,           -- nguoiban.magoc (không phụ thuộc size / tên)
        ngaythem    DATETIME     NOT NULL DEFAULT GETDATE(),
        CONSTRAINT PK_yeuthich PRIMARY KEY (makhachhang, magoc)
    );
    CREATE INDEX IX_yeuthich_magoc ON yeuthich(magoc);
END
GO

-- 2) Cấu hình của quản lý cho danh sách Top (chỉ có dòng khi quản lý đã ghim hoặc ẩn sản phẩm).
IF OBJECT_ID('top_yeuthich', 'U') IS NULL
BEGIN
    CREATE TABLE top_yeuthich (
        magoc       VARCHAR(50) NOT NULL PRIMARY KEY,
        ghim        BIT NOT NULL DEFAULT 0,          -- 1 = quản lý ghim lên đầu danh sách Top
        thutu       INT NOT NULL DEFAULT 0,          -- thứ tự giữa các sản phẩm đã ghim (nhỏ đứng trước)
        an          BIT NOT NULL DEFAULT 0,          -- 1 = ẩn khỏi Top ở trang chủ
        ngaycapnhat DATETIME NOT NULL DEFAULT GETDATE()
    );
END
GO

-- 3) Cấu hình chung của mục Top (khóa TOP_HIEN_THI = số áo hiển thị ở trang chủ; không có dòng = 8).
IF OBJECT_ID('cauhinh_yeuthich', 'U') IS NULL
BEGIN
    CREATE TABLE cauhinh_yeuthich (
        khoa   VARCHAR(50) NOT NULL PRIMARY KEY,
        giatri INT NOT NULL
    );
END
GO

SELECT * FROM yeuthich;
SELECT * FROM top_yeuthich;
SELECT * FROM cauhinh_yeuthich;
GO

-- =========================================================================
-- ĐÁNH GIÁ SẢN PHẨM (1-5 sao + nhận xét) CỦA KHÁCH ĐÃ NHẬN HÀNG  (phần của LuongDucAnh / NguyenDucAnh)
--  * Khách chỉ đánh giá được sản phẩm đã NHẬN HÀNG (trangthai.tinhtrang = 2): trang /danhgia
--  * 1 đánh giá = 1 ĐƠN HÀNG + 1 SẢN PHẨM (tính theo MÃ GỐC, gộp mọi size); mua lại ở đơn khác được đánh giá thêm
--  * sosao có thể NULL (chỉ viết nhận xét); noidung tối đa 1000 ký tự (code Java giới hạn)
--  * trangthai: 1 = đang hiển thị, 0 = admin đã ẩn
--  * Đây là nơi DUY NHẤT tạo bảng danhgia. Chạy lại nhiều lần vẫn an toàn.
-- =========================================================================
IF OBJECT_ID('dbo.danhgia', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.danhgia (
        madanhgia   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia PRIMARY KEY,
        makhachhang NVARCHAR(100) NOT NULL,           -- email khách hàng
        magoc       VARCHAR(50)   NOT NULL,           -- nguoiban.magoc
        madonhang   INT           NULL,               -- donhang.madonhang
        sosao       INT           NULL,               -- 1..5, NULL = chỉ có nhận xét
        noidung     NVARCHAR(MAX) NULL,
        trangthai   BIT           NOT NULL CONSTRAINT DF_danhgia_trangthai DEFAULT 1,
        ngaydanhgia DATETIME      NOT NULL CONSTRAINT DF_danhgia_ngay DEFAULT GETDATE(),
        CONSTRAINT CK_danhgia_sosao CHECK (sosao IS NULL OR sosao BETWEEN 1 AND 5),
        CONSTRAINT CK_danhgia_co_noidung CHECK (sosao IS NOT NULL OR NULLIF(LTRIM(RTRIM(noidung)), '') IS NOT NULL),
        CONSTRAINT FK_danhgia_dangky FOREIGN KEY (makhachhang) REFERENCES dbo.dangky(email) ON DELETE CASCADE
    );
END
GO

-- Nâng cấp bảng danhgia BẢN CŨ (nếu DB đang có) lên cấu trúc mới, giữ dữ liệu.
IF COL_LENGTH('dbo.danhgia', 'madonhang') IS NULL
    ALTER TABLE dbo.danhgia ADD madonhang INT NULL;
GO
IF COL_LENGTH('dbo.danhgia', 'trangthai') IS NULL
    ALTER TABLE dbo.danhgia ADD trangthai BIT NOT NULL CONSTRAINT DF_danhgia_trangthai DEFAULT 1;
GO
-- sosao phải cho phép NULL (gỡ CHECK trước khi ALTER COLUMN, tránh lỗi 5074/4922). Chỉ chạy khi là BẢN CŨ.
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.danhgia') AND name = 'sosao' AND is_nullable = 0)
BEGIN
    IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_danhgia_sosao' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
        ALTER TABLE dbo.danhgia DROP CONSTRAINT CK_danhgia_sosao;
    IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_danhgia_co_noidung' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
        ALTER TABLE dbo.danhgia DROP CONSTRAINT CK_danhgia_co_noidung;
    ALTER TABLE dbo.danhgia ALTER COLUMN sosao INT NULL;
    ALTER TABLE dbo.danhgia ADD CONSTRAINT CK_danhgia_sosao CHECK (sosao IS NULL OR sosao BETWEEN 1 AND 5);
END
GO

-- noidung phải là NVARCHAR(MAX) NULL (bản cũ là NVARCHAR(500)). CK_danhgia_co_noidung được tạo lại ngay bên dưới.
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.danhgia') AND name = 'noidung' AND (max_length <> -1 OR is_nullable = 0))
BEGIN
    IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_danhgia_co_noidung' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
        ALTER TABLE dbo.danhgia DROP CONSTRAINT CK_danhgia_co_noidung;
    ALTER TABLE dbo.danhgia ALTER COLUMN noidung NVARCHAR(MAX) NULL;
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_danhgia_co_noidung' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
    ALTER TABLE dbo.danhgia WITH NOCHECK
        ADD CONSTRAINT CK_danhgia_co_noidung CHECK (sosao IS NOT NULL OR NULLIF(LTRIM(RTRIM(noidung)), '') IS NOT NULL);
GO

-- Bỏ ràng buộc duy nhất kiểu cũ (mỗi khách 1 đánh giá / 1 sản phẩm)
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = 'UQ_danhgia_khach_sanpham' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
    ALTER TABLE dbo.danhgia DROP CONSTRAINT UQ_danhgia_khach_sanpham;
GO

-- Khóa ngoại tới đơn hàng (WITH NOCHECK: dữ liệu cũ có madonhang = 0 hoặc âm vẫn được giữ)
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_danhgia_donhang' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
    ALTER TABLE dbo.danhgia WITH NOCHECK
        ADD CONSTRAINT FK_danhgia_donhang FOREIGN KEY (madonhang) REFERENCES dbo.donhang(madonhang);
GO

-- Mỗi (khách + sản phẩm + đơn hàng) chỉ 1 đánh giá
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_danhgia_khach_magoc_donhang' AND object_id = OBJECT_ID('dbo.danhgia'))
    CREATE UNIQUE INDEX UX_danhgia_khach_magoc_donhang ON dbo.danhgia(makhachhang, magoc, madonhang) WHERE madonhang IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_danhgia_magoc' AND object_id = OBJECT_ID('dbo.danhgia'))
    CREATE INDEX IX_danhgia_magoc ON dbo.danhgia(magoc, trangthai) INCLUDE (sosao, ngaydanhgia);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_danhgia_ngay' AND object_id = OBJECT_ID('dbo.danhgia'))
    CREATE INDEX IX_danhgia_ngay ON dbo.danhgia(ngaydanhgia DESC);
GO

SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'danhgia';
SELECT * FROM dbo.danhgia;
GO

-- ===== ẢNH + BÌNH LUẬN DƯỚI ĐÁNH GIÁ =====
-- Ảnh khách đăng kèm đánh giá (danhgia_anh) + bình luận dưới đánh giá (danhgia_binhluan).
-- DanhGiaMoRongDAO cũng tự tạo 2 bảng này ở lần dùng đầu; đặt ở đây để chạy 1 lần là đủ,
-- kể cả khi tài khoản SQL của ứng dụng không có quyền CREATE TABLE. Chạy lại nhiều lần vẫn an toàn.
IF OBJECT_ID('dbo.danhgia_anh', 'U') IS NULL
    CREATE TABLE dbo.danhgia_anh (
        maanh INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia_anh PRIMARY KEY,
        madanhgia INT NOT NULL,
        tenfile VARCHAR(200) NOT NULL,
        ngay DATETIME NOT NULL CONSTRAINT DF_danhgia_anh_ngay DEFAULT GETDATE(),
        CONSTRAINT FK_danhgia_anh_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE
    );
GO

IF OBJECT_ID('dbo.danhgia_binhluan', 'U') IS NULL
    CREATE TABLE dbo.danhgia_binhluan (
        mabinhluan INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia_binhluan PRIMARY KEY,
        madanhgia INT NOT NULL,
        makhachhang NVARCHAR(100) NOT NULL,
        noidung NVARCHAR(500) NOT NULL,
        ngay DATETIME NOT NULL CONSTRAINT DF_danhgia_binhluan_ngay DEFAULT GETDATE(),
        trangthai BIT NOT NULL CONSTRAINT DF_danhgia_binhluan_tt DEFAULT 1,
        mabinhluancha INT NULL,
        CONSTRAINT FK_danhgia_binhluan_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE
    );
GO

IF COL_LENGTH('dbo.danhgia_binhluan', 'mabinhluancha') IS NULL
    ALTER TABLE dbo.danhgia_binhluan ADD mabinhluancha INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_danhgia_binhluan_cha' AND parent_object_id = OBJECT_ID('dbo.danhgia_binhluan'))
    ALTER TABLE dbo.danhgia_binhluan ADD CONSTRAINT FK_danhgia_binhluan_cha FOREIGN KEY (mabinhluancha) REFERENCES dbo.danhgia_binhluan(mabinhluan);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_danhgia_binhluan_dg' AND object_id = OBJECT_ID('dbo.danhgia_binhluan'))
    CREATE INDEX IX_danhgia_binhluan_dg ON dbo.danhgia_binhluan(madanhgia, trangthai, ngay);
GO


IF COL_LENGTH('donhang', 'emailnhanvienbanhang') IS NULL
BEGIN
    ALTER TABLE donhang ADD emailnhanvienbanhang NVARCHAR(100) NULL;
END
GO

-- Bảng lương đã CHỐT theo tháng (đóng băng số liệu, dùng làm căn cứ thanh toán).
IF OBJECT_ID('luongnhanvienbanhang', 'U') IS NULL
BEGIN
    CREATE TABLE luongnhanvienbanhang (
        maluong        INT IDENTITY(1,1) PRIMARY KEY,
        email          NVARCHAR(100) NOT NULL,      -- nhanvienbanhang.email
        thang          INT           NOT NULL,
        nam            INT           NOT NULL,
        luongcoban     BIGINT        NOT NULL,
        sodonhoanthanh INT           NOT NULL DEFAULT 0,
        tonghoadon     BIGINT        NOT NULL DEFAULT 0,
        hoahong        BIGINT        NOT NULL DEFAULT 0,
        tongluong      BIGINT        NOT NULL,
        trangthai      NVARCHAR(50)  NOT NULL DEFAULT N'Chưa thanh toán',
        ngaychot       DATETIME      NULL,
        ngaythanhtoan  DATETIME      NULL,
        CONSTRAINT UQ_luongnhanvienbanhang UNIQUE (email, thang, nam)   -- mỗi người chỉ chốt 1 lần / tháng
    );
END
GO

SELECT * FROM luongnhanvienbanhang;
GO


-- =========================================================================
-- MIGRATION: QUẢN LÝ CHƯƠNG TRÌNH FLASH SALE
--   * QUẢN TRỊ VIÊN : menu "Quản lý Flash Sale" -> /quanlyflashsale
--   * KHÁCH HÀNG : thấy giá Flash Sale + đồng hồ đếm ngược; giỏ hàng/thanh toán tính đúng giá Flash Sale (server tự tính)
-- =========================================================================
USE datn
GO

-- 1) Chương trình Flash Sale.
--    apdungtatca = 1 : giảm "phantram" % cho TẤT CẢ sản phẩm.
--    apdungtatca = 0 : chỉ giảm cho các sản phẩm khai báo ở bảng flashsale_sanpham.
IF OBJECT_ID('flashsale', 'U') IS NULL
BEGIN
    CREATE TABLE flashsale (
        maflash         INT IDENTITY(1,1) PRIMARY KEY,
        tenchuongtrinh  NVARCHAR(150) NOT NULL,
        mota            NVARCHAR(255) NULL,
        apdungtatca     BIT NOT NULL DEFAULT 0,
        phantram        INT NOT NULL,                   -- % giảm mặc định của chương trình (1 - 90)
        thoigianbatdau  DATETIME NOT NULL,
        thoigianketthuc DATETIME NOT NULL,
        trangthai       BIT NOT NULL DEFAULT 1,         -- 1 = bật, 0 = tắt thủ công
        ngaytao         DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_flashsale_phantram CHECK (phantram BETWEEN 1 AND 90),
        CONSTRAINT CK_flashsale_thoigian CHECK (thoigianketthuc > thoigianbatdau)
    );
END
GO

-- 2) Sản phẩm tham gia chương trình (chỉ dùng khi apdungtatca = 0). Tính theo MÃ GỐC (nguoiban.magoc), gộp mọi size.
IF OBJECT_ID('flashsale_sanpham', 'U') IS NULL
BEGIN
    CREATE TABLE flashsale_sanpham (
        id       INT IDENTITY(1,1) PRIMARY KEY,
        maflash  INT NOT NULL,
        magoc    VARCHAR(50) NOT NULL,
        phantram INT NULL,                              -- NULL = dùng % của chương trình
        soluong  INT NOT NULL DEFAULT 0,                -- số suất Flash Sale (tổng mọi size). 0 = không giới hạn
        CONSTRAINT FK_flashsale_sanpham_flashsale FOREIGN KEY (maflash)
            REFERENCES flashsale(maflash) ON DELETE CASCADE,
        CONSTRAINT UQ_flashsale_sanpham UNIQUE (maflash, magoc),
        CONSTRAINT CK_flashsale_sanpham_phantram CHECK (phantram IS NULL OR phantram BETWEEN 1 AND 90),
        CONSTRAINT CK_flashsale_sanpham_soluong CHECK (soluong >= 0)
    );
END
GO

-- 3) Ghi nhận dòng đơn hàng bán theo Flash Sale (để thống kê + đếm số suất đã bán).
--    Đơn bị hủy (tinhtrang = 3) tự động KHÔNG còn được tính vào số suất đã bán.
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'maflash')
BEGIN
    ALTER TABLE trangthai ADD maflash INT NULL;
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'maflashsp')
BEGIN
    ALTER TABLE trangthai ADD maflashsp INT NULL;
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'giagoc')
BEGIN
    ALTER TABLE trangthai ADD giagoc INT NULL;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_trangthai_flashsale')
BEGIN
    ALTER TABLE trangthai ADD CONSTRAINT FK_trangthai_flashsale
        FOREIGN KEY (maflash) REFERENCES flashsale(maflash);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_trangthai_flashsale_sanpham')
BEGIN
    ALTER TABLE trangthai ADD CONSTRAINT FK_trangthai_flashsale_sanpham
        FOREIGN KEY (maflashsp) REFERENCES flashsale_sanpham(id);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_trangthai_maflashsp' AND object_id = OBJECT_ID('trangthai'))
BEGIN
    CREATE INDEX IX_trangthai_maflashsp ON trangthai(maflashsp);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_trangthai_maflash' AND object_id = OBJECT_ID('trangthai'))
BEGIN
    CREATE INDEX IX_trangthai_maflash ON trangthai(maflash);
END
GO

SELECT * FROM flashsale;
SELECT * FROM flashsale_sanpham;
GO


-- =========================================================================
-- MIGRATION: IN ÁO THEO YÊU CẦU (tên + số áo) + QUẢN LÝ DANH SÁCH THIẾT KẾ
--   * QUẢN TRỊ VIÊN: menu "In áo theo yêu cầu" -> /quanlyinan
--   * KHÁCH HÀNG: ở trang chi tiết sản phẩm chọn kiểu in, nhập tên + số áo, xem trước, phí in cộng vào giá.
--       Đơn có in phải IN XONG mới duyệt giao được.
-- =========================================================================
USE datn
GO

-- 1) Danh sách thiết kế (kiểu in) do admin quản lý.
IF OBJECT_ID('kieuin', 'U') IS NULL
BEGIN
    CREATE TABLE kieuin (
        makieu   INT IDENTITY(1,1) PRIMARY KEY,
        tenkieu  NVARCHAR(100) NOT NULL,
        mota     NVARCHAR(255) NULL,
        phi      INT NOT NULL DEFAULT 0,                  -- phí in cho MỖI chiếc áo (đ)
        mauchu   VARCHAR(7) NOT NULL DEFAULT '#FFFFFF',   -- màu chữ in, dạng #RRGGBB
        kieuchu  VARCHAR(30) NOT NULL DEFAULT 'classic',  -- classic | block | modern | serif
        trangthai BIT NOT NULL DEFAULT 1,                 -- 1 = đang bán, 0 = ẩn
        thutu    INT NOT NULL DEFAULT 0,
        ngaytao  DATETIME NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_kieuin_phi CHECK (phi >= 0),
        CONSTRAINT CK_kieuin_mau CHECK (mauchu LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]')
    );
END
GO

-- Dữ liệu mẫu (chỉ thêm khi bảng còn trống)
IF NOT EXISTS (SELECT 1 FROM kieuin)
BEGIN
    INSERT INTO kieuin (tenkieu, mota, phi, mauchu, kieuchu, thutu) VALUES
    (N'In chuẩn - Trắng',  N'Chữ trắng font cổ điển, hợp áo sẫm màu',          80000,  '#FFFFFF', 'classic', 1),
    (N'In vàng Gold',      N'Chữ vàng ánh kim, font đậm khối',                 100000, '#D4AF37', 'block',   2),
    (N'In đen',            N'Chữ đen font hiện đại, hợp áo sáng màu',          80000,  '#111111', 'modern',  3);
END
GO

-- 2) Giỏ hàng: nội dung in khách yêu cầu (NULL = không in). Mỗi bộ (tên, số, kiểu) khác nhau là 1 dòng giỏ riêng.
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'tenin')
    ALTER TABLE giohang ADD tenin NVARCHAR(30) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'soin')
    ALTER TABLE giohang ADD soin VARCHAR(2) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'mathietke')
    ALTER TABLE giohang ADD mathietke INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('giohang') AND name = 'phiin')
    ALTER TABLE giohang ADD phiin INT NOT NULL CONSTRAINT DF_giohang_phiin DEFAULT 0;   -- phiin đã nằm TRONG giaban
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_giohang_kieuin')
    ALTER TABLE giohang ADD CONSTRAINT FK_giohang_kieuin FOREIGN KEY (mathietke) REFERENCES kieuin(makieu);
GO

-- 3) Dòng đơn hàng: lưu NGUYÊN BẢN yêu cầu in (admin sửa kiểu sau này không ảnh hưởng đơn cũ)
--    trangthaiin: 0 = Chờ in, 1 = Đang in, 2 = Đã in xong
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'tenin')
    ALTER TABLE trangthai ADD tenin NVARCHAR(30) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'soin')
    ALTER TABLE trangthai ADD soin VARCHAR(2) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'mathietke')
    ALTER TABLE trangthai ADD mathietke INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'tenkieuin')
    ALTER TABLE trangthai ADD tenkieuin NVARCHAR(100) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'mauin')
    ALTER TABLE trangthai ADD mauin VARCHAR(7) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'fontin')
    ALTER TABLE trangthai ADD fontin VARCHAR(30) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'phiin')
    ALTER TABLE trangthai ADD phiin INT NOT NULL CONSTRAINT DF_trangthai_phiin DEFAULT 0;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'trangthaiin')
    ALTER TABLE trangthai ADD trangthaiin TINYINT NOT NULL CONSTRAINT DF_trangthai_trangthaiin DEFAULT 0;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'ghichuin')
    ALTER TABLE trangthai ADD ghichuin NVARCHAR(255) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('trangthai') AND name = 'ngaycapnhatin')
    ALTER TABLE trangthai ADD ngaycapnhatin DATETIME NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_trangthai_kieuin')
    ALTER TABLE trangthai ADD CONSTRAINT FK_trangthai_kieuin FOREIGN KEY (mathietke) REFERENCES kieuin(makieu);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_trangthai_inan' AND object_id = OBJECT_ID('trangthai'))
    CREATE INDEX IX_trangthai_inan ON trangthai(trangthaiin);
GO

SELECT * FROM kieuin;
GO

-- =========================================================================
-- PHẦN 12: QUẢN LÝ PHỤ KIỆN
--   Phụ kiện dùng CHUNG các bảng nguoiban / nguoidung / khohang với áo đấu:
--     danhmuc = N'Phụ kiện', kichco = 'FREE' (không có size), magoc = masanpham.
--   Bảng phukien_thongtin chỉ lưu thông tin RIÊNG của phụ kiện, nối 1-1 với nguoiban theo masanpham.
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

-- DỮ LIỆU MẪU (6 phụ kiện). Không cần thì xóa bằng:  DELETE FROM nguoiban WHERE masanpham LIKE 'PK0%';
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

SELECT nb.masanpham, nb.tensanpham, pk.loai, pk.thuonghieu, nb.giasanpham, nb.soluongsanpham, nb.trangthai
FROM nguoiban nb
LEFT JOIN phukien_thongtin pk ON pk.masanpham = nb.masanpham
WHERE nb.danhmuc = N'Phụ kiện';
GO

-- =========================================================================
-- PHẦN 13: QUẢN LÝ NHẬP HÀNG - BẢN CỦA SƠN (đang dùng)
--   - phieunhap          : 1 phiếu = 1 lần nhập hàng từ 1 nhà cung cấp
--   - phieunhap_chitiet  : các dòng của phiếu (SIZE, MÔ TẢ, tên sản phẩm chụp lại lúc nhập)
--   Cố ý KHÔNG đặt khóa ngoại từ phieunhap_chitiet sang nguoiban: xóa sản phẩm không làm mất lịch sử nhập hàng.
--   Tồn kho do code Java cộng/trừ ở nguoiban + khohang nên KHÔNG cần trigger mới. An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('phieunhap', 'U') IS NULL
BEGIN
    CREATE TABLE phieunhap (
        maphieunhap INT IDENTITY(1,1) PRIMARY KEY,
        nhacungcap  NVARCHAR(100) NOT NULL,
        ngaynhap    DATE          NOT NULL CONSTRAINT DF_phieunhap_ngaynhap DEFAULT (CAST(GETDATE() AS DATE)),
        nguoinhap   NVARCHAR(100) NULL,                      -- email người lập phiếu
        ghichu      NVARCHAR(500) NULL,
        tongsoluong INT           NOT NULL CONSTRAINT DF_phieunhap_tongsl DEFAULT 0,
        tongtien    BIGINT        NOT NULL CONSTRAINT DF_phieunhap_tongtien DEFAULT 0,
        trangthai   NVARCHAR(20)  NOT NULL CONSTRAINT DF_phieunhap_trangthai DEFAULT N'Hoàn tất',   -- Hoàn tất | Đã hủy
        ngaytao     DATETIME      NOT NULL CONSTRAINT DF_phieunhap_ngaytao DEFAULT GETDATE(),
        ngayhuy     DATETIME      NULL,
        lydohuy     NVARCHAR(255) NULL
    );
    CREATE INDEX IX_phieunhap_ngaynhap ON phieunhap(ngaynhap);
    CREATE INDEX IX_phieunhap_trangthai ON phieunhap(trangthai);
END
GO

IF OBJECT_ID('phieunhap_chitiet', 'U') IS NULL
BEGIN
    CREATE TABLE phieunhap_chitiet (
        machitiet   INT IDENTITY(1,1) PRIMARY KEY,
        maphieunhap INT           NOT NULL,
        masanpham   VARCHAR(50)   NOT NULL,                  -- mã dòng nguoiban, đã gồm size (vd mu1-M)
        magoc       VARCHAR(50)   NULL,                      -- mã gốc của sản phẩm (gộp các size)
        tensanpham  NVARCHAR(100) NOT NULL,                  -- chụp lại lúc nhập
        kichco      VARCHAR(10)   NOT NULL,                  -- SIZE của áo (phụ kiện: FREE)
        mota        NVARCHAR(500) NOT NULL,                  -- MÔ TẢ của sản phẩm ghi trên phiếu
        soluong     INT           NOT NULL,
        gianhap     INT           NOT NULL,                  -- giá nhập 1 sản phẩm (đồng)
        CONSTRAINT FK_phieunhap_chitiet_phieunhap FOREIGN KEY (maphieunhap)
            REFERENCES phieunhap(maphieunhap) ON DELETE CASCADE,
        CONSTRAINT CK_phieunhap_chitiet_soluong CHECK (soluong > 0),
        CONSTRAINT CK_phieunhap_chitiet_gianhap CHECK (gianhap >= 0)
    );
    CREATE INDEX IX_phieunhap_chitiet_phieu ON phieunhap_chitiet(maphieunhap);
    CREATE INDEX IX_phieunhap_chitiet_sanpham ON phieunhap_chitiet(masanpham);
END
GO

SELECT COUNT(*) AS so_phieu_nhap FROM phieunhap;
GO

-- =========================================================================
-- QUẢN LÝ KHIẾU NẠI ĐƠN HÀNG
--   Vòng đời: Chờ xử lý -> Đang xử lý -> Đã giải quyết | Từ chối (hai trạng thái cuối là kết thúc).
--   Mỗi đơn chỉ có 1 khiếu nại chưa xử lý xong tại một thời điểm (ứng dụng kiểm tra).
--   masanpham không đặt khóa ngoại để xóa sản phẩm không làm mất lịch sử khiếu nại.
-- =========================================================================
IF OBJECT_ID('khieunai', 'U') IS NULL
BEGIN
    CREATE TABLE khieunai (
        makhieunai  INT IDENTITY(1,1) PRIMARY KEY,
        madonhang   INT            NOT NULL,
        makhachhang VARCHAR(100)   NOT NULL,                 -- email khách (giống donhang.makhachhang)
        masanpham   VARCHAR(50)    NULL,                     -- sản phẩm bị khiếu nại (NULL = cả đơn)
        tensanpham  NVARCHAR(100)  NULL,
        loai        NVARCHAR(50)   NOT NULL,                 -- Hàng lỗi, Sai size, Giao thiếu, Giao chậm...
        noidung     NVARCHAR(1000) NOT NULL,
        hinhanh     VARCHAR(255)   NULL,                     -- ảnh minh chứng (tuỳ chọn)
        trangthai   NVARCHAR(20)   NOT NULL DEFAULT (N'Chờ xử lý'),
        huongxuly   NVARCHAR(50)   NULL,                     -- Hoàn tiền, Đổi hàng... (khi Đã giải quyết)
        phanhoi     NVARCHAR(1000) NULL,                     -- phản hồi của cửa hàng cho khách
        nguoixuly   NVARCHAR(100)  NULL,                     -- email tài khoản xử lý
        ngaytao     DATETIME       NOT NULL DEFAULT (GETDATE()),
        ngayxuly    DATETIME       NULL,
        CONSTRAINT CK_khieunai_trangthai CHECK (trangthai IN (N'Chờ xử lý', N'Đang xử lý', N'Đã giải quyết', N'Từ chối')),
        CONSTRAINT FK_khieunai_donhang FOREIGN KEY (madonhang) REFERENCES donhang(madonhang) ON DELETE CASCADE
    );
    CREATE INDEX IX_khieunai_madonhang   ON khieunai(madonhang);
    CREATE INDEX IX_khieunai_makhachhang ON khieunai(makhachhang);
    CREATE INDEX IX_khieunai_trangthai   ON khieunai(trangthai);
END
GO

SELECT COUNT(*) AS so_khieunai FROM khieunai;
GO

-- (Phương án nhập hàng thay thế "maphieu / chitietphieunhap" của file datn_gop.sql đã được bỏ khỏi bản này
--  vì cùng tên bảng "phieunhap" với bản Sơn đang dùng ở trên.)

-- =========================================================================
-- KIỂM TRA CHẤT LƯỢNG ĐẦU RA
-- =========================================================================
IF OBJECT_ID('kiemtra_chatluong', 'U') IS NULL
BEGIN
    CREATE TABLE kiemtra_chatluong (
        makiemtra     INT IDENTITY(1,1) PRIMARY KEY,
        madonhang     INT           NOT NULL,                 -- donhang.madonhang (mỗi đơn 1 phiếu)
        ketqua        NVARCHAR(20)  NOT NULL,                 -- N'Đạt' | N'Không đạt'
        -- 6 tiêu chí kiểm tra: 1 = đạt, 0 = lỗi
        dungmau       BIT           NOT NULL DEFAULT 1,       -- đúng mẫu / mã sản phẩm
        dungsize      BIT           NOT NULL DEFAULT 1,       -- đúng size
        dusoluong     BIT           NOT NULL DEFAULT 1,       -- đủ số lượng
        ngoaiquantot  BIT           NOT NULL DEFAULT 1,       -- ngoại quan tốt (không bẩn, rách, lỗi chỉ)
        temphukien    BIT           NOT NULL DEFAULT 1,       -- đủ tem nhãn / phụ kiện đi kèm
        donggoitot    BIT           NOT NULL DEFAULT 1,       -- đóng gói chắc chắn
        ghichu        NVARCHAR(500) NULL,
        nguoikiemtra  NVARCHAR(100) NOT NULL,                 -- email tài khoản admin kiểm tra
        ngaykiemtra   DATETIME      NOT NULL DEFAULT GETDATE(),
        solankiemtra  INT           NOT NULL DEFAULT 1,
        -- Xử lý khi "Không đạt"
        huongxuly     NVARCHAR(100) NULL,
        trangthaixuly NVARCHAR(30)  NULL,                     -- N'Chưa xử lý' | N'Đã xử lý' (NULL nếu Đạt)
        ngayxuly      DATETIME      NULL,
        CONSTRAINT UQ_kiemtra_chatluong_don UNIQUE (madonhang),
        CONSTRAINT CK_kiemtra_chatluong_ketqua CHECK (ketqua IN (N'Đạt', N'Không đạt')),
        CONSTRAINT CK_kiemtra_chatluong_xuly CHECK (trangthaixuly IS NULL OR trangthaixuly IN (N'Chưa xử lý', N'Đã xử lý'))
    );
    CREATE INDEX IX_kiemtra_chatluong_ketqua ON kiemtra_chatluong(ketqua, trangthaixuly);
END
GO

SELECT * FROM kiemtra_chatluong ORDER BY makiemtra DESC;
GO


-- =========================================================================
-- PHẦN 14: TÍCH ĐIỂM THÀNH VIÊN   (nguồn: datn__3_.sql)
--   * dangky.diem            : số điểm hiện có của khách (không âm)
--   * lichsudiem             : lịch sử cộng / trừ điểm (loai = 'CONG' | 'TRU')
--   * donhang.diemdung       : số điểm khách dùng khi đặt đơn
--   * donhang.sotiengiamdiem : số tiền được giảm nhờ dùng điểm
--   * trangthai.diemduoccong : số điểm được cộng cho dòng đơn
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dangky') AND name = 'diem'
)
BEGIN
    ALTER TABLE dangky ADD diem INT NOT NULL CONSTRAINT DF_dangky_diem DEFAULT 0;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_dangky_diem')
BEGIN
    ALTER TABLE dangky ADD CONSTRAINT CK_dangky_diem CHECK (diem >= 0);
END
GO

IF OBJECT_ID('lichsudiem', 'U') IS NULL
BEGIN
    CREATE TABLE lichsudiem (
        id           INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang  NVARCHAR(100) NOT NULL,            -- = dangky.email
        madonhang    INT NULL,
        matrangthai  INT NULL,
        loai         VARCHAR(10) NOT NULL,              -- 'CONG' | 'TRU'
        sodiem       INT NOT NULL,
        ngay         DATETIME NOT NULL DEFAULT GETDATE(),
        ghichu       NVARCHAR(255) NULL,
        CONSTRAINT CK_lichsudiem_loai   CHECK (loai IN ('CONG', 'TRU')),
        CONSTRAINT CK_lichsudiem_sodiem CHECK (sodiem > 0),
        CONSTRAINT FK_lichsudiem_dangky FOREIGN KEY (makhachhang) REFERENCES dangky(email)
    );
    CREATE INDEX IX_lichsudiem_khach ON lichsudiem(makhachhang, id);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('donhang') AND name = 'diemdung'
)
BEGIN
    ALTER TABLE donhang ADD diemdung INT NOT NULL CONSTRAINT DF_donhang_diemdung DEFAULT 0;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('donhang') AND name = 'sotiengiamdiem'
)
BEGIN
    ALTER TABLE donhang ADD sotiengiamdiem INT NOT NULL CONSTRAINT DF_donhang_sotiengiamdiem DEFAULT 0;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('trangthai') AND name = 'diemduoccong'
)
BEGIN
    ALTER TABLE trangthai ADD diemduoccong INT NOT NULL CONSTRAINT DF_trangthai_diemduoccong DEFAULT 0;
END
GO

SELECT email, hoten, diem FROM dangky;
SELECT TOP 10 * FROM lichsudiem ORDER BY id DESC;
GO

-- =========================================================================
-- PHẦN 15: ĐỔI TRẢ – CHỈ KHI SẢN PHẨM LỖI, TRONG 7 NGÀY KỂ TỪ KHI NHẬN HÀNG   (nguồn: datn__3_.sql)
--   * doitra               : yêu cầu đổi / trả của khách (HOAN_TIEN | DOI_SAN_PHAM)
--                            trạng thái CHO_DUYET -> DA_DUYET | TU_CHOI
--                            mỗi dòng đơn (matrangthai) chỉ có 1 yêu cầu chưa bị từ chối
--   * trangthai.ngaynhan   : ngày khách nhận hàng (tinhtrang = 2). Hạn đổi trả = ngaynhan + 7 ngày
--   * trg_TrangThai_NgayNhan : tự ghi ngaynhan khi dòng chuyển sang "Đã nhận"
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('doitra', 'U') IS NULL
BEGIN
    CREATE TABLE doitra (
        id           INT IDENTITY(1,1) PRIMARY KEY,
        madonhang    INT NOT NULL,
        matrangthai  INT NOT NULL,
        makhachhang  NVARCHAR(100) NOT NULL,            -- = dangky.email
        lydo         NVARCHAR(500) NOT NULL,
        hinhthuc     VARCHAR(20) NOT NULL CONSTRAINT DF_doitra_hinhthuc DEFAULT 'HOAN_TIEN',
        masanphammoi VARCHAR(50) NULL,
        trangthai    VARCHAR(20) NOT NULL CONSTRAINT DF_doitra_trangthai DEFAULT 'CHO_DUYET',
        phanhoi      NVARCHAR(500) NULL,
        ngaytao      DATETIME NOT NULL CONSTRAINT DF_doitra_ngaytao DEFAULT GETDATE(),
        ngayxuly     DATETIME NULL,
        CONSTRAINT CK_doitra_trangthai CHECK (trangthai IN ('CHO_DUYET', 'DA_DUYET', 'TU_CHOI')),
        CONSTRAINT CK_doitra_hinhthuc CHECK (hinhthuc IN ('HOAN_TIEN', 'DOI_SAN_PHAM') AND (hinhthuc = 'HOAN_TIEN' OR masanphammoi IS NOT NULL)),
        CONSTRAINT FK_doitra_dangky FOREIGN KEY (makhachhang) REFERENCES dangky(email)
    );
    CREATE INDEX IX_doitra_khach ON doitra(makhachhang, id);
    CREATE INDEX IX_doitra_trangthai ON doitra(trangthai, id);
    -- index lọc (filtered) -> cần SET QUOTED_IDENTIFIER ON (đã bật ở đầu file)
    CREATE UNIQUE INDEX UX_doitra_dong_dangxuly ON doitra(matrangthai) WHERE trangthai <> 'TU_CHOI';
END
GO

SELECT TOP 10 * FROM doitra ORDER BY id DESC;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('trangthai') AND name = 'ngaynhan'
)
BEGIN
    ALTER TABLE trangthai ADD ngaynhan DATETIME NULL;
END
GO

-- Dữ liệu cũ chưa biết ngày nhận thật: tạm lấy ngày mua (đơn cũ coi như đã hết hạn đổi trả)
UPDATE trangthai SET ngaynhan = ngaymua WHERE tinhtrang = 2 AND ngaynhan IS NULL;
GO

-- Tự ghi ngaynhan mỗi khi dòng chuyển sang "Đã nhận" (khách xác nhận hoặc admin đổi trạng thái)
DROP TRIGGER IF EXISTS trg_TrangThai_NgayNhan;
GO
CREATE TRIGGER trg_TrangThai_NgayNhan
ON trangthai
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(tinhtrang) RETURN;
    UPDATE t
    SET t.ngaynhan = GETDATE()
    FROM trangthai t
    JOIN inserted i ON i.matrangthai = t.matrangthai
    JOIN deleted  d ON d.matrangthai = t.matrangthai
    WHERE i.tinhtrang = 2 AND ISNULL(d.tinhtrang, -1) <> 2;
END;
GO

SELECT TOP 10 matrangthai, tinhtrang, ngaymua, ngaynhan FROM trangthai ORDER BY matrangthai DESC;
GO

-- =========================================================================
-- PHẦN 16: DANH SÁCH THIẾT KẾ IN (CLB + tên cầu thủ + số áo + mùa giải)   (nguồn: datn__3_.sql)
--   Khác với bảng "kieuin" (kiểu in: màu chữ / font / phí in) ở trên.
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('thietkein', 'U') IS NULL
BEGIN
    CREATE TABLE thietkein (
        id        INT IDENTITY(1,1) PRIMARY KEY,
        clb       NVARCHAR(100) NOT NULL,
        tencauthu NVARCHAR(100) NOT NULL,
        soao      INT NOT NULL,
        mua       NVARCHAR(20) NOT NULL,
        giain     INT NOT NULL CONSTRAINT DF_thietkein_giain DEFAULT 0,
        trangthai NVARCHAR(30) NOT NULL CONSTRAINT DF_thietkein_trangthai DEFAULT N'Đang bán',
        ngaytao   DATETIME NOT NULL CONSTRAINT DF_thietkein_ngaytao DEFAULT GETDATE(),
        CONSTRAINT CK_thietkein_soao CHECK (soao BETWEEN 0 AND 99),
        CONSTRAINT CK_thietkein_giain CHECK (giain >= 0),
        CONSTRAINT CK_thietkein_trangthai CHECK (trangthai IN (N'Đang bán', N'Ngừng bán')),
        CONSTRAINT UQ_thietkein_clb_mua_soao UNIQUE (clb, mua, soao)
    );
    CREATE INDEX IX_thietkein_clb ON thietkein(clb);
END
GO

-- Sửa dữ liệu cũ: Yamal số 19 -> 10 (chỉ khi chưa có ai mang số 10 ở CLB/mùa đó)
UPDATE thietkein SET soao = 10
WHERE clb = N'Barcelona' AND tencauthu = N'YAMAL' AND mua = N'2026-2027' AND soao = 19
  AND NOT EXISTS (SELECT 1 FROM thietkein x WHERE x.clb = N'Barcelona' AND x.mua = N'2026-2027' AND x.soao = 10);
GO

INSERT INTO thietkein (clb, tencauthu, soao, mua, giain)
SELECT v.clb, v.tencauthu, v.soao, v.mua, v.giain
FROM (VALUES
    (N'Real Madrid', N'MBAPPE', 10, N'2026-2027', 120000),
    (N'Barcelona',   N'YAMAL',  10, N'2026-2027', 120000)
) AS v(clb, tencauthu, soao, mua, giain)
WHERE NOT EXISTS (SELECT 1 FROM thietkein x WHERE x.clb = v.clb AND x.mua = v.mua AND x.soao = v.soao);
GO

SELECT COUNT(*) AS so_thiet_ke FROM thietkein;
GO


-- =========================================================================
-- THANH TOÁN ONLINE (CHUYỂN KHOẢN NGÂN HÀNG)
--   Chỉ giữ MỘT khối này. Khối này đã gồm cả phần nâng cấp bảng cũ nên chạy lại trên DB cũ vẫn an toàn.
-- =========================================================================
-- 1) Danh mục ngân hàng nhận tiền ----------------------------------------
IF OBJECT_ID('cauhinh_thanhtoan_online', 'U') IS NULL
BEGIN
    CREATE TABLE cauhinh_thanhtoan_online (
        maphuongthuc  VARCHAR(20)   NOT NULL PRIMARY KEY,     -- TECHCOMBANK | MSB | VIETINBANK
        tenphuongthuc NVARCHAR(50)  NOT NULL,                 -- tên hiển thị (ngân hàng)
        bat           BIT           NOT NULL DEFAULT 1,       -- 1 = khách được chọn / admin được ghi nhận
        thongtin      NVARCHAR(300) NULL,                     -- chi nhánh / ghi chú thêm
        thutu         INT           NOT NULL DEFAULT 0
    );
END
GO

IF COL_LENGTH('cauhinh_thanhtoan_online', 'tenchutk') IS NULL
    ALTER TABLE cauhinh_thanhtoan_online ADD tenchutk NVARCHAR(100) NULL;      -- tên chủ tài khoản
GO
IF COL_LENGTH('cauhinh_thanhtoan_online', 'sotaikhoan') IS NULL
    ALTER TABLE cauhinh_thanhtoan_online ADD sotaikhoan VARCHAR(30) NULL;      -- số tài khoản
GO
IF COL_LENGTH('cauhinh_thanhtoan_online', 'anhqr') IS NULL
    ALTER TABLE cauhinh_thanhtoan_online ADD anhqr VARCHAR(100) NULL;          -- tên file ảnh QR trong web/image
GO

-- Bản cũ có 4 phương thức mẫu (CHUYENKHOAN, MOMO, VNPAY, ZALOPAY): bỏ nếu chưa có giao dịch, không thì chỉ tắt
IF OBJECT_ID('thanhtoan_online', 'U') IS NOT NULL
BEGIN
    DELETE FROM cauhinh_thanhtoan_online
     WHERE maphuongthuc IN ('CHUYENKHOAN', 'MOMO', 'VNPAY', 'ZALOPAY')
       AND NOT EXISTS (SELECT 1 FROM thanhtoan_online g WHERE g.maphuongthuc = cauhinh_thanhtoan_online.maphuongthuc);
END
UPDATE cauhinh_thanhtoan_online SET bat = 0 WHERE maphuongthuc IN ('CHUYENKHOAN', 'MOMO', 'VNPAY', 'ZALOPAY');
GO

-- 3 ngân hàng nhận tiền (thêm mới hoặc cập nhật lại nếu đã có)
MERGE cauhinh_thanhtoan_online AS dich
USING (VALUES
    ('TECHCOMBANK', N'Techcombank', N'HOANG THANH SON', '1221889966', N'Techcombank - quét VietQR / napas 247', 'qr_techcombank.png', 1),
    ('MSB',         N'MSB',         N'HOANG THANH SON', '9019122009', N'MSB - quét VietQR / napas 247',         'qr_msb.png',         2),
    ('VIETINBANK',  N'VietinBank',  N'BUI DUY KHANH',   '103884138084', N'VietinBank - CN Đống Đa - PGD Nguyễn Văn Lộc', 'qr_vietinbank.png', 3)
) AS nguon (maphuongthuc, tenphuongthuc, tenchutk, sotaikhoan, thongtin, anhqr, thutu)
ON dich.maphuongthuc = nguon.maphuongthuc
WHEN MATCHED AND (dich.sotaikhoan IS NULL OR dich.anhqr IS NULL) THEN
    UPDATE SET tenphuongthuc = nguon.tenphuongthuc, tenchutk = nguon.tenchutk, sotaikhoan = nguon.sotaikhoan,
               thongtin = ISNULL(dich.thongtin, nguon.thongtin), anhqr = nguon.anhqr, thutu = nguon.thutu
WHEN NOT MATCHED THEN
    INSERT (maphuongthuc, tenphuongthuc, bat, thongtin, thutu, tenchutk, sotaikhoan, anhqr)
    VALUES (nguon.maphuongthuc, nguon.tenphuongthuc, 1, nguon.thongtin, nguon.thutu, nguon.tenchutk, nguon.sotaikhoan, nguon.anhqr);
GO

-- 2) Giao dịch thanh toán online ------------------------------------------
IF OBJECT_ID('thanhtoan_online', 'U') IS NULL
BEGIN
    CREATE TABLE thanhtoan_online (
        mathanhtoan  INT IDENTITY(1,1) PRIMARY KEY,
        madonhang    INT           NOT NULL,                  -- donhang.madonhang
        maphuongthuc VARCHAR(20)   NOT NULL,                  -- cauhinh_thanhtoan_online.maphuongthuc
        sotien       BIGINT        NOT NULL,                  -- số tiền phải chuyển / đã thu (đồng)
        magiaodich   NVARCHAR(100) NULL,                      -- mã giao dịch của ngân hàng (do ADMIN đối chiếu & nhập)
        trangthai    NVARCHAR(30)  NOT NULL DEFAULT N'Chờ thanh toán',
        ghichu       NVARCHAR(500) NULL,                      -- ghi chú của admin
        nguoitao     NVARCHAR(100) NOT NULL,                  -- email khách (khách đặt) hoặc admin (ghi nhận tay)
        ngaytao      DATETIME      NOT NULL DEFAULT GETDATE(),
        nguoixuly    NVARCHAR(100) NULL,                      -- email admin xác nhận / đánh dấu / hoàn tiền
        ngayxacnhan  DATETIME      NULL,                      -- thời điểm admin xác nhận đã nhận tiền
        ngayhoan     DATETIME      NULL,
        lydo         NVARCHAR(300) NULL,                      -- lý do thất bại / hoàn tiền
        ngaycapnhat  DATETIME      NULL,
        ghichukhach  NVARCHAR(200) NULL,                      -- khách ghi khi báo đã chuyển (VD: 6 số cuối mã GD)
        ngaykhachbao DATETIME      NULL                       -- lúc khách bấm "Tôi đã chuyển khoản"
    );
    CREATE INDEX IX_thanhtoan_online_don ON thanhtoan_online(madonhang);
    CREATE INDEX IX_thanhtoan_online_trangthai ON thanhtoan_online(trangthai, mathanhtoan);
END
GO

-- Nâng cấp bảng cũ (nếu đã chạy bản trước): 2 cột mới
IF COL_LENGTH('thanhtoan_online', 'ghichukhach') IS NULL
    ALTER TABLE thanhtoan_online ADD ghichukhach NVARCHAR(200) NULL;
GO
IF COL_LENGTH('thanhtoan_online', 'ngaykhachbao') IS NULL
    ALTER TABLE thanhtoan_online ADD ngaykhachbao DATETIME NULL;
GO

-- Ràng buộc: thêm trạng thái "Chờ xác nhận" (tạo mới hoặc thay ràng buộc cũ)
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_thanhtoan_online_trangthai' AND definition LIKE N'%Chờ xác nhận%')
BEGIN
    IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_thanhtoan_online_trangthai')
        ALTER TABLE thanhtoan_online DROP CONSTRAINT CK_thanhtoan_online_trangthai;
    ALTER TABLE thanhtoan_online ADD CONSTRAINT CK_thanhtoan_online_trangthai
        CHECK (trangthai IN (N'Chờ thanh toán', N'Chờ xác nhận', N'Đã thanh toán', N'Thất bại', N'Đã hoàn tiền'));
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_thanhtoan_online_magd' AND definition LIKE N'%Chờ xác nhận%')
BEGIN
    IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_thanhtoan_online_magd')
        ALTER TABLE thanhtoan_online DROP CONSTRAINT CK_thanhtoan_online_magd;
    ALTER TABLE thanhtoan_online ADD CONSTRAINT CK_thanhtoan_online_magd
        CHECK (trangthai IN (N'Chờ thanh toán', N'Chờ xác nhận', N'Thất bại') OR magiaodich IS NOT NULL);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_thanhtoan_online_sotien')
    ALTER TABLE thanhtoan_online ADD CONSTRAINT CK_thanhtoan_online_sotien CHECK (sotien > 0);
GO

-- Mỗi đơn chỉ có 1 giao dịch "Đã thanh toán" (index duy nhất có điều kiện)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_thanhtoan_don_dathu' AND object_id = OBJECT_ID('thanhtoan_online'))
    CREATE UNIQUE INDEX UX_thanhtoan_don_dathu ON thanhtoan_online(madonhang) WHERE trangthai = N'Đã thanh toán';
GO

-- 1 mã giao dịch chỉ ghi nhận 1 lần cho mỗi ngân hàng
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_thanhtoan_magd' AND object_id = OBJECT_ID('thanhtoan_online'))
    CREATE UNIQUE INDEX UX_thanhtoan_magd ON thanhtoan_online(maphuongthuc, magiaodich) WHERE magiaodich IS NOT NULL;
GO

-- =========================================================================
-- (TÙY CHỌN): DỮ LIỆU MẪU để thử trang admin /quanlythanhtoanonline
-- Lấy tối đa 5 đơn hàng MỚI NHẤT còn dòng sản phẩm chưa hủy trong database của bạn:
--   #1 Đã thanh toán (Techcombank)   | #2 Chờ xác nhận - khách báo đã chuyển (MSB)
--   #3 Thất bại (VietinBank)         | #4 Đã hoàn tiền (Techcombank)
--   #5 Chờ thanh toán (VietinBank)
-- Chỉ chạy khi bảng giao dịch đang TRỐNG. Không cần thì bỏ qua phần này.
-- =========================================================================
IF NOT EXISTS (SELECT 1 FROM thanhtoan_online)
BEGIN
    ;WITH don AS (
        SELECT d.madonhang,
               ROW_NUMBER() OVER (ORDER BY d.madonhang DESC) AS rn,
               (SELECT SUM(CAST(t.giaban AS BIGINT) * t.soluong) FROM trangthai t
                 WHERE t.madonhang = d.madonhang AND t.tinhtrang <> 3) AS tongdon
        FROM donhang d
        WHERE EXISTS (SELECT 1 FROM trangthai t WHERE t.madonhang = d.madonhang AND t.tinhtrang <> 3)
    )
    INSERT INTO thanhtoan_online
        (madonhang, maphuongthuc, sotien, magiaodich, trangthai, ghichu, nguoitao,
         ngaytao, nguoixuly, ngayxacnhan, ngayhoan, lydo, ngaycapnhat, ghichukhach, ngaykhachbao)
    SELECT madonhang,
        CASE rn WHEN 2 THEN 'MSB' WHEN 3 THEN 'VIETINBANK' WHEN 5 THEN 'VIETINBANK' ELSE 'TECHCOMBANK' END,
        tongdon,
        CASE rn WHEN 1 THEN N'FT26111701' WHEN 4 THEN N'FT26111502' ELSE NULL END,
        CASE rn WHEN 1 THEN N'Đã thanh toán' WHEN 2 THEN N'Chờ xác nhận' WHEN 3 THEN N'Thất bại'
                WHEN 4 THEN N'Đã hoàn tiền' ELSE N'Chờ thanh toán' END,
        NULL,
        N'khachhang@example.com',
        DATEADD(HOUR, -CAST(rn AS INT) * 3, GETDATE()),
        CASE WHEN rn IN (1, 3, 4) THEN N'khanhbdth08636@gmail.com' ELSE NULL END,
        CASE WHEN rn IN (1, 4) THEN DATEADD(HOUR, -CAST(rn AS INT) * 3 + 1, GETDATE()) ELSE NULL END,
        CASE WHEN rn = 4 THEN GETDATE() ELSE NULL END,
        CASE rn WHEN 3 THEN N'Không nhận được tiền sau 24 giờ'
                WHEN 4 THEN N'Khách hủy đơn, hoàn tiền về tài khoản' ELSE NULL END,
        CASE WHEN rn IN (1, 3, 4) THEN GETDATE() ELSE NULL END,
        CASE WHEN rn IN (1, 2, 3, 4) THEN N'Đã chuyển lúc ' + CONVERT(NVARCHAR(5), GETDATE(), 108) ELSE NULL END,
        CASE WHEN rn IN (1, 2, 3, 4) THEN DATEADD(HOUR, -CAST(rn AS INT) * 3, GETDATE()) ELSE NULL END
    FROM don
    WHERE rn <= 5 AND tongdon > 0;
END
GO

SELECT * FROM cauhinh_thanhtoan_online ORDER BY thutu;
SELECT * FROM thanhtoan_online ORDER BY mathanhtoan DESC;
GO

-- (Muốn xóa sạch giao dịch để nhập lại từ đầu thì bỏ dấu -- ở dòng dưới rồi chạy)
-- DELETE FROM thanhtoan_online;
GO


-- =========================================================================
-- OTP QUÊN MẬT KHẨU
-- =========================================================================
IF OBJECT_ID(N'dbo.OTPLogin', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OTPLogin (
        OTPId BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OTPLogin PRIMARY KEY,
        Email NVARCHAR(100) NOT NULL,
        AccountRole VARCHAR(12) NOT NULL,
        Purpose VARCHAR(20) NOT NULL CONSTRAINT DF_OTPLogin_Purpose DEFAULT ('PASSWORD_RESET'),
        OTPHash VARCHAR(128) NOT NULL,
        CreatedAt DATETIME2(3) NOT NULL,
        ExpiresAt DATETIME2(3) NOT NULL,
        WrongAttempts TINYINT NOT NULL CONSTRAINT DF_OTPLogin_WrongAttempts DEFAULT (0),
        Status TINYINT NOT NULL CONSTRAINT DF_OTPLogin_Status DEFAULT (0),
        UsedAt DATETIME2(3) NULL,
        ClientIP VARCHAR(45) NOT NULL,
        CONSTRAINT CK_OTPLogin_Role CHECK (AccountRole IN ('CUSTOMER','ADMIN','QUANLY','DOANHTHU','STAFF')),
        CONSTRAINT CK_OTPLogin_Status CHECK (Status IN (0,1,2,3)),
        CONSTRAINT CK_OTPLogin_Attempts CHECK (WrongAttempts BETWEEN 0 AND 5),
        CONSTRAINT CK_OTPLogin_Expiry CHECK (ExpiresAt > CreatedAt)
    );
END;
GO

IF COL_LENGTH(N'dbo.OTPLogin', N'Purpose') IS NULL
    ALTER TABLE dbo.OTPLogin ADD Purpose VARCHAR(20) NOT NULL CONSTRAINT DF_OTPLogin_Purpose DEFAULT ('PASSWORD_RESET');
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'CK_OTPLogin_Purpose')
    ALTER TABLE dbo.OTPLogin ADD CONSTRAINT CK_OTPLogin_Purpose CHECK (Purpose IN ('PASSWORD_RESET'));
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'IX_OTPLogin_Email_CreatedAt')
    CREATE INDEX IX_OTPLogin_Email_CreatedAt ON dbo.OTPLogin(Email, CreatedAt DESC) INCLUDE (Status, AccountRole);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'IX_OTPLogin_IP_CreatedAt')
    CREATE INDEX IX_OTPLogin_IP_CreatedAt ON dbo.OTPLogin(ClientIP, CreatedAt DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'UX_OTPLogin_OneActivePerAccount')
    CREATE UNIQUE INDEX UX_OTPLogin_OneActivePerAccount ON dbo.OTPLogin(Email, AccountRole) WHERE Status=0;
GO

/* Status: 0 active, 1 used, 2 expired, 3 invalidated/attempt-locked.
   No account FK is declared: the app authenticates existing account
   tables with a shared email identifier and their schema must remain intact. */

SELECT * FROM dangky;
GO


-- 1) Ca làm do admin chia cho từng nhân viên (1 dòng = 1 ca của 1 người trong 1 ngày)
IF OBJECT_ID('calamviec', 'U') IS NULL
BEGIN
    CREATE TABLE calamviec (
        macalam    INT IDENTITY(1,1) PRIMARY KEY,
        email      NVARCHAR(100) NOT NULL,           -- nhanvienbanhang.email
        ngay       DATE          NOT NULL,
        giobatdau  TIME(0)       NOT NULL,
        gioketthuc TIME(0)       NOT NULL,
        ghichu     NVARCHAR(200) NULL,
        ngaytao    DATETIME      NOT NULL DEFAULT GETDATE(),
        CONSTRAINT FK_calamviec_nhanvien FOREIGN KEY (email) REFERENCES nhanvienbanhang(email),
        CONSTRAINT CK_calamviec_gio CHECK (gioketthuc > giobatdau)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_calamviec_email_ngay' AND object_id = OBJECT_ID('calamviec'))
    CREATE INDEX IX_calamviec_email_ngay ON calamviec (email, ngay);
GO

-- 2) Bản ghi chấm công: mỗi ca tối đa 1 lần chấm công (UNIQUE macalam)
IF OBJECT_ID('chamcong', 'U') IS NULL
BEGIN
    CREATE TABLE chamcong (
        machamcong INT IDENTITY(1,1) PRIMARY KEY,
        macalam    INT           NOT NULL UNIQUE,
        email      NVARCHAR(100) NOT NULL,
        giovao     DATETIME      NOT NULL,           -- thời điểm đăng nhập / bấm chấm công
        phutmuon   INT           NOT NULL DEFAULT 0, -- số phút muộn so với giờ bắt đầu ca
        sotientru  BIGINT        NOT NULL DEFAULT 0, -- tiền bị trừ của ca này
        CONSTRAINT FK_chamcong_calam FOREIGN KEY (macalam) REFERENCES calamviec(macalam) ON DELETE CASCADE
    );
END
GO

-- 3) Cột "khautru" ở bảng lương: tổng tiền đi muộn của tháng, đóng băng khi chốt lương
IF OBJECT_ID('luongnhanvienbanhang', 'U') IS NOT NULL AND COL_LENGTH('luongnhanvienbanhang', 'khautru') IS NULL
BEGIN
    ALTER TABLE luongnhanvienbanhang ADD khautru BIGINT NOT NULL DEFAULT 0;
END
GO


SELECT * FROM calamviec;
GO

-- LƯU Ý: bên dưới là bảng "calam" (gộp ca làm + chấm công + tiền phạt vào MỘT bảng, cột phạt ở
-- luongnhanvienbanhang là "tienphat"). Nó TRÙNG CHỨC NĂNG với calamviec + chamcong + cột "khautru" ở trên.
-- Cả hai được giữ lại để không làm hỏng code cũ/mới; khi chắc chắn code Java dùng bản nào thì xóa bản còn lại.
IF OBJECT_ID('calam', 'U') IS NULL
BEGIN
    CREATE TABLE calam (
        macalam     INT IDENTITY(1,1) PRIMARY KEY,
        email       NVARCHAR(100) NOT NULL,
        ngay        DATE          NOT NULL,
        giobatdau   TIME(0)       NOT NULL,
        gioketthuc  TIME(0)       NOT NULL,
        ghichu      NVARCHAR(200) NULL,
        ngaytao     DATETIME      NOT NULL DEFAULT GETDATE(),
        giovao      DATETIME      NULL,
        phutmuon    INT           NOT NULL DEFAULT 0,
        tienphat    BIGINT        NOT NULL DEFAULT 0
    );
    CREATE INDEX IX_calam_email_ngay ON calam (email, ngay);
END
GO

IF COL_LENGTH('luongnhanvienbanhang', 'tienphat') IS NULL
    ALTER TABLE luongnhanvienbanhang ADD tienphat BIGINT NOT NULL CONSTRAINT DF_luongnvbh_tienphat DEFAULT 0;
GO

SELECT * FROM calam;

-- =========================================================================
-- GHI CHÚ SAU KHI GỘP
-- =========================================================================
-- 1) NHẬP HÀNG: dùng bản Sơn: phieunhap(maphieunhap, nguoinhap, tongsoluong, lydohuy, trangthai 'Hoàn tất'|'Đã hủy')
--    + phieunhap_chitiet(machitiet, maphieunhap, magoc, ...). Nếu DAO báo "Invalid column name 'maphieu'"
--    thì code đang dùng bản datn_gop (maphieu / chitietphieunhap).
-- 2) CA LÀM: calamviec + chamcong (+ luongnhanvienbanhang.khautru) và calam (+ luongnhanvienbanhang.tienphat)
--    là hai thiết kế trùng nhau; hiện đang giữ cả hai. Khi chắc chắn code Java dùng bản nào thì xóa bản còn lại.
-- 3) ĐỔI TRẢ (PHẦN 15, bảng doitra) và KHIẾU NẠI (bảng khieunai) là hai chức năng riêng, đều được giữ.
--    THIẾT KẾ IN (PHẦN 16, bảng thietkein) và KIỂU IN (bảng kieuin) cũng là hai bảng riêng.
-- 4) Mật khẩu trong dữ liệu mẫu (admin123, 123) đang để dạng chữ thường, chưa mã hóa.
-- =========================================================================
GO

-- =========================================================================
-- LƯU THIẾT KẾ ÁO CỦA KHÁCH (tên + số + kiểu in) VÀ NHẬT KÝ THAO TÁC THIẾT KẾ
--   * thietkeao_luu  : thiết kế khách đã lưu. Chụp lại tên sản phẩm / kiểu in lúc lưu để thiết kế
--                      vẫn đọc được khi admin sửa hoặc xóa kiểu in, hoặc sản phẩm bị xóa.
--                      Cố ý KHÔNG đặt FK tới nguoiban / kieuin.
--   * lichsuthietke  : nhật ký thao tác (LUU | DOI_TEN | XOA | THEM_GIO).
--   An toàn để chạy nhiều lần.
-- =========================================================================

-- 1) Thiết kế khách đã lưu
IF OBJECT_ID('thietkeao_luu', 'U') IS NULL
BEGIN
    CREATE TABLE thietkeao_luu (
        id           INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang  NVARCHAR(100) NOT NULL,              -- = dangky.email
        tenthietke   NVARCHAR(100) NOT NULL,              -- tên khách đặt cho thiết kế
        masanpham    VARCHAR(50)   NOT NULL,              -- mã dòng nguoiban (đã gồm size) lúc lưu
        magoc        VARCHAR(50)   NULL,                  -- mã gốc (gộp mọi size) -> dùng lại với size khác
        tensanpham   NVARCHAR(100) NULL,
        hinhanh      NVARCHAR(255) NULL,
        tenin        NVARCHAR(30)  NULL,
        soin         VARCHAR(2)    NULL,
        mathietke    INT           NULL,                  -- kieuin.makieu
        tenkieuin    NVARCHAR(100) NULL,
        mauin        VARCHAR(7)    NULL,
        fontin       VARCHAR(30)   NULL,
        phiin        INT           NOT NULL CONSTRAINT DF_thietkeao_luu_phiin DEFAULT 0,
        ghichu       NVARCHAR(255) NULL,
        ngaytao      DATETIME      NOT NULL CONSTRAINT DF_thietkeao_luu_ngaytao DEFAULT GETDATE(),
        ngaycapnhat  DATETIME      NOT NULL CONSTRAINT DF_thietkeao_luu_ngaycn DEFAULT GETDATE(),
        CONSTRAINT CK_thietkeao_luu_noidung CHECK (tenin IS NOT NULL OR soin IS NOT NULL),
        CONSTRAINT FK_thietkeao_luu_dangky FOREIGN KEY (makhachhang) REFERENCES dangky(email) ON DELETE CASCADE
    );
    CREATE INDEX IX_thietkeao_luu_khach ON thietkeao_luu(makhachhang, id DESC);
END
GO

-- 2) Nhật ký thao tác thiết kế. mathietkeluu KHÔNG có FK để dòng "Xóa thiết kế" vẫn còn sau khi thiết kế bị xóa.
--    (Các lần ĐẶT HÀNG có in lấy thẳng từ bảng trangthai khi xem lịch sử, không ghi trùng vào đây.)
IF OBJECT_ID('lichsuthietke', 'U') IS NULL
BEGIN
    CREATE TABLE lichsuthietke (
        id           INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang  NVARCHAR(100) NOT NULL,
        mathietkeluu INT           NULL,                  -- thietkeao_luu.id (không FK)
        hanhdong     VARCHAR(20)   NOT NULL,              -- LUU | DOI_TEN | XOA | THEM_GIO
        tenthietke   NVARCHAR(100) NULL,
        masanpham    VARCHAR(50)   NULL,
        tensanpham   NVARCHAR(100) NULL,
        hinhanh      NVARCHAR(255) NULL,
        tenin        NVARCHAR(30)  NULL,
        soin         VARCHAR(2)    NULL,
        tenkieuin    NVARCHAR(100) NULL,
        mauin        VARCHAR(7)    NULL,
        fontin       VARCHAR(30)   NULL,
        phiin        INT           NOT NULL CONSTRAINT DF_lichsuthietke_phiin DEFAULT 0,
        ghichu       NVARCHAR(255) NULL,
        ngay         DATETIME      NOT NULL CONSTRAINT DF_lichsuthietke_ngay DEFAULT GETDATE(),
        CONSTRAINT CK_lichsuthietke_hanhdong CHECK (hanhdong IN ('LUU', 'DOI_TEN', 'XOA', 'THEM_GIO')),
        CONSTRAINT FK_lichsuthietke_dangky FOREIGN KEY (makhachhang) REFERENCES dangky(email) ON DELETE CASCADE
    );
    CREATE INDEX IX_lichsuthietke_khach ON lichsuthietke(makhachhang, id DESC);
END
GO

SELECT COUNT(*) AS so_thiet_ke_da_luu FROM thietkeao_luu;
SELECT COUNT(*) AS so_dong_lich_su FROM lichsuthietke;
GO


-- =========================================================================
-- PHẦN 17: BỔ SUNG CHO KHỚP CODE JAVA (phí vận chuyển / đặt cọc / ảnh đổi trả)
-- (ĐÃ BỎ các bảng giao hàng - shipper: ShipperProfile, PhanCongGiaoHang, LichSuGiaoHang, CODDoiSoat,
--  cột donhang.TrangThaiGiaoHang và 2 lệnh UPDATE đồng bộ nó.)
-- Mọi lệnh đều kiểm tra "chưa có mới tạo" nên chạy lại không lỗi.
-- =========================================================================
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
GO

-- 17.1) donhang: phí + phương thức vận chuyển (DonHangDAO.themDonHang ghi 2 cột này -> thiếu là "Đặt hàng thất bại")
IF COL_LENGTH('dbo.donhang', 'phivanchuyen') IS NULL
    ALTER TABLE dbo.donhang ADD phivanchuyen DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_donhang_phivanchuyen DEFAULT (0);
GO
IF COL_LENGTH('dbo.donhang', 'phuongthucvanchuyen') IS NULL
    ALTER TABLE dbo.donhang ADD phuongthucvanchuyen NVARCHAR(30) NOT NULL
        CONSTRAINT DF_donhang_phuongthucvanchuyen DEFAULT (N'STANDARD');
GO

-- Trạng thái dòng đơn trangthai.tinhtrang:
--   0 chờ xác nhận, 5 đã xác nhận, 1 đang giao, 4 đã giao (chờ khách xác nhận), 2 đã nhận, 3 hủy / hoàn trả.

-- 17.3) Thanh toán online: chọn thanh toán toàn bộ hoặc ĐẶT CỌC (ThanhToanOnlineDAO / ThanhToanKhachServlet)
IF COL_LENGTH('dbo.thanhtoan_online', 'hinhthuc') IS NULL
    ALTER TABLE dbo.thanhtoan_online ADD hinhthuc VARCHAR(10) NOT NULL
        CONSTRAINT DF_thanhtoan_hinhthuc DEFAULT 'TOANBO';
GO
IF COL_LENGTH('dbo.thanhtoan_online', 'tiledatcoc') IS NULL
    ALTER TABLE dbo.thanhtoan_online ADD tiledatcoc INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_thanhtoan_hinhthuc')
    ALTER TABLE dbo.thanhtoan_online ADD CONSTRAINT CK_thanhtoan_hinhthuc
        CHECK (hinhthuc = 'TOANBO' OR (hinhthuc = 'DATCOC' AND tiledatcoc BETWEEN 1 AND 99));
GO

-- 17.4) Đổi trả: ảnh sản phẩm lỗi khách đính kèm (DoiTraDAO / DoiTraServlet)
IF OBJECT_ID('dbo.doitra', 'U') IS NOT NULL AND COL_LENGTH('dbo.doitra', 'hinhanh') IS NULL
    ALTER TABLE dbo.doitra ADD hinhanh NVARCHAR(255) NULL;
GO

-- =========================================================================
-- PHẦN 18: HỒ SƠ KHÁCH HÀNG - ẢNH ĐẠI DIỆN + THỜI ĐIỂM CẬP NHẬT   (Hoàng Thanh Sơn)
-- Phục vụ: Trang cá nhân / Tùy chỉnh thông tin (khách) và Quản lý thông tin khách hàng (Admin, chỉ xem).
-- Chỉ THÊM 2 cột vào bảng dangky NẾU CHƯA CÓ - không xóa, không ghi đè dữ liệu. Chạy lại nhiều lần được.
-- Với database ĐANG DÙNG (đã có dữ liệu): KHÔNG chạy cả file này (đầu file có DROP TABLE) -
--   chỉ chạy file riêng migration_hoso_khachhang.sql (nội dung giống hệt phần này).
-- =========================================================================
USE datn;
GO

-- avatar: TÊN FILE ảnh đại diện (vd avatar_3f9c...e1.jpg), file nằm trong lodi_uploads/image và phục vụ qua /image/<tên file>. NULL = ảnh mặc định.
IF COL_LENGTH('dbo.dangky', 'avatar') IS NULL
    ALTER TABLE dbo.dangky ADD avatar NVARCHAR(255) NULL;
GO

-- updated_at: thời điểm khách cập nhật hồ sơ gần nhất (NULL = chưa cập nhật từ trang cá nhân).
IF COL_LENGTH('dbo.dangky', 'updated_at') IS NULL
    ALTER TABLE dbo.dangky ADD updated_at DATETIME2 NULL;
GO

-- =========================================================================
-- KIỂM TRA CUỐI (đứng SAU mọi phần tạo bảng / cột)
-- Kết quả RỖNG = database đã đủ bảng/cột cho code Java (đã bỏ các bảng/cột shipper khỏi danh sách; thietkein.mauao/mauchu được thêm ở PHẦN 21 cuối file)
-- =========================================================================
DECLARE @bang TABLE (ten SYSNAME);
INSERT @bang VALUES ('donhang'),('trangthai'),('giohang'),('dangky'),('nguoidung'),('nguoiban'),('khohang'),
 ('phieugiamgia'),('kieuin'),('thietkein'),('thietkeao_luu'),('lichsuthietke'),('flashsale'),('flashsale_sanpham'),
 ('phukien_thongtin'),('yeuthich'),('top_yeuthich'),('cauhinh_yeuthich'),('lichsudiem'),('doitra'),('khieunai'),
 ('thanhtoan_online'),('cauhinh_thanhtoan_online'),('banner'),('chat_hoithoai'),('chat_tinnhan'),('danhgia'),
 ('phieunhap'),('phieunhap_chitiet'),('calam'),('kiemtra_chatluong'),('nhanvienbanhang'),('luongnhanvienbanhang'),
 ('OTPLogin'),('baidang'),('baidang_sanpham'),('videosp'),('videosp_sanpham');
SELECT 'BANG THIEU' AS loai, ten AS chi_tiet FROM @bang WHERE OBJECT_ID('dbo.' + ten, 'U') IS NULL;

DECLARE @cot TABLE (bang SYSNAME, cot SYSNAME);
INSERT @cot VALUES
 ('donhang','phuongthucthanhtoan'),('donhang','phivanchuyen'),('donhang','phuongthucvanchuyen'),('donhang','tinhthanh'),
 ('donhang','magiamgia'),('donhang','sotiengiam'),('donhang','tongtiensaugiam'),('donhang','diemdung'),
 ('donhang','sotiengiamdiem'),('donhang','emailnhanvienbanhang'),
 ('trangthai','diemduoccong'),('trangthai','ngaynhan'),('trangthai','tenin'),
 ('trangthai','soin'),('trangthai','mathietke'),('trangthai','tenkieuin'),('trangthai','mauin'),('trangthai','fontin'),
 ('trangthai','phiin'),('trangthai','trangthaiin'),('trangthai','ghichuin'),('trangthai','maflash'),
 ('trangthai','maflashsp'),('trangthai','giagoc'),
 ('giohang','tenin'),('giohang','soin'),('giohang','mathietke'),('giohang','phiin'),
 ('dangky','diem'),('dangky','trangthai'),('dangky','avatar'),('dangky','updated_at'),
 ('thanhtoan_online','hinhthuc'),('thanhtoan_online','tiledatcoc'),('doitra','hinhanh');
SELECT 'COT THIEU' AS loai, bang + '.' + cot AS chi_tiet FROM @cot
WHERE OBJECT_ID('dbo.' + bang, 'U') IS NOT NULL AND COL_LENGTH('dbo.' + bang, cot) IS NULL;
GO

-- =========================================================================
-- DỮ LIỆU MẪU: 1 tài khoản khách hàng để thử (chỉ thêm khi chưa có)
-- =========================================================================
INSERT INTO dangky (email, hoten, matkhau, sodienthoai, diachi)
SELECT N'khach1@gmail.com', N'Nguyễn Văn A', N'123456', '0912345678', N'Hà Nội'
WHERE NOT EXISTS (SELECT 1 FROM dangky WHERE LOWER(email) = LOWER(N'khach1@gmail.com'));
GO

-- =========================================================================
-- PHẦN 19: ĐỐI CHIẾU SỐ LIỆU "BÁO CÁO TỶ LỆ ĐƠN HÀNG"   (Hoàng Thanh Sơn)
-- CHỈ CÓ SELECT: không INSERT/UPDATE/DELETE, không đổi cấu trúc. KHÔNG BẮT BUỘC phải chạy:
-- chức năng báo cáo chạy được mà không cần SQL nào; phần này chỉ để tự kiểm tra lại số trên trang báo cáo.
-- Chạy từng khối (bôi đen rồi F5). (Database mới tạo từ file này chưa có đơn hàng nên các khối trả về rỗng.)
-- =========================================================================
USE datn;
GO


-- 1) Các trạng thái đơn đang có thực tế trong database (mỗi dòng = 1 sản phẩm/size của 1 đơn)
--    0 = Chờ xác nhận | 5 = Đã xác nhận | 1 = Đang giao | 4 = Đã giao (chờ khách xác nhận) | 2 = Đã nhận | 3 = Hủy / Hoàn trả
--    Nếu thấy giá trị khác (hoặc NULL) thì đơn chứa dòng đó sẽ được xếp vào nhóm "Khác".
SELECT tinhtrang, COUNT(*) AS so_dong FROM trangthai GROUP BY tinhtrang ORDER BY tinhtrang;
GO

-- 2) Dòng trangthai không gắn với đơn nào (dữ liệu cũ) - không được tính vào báo cáo
SELECT COUNT(*) AS dong_khong_co_don FROM trangthai WHERE madonhang IS NULL;
GO

-- 3) Đơn hàng của từng năm / tháng (để biết nên chọn khoảng thời gian nào)
SELECT YEAR(ngaydat) AS nam, MONTH(ngaydat) AS thang, COUNT(*) AS so_don
FROM donhang WHERE ngaydat IS NOT NULL
GROUP BY YEAR(ngaydat), MONTH(ngaydat) ORDER BY nam, thang;
GO

-- 4) ĐỐI CHIẾU với giao diện: đổi @tu / @den theo khoảng đang xem (ĐẦU bao gồm, CUỐI không bao gồm).
--    Ví dụ cả tháng 11/2026: @tu = '2026-11-01', @den = '2026-12-01'. Một ngày: '2026-11-15' -> '2026-11-16'.
DECLARE @tu DATETIME = '2026-11-01', @den DATETIME = '2026-12-01';

WITH dong AS (
  SELECT d.madonhang, COUNT(t.matrangthai) AS so_dong,
         SUM(CASE WHEN t.tinhtrang = 0 THEN 1 ELSE 0 END) AS n0,
         SUM(CASE WHEN t.tinhtrang = 1 THEN 1 ELSE 0 END) AS n1,
         SUM(CASE WHEN t.tinhtrang = 2 THEN 1 ELSE 0 END) AS n2,
         SUM(CASE WHEN t.tinhtrang = 3 THEN 1 ELSE 0 END) AS n3,
         SUM(CASE WHEN t.tinhtrang = 4 THEN 1 ELSE 0 END) AS n4
  FROM donhang d
  LEFT JOIN trangthai t ON t.madonhang = d.madonhang
  WHERE d.ngaydat >= @tu AND d.ngaydat < @den
  GROUP BY d.madonhang                       -- 1 dòng / đơn => không đếm trùng
), pl AS (
  SELECT CASE WHEN so_dong = 0 THEN 'KHAC'
              WHEN n0 + n1 + n2 + n3 + n4 <> so_dong THEN 'KHAC'
              WHEN n3 = so_dong THEN 'HUY'
              WHEN n0 + n1 + n4 > 0 THEN 'DANG_XU_LY'
              ELSE 'THANH_CONG' END AS nhom
  FROM dong
)
SELECT nhom, COUNT(*) AS so_don FROM pl GROUP BY nhom ORDER BY nhom;
-- (nhóm LOI không xuất hiện vì hệ thống không có trạng thái lỗi cho đơn hàng)
-- (Lưu ý: dòng có tinhtrang = 5 "Đã xác nhận" hiện rơi vào nhóm KHAC ở truy vấn này; muốn tính là đang xử lý thì thêm n5.)

-- Tổng số đơn của khoảng đó: PHẢI bằng tổng các nhóm ở bảng kết quả ngay trên
SELECT COUNT(*) AS tong_don FROM donhang WHERE ngaydat >= @tu AND ngaydat < @den;
GO

-- =========================================================================
-- PHẦN 20: ĐỐI CHIẾU "TỔNG HỢP ĐỒNG PHỤC THEO SIZE"   (Hoàng Thanh Sơn)
-- CHỈ CÓ SELECT: không INSERT/UPDATE/DELETE, không đổi cấu trúc. KHÔNG BẮT BUỘC phải chạy.
--
-- Nguồn số liệu: bảng nguoiban - mỗi SIZE của một mẫu là MỘT DÒNG (masanpham riêng, cùng magoc),
-- soluongsanpham là tồn kho của size đó. Phụ kiện (danhmuc = N'Phụ kiện', kichco = 'FREE') không có size nên không tính.
-- Mẫu sản phẩm = magoc (thiếu magoc thì dùng masanpham); size được chuẩn hóa bằng LTRIM/RTRIM/UPPER.
-- khohang chỉ dùng để đối chiếu (khối 6), không cộng vào tồn kho.
-- =========================================================================
USE datn;
GO

-- 1) Các size thực tế đang có (chính là các cột của bảng), số dòng và tổng số lượng từng size
SELECT UPPER(LTRIM(RTRIM(ISNULL(kichco, '')))) AS size, COUNT(*) AS so_dong, SUM(ISNULL(soluongsanpham, 0)) AS tong
FROM nguoiban
WHERE ISNULL(danhmuc, '') <> N'Phụ kiện'
GROUP BY UPPER(LTRIM(RTRIM(ISNULL(kichco, ''))))
ORDER BY size;
GO

-- 2) Ma trận dạng dòng: mỗi (mẫu, size) một dòng - đối chiếu từng ô của bảng
SELECT ISNULL(NULLIF(LTRIM(RTRIM(magoc)), ''), masanpham) AS ma_mau,
       MIN(tensanpham) AS ten_san_pham,
       UPPER(LTRIM(RTRIM(ISNULL(kichco, '')))) AS size,
       SUM(ISNULL(soluongsanpham, 0)) AS so_luong,
       COUNT(*) AS so_dong                       -- > 1 nghĩa là trùng (mẫu, size): trang đã cộng gộp và có ghi chú
FROM nguoiban
WHERE ISNULL(danhmuc, '') <> N'Phụ kiện'
GROUP BY ISNULL(NULLIF(LTRIM(RTRIM(magoc)), ''), masanpham), UPPER(LTRIM(RTRIM(ISNULL(kichco, ''))))
ORDER BY ma_mau, size;
GO

-- 3) Tổng tồn kho từng mẫu + số mẫu + tổng tồn
SELECT ISNULL(NULLIF(LTRIM(RTRIM(magoc)), ''), masanpham) AS ma_mau, MIN(tensanpham) AS ten_san_pham,
       SUM(ISNULL(soluongsanpham, 0)) AS tong_ton
FROM nguoiban
WHERE ISNULL(danhmuc, '') <> N'Phụ kiện'
GROUP BY ISNULL(NULLIF(LTRIM(RTRIM(magoc)), ''), masanpham)
ORDER BY ten_san_pham, ma_mau;

SELECT COUNT(DISTINCT ISNULL(NULLIF(LTRIM(RTRIM(magoc)), ''), masanpham)) AS so_mau,
       SUM(ISNULL(soluongsanpham, 0)) AS tong_ton_kho
FROM nguoiban
WHERE ISNULL(danhmuc, '') <> N'Phụ kiện';
GO

-- 4) Số biến thể (mẫu x size) còn hàng / hết hàng
SELECT SUM(CASE WHEN t.so_luong > 0 THEN 1 ELSE 0 END) AS bien_the_con_hang,
       SUM(CASE WHEN t.so_luong <= 0 THEN 1 ELSE 0 END) AS bien_the_het_hang
FROM (SELECT ISNULL(NULLIF(LTRIM(RTRIM(magoc)), ''), masanpham) AS ma_mau,
             UPPER(LTRIM(RTRIM(ISNULL(kichco, '')))) AS size,
             SUM(ISNULL(soluongsanpham, 0)) AS so_luong
      FROM nguoiban
      WHERE ISNULL(danhmuc, '') <> N'Phụ kiện'
      GROUP BY ISNULL(NULLIF(LTRIM(RTRIM(magoc)), ''), masanpham), UPPER(LTRIM(RTRIM(ISNULL(kichco, ''))))) t;
GO

-- 5) Dòng dữ liệu bất thường
SELECT masanpham, magoc, tensanpham, kichco, soluongsanpham,
       CASE WHEN soluongsanpham IS NULL THEN N'Chưa có số lượng'
            WHEN soluongsanpham < 0 THEN N'Số lượng âm'
            WHEN LTRIM(RTRIM(ISNULL(kichco, ''))) = '' THEN N'Chưa ghi size' END AS van_de
FROM nguoiban
WHERE ISNULL(danhmuc, '') <> N'Phụ kiện'
  AND (soluongsanpham IS NULL OR soluongsanpham < 0 OR LTRIM(RTRIM(ISNULL(kichco, ''))) = '');
GO

-- 6) Lệch giữa Quản lý sản phẩm (nguoiban.soluongsanpham) và Kho hàng (khohang.soluongton)
--    Lệch là bình thường nếu từng giảm số lượng ở trang "Quản lý size" (code chỉ đồng bộ kho khi TĂNG).
SELECT n.masanpham, n.tensanpham, n.kichco, n.soluongsanpham AS ton_quan_ly_san_pham, k.ton AS ton_kho_hang
FROM nguoiban n
LEFT JOIN (SELECT masanpham, SUM(ISNULL(soluongton, 0)) AS ton FROM khohang GROUP BY masanpham) k ON k.masanpham = n.masanpham
WHERE ISNULL(n.danhmuc, '') <> N'Phụ kiện'
  AND (k.masanpham IS NULL OR k.ton <> ISNULL(n.soluongsanpham, 0))
ORDER BY n.tensanpham, n.masanpham;
GO


IF OBJECT_ID('baidang', 'U') IS NULL
BEGIN
    CREATE TABLE baidang (
        id            INT IDENTITY(1,1) PRIMARY KEY,
        tieude        NVARCHAR(200) NOT NULL,
        tomtat        NVARCHAR(400) NULL,                 -- mô tả ngắn hiện trên thẻ bài (trống = tự lấy đầu nội dung)
        noidung       NVARCHAR(MAX) NOT NULL,             -- nội dung đầy đủ (văn bản thường, xuống dòng giữ nguyên)
        hinhanh       NVARCHAR(200) NULL,                 -- tên file ảnh (ImageStorage), có thể không có ảnh
        dang          BIT NOT NULL DEFAULT 1,             -- 1 = đã đăng, 0 = nháp (chưa đăng)
        hien_trangchu BIT NOT NULL DEFAULT 0,
        hien_sanpham  BIT NOT NULL DEFAULT 0,
        thutu         INT NOT NULL DEFAULT 0,             -- nhỏ hiện trước (cùng thứ tự thì bài mới hơn hiện trước)
        ngaytao       DATETIME NOT NULL DEFAULT GETDATE(),
        ngaycapnhat   DATETIME NULL
    );
    CREATE INDEX IX_baidang_hienthi ON baidang(dang, hien_trangchu, hien_sanpham, thutu);
END
GO

-- Gắn bài đăng vào sản phẩm theo TÊN sản phẩm (mỗi size là 1 dòng riêng trong bảng nguoidung,
-- nên gắn theo tên để bài hiện ở mọi size của cùng 1 sản phẩm). Xóa bài thì xóa luôn các dòng gắn.
IF OBJECT_ID('baidang_sanpham', 'U') IS NULL
BEGIN
    CREATE TABLE baidang_sanpham (
        baidang_id INT NOT NULL,
        tensanpham NVARCHAR(200) NOT NULL,
        CONSTRAINT PK_baidang_sanpham PRIMARY KEY (baidang_id, tensanpham),
        CONSTRAINT FK_baidang_sanpham_baidang FOREIGN KEY (baidang_id) REFERENCES baidang(id) ON DELETE CASCADE
    );
    CREATE INDEX IX_baidang_sanpham_ten ON baidang_sanpham(tensanpham);
END
GO

SELECT * FROM baidang ORDER BY thutu, id DESC;
GO

-- =========================================================================
-- VIDEO GIỚI THIỆU SẢN PHẨM (đăng video: YouTube hoặc file tải lên)   (nguồn: migration_video.sql)
--   * videosp          : 1 dòng = 1 video (dang = 1 đã đăng, 0 = nháp; hien_trangchu / hien_sanpham = nơi hiển thị)
--   * videosp_sanpham  : gắn video vào sản phẩm theo TÊN sản phẩm (hiện ở mọi size). Xóa video thì xóa luôn các dòng gắn.
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('dbo.videosp', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.videosp (
        id             INT IDENTITY(1,1) PRIMARY KEY,
        tieude         NVARCHAR(200) NOT NULL,
        mota           NVARCHAR(500) NULL,
        loai           VARCHAR(10)   NOT NULL,                 -- youtube | file
        nguon          VARCHAR(255)  NOT NULL,                 -- youtube: ID 11 ký tự | file: tên file trong thư mục upload video
        hinhanh        NVARCHAR(255) NULL,                     -- ảnh bìa (tên file trong thư mục ảnh), NULL = dùng ảnh mặc định
        dang           BIT           NOT NULL CONSTRAINT DF_videosp_dang DEFAULT 1,           -- 1 = đã đăng, 0 = nháp
        hien_trangchu  BIT           NOT NULL CONSTRAINT DF_videosp_trangchu DEFAULT 0,
        hien_sanpham   BIT           NOT NULL CONSTRAINT DF_videosp_sanpham DEFAULT 0,
        thutu          INT           NOT NULL CONSTRAINT DF_videosp_thutu DEFAULT 0,
        ngaytao        DATETIME      NOT NULL CONSTRAINT DF_videosp_ngaytao DEFAULT GETDATE(),
        ngaycapnhat    DATETIME      NOT NULL CONSTRAINT DF_videosp_ngaycapnhat DEFAULT GETDATE(),
        CONSTRAINT CK_videosp_loai CHECK (loai IN ('youtube', 'file'))
    );
    CREATE INDEX IX_videosp_dang ON dbo.videosp(dang, thutu);
END
GO

IF OBJECT_ID('dbo.videosp_sanpham', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.videosp_sanpham (
        videosp_id  INT           NOT NULL,
        tensanpham  NVARCHAR(100) NOT NULL,                    -- theo TÊN sản phẩm (nguoidung.tensanpham) nên hiện ở mọi size
        CONSTRAINT PK_videosp_sanpham PRIMARY KEY (videosp_id, tensanpham),
        CONSTRAINT FK_videosp_sanpham_video FOREIGN KEY (videosp_id) REFERENCES dbo.videosp(id) ON DELETE CASCADE
    );
    CREATE INDEX IX_videosp_sanpham_ten ON dbo.videosp_sanpham(tensanpham);
END
GO

SELECT COUNT(*) AS so_video FROM dbo.videosp;
GO

SELECT * FROM dangky;
GO


-- =========================================================================================
-- SQL BỔ SUNG: THIẾT KẾ MÀU ÁO + NHÀ PHÂN PHỐI        Database: datn
-- Mọi lệnh đều kiểm tra tồn tại nên chạy lại vẫn an toàn.
--
-- PHẦN A  Thiết kế màu áo:
--   + bảng thietkemauao (khách lưu thiết kế màu + logo)
--   + cột giohang / trangthai: matkmau, phimau, motamau            (bản chụp màu khi mua)
--   + cột trangthai: trangthaimau, ghichumau, ngayduyetmau          (QTV duyệt / từ chối đơn)
--   + 6 dòng áo nền "Áo thiết kế riêng" TKMAU-S/M/L/XL/XXL/XXXL (nguoiban + khohang)
-- PHẦN B  Nhà phân phối:
--   + bảng nhaphanphoi (+ 6 hãng mẫu), cột khohang.manhaphanphoi, phieunhap.manhaphanphoi, 2 trigger tự liên kết
-- Yêu cầu có sẵn: cột in của giohang / trangthai (PHẦN in áo ở trên) và các bảng nguoiban, khohang, giohang, trangthai.
-- =========================================================================================

-- ################################ PHẦN A: THIẾT KẾ MÀU ÁO ################################
-- ######## migration_thietkemau.sql ########
--   * KHÁCH HÀNG: menu "Thiết kế màu áo" -> /thietkemauao
--       Chọn màu từng bộ phận: THÂN, TAY, CỔ, BO TAY, VIỀN, HỌA TIẾT (kiểu + màu), nhập MÃ HEX (#RRGGBB),
--       tải LOGO (vị trí + cỡ). Xem trước trực tiếp, lưu / sửa / xóa thiết kế của mình.
--   * QUẢN TRỊ VIÊN: menu "Thiết kế màu áo" -> /quanlythietkemauao: xem thiết kế khách đã lưu + duyệt / từ chối kèm ghi chú.
USE datn
GO

IF OBJECT_ID('thietkemauao', 'U') IS NULL
BEGIN
    CREATE TABLE thietkemauao (
        mathietke    INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang  VARCHAR(100)  NOT NULL,                          -- email khách (giống giohang / yeuthich)
        tenthietke   NVARCHAR(100) NOT NULL,
        mauthan      VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu THÂN áo, dạng #RRGGBB
        mautay       VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu TAY áo
        mauco        VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu CỔ áo
        maubotay     VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu BO TAY
        mauvien      VARCHAR(7)    NOT NULL DEFAULT '#0D0D0E',        -- màu VIỀN (gấu áo, đường may vai)
        mauhoatiet   VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu HỌA TIẾT
        kieuhoatiet  VARCHAR(20)   NOT NULL DEFAULT 'none',           -- none | socdoc | socngang | chambi | cheo | caro
        logo         NVARCHAR(255) NULL,                              -- tên file logo trong thư mục upload (xem ImageStorage), NULL = không logo
        vitrilogo    VARCHAR(20)   NOT NULL DEFAULT 'nguc-trai',      -- nguc-trai | nguc-phai | giua-nguc | tay-trai
        cologo       VARCHAR(1)    NOT NULL DEFAULT 'M',              -- S | M | L
        ghichu       NVARCHAR(255) NULL,                              -- ghi chú của khách
        trangthai    TINYINT       NOT NULL DEFAULT 0,                -- 0 = Mới, 1 = Đã duyệt, 2 = Từ chối
        ghichuadmin  NVARCHAR(255) NULL,                              -- phản hồi của admin
        ngaytao      DATETIME      NOT NULL DEFAULT GETDATE(),
        ngaycapnhat  DATETIME      NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_tkmau_than   CHECK (mauthan    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_tay    CHECK (mautay     LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_co     CHECK (mauco      LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_botay  CHECK (maubotay   LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_vien   CHECK (mauvien    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_hoatiet CHECK (mauhoatiet LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_kieu   CHECK (kieuhoatiet IN ('none','socdoc','socngang','chambi','cheo','caro')),
        CONSTRAINT CK_tkmau_vitri  CHECK (vitrilogo  IN ('nguc-trai','nguc-phai','giua-nguc','tay-trai')),
        CONSTRAINT CK_tkmau_cologo CHECK (cologo     IN ('S','M','L')),
        CONSTRAINT CK_tkmau_tt     CHECK (trangthai  IN (0,1,2))
    );
    CREATE INDEX IX_tkmau_khach ON thietkemauao (makhachhang, ngaycapnhat DESC);
    CREATE INDEX IX_tkmau_trangthai ON thietkemauao (trangthai);
END
GO

SELECT * FROM thietkemauao;
GO

-- ######## migration_thietkemau_muahang.sql ########
-- MUA ÁO THIẾT KẾ MÀU (khách đặt mua áo đã thiết kế ở /thietkemauao)
--   * Áo thiết kế riêng là hàng "áo nền" (danhmuc = N'Áo thiết kế riêng', mã TKMAU-S / M / L / XL / XXL / XXXL) trong nguoiban:
--     có giá, tồn kho, size => giỏ hàng, đặt hàng, trừ / hoàn kho, doanh thu chạy luôn.
--     Áo nền KHÔNG hiện ở trang bán hàng (nguoidungdao.sp() đã loại), chỉ hiện ở trang Quản lý sản phẩm / kho.
--   * Màu / logo khách chọn được CHỤP LẠI (motamau) lúc bỏ vào giỏ và lúc đặt đơn.

-- 1) Giỏ hàng + dòng đơn hàng: thêm thông tin thiết kế màu
IF COL_LENGTH('giohang', 'matkmau') IS NULL
    ALTER TABLE giohang ADD matkmau INT NULL;            -- thietkemauao.mathietke (KHÔNG khóa ngoại: xóa thiết kế không được làm mất đơn)
IF COL_LENGTH('giohang', 'phimau') IS NULL
    ALTER TABLE giohang ADD phimau INT NOT NULL CONSTRAINT DF_giohang_phimau DEFAULT 0;   -- phí thiết kế / áo, ĐÃ nằm trong giaban
IF COL_LENGTH('giohang', 'motamau') IS NULL
    ALTER TABLE giohang ADD motamau NVARCHAR(600) NULL;  -- bản chụp màu từng bộ phận + họa tiết + logo (xem model.MauAoChup)
GO

IF COL_LENGTH('trangthai', 'matkmau') IS NULL
    ALTER TABLE trangthai ADD matkmau INT NULL;
IF COL_LENGTH('trangthai', 'phimau') IS NULL
    ALTER TABLE trangthai ADD phimau INT NOT NULL CONSTRAINT DF_trangthai_phimau DEFAULT 0;
IF COL_LENGTH('trangthai', 'motamau') IS NULL
    ALTER TABLE trangthai ADD motamau NVARCHAR(600) NULL;
GO

-- 2) Áo nền "Áo thiết kế riêng" (6 size). Giá nền 250.000đ, tồn 1000 / size: đổi ở trang Quản lý sản phẩm.
--    magoc = NULL để áo nền không lọt vào Flash Sale / Top yêu thích / báo cáo mẫu áo.
DECLARE @homnay DATE = CAST(GETDATE() AS DATE);
INSERT INTO nguoiban (masanpham, magoc, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai, danhmuc)
SELECT v.ma, NULL, N'Áo thiết kế riêng', 'default.png', 1000, v.size, 250000, @homnay, '1', N'Áo thiết kế riêng'
FROM (VALUES ('TKMAU-S', 'S'), ('TKMAU-M', 'M'), ('TKMAU-L', 'L'), ('TKMAU-XL', 'XL'), ('TKMAU-XXL', 'XXL'), ('TKMAU-XXXL', 'XXXL')) AS v(ma, size)
WHERE NOT EXISTS (SELECT 1 FROM nguoiban n WHERE n.masanpham = v.ma);

INSERT INTO khohang (masanpham, soluongnhap, soluongton, vitri, nhacungcap)
SELECT n.masanpham, 1000, 1000, N'Kho áo thiết kế', N'Nhập mẫu'
FROM nguoiban n
WHERE n.masanpham IN ('TKMAU-S', 'TKMAU-M', 'TKMAU-L', 'TKMAU-XL', 'TKMAU-XXL', 'TKMAU-XXXL')
  AND NOT EXISTS (SELECT 1 FROM khohang k WHERE k.masanpham = n.masanpham);
GO

SELECT masanpham, tensanpham, kichco, giasanpham, soluongsanpham, danhmuc FROM nguoiban WHERE danhmuc = N'Áo thiết kế riêng';
SELECT 'giohang' AS bang, COL_LENGTH('giohang', 'motamau') AS cot_motamau, 'trangthai' AS bang2, COL_LENGTH('trangthai', 'motamau') AS cot_motamau2;
GO

-- ######## migration_thietkemau_duyetdon.sql ########
-- QTV DUYỆT ĐƠN ÁO THIẾT KẾ -> mới đẩy sang Quản lý đơn hàng (cập nhật trạng thái)
--   Luồng:  Khách đặt mua áo thiết kế
--             -> dòng đơn có trangthaimau = 0 (CHỜ QTV DUYỆT): chưa hiện ở trang Cập nhật trạng thái / In áo theo yêu cầu
--             -> QTV duyệt ở trang "Thiết kế màu áo"  => trangthaimau = 1: đơn hiện ở Cập nhật trạng thái như đơn thường
--             -> QTV từ chối (bắt buộc ghi lý do)     => trangthaimau = 2: đơn tự HỦY, hoàn kho / điểm / mã giảm giá, khách thấy lý do
--   trangthaimau = NULL: dòng đơn bình thường (không phải áo thiết kế), không bị ảnh hưởng.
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

-- ################################ PHẦN B: NHÀ PHÂN PHỐI ################################
-- QUẢN LÝ NHÀ PHÂN PHỐI ÁO (hãng: Nike, Adidas, Puma, ...)
--   Luồng QUẢN LÝ SẢN PHẨM (vai trò QUANLY). Trang: /quanlynhaphanphoi (tab "Nhà phân phối" cạnh tab "Nhập hàng").
--   LIÊN KẾT VỚI KHO HÀNG:
--     - khohang.manhaphanphoi    : dòng kho do nhà phân phối nào cung cấp  (khóa ngoại, xóa NPP -> về NULL)
--     - phieunhap.manhaphanphoi  : phiếu nhập hàng của nhà phân phối nào    (khóa ngoại, xóa NPP -> về NULL)
--     - Cột chữ khohang.nhacungcap / phieunhap.nhacungcap VẪN GIỮ NGUYÊN để các trang cũ chạy như trước.
--     - 2 trigger tự gắn manhaphanphoi khi tên nhà cung cấp gõ vào TRÙNG tên một nhà phân phối
--       (không phân biệt hoa thường). Trigger KHÔNG đụng tới số lượng nên không gây lỗi cộng đôi tồn kho.
USE datn;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF OBJECT_ID('dbo.nhaphanphoi', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.nhaphanphoi (
        manhaphanphoi   INT IDENTITY(1,1) PRIMARY KEY,
        tennhaphanphoi  NVARCHAR(100) NOT NULL,                 -- tên hiển thị, vd "Nike Vietnam"; TRÙNG với khohang.nhacungcap
        thuonghieu      NVARCHAR(100) NOT NULL,                 -- hãng áo: Nike, Adidas, Puma...
        quocgia         NVARCHAR(100) NULL,
        nguoilienhe     NVARCHAR(100) NULL,
        sodienthoai     VARCHAR(20)   NULL,
        email           NVARCHAR(100) NULL,
        diachi          NVARCHAR(255) NULL,
        website         NVARCHAR(150) NULL,
        ghichu          NVARCHAR(500) NULL,
        trangthai       NVARCHAR(20)  NOT NULL CONSTRAINT DF_nhaphanphoi_trangthai DEFAULT N'Hợp tác',   -- Hợp tác | Tạm ngừng
        ngaytao         DATETIME      NOT NULL CONSTRAINT DF_nhaphanphoi_ngaytao DEFAULT GETDATE(),
        ngaycapnhat     DATETIME      NULL,
        CONSTRAINT UQ_nhaphanphoi_ten UNIQUE (tennhaphanphoi),
        CONSTRAINT CK_nhaphanphoi_trangthai CHECK (trangthai IN (N'Hợp tác', N'Tạm ngừng'))
    );
    CREATE INDEX IX_nhaphanphoi_thuonghieu ON dbo.nhaphanphoi(thuonghieu);
END
GO

-- Dữ liệu mẫu: chỉ ghi thông tin công khai của hãng, các ô liên hệ để trống cho cửa hàng tự điền.
INSERT INTO dbo.nhaphanphoi (tennhaphanphoi, thuonghieu, quocgia, website, ghichu)
SELECT v.ten, v.hang, v.quocgia, v.web, v.ghichu
FROM (VALUES
    (N'Nike',        N'Nike',        N'Hoa Kỳ',   N'https://www.nike.com',       N'Áo đấu, áo tập, áo thun thể thao'),
    (N'Adidas',      N'Adidas',      N'Đức',      N'https://www.adidas.com',     N'Áo đấu CLB và đội tuyển'),
    (N'Puma',        N'Puma',        N'Đức',      N'https://www.puma.com',       N'Áo đấu, áo tập'),
    (N'Umbro',       N'Umbro',       N'Anh',      N'https://www.umbro.com',      NULL),
    (N'New Balance', N'New Balance', N'Hoa Kỳ',   N'https://www.newbalance.com', NULL),
    (N'Kappa',       N'Kappa',       N'Ý',        N'https://www.kappa.com',      NULL)
) AS v(ten, hang, quocgia, web, ghichu)
WHERE NOT EXISTS (SELECT 1 FROM dbo.nhaphanphoi n WHERE n.tennhaphanphoi = v.ten);
GO

-- ---------- Liên kết KHO HÀNG ----------
IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL AND COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NULL
BEGIN
    ALTER TABLE dbo.khohang ADD manhaphanphoi INT NULL;
END
GO

IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_khohang_nhaphanphoi')
BEGIN
    ALTER TABLE dbo.khohang ADD CONSTRAINT FK_khohang_nhaphanphoi
        FOREIGN KEY (manhaphanphoi) REFERENCES dbo.nhaphanphoi(manhaphanphoi) ON DELETE SET NULL;
END
GO

IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_khohang_nhaphanphoi' AND object_id = OBJECT_ID('dbo.khohang'))
BEGIN
    CREATE INDEX IX_khohang_nhaphanphoi ON dbo.khohang(manhaphanphoi);
END
GO

-- ---------- Liên kết PHIẾU NHẬP (nếu đã có bảng phieunhap) ----------
IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL AND COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NULL
BEGIN
    ALTER TABLE dbo.phieunhap ADD manhaphanphoi INT NULL;
END
GO

IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_phieunhap_nhaphanphoi')
BEGIN
    ALTER TABLE dbo.phieunhap ADD CONSTRAINT FK_phieunhap_nhaphanphoi
        FOREIGN KEY (manhaphanphoi) REFERENCES dbo.nhaphanphoi(manhaphanphoi) ON DELETE SET NULL;
END
GO

IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_phieunhap_nhaphanphoi' AND object_id = OBJECT_ID('dbo.phieunhap'))
BEGIN
    CREATE INDEX IX_phieunhap_nhaphanphoi ON dbo.phieunhap(manhaphanphoi);
END
GO

-- ---------- Gắn dữ liệu CŨ: tên nhà cung cấp trùng tên nhà phân phối ----------
-- (dùng EXEC để cột manhaphanphoi vừa thêm ở batch trên được biên dịch đúng)
IF COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NOT NULL
    EXEC(N'UPDATE k SET k.manhaphanphoi = n.manhaphanphoi
           FROM dbo.khohang k JOIN dbo.nhaphanphoi n ON LOWER(LTRIM(RTRIM(k.nhacungcap))) = LOWER(n.tennhaphanphoi)
           WHERE k.manhaphanphoi IS NULL');
GO
IF COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NOT NULL
    EXEC(N'UPDATE p SET p.manhaphanphoi = n.manhaphanphoi
           FROM dbo.phieunhap p JOIN dbo.nhaphanphoi n ON LOWER(LTRIM(RTRIM(p.nhacungcap))) = LOWER(n.tennhaphanphoi)
           WHERE p.manhaphanphoi IS NULL');
GO

-- ---------- Trigger tự liên kết khi gõ tên nhà cung cấp ở Kho hàng / Nhập hàng ----------
IF COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NOT NULL
BEGIN
    IF OBJECT_ID('dbo.trg_khohang_nhaphanphoi', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_khohang_nhaphanphoi;
    EXEC(N'
    CREATE TRIGGER dbo.trg_khohang_nhaphanphoi ON dbo.khohang AFTER INSERT, UPDATE AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL(OBJECT_ID(''dbo.trg_khohang_nhaphanphoi'')) > 1 RETURN;
        -- Chỉ xử lý khi tên nhà cung cấp được ghi/sửa; nếu người dùng đã chọn sẵn mã NPP thì giữ nguyên.
        IF NOT UPDATE(nhacungcap) RETURN;
        IF UPDATE(manhaphanphoi)
            AND EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON d.makho = i.makho
                        WHERE ISNULL(i.manhaphanphoi, 0) <> ISNULL(d.manhaphanphoi, 0)) RETURN;
        UPDATE k SET k.manhaphanphoi = (SELECT TOP 1 n.manhaphanphoi FROM dbo.nhaphanphoi n
                                        WHERE LOWER(n.tennhaphanphoi) = LOWER(LTRIM(RTRIM(i.nhacungcap))))
        FROM dbo.khohang k JOIN inserted i ON i.makho = k.makho;
    END');
END
GO

IF COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NOT NULL
BEGIN
    IF OBJECT_ID('dbo.trg_phieunhap_nhaphanphoi', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_phieunhap_nhaphanphoi;
    EXEC(N'
    CREATE TRIGGER dbo.trg_phieunhap_nhaphanphoi ON dbo.phieunhap AFTER INSERT AS
    BEGIN
        SET NOCOUNT ON;
        UPDATE p SET p.manhaphanphoi = (SELECT TOP 1 n.manhaphanphoi FROM dbo.nhaphanphoi n
                                        WHERE LOWER(n.tennhaphanphoi) = LOWER(LTRIM(RTRIM(i.nhacungcap))))
        FROM dbo.phieunhap p JOIN inserted i ON i.maphieunhap = p.maphieunhap
        WHERE p.manhaphanphoi IS NULL;
    END');
END
GO

-- Kiểm tra nhanh
SELECT n.manhaphanphoi, n.tennhaphanphoi, n.thuonghieu, n.trangthai,
       (SELECT COUNT(*) FROM dbo.khohang k WHERE k.manhaphanphoi = n.manhaphanphoi) AS so_dong_kho
FROM dbo.nhaphanphoi n ORDER BY n.manhaphanphoi;
GO

-- ======================== KIỂM TRA SAU KHI CHẠY (đều phải ra kết quả) ========================
SELECT 'thietkemauao' AS doi_tuong, CASE WHEN OBJECT_ID('dbo.thietkemauao','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END AS ket_qua
UNION ALL SELECT 'nhaphanphoi', CASE WHEN OBJECT_ID('dbo.nhaphanphoi','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'giohang.matkmau/phimau/motamau', CASE WHEN COL_LENGTH('giohang','matkmau') IS NOT NULL AND COL_LENGTH('giohang','phimau') IS NOT NULL AND COL_LENGTH('giohang','motamau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'trangthai.matkmau/phimau/motamau', CASE WHEN COL_LENGTH('trangthai','matkmau') IS NOT NULL AND COL_LENGTH('trangthai','phimau') IS NOT NULL AND COL_LENGTH('trangthai','motamau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'trangthai.trangthaimau/ghichumau/ngayduyetmau', CASE WHEN COL_LENGTH('trangthai','trangthaimau') IS NOT NULL AND COL_LENGTH('trangthai','ghichumau') IS NOT NULL AND COL_LENGTH('trangthai','ngayduyetmau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'khohang.manhaphanphoi', CASE WHEN COL_LENGTH('khohang','manhaphanphoi') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'phieunhap.manhaphanphoi', CASE WHEN COL_LENGTH('phieunhap','manhaphanphoi') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'ao nen TKMAU (can 6 dong)', CAST((SELECT COUNT(*) FROM nguoiban WHERE masanpham LIKE 'TKMAU-%') AS NVARCHAR(10));
GO

-- =========================================================================
-- PHẦN 21: BỔ SUNG CÒN THIẾU THEO CODE JAVA   (đối chiếu từ ThietKeInDAO, VerifyRegisterOTPServlet, CapNhatTrangThaiDAO)
--   21.1  thietkein.mauao / mauchu : ThietKeInDAO thêm + sửa 2 cột này (thiếu là lỗi "Invalid column name")
--   21.2  OTPLogin cho phép Purpose = 'REGISTER' (OTP đăng ký) và mỗi mục đích 1 OTP đang hoạt động
--   21.3  trangthai.tinhtrang cho phép mã 5 = Đã xác nhận (luồng mới khi bỏ shipper)
--   An toàn để chạy nhiều lần.
-- =========================================================================
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- 21.1) Màu áo + màu chữ của thiết kế in (nguồn: migration_diemthuong_doitra_thietke.sql)
IF COL_LENGTH('dbo.thietkein', 'mauao') IS NULL
    ALTER TABLE dbo.thietkein ADD mauao CHAR(7) NOT NULL CONSTRAINT DF_thietkein_mauao DEFAULT '#C8102E' WITH VALUES;
GO
IF COL_LENGTH('dbo.thietkein', 'mauchu') IS NULL
    ALTER TABLE dbo.thietkein ADD mauchu CHAR(7) NOT NULL CONSTRAINT DF_thietkein_mauchu DEFAULT '#FFFFFF' WITH VALUES;
GO

-- 21.2) OTP đăng ký (nguồn: migration_otp_login.sql + migration_register_otp.sql)
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.OTPLogin') AND name = N'CK_OTPLogin_Purpose')
    ALTER TABLE dbo.OTPLogin DROP CONSTRAINT CK_OTPLogin_Purpose;
GO
ALTER TABLE dbo.OTPLogin ADD CONSTRAINT CK_OTPLogin_Purpose CHECK (Purpose IN ('PASSWORD_RESET','REGISTER'));
GO
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.OTPLogin') AND name = N'UX_OTPLogin_OneActivePerAccount')
    DROP INDEX UX_OTPLogin_OneActivePerAccount ON dbo.OTPLogin;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.OTPLogin') AND name = N'UX_OTPLogin_OneActivePerPurpose')
    CREATE UNIQUE INDEX UX_OTPLogin_OneActivePerPurpose ON dbo.OTPLogin(Email, AccountRole, Purpose) WHERE Status = 0;
GO

-- 21.3) Trạng thái dòng đơn: 0 chờ xác nhận | 5 đã xác nhận | 1 đang giao | 4 đã giao | 2 đã nhận | 3 hủy
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.trangthai') AND name = N'CK_trangthai_tinhtrang_0_5')
    ALTER TABLE dbo.trangthai ADD CONSTRAINT CK_trangthai_tinhtrang_0_5 CHECK (tinhtrang IN (0,1,2,3,4,5));
GO

-- Kiểm tra: phải ra 4 dòng OK
SELECT 'thietkein.mauao/mauchu' AS muc, CASE WHEN COL_LENGTH('thietkein','mauao') IS NOT NULL AND COL_LENGTH('thietkein','mauchu') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END AS ket_qua
UNION ALL SELECT 'OTP REGISTER', CASE WHEN EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_OTPLogin_Purpose' AND definition LIKE N'%REGISTER%') THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'OTP 1 active / purpose', CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_OTPLogin_OneActivePerPurpose') THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'tinhtrang 0-5', CASE WHEN EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_trangthai_tinhtrang_0_5') THEN N'OK' ELSE N'THIẾU' END;
GO






-- =========================================================================================
-- SQL CÒN THIẾU cho bản ghép: THIẾT KẾ MÀU ÁO + NHÀ PHÂN PHỐI + VIDEO + QUÀ TẶNG KÈM + KIỂM TRA BỐ CỤC        Database: datn
-- Chạy SAU datn_final_gop.sql, chạy 1 lần trong SSMS (chạy lại vẫn an toàn - mọi lệnh đều kiểm tra tồn tại).
--
-- PHẦN 1  Thiết kế màu áo:
--   + bảng thietkemauao (khách lưu thiết kế màu + logo)
--   + cột giohang / trangthai: matkmau, phimau, motamau            (bản chụp màu khi mua)
--   + cột trangthai: trangthaimau, ghichumau, ngayduyetmau          (QTV duyệt / từ chối đơn)
--   + 6 dòng áo nền "Áo thiết kế riêng" TKMAU-S/M/L/XL/XXL/XXXL (nguoiban + khohang)
-- PHẦN 2  Nhà phân phối:
--   + bảng nhaphanphoi (+ 6 hãng mẫu), cột khohang.manhaphanphoi, phieunhap.manhaphanphoi, 2 trigger tự liên kết
-- PHẦN 3  Video giới thiệu sản phẩm: bảng videosp (+ videosp_sanpham gắn video vào sản phẩm)
-- PHẦN 4  Quà tặng kèm: bảng quatangkem (quà + điều kiện), donhang_quatangkem (quà đã tặng theo đơn)
-- PHẦN 5  Kiểm tra bố cục & vùng in: bảng kiemtrabocuc (nhật ký xử lý của quản lý sản phẩm)
-- Không cần SQL thêm cho: Lịch sử thiết kế (Khánh + khách), Xem áo 3D theo màu thiết kế, chuyển quyền In áo / Báo cáo font.
-- =========================================================================================

-- ################################ PHẦN 1: THIẾT KẾ MÀU ÁO ################################
-- =========================================================================
-- THIẾT KẾ MÀU ÁO - SQL TỔNG CỦA CHỨC NĂNG (khách hàng + QLSP)      Database: datn
-- Chạy 1 lần, chạy lại vẫn an toàn. Gồm theo thứ tự:
--   1) migration_thietkemau.sql           : bảng thietkemauao (khách lưu thiết kế màu + logo)
--   2) migration_thietkemau_muahang.sql   : mua áo thiết kế (cột giỏ / đơn + áo nền "Áo thiết kế riêng" đủ 6 size S, M, L, XL, XXL, XXXL)
--   3) migration_thietkemau_duyetdon.sql  : QTV duyệt / từ chối đơn áo thiết kế (trangthaimau, ghichumau, ngayduyetmau)
-- Yêu cầu có sẵn: migration_inan.sql (cột in của giohang / trangthai) và các bảng nguoiban, khohang, giohang, trangthai.
-- DB đã chạy bản cũ (4 size) chạy file này là tự thêm XXL, XXXL.
-- =========================================================================
-- ######## migration_thietkemau.sql ########
-- =========================================================================
-- MIGRATION: THIẾT KẾ MÀU SẮC ÁO (chọn màu các bộ phận áo)
-- Chạy 1 lần trên database "datn" TRƯỚC khi chạy web. An toàn để chạy lại.
--
--   * KHÁCH HÀNG: menu "Thiết kế màu áo" -> /thietkemauao
--       Chọn màu từng bộ phận: THÂN, TAY, CỔ, BO TAY, VIỀN, HỌA TIẾT (kiểu + màu), nhập MÃ HEX (#RRGGBB),
--       tải LOGO (vị trí + cỡ). Xem trước trực tiếp, lưu / sửa / xóa thiết kế của mình.
--   * QUẢN TRỊ VIÊN (ADMIN): menu "Thiết kế màu áo" -> /quanlythietkemauao
--       Xem các thiết kế khách đã lưu (mã HEX từng bộ phận, logo) + duyệt / từ chối kèm ghi chú.
-- =========================================================================
USE datn
GO

IF OBJECT_ID('thietkemauao', 'U') IS NULL
BEGIN
    CREATE TABLE thietkemauao (
        mathietke    INT IDENTITY(1,1) PRIMARY KEY,
        makhachhang  VARCHAR(100)  NOT NULL,                          -- email khách (giống giohang / yeuthich)
        tenthietke   NVARCHAR(100) NOT NULL,
        mauthan      VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu THÂN áo, dạng #RRGGBB
        mautay       VARCHAR(7)    NOT NULL DEFAULT '#C8102E',        -- màu TAY áo
        mauco        VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu CỔ áo
        maubotay     VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu BO TAY
        mauvien      VARCHAR(7)    NOT NULL DEFAULT '#0D0D0E',        -- màu VIỀN (gấu áo, đường may vai)
        mauhoatiet   VARCHAR(7)    NOT NULL DEFAULT '#FFFFFF',        -- màu HỌA TIẾT
        kieuhoatiet  VARCHAR(20)   NOT NULL DEFAULT 'none',           -- none | socdoc | socngang | chambi | cheo | caro
        logo         NVARCHAR(255) NULL,                              -- tên file logo trong thư mục upload (xem ImageStorage), NULL = không logo
        vitrilogo    VARCHAR(20)   NOT NULL DEFAULT 'nguc-trai',      -- nguc-trai | nguc-phai | giua-nguc | tay-trai
        cologo       VARCHAR(1)    NOT NULL DEFAULT 'M',              -- S | M | L
        ghichu       NVARCHAR(255) NULL,                              -- ghi chú của khách
        trangthai    TINYINT       NOT NULL DEFAULT 0,                -- 0 = Mới, 1 = Đã duyệt, 2 = Từ chối
        ghichuadmin  NVARCHAR(255) NULL,                              -- phản hồi của admin
        ngaytao      DATETIME      NOT NULL DEFAULT GETDATE(),
        ngaycapnhat  DATETIME      NOT NULL DEFAULT GETDATE(),
        CONSTRAINT CK_tkmau_than   CHECK (mauthan    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_tay    CHECK (mautay     LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_co     CHECK (mauco      LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_botay  CHECK (maubotay   LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_vien   CHECK (mauvien    LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_hoatiet CHECK (mauhoatiet LIKE '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
        CONSTRAINT CK_tkmau_kieu   CHECK (kieuhoatiet IN ('none','socdoc','socngang','chambi','cheo','caro')),
        CONSTRAINT CK_tkmau_vitri  CHECK (vitrilogo  IN ('nguc-trai','nguc-phai','giua-nguc','tay-trai')),
        CONSTRAINT CK_tkmau_cologo CHECK (cologo     IN ('S','M','L')),
        CONSTRAINT CK_tkmau_tt     CHECK (trangthai  IN (0,1,2))
    );
    CREATE INDEX IX_tkmau_khach ON thietkemauao (makhachhang, ngaycapnhat DESC);
    CREATE INDEX IX_tkmau_trangthai ON thietkemauao (trangthai);
END
GO

SELECT * FROM thietkemauao;
GO

-- ######## migration_thietkemau_muahang.sql ########
-- =========================================================================
-- MIGRATION: MUA ÁO THIẾT KẾ MÀU (khách đặt mua áo đã thiết kế ở /thietkemauao)
-- Chạy 1 lần trên database "datn" TRƯỚC khi chạy web. An toàn để chạy lại.
-- Yêu cầu: đã chạy migration_thietkemau.sql (bảng thietkemauao) và migration_inan.sql (cột in của giohang / trangthai).
--
--   Cách hoạt động:
--     * Áo thiết kế riêng là hàng "áo nền" (danhmuc = N'Áo thiết kế riêng', mã TKMAU-S / M / L / XL / XXL / XXXL) trong nguoiban:
--       có giá, có tồn kho, có size => giỏ hàng, đặt hàng, trừ / hoàn kho, vận chuyển, doanh thu chạy luôn.
--       Áo nền KHÔNG hiện ở trang bán hàng (nguoidungdao.sp() đã loại), chỉ hiện ở trang Quản lý sản phẩm / kho để nhập thêm hàng.
--     * Màu / logo khách chọn được CHỤP LẠI (motamau) ngay lúc bỏ vào giỏ và lúc đặt đơn,
--       nên khách sửa / xóa thiết kế sau đó cũng không làm đổi đơn đã đặt.
-- =========================================================================
USE datn
GO

-- 1) Giỏ hàng + dòng đơn hàng: thêm thông tin thiết kế màu
IF COL_LENGTH('giohang', 'matkmau') IS NULL
    ALTER TABLE giohang ADD matkmau INT NULL;            -- thietkemauao.mathietke (KHÔNG khóa ngoại: xóa thiết kế không được làm mất đơn)
IF COL_LENGTH('giohang', 'phimau') IS NULL
    ALTER TABLE giohang ADD phimau INT NOT NULL CONSTRAINT DF_giohang_phimau DEFAULT 0;   -- phí thiết kế / áo, ĐÃ nằm trong giaban
IF COL_LENGTH('giohang', 'motamau') IS NULL
    ALTER TABLE giohang ADD motamau NVARCHAR(600) NULL;  -- bản chụp màu từng bộ phận + họa tiết + logo (xem model.MauAoChup)
GO

IF COL_LENGTH('trangthai', 'matkmau') IS NULL
    ALTER TABLE trangthai ADD matkmau INT NULL;
IF COL_LENGTH('trangthai', 'phimau') IS NULL
    ALTER TABLE trangthai ADD phimau INT NOT NULL CONSTRAINT DF_trangthai_phimau DEFAULT 0;
IF COL_LENGTH('trangthai', 'motamau') IS NULL
    ALTER TABLE trangthai ADD motamau NVARCHAR(600) NULL;
GO

-- 2) Áo nền "Áo thiết kế riêng" (6 size: S, M, L, XL, XXL, XXXL). Giá nền 250.000đ, tồn 1000 / size: đổi ở trang Quản lý sản phẩm.
--    magoc = NULL để áo nền không lọt vào Flash Sale / Top yêu thích / báo cáo mẫu áo.
DECLARE @homnay DATE = CAST(GETDATE() AS DATE);
INSERT INTO nguoiban (masanpham, magoc, tensanpham, hinhanh, soluongsanpham, kichco, giasanpham, ngayban, trangthai, danhmuc)
SELECT v.ma, NULL, N'Áo thiết kế riêng', 'default.png', 1000, v.size, 250000, @homnay, '1', N'Áo thiết kế riêng'
FROM (VALUES ('TKMAU-S', 'S'), ('TKMAU-M', 'M'), ('TKMAU-L', 'L'), ('TKMAU-XL', 'XL'), ('TKMAU-XXL', 'XXL'), ('TKMAU-XXXL', 'XXXL')) AS v(ma, size)
WHERE NOT EXISTS (SELECT 1 FROM nguoiban n WHERE n.masanpham = v.ma);

INSERT INTO khohang (masanpham, soluongnhap, soluongton, vitri, nhacungcap)
SELECT n.masanpham, 1000, 1000, N'Kho áo thiết kế', N'Nhập mẫu'
FROM nguoiban n
WHERE n.masanpham IN ('TKMAU-S', 'TKMAU-M', 'TKMAU-L', 'TKMAU-XL', 'TKMAU-XXL', 'TKMAU-XXXL')
  AND NOT EXISTS (SELECT 1 FROM khohang k WHERE k.masanpham = n.masanpham);
GO

-- Kiểm tra nhanh
SELECT masanpham, tensanpham, kichco, giasanpham, soluongsanpham, danhmuc FROM nguoiban WHERE danhmuc = N'Áo thiết kế riêng';
SELECT 'giohang' AS bang, COL_LENGTH('giohang', 'motamau') AS cot_motamau, 'trangthai' AS bang2, COL_LENGTH('trangthai', 'motamau') AS cot_motamau2;
GO

-- ######## migration_thietkemau_duyetdon.sql ########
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

-- ################################ PHẦN 2: NHÀ PHÂN PHỐI ################################
-- =========================================================================
-- QUẢN LÝ NHÀ PHÂN PHỐI ÁO (hãng: Nike, Adidas, Puma, ...)
--   Luồng QUẢN LÝ SẢN PHẨM (vai trò QUANLY) - phần của Lương Đức Anh.
--   Trang: /quanlynhaphanphoi  (sidebar + tab "Nhà phân phối" cạnh tab "Nhập hàng").
--
--   LIÊN KẾT VỚI KHO HÀNG:
--     - khohang.manhaphanphoi    : dòng kho do nhà phân phối nào cung cấp  (khóa ngoại, xóa NPP -> về NULL)
--     - phieunhap.manhaphanphoi  : phiếu nhập hàng của nhà phân phối nào    (khóa ngoại, xóa NPP -> về NULL)
--     - Cột chữ khohang.nhacungcap / phieunhap.nhacungcap VẪN GIỮ NGUYÊN để các trang cũ
--       (Kho hàng, Nhập hàng, Quản lý size, Phụ kiện) chạy như trước.
--     - 2 trigger tự gắn manhaphanphoi khi tên nhà cung cấp gõ vào TRÙNG tên một nhà phân phối
--       (không phân biệt hoa thường) -> Kho hàng / Nhập hàng không phải sửa code vẫn liên kết được.
--       Trigger KHÔNG đụng tới số lượng nên không gây lỗi cộng đôi tồn kho.
--
--   An toàn để chạy nhiều lần. Chạy SAU khi đã có bảng khohang (và phieunhap nếu có).
-- =========================================================================
USE datn;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF OBJECT_ID('dbo.nhaphanphoi', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.nhaphanphoi (
        manhaphanphoi   INT IDENTITY(1,1) PRIMARY KEY,
        tennhaphanphoi  NVARCHAR(100) NOT NULL,                 -- tên hiển thị, vd "Nike Vietnam"; TRÙNG với khohang.nhacungcap
        thuonghieu      NVARCHAR(100) NOT NULL,                 -- hãng áo: Nike, Adidas, Puma...
        quocgia         NVARCHAR(100) NULL,
        nguoilienhe     NVARCHAR(100) NULL,
        sodienthoai     VARCHAR(20)   NULL,
        email           NVARCHAR(100) NULL,
        diachi          NVARCHAR(255) NULL,
        website         NVARCHAR(150) NULL,
        ghichu          NVARCHAR(500) NULL,
        trangthai       NVARCHAR(20)  NOT NULL CONSTRAINT DF_nhaphanphoi_trangthai DEFAULT N'Hợp tác',   -- Hợp tác | Tạm ngừng
        ngaytao         DATETIME      NOT NULL CONSTRAINT DF_nhaphanphoi_ngaytao DEFAULT GETDATE(),
        ngaycapnhat     DATETIME      NULL,
        CONSTRAINT UQ_nhaphanphoi_ten UNIQUE (tennhaphanphoi),
        CONSTRAINT CK_nhaphanphoi_trangthai CHECK (trangthai IN (N'Hợp tác', N'Tạm ngừng'))
    );
    CREATE INDEX IX_nhaphanphoi_thuonghieu ON dbo.nhaphanphoi(thuonghieu);
END
GO

-- Dữ liệu mẫu: chỉ ghi thông tin công khai của hãng, các ô liên hệ để trống cho cửa hàng tự điền.
INSERT INTO dbo.nhaphanphoi (tennhaphanphoi, thuonghieu, quocgia, website, ghichu)
SELECT v.ten, v.hang, v.quocgia, v.web, v.ghichu
FROM (VALUES
    (N'Nike',        N'Nike',        N'Hoa Kỳ',   N'https://www.nike.com',       N'Áo đấu, áo tập, áo thun thể thao'),
    (N'Adidas',      N'Adidas',      N'Đức',      N'https://www.adidas.com',     N'Áo đấu CLB và đội tuyển'),
    (N'Puma',        N'Puma',        N'Đức',      N'https://www.puma.com',       N'Áo đấu, áo tập'),
    (N'Umbro',       N'Umbro',       N'Anh',      N'https://www.umbro.com',      NULL),
    (N'New Balance', N'New Balance', N'Hoa Kỳ',   N'https://www.newbalance.com', NULL),
    (N'Kappa',       N'Kappa',       N'Ý',        N'https://www.kappa.com',      NULL)
) AS v(ten, hang, quocgia, web, ghichu)
WHERE NOT EXISTS (SELECT 1 FROM dbo.nhaphanphoi n WHERE n.tennhaphanphoi = v.ten);
GO

-- ---------- Liên kết KHO HÀNG ----------
IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL AND COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NULL
BEGIN
    ALTER TABLE dbo.khohang ADD manhaphanphoi INT NULL;
END
GO

IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_khohang_nhaphanphoi')
BEGIN
    ALTER TABLE dbo.khohang ADD CONSTRAINT FK_khohang_nhaphanphoi
        FOREIGN KEY (manhaphanphoi) REFERENCES dbo.nhaphanphoi(manhaphanphoi) ON DELETE SET NULL;
END
GO

IF OBJECT_ID('dbo.khohang', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_khohang_nhaphanphoi' AND object_id = OBJECT_ID('dbo.khohang'))
BEGIN
    CREATE INDEX IX_khohang_nhaphanphoi ON dbo.khohang(manhaphanphoi);
END
GO

-- ---------- Liên kết PHIẾU NHẬP (nếu đã có bảng phieunhap) ----------
IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL AND COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NULL
BEGIN
    ALTER TABLE dbo.phieunhap ADD manhaphanphoi INT NULL;
END
GO

IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_phieunhap_nhaphanphoi')
BEGIN
    ALTER TABLE dbo.phieunhap ADD CONSTRAINT FK_phieunhap_nhaphanphoi
        FOREIGN KEY (manhaphanphoi) REFERENCES dbo.nhaphanphoi(manhaphanphoi) ON DELETE SET NULL;
END
GO

IF OBJECT_ID('dbo.phieunhap', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_phieunhap_nhaphanphoi' AND object_id = OBJECT_ID('dbo.phieunhap'))
BEGIN
    CREATE INDEX IX_phieunhap_nhaphanphoi ON dbo.phieunhap(manhaphanphoi);
END
GO

-- ---------- Gắn dữ liệu CŨ: tên nhà cung cấp trùng tên nhà phân phối ----------
-- (dùng EXEC để cột manhaphanphoi vừa thêm ở batch trên được biên dịch đúng)
IF COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NOT NULL
    EXEC(N'UPDATE k SET k.manhaphanphoi = n.manhaphanphoi
           FROM dbo.khohang k JOIN dbo.nhaphanphoi n ON LOWER(LTRIM(RTRIM(k.nhacungcap))) = LOWER(n.tennhaphanphoi)
           WHERE k.manhaphanphoi IS NULL');
GO
IF COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NOT NULL
    EXEC(N'UPDATE p SET p.manhaphanphoi = n.manhaphanphoi
           FROM dbo.phieunhap p JOIN dbo.nhaphanphoi n ON LOWER(LTRIM(RTRIM(p.nhacungcap))) = LOWER(n.tennhaphanphoi)
           WHERE p.manhaphanphoi IS NULL');
GO

-- ---------- Trigger tự liên kết khi gõ tên nhà cung cấp ở Kho hàng / Nhập hàng ----------
IF COL_LENGTH('dbo.khohang', 'manhaphanphoi') IS NOT NULL
BEGIN
    IF OBJECT_ID('dbo.trg_khohang_nhaphanphoi', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_khohang_nhaphanphoi;
    EXEC(N'
    CREATE TRIGGER dbo.trg_khohang_nhaphanphoi ON dbo.khohang AFTER INSERT, UPDATE AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL(OBJECT_ID(''dbo.trg_khohang_nhaphanphoi'')) > 1 RETURN;
        -- Chỉ xử lý khi tên nhà cung cấp được ghi/sửa; nếu người dùng đã chọn sẵn mã NPP thì giữ nguyên.
        IF NOT UPDATE(nhacungcap) RETURN;
        IF UPDATE(manhaphanphoi)
            AND EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON d.makho = i.makho
                        WHERE ISNULL(i.manhaphanphoi, 0) <> ISNULL(d.manhaphanphoi, 0)) RETURN;
        UPDATE k SET k.manhaphanphoi = (SELECT TOP 1 n.manhaphanphoi FROM dbo.nhaphanphoi n
                                        WHERE LOWER(n.tennhaphanphoi) = LOWER(LTRIM(RTRIM(i.nhacungcap))))
        FROM dbo.khohang k JOIN inserted i ON i.makho = k.makho;
    END');
END
GO

IF COL_LENGTH('dbo.phieunhap', 'manhaphanphoi') IS NOT NULL
BEGIN
    IF OBJECT_ID('dbo.trg_phieunhap_nhaphanphoi', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_phieunhap_nhaphanphoi;
    EXEC(N'
    CREATE TRIGGER dbo.trg_phieunhap_nhaphanphoi ON dbo.phieunhap AFTER INSERT AS
    BEGIN
        SET NOCOUNT ON;
        UPDATE p SET p.manhaphanphoi = (SELECT TOP 1 n.manhaphanphoi FROM dbo.nhaphanphoi n
                                        WHERE LOWER(n.tennhaphanphoi) = LOWER(LTRIM(RTRIM(i.nhacungcap))))
        FROM dbo.phieunhap p JOIN inserted i ON i.maphieunhap = p.maphieunhap
        WHERE p.manhaphanphoi IS NULL;
    END');
END
GO

-- Kiểm tra nhanh
SELECT n.manhaphanphoi, n.tennhaphanphoi, n.thuonghieu, n.trangthai,
       (SELECT COUNT(*) FROM dbo.khohang k WHERE k.manhaphanphoi = n.manhaphanphoi) AS so_dong_kho
FROM dbo.nhaphanphoi n ORDER BY n.manhaphanphoi;
GO

-- ################################ PHẦN 3: VIDEO GIỚI THIỆU SẢN PHẨM (Khánh) ################################
-- =========================================================================
-- MIGRATION: VIDEO GIỚI THIỆU SẢN PHẨM (luồng ADMIN - Bùi Duy Khánh)
-- Chạy 1 lần trên database "datn" TRƯỚC khi dùng chức năng. An toàn để chạy lại.
--
--   * ADMIN: menu "Video giới thiệu" -> /quanlyvideo
--       Thêm video bằng LINK YOUTUBE hoặc TẢI FILE (mp4 / webm / ogv), tiêu đề, mô tả, ảnh bìa (không bắt buộc).
--       Tick nơi hiện: trang chủ / trang sản phẩm / gắn vào sản phẩm cụ thể (trang chi tiết). Đăng ngay hoặc lưu nháp.
--   * KHÁCH: khối "Video giới thiệu" ở trang chủ / sản phẩm / chi tiết sản phẩm + trang /video (không cần đăng nhập).
--   Chưa chạy SQL này thì các trang cũ VẪN CHẠY BÌNH THƯỜNG, chỉ chưa có video nào.
-- =========================================================================
USE datn;
GO

IF OBJECT_ID('dbo.videosp', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.videosp (
        id             INT IDENTITY(1,1) PRIMARY KEY,
        tieude         NVARCHAR(200) NOT NULL,
        mota           NVARCHAR(500) NULL,
        loai           VARCHAR(10)   NOT NULL,                 -- youtube | file
        nguon          VARCHAR(255)  NOT NULL,                 -- youtube: ID 11 ký tự | file: tên file trong thư mục upload video
        hinhanh        NVARCHAR(255) NULL,                     -- ảnh bìa (tên file trong thư mục ảnh), NULL = dùng ảnh mặc định
        dang           BIT           NOT NULL CONSTRAINT DF_videosp_dang DEFAULT 1,           -- 1 = đã đăng, 0 = nháp
        hien_trangchu  BIT           NOT NULL CONSTRAINT DF_videosp_trangchu DEFAULT 0,
        hien_sanpham   BIT           NOT NULL CONSTRAINT DF_videosp_sanpham DEFAULT 0,
        thutu          INT           NOT NULL CONSTRAINT DF_videosp_thutu DEFAULT 0,
        ngaytao        DATETIME      NOT NULL CONSTRAINT DF_videosp_ngaytao DEFAULT GETDATE(),
        ngaycapnhat    DATETIME      NOT NULL CONSTRAINT DF_videosp_ngaycapnhat DEFAULT GETDATE(),
        CONSTRAINT CK_videosp_loai CHECK (loai IN ('youtube', 'file'))
    );
    CREATE INDEX IX_videosp_dang ON dbo.videosp(dang, thutu);
END
GO

IF OBJECT_ID('dbo.videosp_sanpham', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.videosp_sanpham (
        videosp_id  INT           NOT NULL,
        tensanpham  NVARCHAR(100) NOT NULL,                    -- theo TÊN sản phẩm (nguoidung.tensanpham) nên hiện ở mọi size
        CONSTRAINT PK_videosp_sanpham PRIMARY KEY (videosp_id, tensanpham),
        CONSTRAINT FK_videosp_sanpham_video FOREIGN KEY (videosp_id) REFERENCES dbo.videosp(id) ON DELETE CASCADE
    );
    CREATE INDEX IX_videosp_sanpham_ten ON dbo.videosp_sanpham(tensanpham);
END
GO

SELECT COUNT(*) AS so_video FROM dbo.videosp;
GO

-- ################################ PHẦN 4: QUÀ TẶNG KÈM (Nguyễn Xuân Lộc) ################################
USE datn;
GO

IF OBJECT_ID(N'dbo.quatangkem', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.quatangkem (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_quatangkem PRIMARY KEY,
        tenqua NVARCHAR(150) NOT NULL,
        mota NVARCHAR(500) NULL,
        soluongton INT NOT NULL CONSTRAINT DF_quatangkem_soluongton DEFAULT (0),
        giatri INT NOT NULL CONSTRAINT DF_quatangkem_giatri DEFAULT (0),
        donhangtoithieu INT NOT NULL CONSTRAINT DF_quatangkem_donhangtoithieu DEFAULT (0),
        soluongmuatoithieu INT NOT NULL CONSTRAINT DF_quatangkem_soluongmuatoithieu DEFAULT (0),
        ngaybatdau DATE NULL,
        ngayketthuc DATE NULL,
        trangthai BIT NOT NULL CONSTRAINT DF_quatangkem_trangthai DEFAULT (1),
        ngaytao DATETIME NOT NULL CONSTRAINT DF_quatangkem_ngaytao DEFAULT (GETDATE()),
        CONSTRAINT CK_quatangkem_soluongton CHECK (soluongton >= 0),
        CONSTRAINT CK_quatangkem_giatri CHECK (giatri >= 0),
        CONSTRAINT CK_quatangkem_donhangtoithieu CHECK (donhangtoithieu >= 0),
        CONSTRAINT CK_quatangkem_soluongmuatoithieu CHECK (soluongmuatoithieu >= 0),
        CONSTRAINT CK_quatangkem_ngay CHECK (ngaybatdau IS NULL OR ngayketthuc IS NULL OR ngaybatdau <= ngayketthuc)
    );
END;
GO

IF COL_LENGTH(N'dbo.quatangkem', N'soluongmuatoithieu') IS NULL
BEGIN
    ALTER TABLE dbo.quatangkem ADD soluongmuatoithieu INT NOT NULL
        CONSTRAINT DF_quatangkem_soluongmuatoithieu DEFAULT (0);
    ALTER TABLE dbo.quatangkem ADD CONSTRAINT CK_quatangkem_soluongmuatoithieu
        CHECK (soluongmuatoithieu >= 0);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_quatangkem_trangthai_ngay' AND object_id = OBJECT_ID(N'dbo.quatangkem'))
    CREATE INDEX IX_quatangkem_trangthai_ngay ON dbo.quatangkem (trangthai, ngaybatdau, ngayketthuc);
GO

IF OBJECT_ID(N'dbo.donhang_quatangkem', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.donhang_quatangkem (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_donhang_quatangkem PRIMARY KEY,
        madonhang INT NOT NULL,
        idquatang INT NOT NULL,
        tenqua NVARCHAR(150) NOT NULL,
        giatri INT NOT NULL CONSTRAINT DF_donhang_quatangkem_giatri DEFAULT (0),
        ngayxacnhan DATETIME NOT NULL CONSTRAINT DF_donhang_quatangkem_ngayxacnhan DEFAULT (GETDATE()),
        CONSTRAINT UQ_donhang_quatangkem_madonhang UNIQUE (madonhang),
        CONSTRAINT FK_donhang_quatangkem_donhang FOREIGN KEY (madonhang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT FK_donhang_quatangkem_quatang FOREIGN KEY (idquatang) REFERENCES dbo.quatangkem(id)
    );
END;
GO

-- ################################ PHẦN 5: KIỂM TRA BỐ CỤC & VÙNG IN (Lương Đức Anh) ################################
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

-- ======================== KIỂM TRA SAU KHI CHẠY (đều phải ra kết quả) ========================
SELECT 'thietkemauao' AS doi_tuong, CASE WHEN OBJECT_ID('dbo.thietkemauao','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END AS ket_qua
UNION ALL SELECT 'nhaphanphoi', CASE WHEN OBJECT_ID('dbo.nhaphanphoi','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'giohang.matkmau/phimau/motamau', CASE WHEN COL_LENGTH('giohang','matkmau') IS NOT NULL AND COL_LENGTH('giohang','phimau') IS NOT NULL AND COL_LENGTH('giohang','motamau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'trangthai.matkmau/phimau/motamau', CASE WHEN COL_LENGTH('trangthai','matkmau') IS NOT NULL AND COL_LENGTH('trangthai','phimau') IS NOT NULL AND COL_LENGTH('trangthai','motamau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'trangthai.trangthaimau/ghichumau/ngayduyetmau', CASE WHEN COL_LENGTH('trangthai','trangthaimau') IS NOT NULL AND COL_LENGTH('trangthai','ghichumau') IS NOT NULL AND COL_LENGTH('trangthai','ngayduyetmau') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'khohang.manhaphanphoi', CASE WHEN COL_LENGTH('khohang','manhaphanphoi') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'phieunhap.manhaphanphoi', CASE WHEN COL_LENGTH('phieunhap','manhaphanphoi') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'videosp + videosp_sanpham', CASE WHEN OBJECT_ID('dbo.videosp','U') IS NOT NULL AND OBJECT_ID('dbo.videosp_sanpham','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'quatangkem + donhang_quatangkem', CASE WHEN OBJECT_ID('dbo.quatangkem','U') IS NOT NULL AND OBJECT_ID('dbo.donhang_quatangkem','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'kiemtrabocuc', CASE WHEN OBJECT_ID('dbo.kiemtrabocuc','U') IS NOT NULL THEN N'OK' ELSE N'THIẾU' END
UNION ALL SELECT 'ao nen TKMAU (can 6 dong)', CAST((SELECT COUNT(*) FROM nguoiban WHERE masanpham LIKE 'TKMAU-%') AS NVARCHAR(10));
GO

    select * from dangky
GO


-- =========================================================================
-- PHẦN 23: BỔ SUNG CÁC CHỨC NĂNG CÒN THIẾU TRONG BẢN GỘP (đối chiếu từng migration với file này)
--   Thêm: baocao_danhgia, lichsu_vipham, thongbao_khachhang (+ dangky.lydokhoa / ngaykhoa / socanhcao, danhgia.vipham / ngayvipham),
--         phieugiamgia_vanchuyen (+ donhang.magiamgiavc / tiengiamvc / phivanchuyengoc / vchoanluot),
--         vandon, vandon_lichsu.
--   Không thêm: các bảng shipper (đã bỏ chức năng). Mọi lệnh đều kiểm tra tồn tại nên chạy lại vẫn an toàn.
-- =========================================================================

-- ---------- 23.1: Báo cáo đánh giá không phù hợp + tài khoản vi phạm + thông báo khách (Nguyễn Đức Anh)  (nguồn: migration_baocao_danhgia.sql) ----------
USE datn;
GO
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
/* ============================================================================
   MIGRATION: BÁO CÁO ĐÁNH GIÁ KHÔNG PHÙ HỢP  +  CẢNH CÁO 3 LẦN  +  KHÓA TÀI KHOẢN

   Luồng nghiệp vụ:
     Khách báo cáo 1 đánh giá (kèm lý do)  ->  Admin xem chi tiết đánh giá + tài khoản người viết
     ->  XÁC NHẬN VI PHẠM  (đánh giá hiện nhãn đỏ, không tính vào điểm sao; người viết +1 cảnh cáo;
                            gửi thông báo trong tài khoản; đủ 3 lần thì tự khóa tài khoản)
     hoặc TỪ CHỐI báo cáo.

   File này CHỈ THÊM cột / bảng mới. Không xóa, không sửa dữ liệu đánh giá, đơn hàng, tài khoản.
   Chạy lại nhiều lần vẫn an toàn (có kiểm tra tồn tại trước khi tạo).

   Cách chạy: mở SQL Server Management Studio, chọn database "datn", chạy cả file.
   (File datn_final_gop.sql đã có sẵn nội dung này ở PHẦN 21 - nếu đã chạy PHẦN 21 thì không cần chạy file này.)
   ============================================================================ */
USE datn;
GO

/* ---------------------------------------------------------------------------
   1) danhgia: cờ "đã xác nhận vi phạm".
      vipham = 1  -> đánh giá VẪN hiển thị nhưng màu đỏ + nhãn cảnh báo, KHÔNG tính vào điểm sao trung bình.
      (cột trangthai cũ - 1 hiện / 0 admin ẩn - giữ nguyên ý nghĩa)
   --------------------------------------------------------------------------- */
IF COL_LENGTH('dbo.danhgia', 'vipham') IS NULL
    ALTER TABLE dbo.danhgia ADD vipham BIT NOT NULL CONSTRAINT DF_danhgia_vipham DEFAULT 0;
GO
IF COL_LENGTH('dbo.danhgia', 'ngayvipham') IS NULL
    ALTER TABLE dbo.danhgia ADD ngayvipham DATETIME NULL;
GO

/* ---------------------------------------------------------------------------
   2) dangky: số lần cảnh cáo tích lũy + thông tin khóa.
      Khóa tài khoản dùng lại cột dangky.trangthai = N'Đã khóa' sẵn có
      (đăng nhập đã chặn tài khoản này từ trước) nên không cần cơ chế khóa mới.
   --------------------------------------------------------------------------- */
IF COL_LENGTH('dbo.dangky', 'socanhcao') IS NULL
    ALTER TABLE dbo.dangky ADD socanhcao INT NOT NULL CONSTRAINT DF_dangky_socanhcao DEFAULT 0;
GO
IF COL_LENGTH('dbo.dangky', 'ngaykhoa') IS NULL
    ALTER TABLE dbo.dangky ADD ngaykhoa DATETIME NULL;
GO
IF COL_LENGTH('dbo.dangky', 'lydokhoa') IS NULL
    ALTER TABLE dbo.dangky ADD lydokhoa NVARCHAR(255) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_dangky_socanhcao' AND parent_object_id = OBJECT_ID('dbo.dangky'))
    ALTER TABLE dbo.dangky ADD CONSTRAINT CK_dangky_socanhcao CHECK (socanhcao >= 0);
GO

/* ---------------------------------------------------------------------------
   3) baocao_danhgia: mỗi dòng = 1 báo cáo của 1 khách về 1 đánh giá.
      - Mỗi khách chỉ báo cáo 1 đánh giá 1 lần (UNIQUE madanhgia + emailnguoibaocao).
      - emailnguoiviet: email người viết đánh giá, LƯU LẠI lúc báo cáo để đối chiếu khi admin xử lý.
      - trangthai chỉ đi 1 chiều: Chờ xử lý -> Đã xác nhận vi phạm | Đã từ chối.
      - solancanhcao: lần cảnh cáo (1..3) mà báo cáo này đã cộng; NULL = không cộng.
      - emailnguoibaocao / emailnguoiviet KHÔNG đặt khóa ngoại: dangky -> danhgia -> baocao_danhgia đã là 1 chuỗi
        xóa dây chuyền (CASCADE), thêm khóa ngoại thứ 2 tới dangky sẽ bị SQL Server từ chối (multiple cascade paths).
        Nhờ đó các chức năng cũ như xóa sản phẩm / xóa tài khoản vẫn chạy bình thường.
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.baocao_danhgia', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.baocao_danhgia (
        mabaocao         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_baocao_danhgia PRIMARY KEY,
        madanhgia        INT           NOT NULL,
        emailnguoibaocao NVARCHAR(100) NOT NULL,
        emailnguoiviet   NVARCHAR(100) NOT NULL,
        lydo             NVARCHAR(100) NOT NULL,
        motathem         NVARCHAR(500) NULL,
        trangthai        NVARCHAR(30)  NOT NULL CONSTRAINT DF_baocao_danhgia_tt DEFAULT N'Chờ xử lý',
        ngaybaocao       DATETIME      NOT NULL CONSTRAINT DF_baocao_danhgia_ngay DEFAULT GETDATE(),
        ngayxuly         DATETIME      NULL,
        nguoixuly        NVARCHAR(100) NULL,
        ghichuxuly       NVARCHAR(500) NULL,
        solancanhcao     INT           NULL,
        CONSTRAINT CK_baocao_danhgia_tt CHECK (trangthai IN (N'Chờ xử lý', N'Đã xác nhận vi phạm', N'Đã từ chối')),
        CONSTRAINT FK_baocao_danhgia_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_baocao_danhgia_khach' AND object_id = OBJECT_ID('dbo.baocao_danhgia'))
    CREATE UNIQUE INDEX UX_baocao_danhgia_khach ON dbo.baocao_danhgia(madanhgia, emailnguoibaocao);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_baocao_danhgia_tt' AND object_id = OBJECT_ID('dbo.baocao_danhgia'))
    CREATE INDEX IX_baocao_danhgia_tt ON dbo.baocao_danhgia(trangthai, ngaybaocao DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_baocao_danhgia_viet' AND object_id = OBJECT_ID('dbo.baocao_danhgia'))
    CREATE INDEX IX_baocao_danhgia_viet ON dbo.baocao_danhgia(emailnguoiviet);
GO

/* ---------------------------------------------------------------------------
   4) lichsu_vipham: lịch sử vi phạm của từng tài khoản (cảnh cáo / khóa / mở khóa).
      - 2 chỉ mục UNIQUE có điều kiện bên dưới là chốt chặn CUỐI CÙNG ở mức database:
        mỗi báo cáo và mỗi đánh giá chỉ được ghi 1 lần cảnh cáo, dù code bị gọi trùng.
      - madanhgia / mabaocao KHÔNG đặt khóa ngoại và có lưu bản chụp nội dung, để lịch sử vẫn còn
        khi đánh giá bị xóa theo sản phẩm (chức năng cũ của module Yêu thích).
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.lichsu_vipham', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.lichsu_vipham (
        malichsu       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_lichsu_vipham PRIMARY KEY,
        email          NVARCHAR(100)  NOT NULL,
        loai           VARCHAR(20)    NOT NULL,
        lancanhcao     INT            NULL,
        madanhgia      INT            NULL,
        mabaocao       INT            NULL,
        lydo           NVARCHAR(100)  NULL,
        noidungdanhgia NVARCHAR(1000) NULL,
        tensanpham     NVARCHAR(200)  NULL,
        nguoixuly      NVARCHAR(100)  NULL,
        ghichu         NVARCHAR(500)  NULL,
        ngaytao        DATETIME       NOT NULL CONSTRAINT DF_lichsu_vipham_ngay DEFAULT GETDATE(),
        CONSTRAINT CK_lichsu_vipham_loai CHECK (loai IN ('CANH_CAO', 'KHOA', 'MO_KHOA')),
        CONSTRAINT FK_lichsu_vipham_dangky FOREIGN KEY (email) REFERENCES dbo.dangky(email) ON DELETE CASCADE
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_lichsu_vipham_canhcao_baocao' AND object_id = OBJECT_ID('dbo.lichsu_vipham'))
    CREATE UNIQUE INDEX UX_lichsu_vipham_canhcao_baocao ON dbo.lichsu_vipham(mabaocao)
        WHERE loai = 'CANH_CAO' AND mabaocao IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_lichsu_vipham_canhcao_danhgia' AND object_id = OBJECT_ID('dbo.lichsu_vipham'))
    CREATE UNIQUE INDEX UX_lichsu_vipham_canhcao_danhgia ON dbo.lichsu_vipham(madanhgia)
        WHERE loai = 'CANH_CAO' AND madanhgia IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_lichsu_vipham_email' AND object_id = OBJECT_ID('dbo.lichsu_vipham'))
    CREATE INDEX IX_lichsu_vipham_email ON dbo.lichsu_vipham(email, ngaytao DESC);
GO

/* ---------------------------------------------------------------------------
   5) thongbao_khachhang: thông báo hiển thị TRỰC TIẾP trong tài khoản khách hàng trên website
      (chuông thông báo ở thanh menu + trang /thongbao).
      loai: CANH_CAO | KHOA_TAI_KHOAN | MO_KHOA | HE_THONG
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.thongbao_khachhang', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.thongbao_khachhang (
        mathongbao INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_thongbao_khachhang PRIMARY KEY,
        email      NVARCHAR(100)  NOT NULL,
        loai       VARCHAR(20)    NOT NULL,
        tieude     NVARCHAR(200)  NOT NULL,
        noidung    NVARCHAR(1000) NOT NULL,
        madanhgia  INT            NULL,
        dadoc      BIT            NOT NULL CONSTRAINT DF_thongbao_khachhang_dadoc DEFAULT 0,
        ngaytao    DATETIME       NOT NULL CONSTRAINT DF_thongbao_khachhang_ngay DEFAULT GETDATE(),
        CONSTRAINT CK_thongbao_khachhang_loai CHECK (loai IN ('CANH_CAO', 'KHOA_TAI_KHOAN', 'MO_KHOA', 'HE_THONG')),
        CONSTRAINT FK_thongbao_khachhang_dangky FOREIGN KEY (email) REFERENCES dbo.dangky(email) ON DELETE CASCADE
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_thongbao_khachhang_email' AND object_id = OBJECT_ID('dbo.thongbao_khachhang'))
    CREATE INDEX IX_thongbao_khachhang_email ON dbo.thongbao_khachhang(email, dadoc, ngaytao DESC);
GO

/* ---------------------------------------------------------------------------
   6) KIỂM TRA: 5 dòng dưới đây phải trả về cột "da_co" = 1 hết.
   --------------------------------------------------------------------------- */
SELECT N'danhgia.vipham, ngayvipham' AS thanh_phan,
       CASE WHEN COL_LENGTH('dbo.danhgia', 'vipham') IS NOT NULL AND COL_LENGTH('dbo.danhgia', 'ngayvipham') IS NOT NULL THEN 1 ELSE 0 END AS da_co
UNION ALL SELECT N'dangky.socanhcao, ngaykhoa, lydokhoa',
       CASE WHEN COL_LENGTH('dbo.dangky', 'socanhcao') IS NOT NULL AND COL_LENGTH('dbo.dangky', 'ngaykhoa') IS NOT NULL
             AND COL_LENGTH('dbo.dangky', 'lydokhoa') IS NOT NULL THEN 1 ELSE 0 END
UNION ALL SELECT N'bảng baocao_danhgia',      CASE WHEN OBJECT_ID('dbo.baocao_danhgia', 'U')     IS NOT NULL THEN 1 ELSE 0 END
UNION ALL SELECT N'bảng lichsu_vipham',       CASE WHEN OBJECT_ID('dbo.lichsu_vipham', 'U')      IS NOT NULL THEN 1 ELSE 0 END
UNION ALL SELECT N'bảng thongbao_khachhang',  CASE WHEN OBJECT_ID('dbo.thongbao_khachhang', 'U') IS NOT NULL THEN 1 ELSE 0 END;
GO
GO

-- ---------- 23.2: Mã giảm giá vận chuyển (Lương Đức Anh)  (nguồn: migration_magiamgia_vanchuyen.sql) ----------
USE datn;
GO
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
-- =========================================================================
-- MÃ GIẢM GIÁ VẬN CHUYỂN
--   Khách áp mã ở bước thanh toán + Quản lý sản phẩm (QUANLY) quản lý mã - phần của Lương Đức Anh.
--   Chạy SAU khi đã có bảng donhang (có phivanchuyen / phuongthucvanchuyen) - tức datn_full_bo_shipper.sql PHẦN 1-17.
--   File này giống hệt PHẦN 23 của datn_full_bo_shipper.sql (chỉ khác phần đầu USE datn); chạy 1 trong 2 là đủ.
-- =========================================================================
USE datn;
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- =========================================================================
-- PHẦN 23: MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh)
--   Khách: nhập / chọn mã ở trang THANH TOÁN (thongtinkhachhang.jsp) -> giảm phí vận chuyển của đơn.
--   Quản lý sản phẩm (QUANLY): trang /quanlymagiamgiavanchuyen (sidebar + tab "Mã vận chuyển").
--
--   Tách riêng khỏi bảng phieugiamgia (mã giảm giá SẢN PHẨM, NguyenXuanLoc) để hai loại mã dùng được cùng lúc
--   trên một đơn và không đụng tới khóa ngoại donhang.magiamgia.
--
--   Bảng phieugiamgia_vanchuyen:
--     magiamgiavc : mã khách nhập (không phân biệt hoa / thường)
--     loaigiam    : 0 = giảm số tiền cố định | 1 = giảm theo % phí vận chuyển | 2 = miễn phí vận chuyển
--     giatrigiam  : số tiền (loại 0) hoặc % (loại 1); loại 2 để 0
--     giamtoida   : trần số tiền giảm cho loại 1 / 2 (0 = không giới hạn)
--     dieukien    : đơn tối thiểu = TIỀN HÀNG sau mã giảm giá sản phẩm, trước điểm thưởng và phí vận chuyển
--     apdung      : ALL | STANDARD (chỉ giao tiêu chuẩn) | EXPRESS (chỉ giao nhanh)
--     soluong     : số lượt còn lại (trừ khi đặt hàng thành công, cộng lại khi cả đơn bị hủy / hoàn trả)
--   Số tiền giảm KHÔNG BAO GIỜ vượt phí vận chuyển của đơn (phí = 0 thì mã không áp dụng).
--
--   Cột thêm vào donhang:
--     phivanchuyen    : (đã có) = phí khách THỰC TRẢ sau khi giảm  -> thanh toán online, hủy đơn, hóa đơn giữ nguyên cách tính
--     phivanchuyengoc : phí vận chuyển TRƯỚC khi giảm
--     magiamgiavc     : mã vận chuyển đã dùng (NULL = không dùng)
--     tiengiamvc      : số tiền đã giảm
--     vchoanluot      : 1 = đã hoàn lại lượt dùng mã (đơn bị hủy hết) -> chống hoàn lượt 2 lần
--   An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('dbo.phieugiamgia_vanchuyen', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.phieugiamgia_vanchuyen (
        magiamgiavc VARCHAR(30)   NOT NULL CONSTRAINT PK_phieugiamgia_vanchuyen PRIMARY KEY,
        tenphieu    NVARCHAR(100) NOT NULL,
        loaigiam    INT           NOT NULL CONSTRAINT DF_pggvc_loaigiam   DEFAULT (2),
        giatrigiam  INT           NOT NULL CONSTRAINT DF_pggvc_giatrigiam DEFAULT (0),
        giamtoida   INT           NOT NULL CONSTRAINT DF_pggvc_giamtoida  DEFAULT (0),
        dieukien    INT           NOT NULL CONSTRAINT DF_pggvc_dieukien   DEFAULT (0),
        apdung      VARCHAR(10)   NOT NULL CONSTRAINT DF_pggvc_apdung     DEFAULT ('ALL'),
        soluong     INT           NOT NULL CONSTRAINT DF_pggvc_soluong    DEFAULT (0),
        ngaybatdau  DATE          NOT NULL,
        ngayketthuc DATE          NOT NULL,
        trangthai   BIT           NOT NULL CONSTRAINT DF_pggvc_trangthai  DEFAULT (1),
        ngaytao     DATETIME      NOT NULL CONSTRAINT DF_pggvc_ngaytao    DEFAULT (GETDATE()),
        CONSTRAINT CK_pggvc_loaigiam  CHECK (loaigiam IN (0, 1, 2)),
        CONSTRAINT CK_pggvc_giatri    CHECK (giatrigiam >= 0 AND (loaigiam <> 1 OR giatrigiam BETWEEN 1 AND 100) AND (loaigiam <> 0 OR giatrigiam > 0)),
        CONSTRAINT CK_pggvc_giamtoida CHECK (giamtoida >= 0),
        CONSTRAINT CK_pggvc_dieukien  CHECK (dieukien >= 0),
        CONSTRAINT CK_pggvc_apdung    CHECK (apdung IN ('ALL', 'STANDARD', 'EXPRESS')),
        CONSTRAINT CK_pggvc_soluong   CHECK (soluong >= 0),
        CONSTRAINT CK_pggvc_ngay      CHECK (ngayketthuc >= ngaybatdau)
    );
END
GO

IF COL_LENGTH('dbo.donhang', 'magiamgiavc') IS NULL
    ALTER TABLE dbo.donhang ADD magiamgiavc VARCHAR(30) NULL;
IF COL_LENGTH('dbo.donhang', 'tiengiamvc') IS NULL
    ALTER TABLE dbo.donhang ADD tiengiamvc INT NOT NULL CONSTRAINT DF_donhang_tiengiamvc DEFAULT (0);
IF COL_LENGTH('dbo.donhang', 'phivanchuyengoc') IS NULL
    ALTER TABLE dbo.donhang ADD phivanchuyengoc DECIMAL(18,2) NULL;
IF COL_LENGTH('dbo.donhang', 'vchoanluot') IS NULL
    ALTER TABLE dbo.donhang ADD vchoanluot BIT NOT NULL CONSTRAINT DF_donhang_vchoanluot DEFAULT (0);
GO

-- Khóa ngoại: không xóa được mã đã có đơn dùng (muốn ngừng thì KHÓA mã trên trang quản lý)
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_donhang_magiamgiavc')
    ALTER TABLE dbo.donhang ADD CONSTRAINT FK_donhang_magiamgiavc
        FOREIGN KEY (magiamgiavc) REFERENCES dbo.phieugiamgia_vanchuyen (magiamgiavc);
GO

-- Dữ liệu mẫu để thử ngay (chỉ thêm khi chưa có mã đó; hiệu lực 6 tháng kể từ ngày chạy script)
INSERT INTO dbo.phieugiamgia_vanchuyen (magiamgiavc, tenphieu, loaigiam, giatrigiam, giamtoida, dieukien, apdung, soluong, ngaybatdau, ngayketthuc, trangthai)
SELECT v.magiamgiavc, v.tenphieu, v.loaigiam, v.giatrigiam, v.giamtoida, v.dieukien, v.apdung, v.soluong, v.ngaybatdau, v.ngayketthuc, 1
FROM (VALUES
    ('FREESHIP',    N'Miễn phí vận chuyển cho đơn từ 500.000đ',          2,     0,     0, 500000, 'ALL',      100, CAST(GETDATE() AS DATE), DATEADD(MONTH, 6, CAST(GETDATE() AS DATE))),
    ('GIAMSHIP20K', N'Giảm 20.000đ phí vận chuyển cho đơn từ 300.000đ',  0, 20000,     0, 300000, 'ALL',      200, CAST(GETDATE() AS DATE), DATEADD(MONTH, 6, CAST(GETDATE() AS DATE))),
    ('SHIPNHANH50', N'Giảm 50% phí giao nhanh (tối đa 30.000đ)',         1,    50, 30000,      0, 'EXPRESS', 100, CAST(GETDATE() AS DATE), DATEADD(MONTH, 6, CAST(GETDATE() AS DATE)))
) AS v (magiamgiavc, tenphieu, loaigiam, giatrigiam, giamtoida, dieukien, apdung, soluong, ngaybatdau, ngayketthuc)
WHERE NOT EXISTS (SELECT 1 FROM dbo.phieugiamgia_vanchuyen x WHERE x.magiamgiavc = v.magiamgiavc);
GO

-- Kiểm tra nhanh: 2 câu đầu RỖNG = đủ bảng / cột cho trang /quanlymagiamgiavanchuyen và bước thanh toán; câu cuối = số mã hiện có.
SELECT 'BANG THIEU' AS loai, t.ten AS chi_tiet
FROM (VALUES ('phieugiamgia_vanchuyen'), ('donhang')) t(ten)
WHERE OBJECT_ID('dbo.' + t.ten, 'U') IS NULL;
GO
SELECT 'COT THIEU' AS loai, c.bang + '.' + c.cot AS chi_tiet
FROM (VALUES ('donhang','magiamgiavc'),('donhang','tiengiamvc'),('donhang','phivanchuyengoc'),('donhang','vchoanluot'),
             ('donhang','phivanchuyen'),('donhang','phuongthucvanchuyen')) c(bang, cot)
WHERE OBJECT_ID('dbo.' + c.bang, 'U') IS NOT NULL AND COL_LENGTH('dbo.' + c.bang, c.cot) IS NULL;
GO
SELECT COUNT(*) AS so_ma_giam_gia_van_chuyen FROM dbo.phieugiamgia_vanchuyen;
GO
GO

-- ---------- 23.3: Quản lý đơn hàng vận chuyển / vận đơn (Bùi Duy Khánh)  (nguồn: migration_vandon.sql) ----------
USE datn;
GO
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
/*
  QUẢN LÝ ĐƠN HÀNG VẬN CHUYỂN (Bùi Duy Khánh) - vai trò QUANLY.
  Mỗi đơn hàng có tối đa 1 vận đơn, mỗi vận đơn có:
    - mavandon  : mã riêng của hệ thống (VD2612040007), tự sinh, không trùng
    - magiaohang: mã vận đơn do đơn vị vận chuyển cấp (GHN/GHTK/...), có thể nhập và sửa sau
    - thông tin giao nhận, COD, ngày gửi / dự kiến, ghi chú, trạng thái + lịch sử cập nhật
  Chạy lại nhiều lần vẫn an toàn. KHÔNG sửa / xóa dữ liệu cũ. Chạy trên database datn (SQL Server).
*/
USE datn;
GO

IF OBJECT_ID('dbo.vandon', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.vandon (
        mavd            INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_vandon PRIMARY KEY,
        mavandon        NVARCHAR(40)  NOT NULL,                       -- mã riêng của hệ thống
        madonhang       INT           NOT NULL,
        donvivanchuyen  NVARCHAR(50)  NOT NULL,
        magiaohang      NVARCHAR(60)  NULL,                           -- mã vận đơn của đơn vị vận chuyển
        tennguoinhan    NVARCHAR(100) NOT NULL,
        sdtnguoinhan    NVARCHAR(20)  NOT NULL,
        diachinhan      NVARCHAR(300) NOT NULL,
        khoiluong       DECIMAL(9,2)  NULL,                           -- kg
        tienthuho       INT           NOT NULL CONSTRAINT DF_vandon_tienthuho DEFAULT (0),   -- COD
        ngaygui         DATETIME2     NULL,
        ngaydukien      DATE          NULL,
        ghichu          NVARCHAR(500) NULL,
        trangthai       NVARCHAR(20)  NOT NULL CONSTRAINT DF_vandon_trangthai DEFAULT (N'CHOLAY'),
        nguoitao        NVARCHAR(100) NULL,
        ngaytao         DATETIME2     NOT NULL CONSTRAINT DF_vandon_ngaytao DEFAULT (SYSDATETIME()),
        nguoicapnhat    NVARCHAR(100) NULL,
        ngaycapnhat     DATETIME2     NULL,
        CONSTRAINT UQ_vandon_mavandon  UNIQUE (mavandon),
        CONSTRAINT UQ_vandon_madonhang UNIQUE (madonhang),
        CONSTRAINT FK_vandon_donhang   FOREIGN KEY (madonhang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT CK_vandon_trangthai CHECK (trangthai IN (N'CHOLAY', N'DABANGIAO', N'DANGVC', N'DAGIAO', N'THATBAI', N'HUY'))
    );
END
GO

-- Một mã của cùng đơn vị vận chuyển chỉ được gắn cho 1 đơn (bỏ qua vận đơn chưa có mã).
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_vandon_donvi_magiaohang' AND object_id = OBJECT_ID(N'dbo.vandon'))
    CREATE UNIQUE INDEX UX_vandon_donvi_magiaohang ON dbo.vandon (donvivanchuyen, magiaohang) WHERE magiaohang IS NOT NULL;
GO

IF OBJECT_ID('dbo.vandon_lichsu', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.vandon_lichsu (
        id        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_vandon_lichsu PRIMARY KEY,
        mavd      INT           NOT NULL CONSTRAINT FK_vandon_lichsu_vandon FOREIGN KEY REFERENCES dbo.vandon(mavd),
        trangthai NVARCHAR(20)  NOT NULL,
        ghichu    NVARCHAR(300) NULL,
        thoigian  DATETIME2     NOT NULL CONSTRAINT DF_vandon_lichsu_tg DEFAULT (SYSDATETIME()),
        nguoi     NVARCHAR(100) NULL
    );
    CREATE INDEX IX_vandon_lichsu_mavd ON dbo.vandon_lichsu (mavd, thoigian DESC);
END
GO

-- Kiểm tra: 2 câu đầu phải trả về 1, câu 3 trả về số vận đơn hiện có.
SELECT CASE WHEN OBJECT_ID('dbo.vandon','U') IS NOT NULL THEN 1 ELSE 0 END AS co_bang_vandon;
SELECT CASE WHEN OBJECT_ID('dbo.vandon_lichsu','U') IS NOT NULL THEN 1 ELSE 0 END AS co_bang_lichsu;
SELECT COUNT(*) AS so_vandon FROM dbo.vandon;
GO
GO

-- =========================================================================
-- PHẦN 24: LOẠI ÁO (dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in)  (nguồn: migration_loaiao.sql)
-- =========================================================================
USE datn;
GO
-- =========================================================================
-- LOẠI ÁO KHI ĐẶT: Dự phòng / Thủ môn / Đội trưởng / Ban huấn luyện / Không in tên và số
-- Chạy 1 lần trên database "datn". Chạy lại nhiều lần vẫn an toàn.
--
--   * Bảng loaiao        : cấu hình các loại áo (tên hiển thị, PHỤ THU mỗi áo, bật / tắt, thứ tự).
--   * giohang.loaiao     : mã loại áo của dòng giỏ (NULL = áo cầu thủ thường).
--   * giohang.phuthuloai : phụ thu theo loại, ĐÃ NẰM TRONG giaban (giống phiin / phimau).
--   * giohang.chucdanh   : chức danh in kèm tên (chỉ dùng cho loại BANHUANLUYEN).
--   * trangthai.*        : 3 cột trên được sao nguyên bản sang dòng đơn hàng lúc đặt.
--
--   Mã loại: DUBI, THUMON, DOITRUONG, BANHUANLUYEN, KHONGIN.
--   Muốn đổi phụ thu: UPDATE loaiao SET phuthu = ... WHERE ma = 'DOITRUONG';
--   Muốn tắt 1 loại:  UPDATE loaiao SET trangthai = 0 WHERE ma = '...';
-- =========================================================================
USE datn;
GO

IF OBJECT_ID(N'dbo.loaiao', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.loaiao (
        ma        VARCHAR(20)   NOT NULL CONSTRAINT PK_loaiao PRIMARY KEY,
        ten       NVARCHAR(60)  NOT NULL,
        mota      NVARCHAR(255) NULL,
        phuthu    INT           NOT NULL CONSTRAINT DF_loaiao_phuthu DEFAULT 0,   -- phụ thu cho MỖI áo (đ)
        trangthai BIT           NOT NULL CONSTRAINT DF_loaiao_trangthai DEFAULT 1,
        thutu     INT           NOT NULL CONSTRAINT DF_loaiao_thutu DEFAULT 0,
        CONSTRAINT CK_loaiao_phuthu CHECK (phuthu >= 0)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'DUBI')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('DUBI', N'Áo dự phòng', N'Áo đặt thêm để dự phòng, có thể in giống áo chính (được trùng số).', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'THUMON')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('THUMON', N'Áo thủ môn', N'Áo dành cho thủ môn, có tên và số.', 0, 2);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'DOITRUONG')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('DOITRUONG', N'Áo đội trưởng', N'Áo đội trưởng, kèm băng đội trưởng.', 60000, 3);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'BANHUANLUYEN')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('BANHUANLUYEN', N'Áo ban huấn luyện', N'In tên và chức danh (HLV, trợ lý...), không in số.', 0, 4);
IF NOT EXISTS (SELECT 1 FROM dbo.loaiao WHERE ma = 'KHONGIN')
    INSERT INTO dbo.loaiao (ma, ten, mota, phuthu, thutu)
    VALUES ('KHONGIN', N'Áo không in tên và số', N'Áo trơn, không in gì.', 0, 5);
GO

IF COL_LENGTH('dbo.giohang', 'loaiao') IS NULL
    ALTER TABLE dbo.giohang ADD loaiao VARCHAR(20) NULL;
GO
IF COL_LENGTH('dbo.giohang', 'phuthuloai') IS NULL
    ALTER TABLE dbo.giohang ADD phuthuloai INT NOT NULL CONSTRAINT DF_giohang_phuthuloai DEFAULT 0;
GO
IF COL_LENGTH('dbo.giohang', 'chucdanh') IS NULL
    ALTER TABLE dbo.giohang ADD chucdanh NVARCHAR(30) NULL;
GO
IF COL_LENGTH('dbo.trangthai', 'loaiao') IS NULL
    ALTER TABLE dbo.trangthai ADD loaiao VARCHAR(20) NULL;
GO
IF COL_LENGTH('dbo.trangthai', 'phuthuloai') IS NULL
    ALTER TABLE dbo.trangthai ADD phuthuloai INT NOT NULL CONSTRAINT DF_trangthai_phuthuloai DEFAULT 0;
GO
IF COL_LENGTH('dbo.trangthai', 'chucdanh') IS NULL
    ALTER TABLE dbo.trangthai ADD chucdanh NVARCHAR(30) NULL;
GO
PRINT N'Đã thêm chức năng loại áo (loaiao, phuthuloai, chucdanh).';
GO
GO
