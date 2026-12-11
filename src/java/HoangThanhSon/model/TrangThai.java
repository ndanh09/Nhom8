package model;

import java.util.Date;

public class TrangThai {

    private int matrangthai;
    private int magiohang;
    private String makhachhang;
    private String masanpham;
    private int soluong;
    private String kichco;
    private int giaban;
    private Date ngaymua;
    private int tinhtrang;
    private int madonhang;
    private String tensanpham;
    private String hinhanh;

    // ==== Bổ sung cho module QUẢN LÝ VẬN CHUYỂN ====
    private String hotenNguoiNhan;   // họ tên người nhận hàng (lấy từ bảng donhang)
    private String sdtNguoiNhan;     // số điện thoại người nhận hàng (lấy từ bảng donhang)
    private String diaChiNguoiNhan;  // địa chỉ giao hàng (lấy từ bảng donhang)
    private String tinhThanhNguoiNhan; // tỉnh/thành giao hàng (lấy từ bảng donhang), dùng để phân vùng cho vận chuyển
    private String ghiChuDonHang;    // ghi chú đơn hàng (lấy từ bảng donhang)

    // Đơn hàng (donhang) chứa dòng này đang bị admin KHÓA: không ai thao tác được cho tới khi mở khóa.
    private boolean donhangKhoa;
    private boolean daDanhGia;

    public boolean isDaDanhGia() {
        return daDanhGia;
    }

    public void setDaDanhGia(boolean daDanhGia) {
        this.daDanhGia = daDanhGia;
    }

    public boolean isDonhangKhoa() {
        return donhangKhoa;
    }

    public void setDonhangKhoa(boolean donhangKhoa) {
        this.donhangKhoa = donhangKhoa;
    }

    // Danh mục sản phẩm (chỉ dùng ở trang chi tiết sản phẩm trong hóa đơn)
    private String danhmuc;

    public String getDanhmuc() {
        return danhmuc;
    }

    public void setDanhmuc(String danhmuc) {
        this.danhmuc = danhmuc;
    }

    public TrangThai() {
    }


    public String getHotenNguoiNhan() {
        return hotenNguoiNhan;
    }

    public void setHotenNguoiNhan(String hotenNguoiNhan) {
        this.hotenNguoiNhan = hotenNguoiNhan;
    }

    public String getSdtNguoiNhan() {
        return sdtNguoiNhan;
    }

    public void setSdtNguoiNhan(String sdtNguoiNhan) {
        this.sdtNguoiNhan = sdtNguoiNhan;
    }

    public String getDiaChiNguoiNhan() {
        return diaChiNguoiNhan;
    }

    public void setDiaChiNguoiNhan(String diaChiNguoiNhan) {
        this.diaChiNguoiNhan = diaChiNguoiNhan;
    }

    public String getTinhThanhNguoiNhan() {
        return tinhThanhNguoiNhan;
    }

    public void setTinhThanhNguoiNhan(String tinhThanhNguoiNhan) {
        this.tinhThanhNguoiNhan = tinhThanhNguoiNhan;
    }

    public String getGhiChuDonHang() {
        return ghiChuDonHang;
    }

    public void setGhiChuDonHang(String ghiChuDonHang) {
        this.ghiChuDonHang = ghiChuDonHang;
    }

    public int getMadonhang() {
        return madonhang;
    }

    public void setMadonhang(int madonhang) {
        this.madonhang = madonhang;
    }

    public String getTensanpham() {
        return tensanpham;
    }

    public void setTensanpham(String tensanpham) {
        this.tensanpham = tensanpham;
    }

    public String getHinhanh() {
        return hinhanh;
    }

    public void setHinhanh(String hinhanh) {
        this.hinhanh = hinhanh;
    }

    // Tạo các Constructor, Getter và Setter tại đây...
    public int getMatrangthai() {
        return matrangthai;
    }

    public void setMatrangthai(int matrangthai) {
        this.matrangthai = matrangthai;
    }

    public int getMagiohang() {
        return magiohang;
    }

    public void setMagiohang(int magiohang) {
        this.magiohang = magiohang;
    }

    public String getMakhachhang() {
        return makhachhang;
    }

    public void setMakhachhang(String makhachhang) {
        this.makhachhang = makhachhang;
    }

    public String getMasanpham() {
        return masanpham;
    }

    public void setMasanpham(String masanpham) {
        this.masanpham = masanpham;
    }

    public int getSoluong() {
        return soluong;
    }

    public void setSoluong(int soluong) {
        this.soluong = soluong;
    }

    public String getKichco() {
        return kichco;
    }

    public void setKichco(String kichco) {
        this.kichco = kichco;
    }

    public int getGiaban() {
        return giaban;
    }

    public void setGiaban(int giaban) {
        this.giaban = giaban;
    }

