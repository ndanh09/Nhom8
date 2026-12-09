-- =====================================================================
-- CHỨC NĂNG ĐỔI MẬT KHẨU KHÁCH HÀNG (Nguyễn Đức Anh)
-- Mật khẩu mới / mật khẩu đặt lại của khách được lưu dạng PBKDF2
-- ("pbkdf2$210000$<salt>$<hash>", dài khoảng 80 ký tự) nên cột dangky.matkhau
-- phải đủ rộng. Script chỉ nới cột khi cột đang hẹp hơn 100 ký tự; chạy nhiều lần vẫn an toàn.
-- Mật khẩu cũ dạng văn bản thường vẫn đăng nhập được, tự đổi sang PBKDF2 khi khách đổi mật khẩu.
-- =====================================================================
IF EXISTS (
    SELECT 1
    FROM sys.columns c
    WHERE c.object_id = OBJECT_ID(N'dbo.dangky')
      AND c.name = N'matkhau'
      AND c.max_length <> -1                                  -- không phải (MAX)
      AND (CASE WHEN TYPE_NAME(c.user_type_id) IN (N'nvarchar', N'nchar')
                THEN c.max_length / 2 ELSE c.max_length END) < 100
)
BEGIN
    DECLARE @nullable NVARCHAR(10) =
        (SELECT CASE WHEN is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END
         FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.dangky') AND name = N'matkhau');
    EXEC (N'ALTER TABLE dbo.dangky ALTER COLUMN matkhau NVARCHAR(100) ' + @nullable);
    PRINT N'Đã nới cột dangky.matkhau lên NVARCHAR(100).';
END
ELSE
    PRINT N'Cột dangky.matkhau đã đủ rộng, không cần thay đổi.';
GO
