package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.BinhLuan;

/**
 * Bình luận dưới đánh giá + TRẢ LỜI bình luận của người khác (bảng danhgia_binhluan, cột mabinhluancha).
 * Bảng / cột được tự tạo ở lần dùng đầu tiên (nếu tài khoản SQL có quyền); nếu không, chạy
 * migration_binhluan_danhgia.sql bằng tay. Mọi điều kiện đều kiểm tra lại ở đây, không tin dữ liệu form.
 */
public class BinhLuanDAO {

    public static final int TOI_DA_KY_TU = 500;

    public static final int OK = 0;
    public static final int KHONG_HOP_LE = 1;
    public static final int DANH_GIA_KHONG_TON_TAI = 2;
    public static final int BINH_LUAN_CHA_KHONG_TON_TAI = 3;
    public static final int QUA_DAI = 4;
    public static final int LOI = 5;

    private static volatile boolean daCaiSchema;

    public static String thongBao(int kq) {
        switch (kq) {
            case OK: return "Đã gửi bình luận.";
            case KHONG_HOP_LE: return "Vui lòng nhập nội dung bình luận.";
            case DANH_GIA_KHONG_TON_TAI: return "Đánh giá này không còn tồn tại hoặc đã bị ẩn.";
            case BINH_LUAN_CHA_KHONG_TON_TAI: return "Bình luận bạn muốn trả lời không còn tồn tại.";
            case QUA_DAI: return "Bình luận tối đa " + TOI_DA_KY_TU + " ký tự.";
            default: return "Hệ thống đang gặp lỗi, vui lòng thử lại sau.";
        }
    }

    /** Tạo bảng danhgia_binhluan (nếu chưa có) và cột mabinhluancha (nếu bảng cũ chưa có). Chạy lại an toàn. */
    private static void caiSchema() {
        if (daCaiSchema) {
            return;
        }
        synchronized (BinhLuanDAO.class) {
            if (daCaiSchema) {
                return;
            }
            try (Connection con = dbconnect.getConnection(); Statement st = con.createStatement()) {
                st.execute("IF OBJECT_ID('dbo.danhgia_binhluan', 'U') IS NULL "
                        + "CREATE TABLE dbo.danhgia_binhluan ("
                        + " mabinhluan INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia_binhluan PRIMARY KEY,"
                        + " madanhgia INT NOT NULL,"
                        + " makhachhang NVARCHAR(100) NOT NULL,"
                        + " noidung NVARCHAR(500) NOT NULL,"
                        + " ngay DATETIME NOT NULL CONSTRAINT DF_danhgia_binhluan_ngay DEFAULT GETDATE(),"
                        + " trangthai BIT NOT NULL CONSTRAINT DF_danhgia_binhluan_tt DEFAULT 1,"
                        + " CONSTRAINT FK_danhgia_binhluan_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE)");
                st.execute("IF COL_LENGTH('dbo.danhgia_binhluan', 'mabinhluancha') IS NULL "
                        + "ALTER TABLE dbo.danhgia_binhluan ADD mabinhluancha INT NULL");
                st.execute("IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_danhgia_binhluan_cha' "
                        + "AND parent_object_id = OBJECT_ID('dbo.danhgia_binhluan')) "
                        + "ALTER TABLE dbo.danhgia_binhluan ADD CONSTRAINT FK_danhgia_binhluan_cha "
                        + "FOREIGN KEY (mabinhluancha) REFERENCES dbo.danhgia_binhluan(mabinhluan)");
                st.execute("IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_danhgia_binhluan_dg' "
                        + "AND object_id = OBJECT_ID('dbo.danhgia_binhluan')) "
                        + "CREATE INDEX IX_danhgia_binhluan_dg ON dbo.danhgia_binhluan(madanhgia, trangthai, ngay)");
                daCaiSchema = true;
            } catch (Exception e) {
                e.printStackTrace();   // thiếu quyền CREATE/ALTER -> chạy migration_binhluan_danhgia.sql bằng tay
            }
        }
    }

