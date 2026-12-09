package model;

/**
 * 1 chương trình Flash Sale (bảng flashsale) kèm số liệu thống kê.
 * Thời gian lưu dạng chuỗi để tránh lệch múi giờ giữa Tomcat và SQL Server:
 *  - batdauInput / ketthucInput : "yyyy-MM-ddTHH:mm" (đổ thẳng vào ô datetime-local)
 *  - batdauText / ketthucText   : "HH:mm dd/MM/yyyy" (hiển thị)
 */
public class FlashSale {

    public static final String DANG_CHAY = "DANG_CHAY";
    public static final String SAP_DIEN_RA = "SAP_DIEN_RA";
    public static final String DA_KET_THUC = "DA_KET_THUC";
    public static final String DA_TAT = "DA_TAT";

    private int maflash;
    private String tenchuongtrinh;
    private String mota;
    private boolean apdungtatca;
    private int phantram;
    private boolean trangthai;
    private String batdauInput;
    private String ketthucInput;
    private String batdauText;
    private String ketthucText;
    private String tinhtrang = DA_TAT;   // tính ở SQL theo giờ của máy chủ CSDL
    private int conLaiGiay;              // số giây còn lại đến lúc kết thúc (chỉ có ý nghĩa khi đang chạy)
    private int soSanPham;
    private int daBan;
    private long doanhThu;

    public FlashSale() {
    }

    public int getMaflash() { return maflash; }
    public void setMaflash(int maflash) { this.maflash = maflash; }

    public String getTenchuongtrinh() { return tenchuongtrinh; }
    public void setTenchuongtrinh(String tenchuongtrinh) { this.tenchuongtrinh = tenchuongtrinh; }

    public String getMota() { return mota; }
    public void setMota(String mota) { this.mota = mota; }

    public boolean isApdungtatca() { return apdungtatca; }
    public void setApdungtatca(boolean apdungtatca) { this.apdungtatca = apdungtatca; }

    public int getPhantram() { return phantram; }
    public void setPhantram(int phantram) { this.phantram = phantram; }

    public boolean isTrangthai() { return trangthai; }
    public void setTrangthai(boolean trangthai) { this.trangthai = trangthai; }

    public String getBatdauInput() { return batdauInput; }
    public void setBatdauInput(String batdauInput) { this.batdauInput = batdauInput; }

    public String getKetthucInput() { return ketthucInput; }
    public void setKetthucInput(String ketthucInput) { this.ketthucInput = ketthucInput; }

    public String getBatdauText() { return batdauText; }
    public void setBatdauText(String batdauText) { this.batdauText = batdauText; }

    public String getKetthucText() { return ketthucText; }
    public void setKetthucText(String ketthucText) { this.ketthucText = ketthucText; }

    public String getTinhtrang() { return tinhtrang; }
    public void setTinhtrang(String tinhtrang) { this.tinhtrang = tinhtrang; }

    public int getConLaiGiay() { return conLaiGiay; }
    public void setConLaiGiay(int conLaiGiay) { this.conLaiGiay = conLaiGiay; }

    public int getSoSanPham() { return soSanPham; }
    public void setSoSanPham(int soSanPham) { this.soSanPham = soSanPham; }

    public int getDaBan() { return daBan; }
    public void setDaBan(int daBan) { this.daBan = daBan; }

    public long getDoanhThu() { return doanhThu; }
    public void setDoanhThu(long doanhThu) { this.doanhThu = doanhThu; }

    public boolean isDangChay() { return DANG_CHAY.equals(tinhtrang); }
    public boolean isSapDienRa() { return SAP_DIEN_RA.equals(tinhtrang); }
}
