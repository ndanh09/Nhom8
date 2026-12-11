-- =========================================================================
-- MIGRATION: QUẢN LÝ BÀI ĐĂNG GIỚI THIỆU SẢN PHẨM - luồng ADMIN
-- Chạy 1 lần trên database "datn". An toàn để chạy lại (có kiểm tra đã tồn tại chưa).
--
-- Một bài đăng có thể:
--   - hiện ở TRANG CHỦ            (hien_trangchu = 1)
--   - hiện ở TRANG SẢN PHẨM       (hien_sanpham  = 1)
--   - gắn vào 1 hoặc nhiều SẢN PHẨM cụ thể -> hiện ở trang chi tiết của sản phẩm đó (bảng baidang_sanpham)
--   - hoặc không chọn chỗ nào, hoặc để "nháp" (dang = 0) = chưa đăng, khách không thấy.
-- =========================================================================
USE datn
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
