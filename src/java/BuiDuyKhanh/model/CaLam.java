package model;

import java.sql.Date;
import java.sql.Time;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * 1 ca làm của nhân viên bán hàng (do admin chia) kèm kết quả chấm công.
 * giovao == null nghĩa là chưa chấm công (nhân viên chưa đăng nhập trong ca).
 */
public class CaLam {

    private int macalam;
    private String email;
    private String hoten;           // chỉ để hiển thị (join nhanvienbanhang)
    private Date ngay;
    private Time giobatdau;
    private Time gioketthuc;
    private String ghichu;
    private Timestamp giovao;
    private int phutmuon;
    private long tienphat;

    public CaLam() {
    }

    public int getMacalam() { return macalam; }
    public void setMacalam(int macalam) { this.macalam = macalam; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getHoten() { return hoten; }
    public void setHoten(String hoten) { this.hoten = hoten; }

    public Date getNgay() { return ngay; }
    public void setNgay(Date ngay) { this.ngay = ngay; }

    public Time getGiobatdau() { return giobatdau; }
    public void setGiobatdau(Time giobatdau) { this.giobatdau = giobatdau; }

    public Time getGioketthuc() { return gioketthuc; }
    public void setGioketthuc(Time gioketthuc) { this.gioketthuc = gioketthuc; }

    public String getGhichu() { return ghichu; }
    public void setGhichu(String ghichu) { this.ghichu = ghichu; }

    public Timestamp getGiovao() { return giovao; }
    public void setGiovao(Timestamp giovao) { this.giovao = giovao; }

    public int getPhutmuon() { return phutmuon; }
    public void setPhutmuon(int phutmuon) { this.phutmuon = phutmuon; }

    public long getTienphat() { return tienphat; }
    public void setTienphat(long tienphat) { this.tienphat = tienphat; }

    // ------------------------------------------------------------ tiện ích cho JSP

    public boolean isDaChamCong() { return giovao != null; }

    /** yyyy-MM-dd (dùng cho input type=date). */
    public String getNgayStr() { return ngay == null ? "" : ngay.toLocalDate().toString(); }

    /** HH:mm (dùng cho input type=time). */
    public String getBatDauStr() { return giobatdau == null ? "" : cat(giobatdau.toLocalTime()); }

    public String getKetThucStr() { return gioketthuc == null ? "" : cat(gioketthuc.toLocalTime()); }

    private static String cat(LocalTime t) {
        return String.format("%02d:%02d", t.getHour(), t.getMinute());
    }

    public LocalDateTime getThoiDiemBatDau() {
        return LocalDateTime.of(ngay.toLocalDate(), giobatdau.toLocalTime());
    }

    public LocalDateTime getThoiDiemKetThuc() {
        return LocalDateTime.of(ngay.toLocalDate(), gioketthuc.toLocalTime());
    }

    /** Thời lượng ca tính bằng phút. */
    public long getThoiLuongPhut() {
        return java.time.Duration.between(giobatdau.toLocalTime(), gioketthuc.toLocalTime()).toMinutes();
    }

    /** "8 giờ 30 phút" */
    public String getThoiLuongStr() {
        long p = getThoiLuongPhut();
        long g = p / 60;
        long m = p % 60;
        if (g == 0) {
            return m + " phút";
        }
        return m == 0 ? g + " giờ" : g + " giờ " + m + " phút";
    }

    /**
     * Mã trạng thái chấm công để JSP chọn nhãn/màu:
     * DUNGGIO, MUON (đã chấm công) / CHUADEN (ca chưa bắt đầu) / CHOCHAM (ca đang diễn ra, chưa chấm công) / VANG.
     */
    public String getTrangThaiCc() {
        if (giovao != null) {
            return phutmuon > 0 ? "MUON" : "DUNGGIO";
        }
        LocalDateTime now = LocalDateTime.now();
        if (now.isBefore(getThoiDiemBatDau())) {
            return "CHUADEN";
        }
        return now.isAfter(getThoiDiemKetThuc()) ? "VANG" : "CHOCHAM";
    }

    /** Ngày của ca (LocalDate) - tiện cho servlet/DAO. */
    public LocalDate getNgayLocal() { return ngay == null ? null : ngay.toLocalDate(); }
}
