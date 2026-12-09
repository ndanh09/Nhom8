package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.BienTheSize;

/**
 * DAO "Tổng hợp đồng phục theo size" (Hoàng Thanh Sơn) - CHỈ ĐỌC (read-only).
 *
 * ── Nguồn dữ liệu (đã đối chiếu với source + database) ──
 *  - nguoiban(masanpham PK, magoc, tensanpham, hinhanh, danhmuc, kichco, soluongsanpham, ...) là bảng GỐC của Quản lý sản phẩm:
 *    mỗi SIZE của một mẫu là MỘT DÒNG riêng (masanpham riêng, cùng magoc). `soluongsanpham` là tồn kho của đúng size đó -
 *    chính là số mà trang Quản lý size đang xem/sửa, mà giỏ hàng dùng để kiểm tra / trừ khi bán, và mà Flash Sale cộng theo magoc.
 *  - nguoidung là bản sao đồng bộ của nguoiban bằng trigger (cho trang bán hàng) - KHÔNG dùng để tránh đọc trùng.
 *  - khohang(masanpham, soluongnhap, soluongton) là sổ kho được code Java ghi song song; CHỈ dùng để đối chiếu lệch
 *    số liệu (ghi chú chất lượng dữ liệu), không cộng vào tồn kho.
 *  - Phụ kiện (danhmuc = 'Phụ kiện', kichco = 'FREE') không có size và đã có tab riêng nên không nằm trong bảng đồng phục.
 *
 * ── An toàn / read-only ──
 *  - Chỉ 2 câu SELECT cố định, lấy đủ từng cột cần (không SELECT *); tham số đi qua PreparedStatement.
 *  - Không JOIN (mỗi dòng nguoiban được đọc đúng 1 lần) nên không thể nhân đôi số lượng.
 *  - Dùng chung cơ chế chỉ đọc của BaoCaoDonHangDAO: chặn lệnh ghi, kết nối setReadOnly(true), luôn rollback.
 */
public class TongHopDongPhucDAO {

    private static final String SQL_BIEN_THE
            = "SELECT masanpham, magoc, tensanpham, hinhanh, danhmuc, kichco, soluongsanpham "
            + "FROM nguoiban WHERE ISNULL(danhmuc, '') <> ?";

    private static final String SQL_KHO
            = "SELECT masanpham, SUM(ISNULL(soluongton, 0)) AS ton FROM khohang GROUP BY masanpham";

    /** Mọi biến thể size của sản phẩm áo / đồng phục (loại trừ Phụ kiện). */
    public List<BienTheSize> layBienThe() throws SQLException {
        BaoCaoDonHangDAO.chiChoPhepSelect(SQL_BIEN_THE);
        List<BienTheSize> ds = new ArrayList<>();
        Connection con = null;
        try {
            con = BaoCaoDonHangDAO.moKetNoiChiDoc();
            try (PreparedStatement ps = con.prepareStatement(SQL_BIEN_THE)) {
                ps.setString(1, PhuKienDAO.DANH_MUC);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int sl = rs.getInt("soluongsanpham");
                        Integer soluong = rs.wasNull() ? null : sl;
                        ds.add(new BienTheSize(rs.getString("masanpham"), rs.getString("magoc"), rs.getString("tensanpham"),
                                rs.getString("hinhanh"), rs.getString("danhmuc"), rs.getString("kichco"), soluong));
                    }
                }
            }
        } finally {
            BaoCaoDonHangDAO.dong(con);
        }
        return ds;
    }

    /** Tổng khohang.soluongton theo masanpham, chỉ để đối chiếu; null nếu không đọc được (không làm hỏng trang). */
    public Map<String, Long> layTonKho() {
        BaoCaoDonHangDAO.chiChoPhepSelect(SQL_KHO);
        Map<String, Long> m = new HashMap<>();
        Connection con = null;
        try {
            con = BaoCaoDonHangDAO.moKetNoiChiDoc();
            try (PreparedStatement ps = con.prepareStatement(SQL_KHO);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    m.put(rs.getString("masanpham"), rs.getLong("ton"));
                }
            }
            return m;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        } finally {
            BaoCaoDonHangDAO.dong(con);
        }
    }
}
