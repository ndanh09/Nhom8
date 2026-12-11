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
