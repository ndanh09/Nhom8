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
