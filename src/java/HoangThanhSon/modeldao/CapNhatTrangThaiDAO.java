package modeldao;

import connect.dbconnect;
import NguyenXuanLoc.modeldao.DiemThuongDao;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.CallableStatement;
import java.util.ArrayList;
import java.util.List;
import model.TrangThai; // Sử dụng chung model TrangThai sẵn có của bạn

public class CapNhatTrangThaiDAO {
    /**
     * 1. Hàm lấy TOÀN BỘ đơn hàng của TẤT CẢ khách hàng trong hệ thống Dùng để
     * đổ dữ liệu lên bảng quản trị của Admin
     */
    public List<TrangThai> getAllDanhSachDonHang() {
        List<TrangThai> list = new ArrayList<>();
        String sql = "SELECT t.matrangthai, t.magiohang, t.makhachhang, t.masanpham, t.soluong, t.kichco, t.giaban, "
                + "t.ngaymua, t.tinhtrang, t.madonhang, " + InAnDAO.COT_IN + ", "
                + "CASE WHEN d.trangthai = N'Đã khóa' THEN 1 ELSE 0 END AS dakhoa "
                + "FROM trangthai t LEFT JOIN donhang d ON d.madonhang = t.madonhang "
                // ÁO THIẾT KẾ: chỉ đơn QTV đã DUYỆT (ở trang Thiết kế màu áo) mới được đẩy sang đây để cập nhật trạng thái.
                + "WHERE ISNULL(t.trangthaimau, 1) = 1 "
                + "ORDER BY t.ngaymua DESC";

        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                TrangThai tt = new TrangThai();
                tt.setMatrangthai(rs.getInt("matrangthai"));
                tt.setMagiohang(rs.getInt("magiohang"));
                tt.setMakhachhang(rs.getString("makhachhang"));
                tt.setMasanpham(rs.getString("masanpham"));
                tt.setSoluong(rs.getInt("soluong"));
                tt.setKichco(rs.getString("kichco"));
                tt.setGiaban(rs.getInt("giaban"));
                InAnDAO.docIn(rs, tt);   // IN ÁO THEO YÊU CẦU
                tt.setNgaymua(rs.getTimestamp("ngaymua"));
                tt.setTinhtrang(rs.getInt("tinhtrang"));
                tt.setMadonhang(rs.getInt("madonhang"));
                tt.setDonhangKhoa(rs.getInt("dakhoa") == 1);

                list.add(tt);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy mã các dòng (trangthai.matrangthai) của MỘT đơn hàng đang ở đúng trạng thái tinhTrang.
     * Dùng để xác nhận / đổi trạng thái CẢ ĐƠN chỉ bằng 1 lần bấm (đơn có nhiều sản phẩm / nhiều size
     * được lưu thành nhiều dòng cùng madonhang). Chỉ lấy dòng đã hiển thị ở trang này
     * (áo thiết kế phải được duyệt mẫu, giống getAllDanhSachDonHang).
     */
    public List<Integer> layDongTheoDon(int maDonHang, int tinhTrang) {
        List<Integer> ds = new ArrayList<>();
        String sql = "SELECT matrangthai FROM trangthai "
                + "WHERE madonhang = ? AND tinhtrang = ? AND ISNULL(trangthaimau, 1) = 1 "
                + "ORDER BY matrangthai";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maDonHang);
            ps.setInt(2, tinhTrang);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(rs.getInt(1));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }

    /**
     * Kiểm tra thứ tự chuyển trạng thái có hợp lệ không (dành cho NGƯỜI BÁN / quản lý).
     * Luồng đơn hàng (KHÔNG còn shipper, người bán tự làm hết các bước giao):
     *   0 Chờ xác nhận -> 5 Đã xác nhận (người bán xác nhận đơn)  hoặc 3 Hủy đơn
     *   5 Đã xác nhận  -> 1 Đang giao (người bán xác nhận ĐÃ ĐƯA HÀNG CHO ĐƠN VỊ VẬN CHUYỂN)  hoặc 3 Hủy đơn
     *   1 Đang giao    -> 4 Đã giao (người bán xác nhận ĐÃ GIAO tới khách)  hoặc 3 Hủy đơn
     *   4 Đã giao      -> CHỈ được 3 Hủy đơn. Việc chuyển sang "Đã nhận" (2) là của KHÁCH HÀNG
     *                     (TrangThaiDAO.khachXacNhanDaNhan), người bán không tự xác nhận thay khách.
     *   2 Đã nhận      -> 3 Hủy đơn (cho phép hủy/trả hàng sau khi đã nhận)
     *   3 Hủy đơn là trạng thái cuối, không đổi được nữa.
     */
    private boolean chuyenTrangThaiHopLe(int tinhTrangCu, int tinhTrangMoi) {
        switch (tinhTrangCu) {
            case 0:
                return tinhTrangMoi == 5 || tinhTrangMoi == 3;
            case 5:
                return tinhTrangMoi == 1 || tinhTrangMoi == 3;
            case 1:
                return tinhTrangMoi == 4 || tinhTrangMoi == 3;
            case 4:
                return tinhTrangMoi == 3;
            case 2:
                return tinhTrangMoi == 3;
            default:
                return false;
        }
    }

