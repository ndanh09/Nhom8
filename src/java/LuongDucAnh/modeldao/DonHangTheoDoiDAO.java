package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.ThongKeDonHangDoiBong;
import util.ChatbotEngine;
import util.ChatbotTeams;

public class DonHangTheoDoiDAO {

    public static final String KHONG_XAC_DINH = "Chưa xác định đội";

    /** Gom các dòng trangthai của 1 đơn trong 1 đội để quyết định đơn đó thuộc nhóm nào. */
    private static final class TrangThaiDon {

        boolean coDongConHieuLuc;       // có ít nhất 1 dòng chưa bị hủy
        boolean tatCaDongHieuLucDaNhan; // mọi dòng chưa hủy đều đã nhận (tinhtrang = 2)

        TrangThaiDon() {
            this.coDongConHieuLuc = false;
            this.tatCaDongHieuLucDaNhan = true;
        }
    }

    /**
     * @param tuNgay  yyyy-MM-dd hoặc null/rỗng = không giới hạn
     * @param denNgay yyyy-MM-dd hoặc null/rỗng = không giới hạn
     * @return danh sách đội, sắp xếp theo tổng đơn giảm dần (nhóm "Chưa xác định đội" luôn nằm cuối)
     */
    public List<ThongKeDonHangDoiBong> thongKe(Date tuNgay, Date denNgay) {

        StringBuilder sql = new StringBuilder(
                "SELECT t.madonhang, t.matrangthai, t.masanpham, t.soluong, t.giaban, t.tinhtrang, nd.tensanpham "
                + "FROM trangthai t "
                + "LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham "
                + "WHERE 1 = 1 ");
        if (tuNgay != null) {
            sql.append("AND CAST(t.ngaymua AS DATE) >= ? ");
        }
        if (denNgay != null) {
            sql.append("AND CAST(t.ngaymua AS DATE) <= ? ");
        }

        // tên đội -> (khóa đơn -> trạng thái đơn trong đội đó)
        Map<String, Map<String, TrangThaiDon>> donTheoDoi = new LinkedHashMap<>();
        Map<String, ThongKeDonHangDoiBong> ketQua = new LinkedHashMap<>();
        Map<String, String> boNhoDoi = new HashMap<>();   // tên sản phẩm đã chuẩn hóa -> tên đội (đỡ tính lại)

        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {

            int i = 1;
            if (tuNgay != null) {
                ps.setDate(i++, tuNgay);
            }
            if (denNgay != null) {
                ps.setDate(i++, denNgay);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String tenSp = rs.getString("tensanpham");
                    String tenDoi = timDoi(tenSp, boNhoDoi);

                    int soLuong = rs.getInt("soluong");
                    long giaBan = rs.getLong("giaban");
                    int tinhTrang = rs.getInt("tinhtrang");

                    // Dòng cũ chưa có madonhang: coi mỗi dòng là 1 đơn riêng để vẫn được đếm.
                    int maDon = rs.getInt("madonhang");
                    String khoaDon = rs.wasNull() ? ("t" + rs.getInt("matrangthai")) : String.valueOf(maDon);

                    ThongKeDonHangDoiBong tk = ketQua.get(tenDoi);
                    if (tk == null) {
                        tk = new ThongKeDonHangDoiBong(tenDoi);
                        ketQua.put(tenDoi, tk);
                        donTheoDoi.put(tenDoi, new HashMap<String, TrangThaiDon>());
                    }

                    TrangThaiDon td = donTheoDoi.get(tenDoi).get(khoaDon);
                    if (td == null) {
                        td = new TrangThaiDon();
                        donTheoDoi.get(tenDoi).put(khoaDon, td);
                    }

                    if (tinhTrang != 3) {
                        td.coDongConHieuLuc = true;
                        tk.setSoLuongSanPham(tk.getSoLuongSanPham() + soLuong);
                        if (tinhTrang != 2) {
                            td.tatCaDongHieuLucDaNhan = false;
                        }
                    }
                    if (tinhTrang == 2) {
                        tk.setDoanhThu(tk.getDoanhThu() + soLuong * giaBan);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        // Quy mỗi đơn của từng đội về đúng 1 nhóm.
        long tongTatCa = 0;
        for (Map.Entry<String, ThongKeDonHangDoiBong> e : ketQua.entrySet()) {
            ThongKeDonHangDoiBong tk = e.getValue();
            for (TrangThaiDon td : donTheoDoi.get(e.getKey()).values()) {
                if (!td.coDongConHieuLuc) {
                    tk.setDonHuy(tk.getDonHuy() + 1);
                } else if (td.tatCaDongHieuLucDaNhan) {
                    tk.setDonThanhCong(tk.getDonThanhCong() + 1);
                } else {
                    tk.setDonDangXuLy(tk.getDonDangXuLy() + 1);
                }
            }
            tk.setTongDon(tk.getDonThanhCong() + tk.getDonDangXuLy() + tk.getDonHuy());
            tongTatCa += tk.getTongDon();
        }

        List<ThongKeDonHangDoiBong> list = new ArrayList<>(ketQua.values());
        for (ThongKeDonHangDoiBong tk : list) {
            tk.setTyLeDon(tongTatCa > 0 ? tk.getTongDon() * 100.0 / tongTatCa : 0);
        }

        Collections.sort(list, new Comparator<ThongKeDonHangDoiBong>() {
            @Override
            public int compare(ThongKeDonHangDoiBong a, ThongKeDonHangDoiBong b) {
                boolean ax = KHONG_XAC_DINH.equals(a.getTenDoi());
                boolean bx = KHONG_XAC_DINH.equals(b.getTenDoi());
                if (ax != bx) {
                    return ax ? 1 : -1;   // "Chưa xác định đội" luôn cuối bảng
                }
                if (a.getTongDon() != b.getTongDon()) {
                    return b.getTongDon() - a.getTongDon();
                }
                return a.getTenDoi().compareToIgnoreCase(b.getTenDoi());
            }
        });
        return list;
    }

    /** Nhận ra đội từ tên sản phẩm. Alias dài nhất khớp trước (ChatbotTeams đã sắp sẵn), lấy đội đầu tiên. */
    private String timDoi(String tenSanPham, Map<String, String> boNho) {
        String chuanHoa = ChatbotEngine.normalize(tenSanPham);
        String doi = boNho.get(chuanHoa);
        if (doi == null) {
            List<ChatbotTeams.Team> ds = ChatbotTeams.mentioned(chuanHoa);
            doi = ds.isEmpty() ? KHONG_XAC_DINH : ds.get(0).name;
            boNho.put(chuanHoa, doi);
        }
        return doi;
    }
}

