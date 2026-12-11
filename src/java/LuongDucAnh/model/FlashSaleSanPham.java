package model;

/**
 * 1 sản phẩm (gộp theo MÃ GỐC, mọi size) trong 1 chương trình Flash Sale, hoặc 1 sản phẩm ứng viên
 * chưa được thêm vào chương trình (id = 0).
 */
public class FlashSaleSanPham {

    private int id;                    // flashsale_sanpham.id (0 = chưa thêm vào chương trình)
    private int maflash;
    private String magoc;
    private String masanpham;          // 1 mã đại diện (để mở trang chi tiết)
    private String tensanpham;
    private String hinhanh;
    private String danhmuc;
    private int giaGoc;                // giá thấp nhất trong các size
    private Integer phantramRieng;     // null = theo % của chương trình
    private int phantramApDung;        // % thực tế đang áp dụng
    private int giaFlash;              // giá sau giảm (theo giá gốc thấp nhất)
    private int soluong;               // số suất Flash Sale, 0 = không giới hạn
    private int daBan;                 // số suất đã bán (không tính đơn hủy)
    private int tongTon;               // tổng tồn kho mọi size
    private String kichco;             // size đại diện còn hàng (nút Thêm vào giỏ ở trang Flash Sale)

    public FlashSaleSanPham() {
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getMaflash() { return maflash; }
    public void setMaflash(int maflash) { this.maflash = maflash; }

    public String getMagoc() { return magoc; }
    public void setMagoc(String magoc) { this.magoc = magoc; }

    public String getMasanpham() { return masanpham; }
    public void setMasanpham(String masanpham) { this.masanpham = masanpham; }

    public String getTensanpham() { return tensanpham; }
    public void setTensanpham(String tensanpham) { this.tensanpham = tensanpham; }

    public String getHinhanh() { return hinhanh; }
    public void setHinhanh(String hinhanh) { this.hinhanh = hinhanh; }

    public String getDanhmuc() { return danhmuc; }
    public void setDanhmuc(String danhmuc) { this.danhmuc = danhmuc; }

    public int getGiaGoc() { return giaGoc; }
    public void setGiaGoc(int giaGoc) { this.giaGoc = giaGoc; }

    public Integer getPhantramRieng() { return phantramRieng; }
    public void setPhantramRieng(Integer phantramRieng) { this.phantramRieng = phantramRieng; }

    public int getPhantramApDung() { return phantramApDung; }
    public void setPhantramApDung(int phantramApDung) { this.phantramApDung = phantramApDung; }

    public int getGiaFlash() { return giaFlash; }
    public void setGiaFlash(int giaFlash) { this.giaFlash = giaFlash; }

    public int getSoluong() { return soluong; }
    public void setSoluong(int soluong) { this.soluong = soluong; }

    public int getDaBan() { return daBan; }
    public void setDaBan(int daBan) { this.daBan = daBan; }

    public String getKichco() { return kichco; }
    public void setKichco(String kichco) { this.kichco = kichco; }

    public int getTongTon() { return tongTon; }
    public void setTongTon(int tongTon) { this.tongTon = tongTon; }

    /** Số suất còn lại; -1 = không giới hạn. */
    public int getConLai() {
        return soluong > 0 ? Math.max(0, soluong - daBan) : -1;
    }
}