    /**
     * 2. Hàm cập nhật trạng thái đơn hàng trực tiếp vào bảng trangthai Gọi
     * Store Procedure sp_CapNhatTrangThaiDonHang đã viết ở SQL
     */
    public boolean capNhatTrangThai(int maTrangThai, int tinhTrangMoi) {
        try (Connection conn = dbconnect.getConnection()) {
            String sqlGet = "SELECT masanpham, soluong, tinhtrang, madonhang FROM trangthai WHERE matrangthai=?";
            String maSanPham;
            int soLuong;
            int tinhTrangCu;
            int maDonHang;
            try (PreparedStatement psGet = conn.prepareStatement(sqlGet)) {
                psGet.setInt(1, maTrangThai);
                try (ResultSet rs = psGet.executeQuery()) {
                    if (!rs.next()) {
                        return false;
                    }
                    maSanPham = rs.getString("masanpham");
                    soLuong = rs.getInt("soluong");
                    tinhTrangCu = rs.getInt("tinhtrang");
                    maDonHang = rs.getInt("madonhang");
                }
            }

            // Chặn chuyển trạng thái không đúng thứ tự (vd: Chờ xác nhận -> Đã nhận
            // trực tiếp, hoặc cập nhật lùi lại trạng thái trước đó).
            if (!chuyenTrangThaiHopLe(tinhTrangCu, tinhTrangMoi)) {
                return false;
            }

            // ÁO THIẾT KẾ: chưa được QTV duyệt thì không xử lý (đường request trực tiếp cũng bị chặn).
            if (ThietKeMauAoDAO.chuaDuocDuyetMau(maTrangThai)) {
                return false;
            }

            // IN ÁO THEO YÊU CẦU: dòng có in phải "Đã in xong" mới được xác nhận đơn (0 -> 5).
            if (tinhTrangMoi == 5 && new InAnDAO().chuaInXong(maTrangThai)) {
                return false;
            }

            // Lưu ý (giữ nguyên từ bản trước): KHÔNG trừ kho khi chuyển sang "Đã nhận" vì kho đã được
            // trừ đúng 1 lần ngay lúc thanh toán (GioHangDAO.truTonKho).
            //
            // FIX: HOÀN KHO KHI HỦY ĐƠN. Trước đây chỉ hoàn kho khi hủy đơn đang ở trạng thái "Đã nhận"
            // (tinhTrangCu == 2), trong khi kho đã bị trừ từ lúc thanh toán với MỌI đơn -> admin hủy đơn
            // đang Chờ xác nhận / Đang giao / Đã giao thì số hàng đó mất khỏi kho vĩnh viễn. Nay hủy
            // (chuyển sang 3) từ bất kỳ trạng thái nào cũng hoàn kho đúng 1 lần.
            // Đồng thời đổi trạng thái TRƯỚC bằng UPDATE có điều kiện "AND tinhtrang=<cũ>" (chống 2 admin/
            // bấm đúp cùng hủy 1 đơn -> hoàn kho 2 lần) và chỉ hoàn kho khi đổi thành công, trong 1 transaction.
            boolean ok;
            conn.setAutoCommit(false);
            try {
                // Ghi lại thời điểm giao để job tự động "Đã nhận" biết đếm ngày (chỉ khi đã chạy migration_tudong_nhanhang.sql).
                String ghiNgayGiao = (tinhTrangMoi == 4 && TrangThaiDAO.coCotNgayGiao(conn)) ? ", ngaygiao=GETDATE() " : " ";
                String sqlUpdate = "UPDATE trangthai SET tinhtrang=?" + ghiNgayGiao
                        + "WHERE matrangthai=? AND tinhtrang=?" + TrangThaiDAO.DK_KHONG_KHOA;
                try (PreparedStatement psUpdate = conn.prepareStatement(sqlUpdate)) {
                    psUpdate.setInt(1, tinhTrangMoi);
                    psUpdate.setInt(2, maTrangThai);
                    psUpdate.setInt(3, tinhTrangCu);
                    ok = psUpdate.executeUpdate() == 1;
                }
                if (ok && tinhTrangMoi == 3) {
                    TrangThaiDAO.hoanKho(conn, maSanPham, soLuong);
                    DiemThuongDao.xuLyDiemKhiHuy(conn, maDonHang, maTrangThai);
                    TrangThaiDAO.dieuChinhThanhToanChoDongBiHuy(conn, maDonHang);
                    TrangThaiDAO.dongBoSauKhiHuyDong(conn, maDonHang, "ADMIN");
                }
                conn.commit();
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }

            if (ok && tinhTrangMoi == 3) {
                // Hoàn lượt dùng mã giảm giá của hóa đơn (nếu cả hóa đơn đã bị hủy), giống đường khách tự hủy.
                new TrangThaiDAO().hoanLaiMaGiamGiaNeuHetHieuLuc(maDonHang);
            }

            return ok;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
