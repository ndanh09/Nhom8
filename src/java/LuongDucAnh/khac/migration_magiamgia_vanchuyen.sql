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
