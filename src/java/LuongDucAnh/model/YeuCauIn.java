package model;

/** 1 dòng đơn hàng có in theo yêu cầu - hiển thị trong hàng đợi in của admin. */
public class YeuCauIn {

    public static final int CHO_IN = 0;
    public static final int DANG_IN = 1;
    public static final int DA_IN = 2;

    private int matrangthai;
    private int madonhang;
    private String makhachhang;
    private String hoten;
    private String masanpham;
    private String tensanpham;
    private String hinhanh;
    private String kichco;
    private int soluong;
    private String tenin;
    private String soin;
    private String tenkieuin;
    private String mauin;
    private String fontin;
    private int phiin;
    private int trangthaiin;
    private String ghichuin;
    private int tinhtrang;      // trạng thái ĐƠN: 0 chờ xác nhận, 1 đang giao, 2 đã nhận, 3 hủy, 4 đã giao
    private String ngaymua;

    public YeuCauIn() {
    }

    public int getMatrangthai() { return matrangthai; }
    public void setMatrangthai(int matrangthai) { this.matrangthai = matrangthai; }

    public int getMadonhang() { return madonhang; }
    public void setMadonhang(int madonhang) { this.madonhang = madonhang; }

    public String getMakhachhang() { return makhachhang; }
    public void setMakhachhang(String makhachhang) { this.makhachhang = makhachhang; }

    public String getHoten() { return hoten; }
    public void setHoten(String hoten) { this.hoten = hoten; }

    public String getMasanpham() { return masanpham; }
    public void setMasanpham(String masanpham) { this.masanpham = masanpham; }

    public String getTensanpham() { return tensanpham; }
    public void setTensanpham(String tensanpham) { this.tensanpham = tensanpham; }

    public String getHinhanh() { return hinhanh; }
    public void setHinhanh(String hinhanh) { this.hinhanh = hinhanh; }

    public String getKichco() { return kichco; }
    public void setKichco(String kichco) { this.kichco = kichco; }

    public int getSoluong() { return soluong; }
    public void setSoluong(int soluong) { this.soluong = soluong; }

    public String getTenin() { return tenin; }
    public void setTenin(String tenin) { this.tenin = tenin; }

    // LOẠI ÁO (null = áo cầu thủ thường)
    private String loaiao;
    private String chucdanh;
    public String getLoaiao() { return loaiao; }
    public void setLoaiao(String loaiao) { this.loaiao = loaiao; }
    public String getChucdanh() { return chucdanh; }
    public void setChucdanh(String chucdanh) { this.chucdanh = chucdanh; }
    public String getLoaiaoTen() { return model.LoaiAo.tenTheoMa(loaiao); }


    public String getSoin() { return soin; }
    public void setSoin(String soin) { this.soin = soin; }

    public String getTenkieuin() { return tenkieuin; }
    public void setTenkieuin(String tenkieuin) { this.tenkieuin = tenkieuin; }

    public String getMauin() { return mauin; }
    public void setMauin(String mauin) { this.mauin = mauin; }

    public String getFontin() { return fontin; }
    public void setFontin(String fontin) { this.fontin = fontin; }

    public int getPhiin() { return phiin; }
    public void setPhiin(int phiin) { this.phiin = phiin; }

    public int getTrangthaiin() { return trangthaiin; }
    public void setTrangthaiin(int trangthaiin) { this.trangthaiin = trangthaiin; }

    public String getGhichuin() { return ghichuin; }
    public void setGhichuin(String ghichuin) { this.ghichuin = ghichuin; }

    public int getTinhtrang() { return tinhtrang; }
    public void setTinhtrang(int tinhtrang) { this.tinhtrang = tinhtrang; }

    public String getNgaymua() { return ngaymua; }
    public void setNgaymua(String ngaymua) { this.ngaymua = ngaymua; }

    /** Đơn đã hủy -> không in nữa. */
    public boolean isDaHuy() { return tinhtrang == 3; }
}
