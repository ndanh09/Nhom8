package model;

/** Tổng hợp ca làm / chấm công / tiền phạt của 1 nhân viên trong 1 tháng (hiện ở trang admin). */
public class TongHopChamCong {

    private String email;
    private String hoten;
    private int soCa;           // tổng số ca được chia trong tháng
    private int soDaChamCong;   // số ca đã chấm công
    private int soLanMuon;      // số ca bị muộn (>= 1 phút)
    private int soVang;         // số ca đã qua giờ kết thúc mà chưa chấm công
    private int tongPhutMuon;
    private long tongPhat;      // tổng tiền phạt đang bị trừ trong tháng

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getHoten() { return hoten; }
    public void setHoten(String hoten) { this.hoten = hoten; }

    public int getSoCa() { return soCa; }
    public void setSoCa(int soCa) { this.soCa = soCa; }

    public int getSoDaChamCong() { return soDaChamCong; }
    public void setSoDaChamCong(int soDaChamCong) { this.soDaChamCong = soDaChamCong; }

    public int getSoLanMuon() { return soLanMuon; }
    public void setSoLanMuon(int soLanMuon) { this.soLanMuon = soLanMuon; }

    public int getSoVang() { return soVang; }
    public void setSoVang(int soVang) { this.soVang = soVang; }

    public int getTongPhutMuon() { return tongPhutMuon; }
    public void setTongPhutMuon(int tongPhutMuon) { this.tongPhutMuon = tongPhutMuon; }

    public long getTongPhat() { return tongPhat; }
    public void setTongPhat(long tongPhat) { this.tongPhat = tongPhat; }
}
