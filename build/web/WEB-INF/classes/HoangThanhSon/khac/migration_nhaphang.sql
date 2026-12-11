-- =========================================================================
-- MIGRATION: THÊM MODULE QUẢN LÝ NHẬP HÀNG (PHIẾU NHẬP)
-- Chạy file này trên database "datn" ĐANG CÓ DỮ LIỆU.
-- File này CHỈ THÊM 2 bảng (phieunhap, phieunhap_chitiet), không xóa gì, không đụng dữ liệu hiện có.
-- LƯU Ý: KHÔNG chạy datn.sql để thêm chức năng này, vì datn.sql xóa toàn bộ bảng
-- rồi tạo lại (mất hết dữ liệu hiện có).
-- =========================================================================
USE datn
GO

-- =========================================================================
-- QUẢN LÝ NHẬP HÀNG (nội dung gốc: HoangThanhSon/khac/migration_nhaphang.sql)
--   Phiếu nhập hàng nằm trong luồng Quản lý sản phẩm (tab "Nhập hàng", địa chỉ /quanlynhaphang).
--   - phieunhap          : 1 phiếu = 1 lần nhập hàng từ 1 nhà cung cấp (ngày nhập, người lập, tổng SL, tổng tiền,
--                          trạng thái Hoàn tất / Đã hủy).
--   - phieunhap_chitiet  : các dòng của phiếu. Mỗi dòng ghi rõ SIZE (kichco) và MÔ TẢ (mota) của sản phẩm,
--                          kèm tên sản phẩm chụp lại lúc nhập để phiếu cũ vẫn đọc được khi sản phẩm bị đổi tên/xóa.
--   Cố ý KHÔNG đặt khóa ngoại từ phieunhap_chitiet sang nguoiban: xóa sản phẩm không được làm mất lịch sử nhập hàng.
--   Tồn kho do code Java cộng/trừ ở nguoiban + khohang (trigger của nguoiban tự đồng bộ sang nguoidung),
--   nên KHÔNG cần trigger mới. An toàn để chạy nhiều lần.
-- =========================================================================
IF OBJECT_ID('phieunhap', 'U') IS NULL
BEGIN
    CREATE TABLE phieunhap (
        maphieunhap INT IDENTITY(1,1) PRIMARY KEY,
        nhacungcap  NVARCHAR(100) NOT NULL,
        ngaynhap    DATE          NOT NULL CONSTRAINT DF_phieunhap_ngaynhap DEFAULT CAST(GETDATE() AS DATE),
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

-- Kiểm tra nhanh
SELECT COUNT(*) AS so_phieu_nhap FROM phieunhap;
GO
