package model;

import java.sql.Timestamp;

/** 1 tài khoản khách hàng có cảnh cáo / bị khóa do vi phạm (dành cho trang quản trị). */
public class TaiKhoanViPham {

    public static final int TOI_DA_CANH_CAO = 3;

    private String email;
    private String hoTen;
    private String soDienThoai;
    private int soCanhCao;
    private String trangThai;
    private Timestamp ngayKhoa;
    private String lyDoKhoa;
    private int tongLanViPham;          // tổng số lần cảnh cáo đã ghi trong lịch sử (kể cả các đợt đã được đặt lại)
    private Timestamp lanViPhamGanNhat;

    public boolean isDaKhoa() {
        return "Đã khóa".equals(trangThai);
    }

    public int getToiDaCanhCao() {
        return TOI_DA_CANH_CAO;
    }

    public String getEmail() { return email; }
    public void setEmail(String v) { this.email = v; }

    public String getHoTen() { return hoTen; }
    public void setHoTen(String v) { this.hoTen = v; }

    public String getSoDienThoai() { return soDienThoai; }
    public void setSoDienThoai(String v) { this.soDienThoai = v; }

    public int getSoCanhCao() { return soCanhCao; }
    public void setSoCanhCao(int v) { this.soCanhCao = v; }

    public String getTrangThai() { return trangThai; }
    public void setTrangThai(String v) { this.trangThai = v; }

    public Timestamp getNgayKhoa() { return ngayKhoa; }
    public void setNgayKhoa(Timestamp v) { this.ngayKhoa = v; }

    public String getLyDoKhoa() { return lyDoKhoa; }
    public void setLyDoKhoa(String v) { this.lyDoKhoa = v; }

    public int getTongLanViPham() { return tongLanViPham; }
    public void setTongLanViPham(int v) { this.tongLanViPham = v; }

    public Timestamp getLanViPhamGanNhat() { return lanViPhamGanNhat; }
    public void setLanViPhamGanNhat(Timestamp v) { this.lanViPhamGanNhat = v; }
}
