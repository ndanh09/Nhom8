-- =========================================================================
-- MIGRATION: QUẢN LÝ CHẤT LƯỢNG ĐẦU RA (kiểm tra hàng trước khi giao) - luồng ADMIN
-- Người làm: Bùi Duy Khánh
-- Chạy 1 lần trên database "datn". An toàn để chạy lại (có kiểm tra đã tồn tại chưa).
--
-- Quy tắc: mỗi đơn hàng (donhang) có tối đa 1 phiếu kiểm tra chất lượng.
--          Phiếu gồm 6 tiêu chí; thiếu 1 tiêu chí => kết quả "Không đạt".
--          Kiểm tra lại cùng 1 đơn = ghi đè phiếu cũ và tăng solankiemtra.
-- =========================================================================
USE datn
GO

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
