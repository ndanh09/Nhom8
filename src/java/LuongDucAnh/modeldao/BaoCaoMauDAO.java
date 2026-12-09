package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.BaoCaoMau;

/**
 * BÁO CÁO DOANH THU THEO MẪU ÁO (luồng Quản lý sản phẩm - QUANLY).
 *
 * Mẫu áo = nguoiban.magoc (gộp mọi size). Quy ước trạng thái dòng đơn (trangthai.tinhtrang):
 *   0 chờ xác nhận | 1 đang giao | 4 đã giao, chờ khách xác nhận | 2 ĐÃ NHẬN (hoàn tất) | 3 hủy / hoàn trả
 *
 *  - Số lượng đặt   : mọi dòng đơn trừ tinhtrang = 3
 *  - Số lượng đã bán + Doanh thu : chỉ dòng tinhtrang = 2 (cùng cách tính với trang doanh thu hiện có)
 *
 * Phụ kiện (danhmuc = "Phụ kiện") không phải mẫu áo nên bị loại khỏi báo cáo.
 */
public class BaoCaoMauDAO {

    public static final String SAP_XEP_DOANH_THU = "doanhthu";
    public static final String SAP_XEP_SO_LUONG = "soluong";

    /**
     * @param tuNgay        lọc từ ngày (null = không giới hạn), tính theo ngày mua
     * @param denNgay       lọc đến ngày (null = không giới hạn)
     * @param danhmuc       lọc danh mục (rỗng/null = tất cả)
     * @param keyword       tìm theo tên / mã gốc (rỗng/null = tất cả)
     * @param sapXep        SAP_XEP_DOANH_THU hoặc SAP_XEP_SO_LUONG
     * @param hienMauChuaCoDon true = vẫn liệt kê mẫu chưa có đơn nào trong khoảng ngày
     */
    public List<BaoCaoMau> layBaoCao(LocalDate tuNgay, LocalDate denNgay, String danhmuc, String keyword,
            String sapXep, boolean hienMauChuaCoDon) {

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT nb.magoc, MAX(nb.tensanpham) AS ten, MAX(nb.hinhanh) AS hinh, MAX(nb.danhmuc) AS dm, ")
                .append("t.kichco AS size, ")
                .append("SUM(CASE WHEN t.tinhtrang <> 3 THEN t.soluong ELSE 0 END) AS sl_dat, ")
                .append("SUM(CASE WHEN t.tinhtrang = 2 THEN t.soluong ELSE 0 END) AS sl_ban, ")
                .append("SUM(CASE WHEN t.tinhtrang = 2 THEN CAST(t.soluong AS BIGINT) * t.giaban ELSE 0 END) AS doanhthu ")
                .append("FROM nguoiban nb LEFT JOIN trangthai t ON t.masanpham = nb.masanpham ");

        List<Object> params = new ArrayList<>();
        // Điều kiện ngày đặt trong ON của LEFT JOIN để mẫu chưa có đơn vẫn còn dòng (khi cần hiện).
        if (tuNgay != null) {
            sql.append("AND t.ngaymua >= ? ");
            params.add(Date.valueOf(tuNgay));
        }
        if (denNgay != null) {
            sql.append("AND t.ngaymua < DATEADD(DAY, 1, CAST(? AS DATE)) ");
            params.add(Date.valueOf(denNgay));
        }
        sql.append("WHERE nb.magoc IS NOT NULL AND LTRIM(RTRIM(nb.magoc)) <> '' ")
                .append("AND ISNULL(nb.danhmuc, '') <> ? ");
        params.add(PhuKienDAO.DANH_MUC);
        if (danhmuc != null && !danhmuc.trim().isEmpty()) {
            sql.append("AND nb.danhmuc = ? ");
            params.add(danhmuc.trim());
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (nb.tensanpham LIKE ? OR nb.magoc LIKE ?) ");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
        }
        sql.append("GROUP BY nb.magoc, t.kichco");

        Map<String, BaoCaoMau> map = new LinkedHashMap<>();
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                Object p = params.get(i);
                if (p instanceof Date) {
                    ps.setDate(i + 1, (Date) p);
                } else {
                    ps.setString(i + 1, (String) p);
                }
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String magoc = rs.getString("magoc");
                    BaoCaoMau m = map.get(magoc);
                    if (m == null) {
                        m = new BaoCaoMau();
                        m.setMagoc(magoc);
                        m.setTensanpham(rs.getString("ten"));
                        m.setHinhanh(rs.getString("hinh"));
                        m.setDanhmuc(rs.getString("dm"));
                        map.put(magoc, m);
                    }
                    int slDat = rs.getInt("sl_dat");
                    m.setSoLuongDat(m.getSoLuongDat() + slDat);
                    m.setSoLuongDaBan(m.getSoLuongDaBan() + rs.getInt("sl_ban"));
                    m.setDoanhThu(m.getDoanhThu() + rs.getLong("doanhthu"));
                    String size = rs.getString("size");
                    if (size != null && !size.trim().isEmpty() && slDat > 0) {
                        m.getDatTheoSize().merge(size.trim(), slDat, Integer::sum);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        List<BaoCaoMau> ds = new ArrayList<>();
        for (BaoCaoMau m : map.values()) {
            if (hienMauChuaCoDon || m.getSoLuongDat() > 0) {
                ds.add(m);
            }
        }

        Comparator<BaoCaoMau> theoTen = Comparator.comparing(
                (BaoCaoMau m) -> m.getTensanpham() == null ? "" : m.getTensanpham().toLowerCase());
        if (SAP_XEP_SO_LUONG.equals(sapXep)) {
            ds.sort(Comparator.comparingInt(BaoCaoMau::getSoLuongDat).reversed()
                    .thenComparing(Comparator.comparingLong(BaoCaoMau::getDoanhThu).reversed())
                    .thenComparing(theoTen));
        } else {
            ds.sort(Comparator.comparingLong(BaoCaoMau::getDoanhThu).reversed()
                    .thenComparing(Comparator.comparingInt(BaoCaoMau::getSoLuongDat).reversed())
                    .thenComparing(theoTen));
        }
        return ds;
    }
}
