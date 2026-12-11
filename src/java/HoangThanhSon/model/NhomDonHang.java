package model;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * Một lần thanh toán = MỘT đơn hàng (madonhang), gồm nhiều dòng sản phẩm
 * (mỗi dòng là 1 bản ghi bảng trangthai). Lớp này chỉ dùng để HIỂN THỊ:
 * gom các dòng cùng madonhang lại để khách thấy đúng 1 mã đơn.
 */
public class NhomDonHang {

    private final int madonhang;
    private final List<TrangThai> dong = new ArrayList<>();
    private final List<String> quaTang = new ArrayList<>();

    // Phí vận chuyển của đơn (đã trừ mã giảm phí vận chuyển nếu có) - cộng vào tổng đơn hàng.
    private int phiVanChuyen;

    public int getPhiVanChuyen() {
        return phiVanChuyen;
    }

    public void setPhiVanChuyen(int phiVanChuyen) {
        this.phiVanChuyen = Math.max(0, phiVanChuyen);
    }

    public NhomDonHang(int madonhang) {
        this.madonhang = madonhang;
    }

    public void them(TrangThai tt) {
        dong.add(tt);
    }

    public int getMadonhang() {
        return madonhang;
    }

    /**
     * Mã hiển thị cho khách. Dữ liệu cũ không có madonhang (=0) thì dùng mã dòng.
     */
    public int getMaHienThi() {
        if (madonhang > 0 || dong.isEmpty()) {
            return madonhang;
        }
        return dong.get(0).getMatrangthai();
    }

    public List<TrangThai> getDong() {
        return dong;
    }

    public int getSoDong() {
        return dong.size();
    }

    public void themQuaTang(String tenQua) {
        if (tenQua != null && !tenQua.trim().isEmpty()) quaTang.add(tenQua);
    }

    public List<String> getQuaTang() {
        return quaTang;
    }

    public Date getNgaymua() {
        return dong.isEmpty() ? null : dong.get(0).getNgaymua();
    }

    /**
     * Tổng tiền đơn = tổng các dòng còn hiệu lực (không tính dòng đã hủy).
     * Nếu mọi dòng đều đã hủy thì trả về tổng ban đầu của cả đơn. Luôn cộng thêm phí vận chuyển của đơn.
     */
    public int getTongTien() {
        int conHieuLuc = 0;
        int tatCa = 0;
        for (TrangThai tt : dong) {
            int tien = tt.getGiaban() * tt.getSoluong();
            tatCa += tien;
            if (tt.getTinhtrang() != 3) {
                conHieuLuc += tien;
            }
        }
        boolean tatCaDaHuy = true;
        for (TrangThai tt : dong) {
            if (tt.getTinhtrang() != 3) {
                tatCaDaHuy = false;
                break;
            }
        }
        // Tổng đơn hàng = tiền hàng + phí vận chuyển (khớp với hóa đơn và số tiền thanh toán online).
        return (tatCaDaHuy ? tatCa : conHieuLuc) + phiVanChuyen;
    }
}
