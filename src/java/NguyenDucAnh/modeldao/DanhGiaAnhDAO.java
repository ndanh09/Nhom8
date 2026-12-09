package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Ảnh khách hàng chụp kèm đánh giá (bảng danhgia_anh; tên file lưu bằng util.ImageStorage, xem qua /image/<tên file>).
 * Bảng được tự tạo ở lần dùng đầu (nếu tài khoản SQL có quyền); nếu không, chạy migration_danhgia_anh.sql.
 */
public class DanhGiaAnhDAO {

    public static final int TOI_DA_ANH = 3;
    public static final long TOI_DA_BYTE_MOI_ANH = 5L * 1024 * 1024;

    private static volatile boolean daCaiSchema;

    private static void caiSchema() {
        if (daCaiSchema) {
            return;
        }
        synchronized (DanhGiaAnhDAO.class) {
            if (daCaiSchema) {
                return;
            }
            try (Connection con = dbconnect.getConnection(); Statement st = con.createStatement()) {
                st.execute("IF OBJECT_ID('dbo.danhgia_anh', 'U') IS NULL "
                        + "CREATE TABLE dbo.danhgia_anh ("
                        + " maanh INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia_anh PRIMARY KEY,"
                        + " madanhgia INT NOT NULL,"
                        + " tenfile VARCHAR(200) NOT NULL,"
                        + " ngay DATETIME NOT NULL CONSTRAINT DF_danhgia_anh_ngay DEFAULT GETDATE(),"
                        + " CONSTRAINT FK_danhgia_anh_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE)");
                daCaiSchema = true;
            } catch (Exception e) {
                e.printStackTrace();   // thiếu quyền CREATE -> chạy migration_danhgia_anh.sql bằng tay
            }
        }
    }

    /** Mã đánh giá vừa gửi của khách cho 1 sản phẩm (mã gốc) trong 1 đơn; -1 nếu không có. */
    public int layMaDanhGia(String email, String magoc, int maDonHang) {
        String sql = "SELECT madanhgia FROM danhgia WHERE makhachhang = ? AND magoc = ? AND madonhang = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, magoc);
            ps.setInt(3, maDonHang);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : -1;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }

    public boolean them(int maDanhGia, String tenFile) {
        if (maDanhGia <= 0 || tenFile == null || tenFile.trim().isEmpty()) {
            return false;
        }
        caiSchema();
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement("INSERT INTO danhgia_anh (madanhgia, tenfile) VALUES (?, ?)")) {
            ps.setInt(1, maDanhGia);
            ps.setString(2, tenFile.trim());
            return ps.executeUpdate() == 1;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Tên file ảnh của nhiều đánh giá, gom theo mã đánh giá (cũ trước). Chưa có bảng -> map rỗng. */
    public Map<Integer, List<String>> layTheoDanhGia(Collection<Integer> maDanhGias) {
        Map<Integer, List<String>> kq = new HashMap<>();
        if (maDanhGias == null || maDanhGias.isEmpty()) {
            return kq;
        }
        caiSchema();
        StringBuilder in = new StringBuilder();
        for (int i = 0; i < maDanhGias.size(); i++) {
            in.append(i == 0 ? "?" : ",?");
        }
        String sql = "SELECT madanhgia, tenfile FROM danhgia_anh WHERE madanhgia IN (" + in + ") ORDER BY maanh";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            int i = 1;
            for (Integer id : maDanhGias) {
                ps.setInt(i++, id);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    kq.computeIfAbsent(rs.getInt(1), k -> new ArrayList<>()).add(rs.getString(2));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }
}
