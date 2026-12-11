-- =========================================================================
-- KIỂM TRA CHÉO "BÁO CÁO FONT CHỮ & MẪU IN" (/baocaofontin) - CHỈ ĐỌC, không sửa dữ liệu
-- Chạy trong SSMS trên database "datn" rồi so với con số trên trang báo cáo (không lọc ngày).
-- KHÔNG cần chạy migration mới: báo cáo dùng các cột đã có sẵn từ migration_inan.sql.
--
-- Quy ước (giống trang doanh thu / báo cáo doanh thu mẫu áo):
--   dòng in      = trangthai có tenin hoặc soin khác NULL
--   đặt in       = tinhtrang <> 3 (NULL coi như 0)         đã nhận hàng = tinhtrang = 2     hủy/hoàn trả = tinhtrang = 3
--   doanh thu    = SUM(soluong * giaban) của dòng đã nhận hàng (giaban đã gồm phí in)
-- =========================================================================
USE datn
GO

-- 1) SỐ TỔNG: phải bằng 5 thẻ thống kê trên trang báo cáo
SELECT
    ISNULL(SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 THEN soluong ELSE 0 END), 0)                          AS tong_ao_dat_in,
    ISNULL(SUM(CASE WHEN tinhtrang = 2 THEN soluong ELSE 0 END), 0)                                     AS tong_ao_da_nhan,
    ISNULL(SUM(CASE WHEN tinhtrang = 2 THEN CAST(soluong AS BIGINT) * giaban ELSE 0 END), 0)            AS tong_doanh_thu,
    ISNULL(SUM(CASE WHEN tinhtrang = 2 THEN CAST(soluong AS BIGINT) * ISNULL(phiin,0) ELSE 0 END), 0)   AS tong_phi_in,
    ISNULL(SUM(CASE WHEN tinhtrang = 3 THEN soluong ELSE 0 END), 0)                                     AS tong_ao_huy
FROM trangthai
WHERE tenin IS NOT NULL OR soin IS NOT NULL;
GO

-- 2) THEO FONT CHỮ: phải bằng bảng "Font chữ được dùng nhiều nhất" (font lấy đúng lúc khách đặt)
SELECT ISNULL(LOWER(LTRIM(RTRIM(fontin))), '')                                                          AS font,
       SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 THEN soluong ELSE 0 END)                                  AS ao_dat_in,
       SUM(CASE WHEN tinhtrang = 2 THEN soluong ELSE 0 END)                                             AS ao_da_nhan,
       SUM(CASE WHEN tinhtrang = 2 THEN CAST(soluong AS BIGINT) * giaban ELSE 0 END)                    AS doanh_thu
FROM trangthai
WHERE tenin IS NOT NULL OR soin IS NOT NULL
GROUP BY ISNULL(LOWER(LTRIM(RTRIM(fontin))), '')
HAVING SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 THEN soluong ELSE 0 END) > 0
ORDER BY ao_dat_in DESC, ao_da_nhan DESC, doanh_thu DESC;
GO

-- 3) THEO KIỂU IN (tên kiểu + màu + font như lúc đặt)
SELECT ISNULL(LTRIM(RTRIM(tenkieuin)), '')                      AS kieu_in,
       ISNULL(UPPER(LTRIM(RTRIM(mauin))), '')                   AS mau,
       ISNULL(LOWER(LTRIM(RTRIM(fontin))), '')                  AS font,
       SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 THEN soluong ELSE 0 END) AS ao_dat_in,
       SUM(CASE WHEN tinhtrang = 2 THEN soluong ELSE 0 END)            AS ao_da_nhan
FROM trangthai
WHERE tenin IS NOT NULL OR soin IS NOT NULL
GROUP BY ISNULL(LTRIM(RTRIM(tenkieuin)), ''), ISNULL(UPPER(LTRIM(RTRIM(mauin))), ''), ISNULL(LOWER(LTRIM(RTRIM(fontin))), '')
HAVING SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 THEN soluong ELSE 0 END) > 0
ORDER BY ao_dat_in DESC;
GO

-- 4) THEO MẪU ÁO (mã gốc, gộp mọi size)
SELECT COALESCE(NULLIF(LTRIM(RTRIM(nb.magoc)), ''), t.masanpham)  AS magoc,
       SUM(CASE WHEN ISNULL(t.tinhtrang,0) <> 3 THEN t.soluong ELSE 0 END) AS ao_dat_in,
       SUM(CASE WHEN t.tinhtrang = 2 THEN t.soluong ELSE 0 END)            AS ao_da_nhan,
       SUM(CASE WHEN t.tinhtrang = 2 THEN CAST(t.soluong AS BIGINT) * t.giaban ELSE 0 END) AS doanh_thu
FROM trangthai t
LEFT JOIN nguoiban nb ON nb.masanpham = t.masanpham
WHERE t.tenin IS NOT NULL OR t.soin IS NOT NULL
GROUP BY COALESCE(NULLIF(LTRIM(RTRIM(nb.magoc)), ''), t.masanpham)
HAVING SUM(CASE WHEN ISNULL(t.tinhtrang,0) <> 3 THEN t.soluong ELSE 0 END) > 0
ORDER BY ao_dat_in DESC;
GO

-- 5) CẢNH BÁO DỮ LIỆU: dòng in nhưng không ghi font (sẽ hiện "Không ghi font" trong báo cáo) - nên là 0
SELECT COUNT(*) AS dong_in_thieu_font
FROM trangthai
WHERE (tenin IS NOT NULL OR soin IS NOT NULL) AND (fontin IS NULL OR LTRIM(RTRIM(fontin)) = '');
GO
