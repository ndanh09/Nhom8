-- =========================================================================
-- DATABASE: THANH TOÁN ONLINE (chuyển khoản qua QR ngân hàng) - khách chọn, admin xác nhận
-- Người làm: Bùi Duy Khánh
-- Chạy 1 lần trên database "datn". An toàn để chạy lại, và chạy được cả khi bạn đã chạy bản cũ
-- (script tự nâng cấp: thêm trạng thái "Chờ xác nhận", cột tài khoản/QR, đổi sang 3 ngân hàng).
--
-- Bảng:
--   cauhinh_thanhtoan_online : các ngân hàng nhận tiền (chủ TK, số TK, ảnh QR, bật/tắt)
--   thanhtoan_online         : giao dịch thanh toán online gắn với đơn hàng (donhang.madonhang)
--
-- Vòng đời giao dịch:
--   khách đặt hàng chọn ngân hàng      -> Chờ thanh toán
--   khách bấm "Tôi đã chuyển khoản"    -> Chờ xác nhận   (admin thấy "khách báo đã thanh toán")
--   admin đối chiếu & bấm xác nhận     -> Đã thanh toán  -> (nếu cần) Đã hoàn tiền
--   admin từ chối / không nhận được    -> Thất bại
-- Ràng buộc ở mức DB:
--   * mỗi đơn chỉ có tối đa 1 giao dịch "Đã thanh toán" (không thu tiền 2 lần)
--   * 1 mã giao dịch ngân hàng chỉ được ghi nhận 1 lần cho mỗi ngân hàng
--   * giao dịch "Đã thanh toán"/"Đã hoàn tiền" bắt buộc có mã giao dịch
-- Không có chức năng xóa giao dịch (sổ tiền phải giữ nguyên để đối soát).
-- =========================================================================
USE datn
GO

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
-- PHẦN 2 (TÙY CHỌN): DỮ LIỆU MẪU để thử trang admin /quanlythanhtoanonline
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

-- Xem kết quả
SELECT * FROM cauhinh_thanhtoan_online ORDER BY thutu;
SELECT * FROM thanhtoan_online ORDER BY mathanhtoan DESC;
GO

-- (Muốn xóa sạch giao dịch để nhập lại từ đầu thì bỏ dấu -- ở dòng dưới rồi chạy)
-- DELETE FROM thanhtoan_online;