    public Date getNgaymua() {
        return ngaymua;
    }

    public void setNgaymua(Date ngaymua) {
        this.ngaymua = ngaymua;
    }

    public int getTinhtrang() {
        return tinhtrang;
    }

    public void setTinhtrang(int tinhtrang) {
        this.tinhtrang = tinhtrang;
    }

    // ==== IN ÁO THEO YÊU CẦU (tên + số áo khách muốn in; null = không in) ====
    private String tenin;        // tên in trên lưng áo (đã viết hoa)
    private String soin;         // số áo (tối đa 2 chữ số)
    private int mathietke;       // mã kiểu in (bảng kieuin)
    private int phiin;           // phí in cho mỗi áo - ĐÃ NẰM TRONG giaban
    private String tenkieuin;    // tên kiểu in
    private String mauin;        // màu chữ in, dạng #RRGGBB
    private String fontin;       // font in (classic | block | modern | serif)

    public String getTenin() { return tenin; }
    public void setTenin(String tenin) { this.tenin = tenin; }

    public String getSoin() { return soin; }
    public void setSoin(String soin) { this.soin = soin; }

    public int getMathietke() { return mathietke; }
    public void setMathietke(int mathietke) { this.mathietke = mathietke; }

    public int getPhiin() { return phiin; }
    public void setPhiin(int phiin) { this.phiin = phiin; }

    public String getTenkieuin() { return tenkieuin; }
    public void setTenkieuin(String tenkieuin) { this.tenkieuin = tenkieuin; }

    public String getMauin() { return mauin; }
    public void setMauin(String mauin) { this.mauin = mauin; }

    public String getFontin() { return fontin; }
    public void setFontin(String fontin) { this.fontin = fontin; }

    /** true nếu dòng này có in theo yêu cầu (có tên hoặc số). */
    public boolean isCoIn() {
        return (tenin != null && !tenin.isEmpty()) || (soin != null && !soin.isEmpty());
    }

    // ==== MUA ÁO THIẾT KẾ MÀU (bản chụp thiết kế màu khách đặt; matkmau = 0 / motamau = null: áo thường) ====
    private int matkmau;         // mã thiết kế (thietkemauao.mathietke), chỉ để tham chiếu
    private int phimau;          // phí thiết kế cho mỗi áo - ĐÃ NẰM TRONG giaban
    private String motamau;      // bản chụp màu từng bộ phận + logo (xem model.MauAoChup)

    public int getMatkmau() { return matkmau; }
    public void setMatkmau(int matkmau) { this.matkmau = matkmau; }

    public int getPhimau() { return phimau; }
    public void setPhimau(int phimau) { this.phimau = phimau; }

    public String getMotamau() { return motamau; }
    public void setMotamau(String motamau) { this.motamau = motamau; }

    // QTV DUYỆT ĐƠN ÁO THIẾT KẾ: -1 không phải áo thiết kế | 0 chờ QTV duyệt | 1 đã duyệt | 2 bị từ chối
    private int trangthaimau = -1;
    private String ghichumau;    // lý do QTV từ chối

    public int getTrangthaimau() { return trangthaimau; }
    public void setTrangthaimau(int trangthaimau) { this.trangthaimau = trangthaimau; }

    public String getGhichumau() { return ghichumau; }
    public void setGhichumau(String ghichumau) { this.ghichumau = ghichumau; }

    /** Bản chụp thiết kế màu đã giải mã (null nếu dòng này không phải áo thiết kế). */
    public MauAoChup getMauAo() { return MauAoChup.doc(motamau); }

    public boolean isCoMau() { return getMauAo() != null; }

    // Tiến độ in (chỉ dùng ở dòng ĐƠN HÀNG): 0 = chờ in, 1 = đang in, 2 = đã in xong
    private int trangthaiin;
    private String ghichuin;

    public int getTrangthaiin() { return trangthaiin; }
    public void setTrangthaiin(int trangthaiin) { this.trangthaiin = trangthaiin; }

    public String getGhichuin() { return ghichuin; }
    public void setGhichuin(String ghichuin) { this.ghichuin = ghichuin; }

    // ==== LOẠI ÁO (sao nguyên bản từ giỏ hàng lúc đặt; null = áo cầu thủ thường) ====
    private String loaiao;
    private int phuthuloai;
    private String chucdanh;
    public String getLoaiao() { return loaiao; }
    public void setLoaiao(String loaiao) { this.loaiao = loaiao; }
    public int getPhuthuloai() { return phuthuloai; }
    public void setPhuthuloai(int phuthuloai) { this.phuthuloai = phuthuloai; }
    public String getChucdanh() { return chucdanh; }
    public void setChucdanh(String chucdanh) { this.chucdanh = chucdanh; }
    public String getLoaiaoTen() { return model.LoaiAo.tenTheoMa(loaiao); }

}