    /** Thêm bình luận (maCha = null) hoặc trả lời một bình luận (maCha != null). */
    public int them(String email, int maDanhGia, Integer maCha, String noiDung) {
        String nd = noiDung == null ? "" : noiDung.trim();
        if (email == null || email.trim().isEmpty() || maDanhGia <= 0 || nd.isEmpty()) {
            return KHONG_HOP_LE;
        }
        if (nd.length() > TOI_DA_KY_TU) {
            return QUA_DAI;
        }
        caiSchema();
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT 1 FROM danhgia WHERE madanhgia = ? AND trangthai = 1")) {
                ps.setInt(1, maDanhGia);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return DANH_GIA_KHONG_TON_TAI;
                    }
                }
            }
            if (maCha != null) {
                // Bình luận được trả lời phải thuộc CÙNG đánh giá và đang hiển thị
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT 1 FROM danhgia_binhluan WHERE mabinhluan = ? AND madanhgia = ? AND trangthai = 1")) {
                    ps.setInt(1, maCha);
                    ps.setInt(2, maDanhGia);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            return BINH_LUAN_CHA_KHONG_TON_TAI;
                        }
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO danhgia_binhluan (madanhgia, makhachhang, noidung, mabinhluancha) VALUES (?, ?, ?, ?)")) {
                ps.setInt(1, maDanhGia);
                ps.setString(2, email.trim());
                ps.setString(3, nd);
                if (maCha == null) {
                    ps.setNull(4, java.sql.Types.INTEGER);
                } else {
                    ps.setInt(4, maCha);
                }
                return ps.executeUpdate() == 1 ? OK : LOI;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return LOI;
        }
    }

    /**
     * Bình luận (đang hiển thị) của nhiều đánh giá, gom theo mã đánh giá. Mỗi danh sách đã xếp thành cây
     * (bình luận gốc cũ trước, trả lời nằm ngay dưới bình luận được trả lời) kèm capDo.
     */
    public Map<Integer, List<BinhLuan>> layTheoDanhGia(Collection<Integer> maDanhGias, String emailXem) {
        Map<Integer, List<BinhLuan>> kq = new HashMap<>();
        if (maDanhGias == null || maDanhGias.isEmpty()) {
            return kq;
        }
        caiSchema();
        StringBuilder in = new StringBuilder();
        for (int i = 0; i < maDanhGias.size(); i++) {
            in.append(i == 0 ? "?" : ",?");
        }
        String sql = "SELECT b.mabinhluan, b.madanhgia, b.mabinhluancha, b.makhachhang, k.hoten AS ten, b.noidung, b.ngay "
                + "FROM danhgia_binhluan b LEFT JOIN dangky k ON k.email = b.makhachhang "
                + "WHERE b.trangthai = 1 AND b.madanhgia IN (" + in + ") ORDER BY b.ngay ASC, b.mabinhluan ASC";
        Map<Integer, List<BinhLuan>> phang = new LinkedHashMap<>();
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            int i = 1;
            for (Integer id : maDanhGias) {
                ps.setInt(i++, id);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BinhLuan b = new BinhLuan();
                    b.setMaBinhLuan(rs.getInt("mabinhluan"));
                    b.setMaDanhGia(rs.getInt("madanhgia"));
                    int cha = rs.getInt("mabinhluancha");
                    b.setMaBinhLuanCha(rs.wasNull() ? null : cha);
                    b.setMaKhachHang(rs.getString("makhachhang"));
                    String ten = rs.getString("ten");
                    b.setTenKhachHang(ten == null || ten.trim().isEmpty() ? "Khách hàng" : ten.trim());
                    b.setNoiDung(rs.getString("noidung"));
                    Timestamp t = rs.getTimestamp("ngay");
                    b.setNgay(t);
                    b.setLaCuaToi(emailXem != null && b.getMaKhachHang() != null
                            && b.getMaKhachHang().trim().equalsIgnoreCase(emailXem));
                    phang.computeIfAbsent(b.getMaDanhGia(), k -> new ArrayList<>()).add(b);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            return kq;   // chưa có bảng -> không có bình luận, trang đánh giá vẫn hiển thị bình thường
        }
        for (Map.Entry<Integer, List<BinhLuan>> en : phang.entrySet()) {
            kq.put(en.getKey(), xepCay(en.getValue()));
        }
        return kq;
    }

    /** Xếp danh sách phẳng thành cây rồi duyệt theo chiều sâu: gốc -> các trả lời của nó (theo thời gian). */
    private static List<BinhLuan> xepCay(List<BinhLuan> ds) {
        Map<Integer, BinhLuan> theoMa = new HashMap<>();
        Map<Integer, List<BinhLuan>> con = new HashMap<>();
        List<BinhLuan> goc = new ArrayList<>();
        for (BinhLuan b : ds) {
            theoMa.put(b.getMaBinhLuan(), b);
        }
        for (BinhLuan b : ds) {
            Integer cha = b.getMaBinhLuanCha();
            if (cha != null && theoMa.containsKey(cha)) {
                con.computeIfAbsent(cha, k -> new ArrayList<>()).add(b);
                b.setTenNguoiDuocTraLoi(theoMa.get(cha).getTenKhachHang());
            } else {
                goc.add(b);   // gốc, hoặc cha đã bị ẩn -> coi như bình luận gốc
            }
        }
        List<BinhLuan> kq = new ArrayList<>();
        for (BinhLuan g : goc) {
            duyet(g, 0, con, kq);
        }
        return kq;
    }

    private static void duyet(BinhLuan b, int cap, Map<Integer, List<BinhLuan>> con, List<BinhLuan> kq) {
        b.setCapDo(cap);
        kq.add(b);
        List<BinhLuan> ds = con.get(b.getMaBinhLuan());
        if (ds != null) {
            for (BinhLuan c : ds) {
                duyet(c, cap + 1, con, kq);
            }
        }
    }
}
