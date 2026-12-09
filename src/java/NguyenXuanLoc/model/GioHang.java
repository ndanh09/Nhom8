package model;

public class GioHang {
    private int magiohang;      // Mã dòng tự tăng trong SQL Server
    private String makhachhang; // Mã tài khoản người mua (mặc định là GUEST)
    private String masanpham;   // Mã sản phẩm
    private String tensanpham;  // FIX: Tên sản phẩm - dùng để tra các size khác nhau của cùng 1 sản phẩm bên bảng nguoidung
    private int soluong;        // Số lượng mua
    private String kichco;      // Kích cỡ (Size) của sản phẩm
    private int giaban;         // Giá bán tại thời điểm mua
    private int tonKho;         // Số lượng còn lại trong kho (để hiển thị & giới hạn ở giỏ hàng)

    // Constructor không tham số (Bắt buộc phải có trong Java Bean)
    public GioHang() {
    }

    // Constructor đầy đủ tham số để khởi tạo nhanh đối tượng
    public GioHang(String makhachhang, String masanpham, int soluong, String kichco, int giaban) {
        this.makhachhang = makhachhang;
        this.masanpham = masanpham;
        this.soluong = soluong;
        this.kichco = kichco;
        this.giaban = giaban;
    }

    // Toàn bộ các hàm Getter và Setter để các file Servlet/DAO có thể gọi lấy dữ liệu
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

    public String getTensanpham() {
        return tensanpham;
    }

    public void setTensanpham(String tensanpham) {
        this.tensanpham = tensanpham;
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

    // FIX: Mỗi size của 1 sản phẩm là 1 dòng riêng trong bảng nguoidung
    // (masanpham là khoá chính), nên masanpham thực tế lưu dạng
    // "<mã gốc>-<size>", vd "ARG1-XL". Cột "Kích cỡ" ở giỏ hàng đã hiển thị
    // size riêng rồi, nên hàm này trả về ĐÚNG mã gốc (bỏ đúng hậu tố
    // "-<size>" ở cuối, dựa theo giá trị kichco thật của dòng này) để hiển
    // thị ở cột "Mã sản phẩm", tránh lặp lại size 2 lần.
    // Chỉ dùng để HIỂN THỊ - các chỗ khác (tạo đơn, trừ tồn kho...) vẫn
    // phải dùng getMasanpham() (mã đầy đủ, đúng khoá chính trong DB).
    public String getMaSanPhamGoc() {

        if (masanpham == null) {
            return masanpham;
        }

        if (kichco != null && !kichco.isEmpty()) {

            String hauTo = "-" + kichco;

            if (masanpham.endsWith(hauTo)) {
                return masanpham.substring(0, masanpham.length() - hauTo.length());
            }
        }

        return masanpham;
    }

    public int getGiaban() {
        return giaban;
    }

    public void setGiaban(int giaban) {
        this.giaban = giaban;
    }

    public int getTonKho() {
        return tonKho;
    }

    public void setTonKho(int tonKho) {
        this.tonKho = tonKho;
    }

    // Tên file ảnh sản phẩm (nguoidung.hinhanh) để hiện ở trang thanh toán; hiển thị qua /image/<tên file>
    private String hinhanh;

    public String getHinhanh() {
        return hinhanh;
    }

    public void setHinhanh(String hinhanh) {
        this.hinhanh = hinhanh;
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

    // ==== LOẠI ÁO (dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in); null = áo cầu thủ thường ====
    private String loaiao;
    private int phuthuloai;     // phụ thu theo loại cho mỗi áo - ĐÃ NẰM TRONG giaban
    private String chucdanh;    // chức danh in kèm tên (chỉ loại BANHUANLUYEN)

    public String getLoaiao() { return loaiao; }
    public void setLoaiao(String loaiao) { this.loaiao = loaiao; }
    public int getPhuthuloai() { return phuthuloai; }
    public void setPhuthuloai(int phuthuloai) { this.phuthuloai = phuthuloai; }
    public String getChucdanh() { return chucdanh; }
    public void setChucdanh(String chucdanh) { this.chucdanh = chucdanh; }

    /** true nếu dòng này có chọn loại áo. */
    public boolean isCoLoai() {
        return loaiao != null && !loaiao.isEmpty();
    }

    /** Tên hiển thị của loại áo ("" nếu áo thường). */
    public String getLoaiaoTen() {
        return model.LoaiAo.tenTheoMa(loaiao);
    }

    // ==== MUA ÁO THIẾT KẾ MÀU (bản chụp thiết kế màu khách đã bỏ vào giỏ; motamau = null: áo thường) ====
    private int matkmau;         // mã thiết kế (thietkemauao.mathietke), chỉ để tham chiếu
    private int phimau;          // phí thiết kế cho mỗi áo - ĐÃ NẰM TRONG giaban
    private String motamau;      // bản chụp màu từng bộ phận + logo (xem model.MauAoChup)

    public int getMatkmau() { return matkmau; }
    public void setMatkmau(int matkmau) { this.matkmau = matkmau; }

    public int getPhimau() { return phimau; }
    public void setPhimau(int phimau) { this.phimau = phimau; }

    public String getMotamau() { return motamau; }
    public void setMotamau(String motamau) { this.motamau = motamau; }

    // Giỏ hàng chưa có bước QTV duyệt (chỉ có ở dòng đơn hàng); 2 hàm này để trang dùng chung _thietkemau_dong.jspf đọc được.
    public int getTrangthaimau() { return -1; }
    public String getGhichumau() { return null; }

    /** Bản chụp thiết kế màu đã giải mã (null nếu dòng này không phải áo thiết kế). */
    public MauAoChup getMauAo() { return MauAoChup.doc(motamau); }

    public boolean isCoMau() { return getMauAo() != null; }
}