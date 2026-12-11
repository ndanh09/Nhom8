package modeldao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import connect.dbconnect;
import model.GioHang;

public class GioHangDAO {

    // (Đã bỏ giới hạn cố định 10 sản phẩm/loại; giờ chỉ giới hạn theo đúng
    // tồn kho thực tế của từng size khi thêm/sửa số lượng trong giỏ hàng.)

    // 1. Kiểm tra sản phẩm cùng size đã có trong giỏ chưa
    public boolean checkTrungTrongGio(String maKhachHang, String maSanPham, String kichCo) {

        String sql = "SELECT * FROM giohang "
                   + "WHERE makhachhang = ? "
                   + "AND masanpham = ? "
                   + "AND kichco = ?";

        try (
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, maKhachHang);
            ps.setString(2, maSanPham);
            ps.setString(3, kichCo);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // IN THEO YÊU CẦU: 1 dòng giỏ = 1 sản phẩm + size + (tên in, số in, kiểu in). Cùng bộ thì cộng dồn số lượng,
    // khác bộ (hoặc 1 bên không in) thì là dòng riêng.
    private static final String DK_IN = " AND ISNULL(tenin,'') = ? AND ISNULL(soin,'') = ? AND ISNULL(mathietke,0) = ? AND loaiao IS NULL";

    private static String tenInKhoa(GioHang item) {
        return item.getTenin() == null ? "" : item.getTenin();
    }

    private static String soInKhoa(GioHang item) {
        return item.getSoin() == null ? "" : item.getSoin();
    }

    public boolean checkTrungDongGio(GioHang item) {

        String sql = "SELECT 1 FROM giohang "
                   + "WHERE makhachhang = ? "
                   + "AND masanpham = ? "
                   + "AND kichco = ?"
                   + DK_IN;

        try (
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, item.getMakhachhang());
            ps.setString(2, item.getMasanpham());
            ps.setString(3, item.getKichco());
            ps.setString(4, tenInKhoa(item));
            ps.setString(5, soInKhoa(item));
            ps.setInt(6, item.getMathietke());

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
    // 1b. Lấy số lượng ĐANG CÓ trong giỏ của đúng 1 sản phẩm + size (0 nếu
    // chưa có trong giỏ). Dùng để kiểm tra giới hạn tối đa (mỗi sản phẩm
    // tối đa 10 cái) trước khi cộng thêm số lượng mới vào giỏ.
    public int getSoLuongTrongGio(String maKhachHang, String maSanPham, String kichCo) {

        // IN THEO YÊU CẦU: cộng TẤT CẢ dòng (in / không in) của cùng sản phẩm + size vì chung 1 kho.
        String sql = "SELECT ISNULL(SUM(soluong), 0) AS soluong FROM giohang "
                   + "WHERE makhachhang = ? "
                   + "AND masanpham = ? "
                   + "AND kichco = ?";

        try (
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, maKhachHang);
            ps.setString(2, maSanPham);
            ps.setString(3, kichCo);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("soluong");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }


    // 2. Thêm sản phẩm vào giỏ
    // Nếu trùng sản phẩm + size thì cộng số lượng
    public boolean activeThemGioHang(GioHang item) {

        try (
            Connection conn = dbconnect.getConnection()
        ) {


            if (checkTrungDongGio(item)) {


                String sql = "UPDATE giohang "
                           + "SET soluong = soluong + ? "
                           + "WHERE makhachhang = ? "
                           + "AND masanpham = ? "
                           + "AND kichco = ?"
                           + DK_IN;


                try(
                    PreparedStatement ps = conn.prepareStatement(sql)
                ){

                    ps.setInt(1,item.getSoluong());
                    ps.setString(2,item.getMakhachhang());
                    ps.setString(3,item.getMasanpham());
                    ps.setString(4,item.getKichco());
                    ps.setString(5,tenInKhoa(item));
                    ps.setString(6,soInKhoa(item));
                    ps.setInt(7,item.getMathietke());

                    return ps.executeUpdate() > 0;
                }


            }else{


                // IN THEO YÊU CẦU: dòng có in thì lưu thêm tên / số / kiểu in / phí in (phí đã nằm trong giaban).
                String sql = item.isCoIn()
                           ? "INSERT INTO giohang "
                           + "(makhachhang,masanpham,soluong,kichco,giaban,tenin,soin,mathietke,phiin) "
                           + "VALUES(?,?,?,?,?,?,?,?,?)"
                           : "INSERT INTO giohang "
                           + "(makhachhang,masanpham,soluong,kichco,giaban) "
                           + "VALUES(?,?,?,?,?)";


                try(
                    PreparedStatement ps = conn.prepareStatement(sql)
                ){

                    ps.setString(1,item.getMakhachhang());
                    ps.setString(2,item.getMasanpham());
                    ps.setInt(3,item.getSoluong());
                    ps.setString(4,item.getKichco());
                    ps.setInt(5,item.getGiaban());
                    if (item.isCoIn()) {
                        ps.setString(6,item.getTenin() == null || item.getTenin().isEmpty() ? null : item.getTenin());
                        ps.setString(7,item.getSoin() == null || item.getSoin().isEmpty() ? null : item.getSoin());
                        ps.setInt(8,item.getMathietke());
                        ps.setInt(9,item.getPhiin());
                    }


                    return ps.executeUpdate() > 0;

                }

            }


        } catch(Exception e){

            e.printStackTrace();

        }


        return false;
    }



    // 3. Lấy danh sách giỏ hàng theo khách hàng
    // FIX: JOIN thêm bảng nguoidung để lấy tensanpham -> dùng tra các size
    // thực tế đang có của sản phẩm đó (đồng bộ size với nguoidung).
    public ArrayList<GioHang> getDanhSachGioHang(String maKhachHang){

        ArrayList<GioHang> list = new ArrayList<>();


        String sql = "SELECT gh.magiohang,"
                   + "gh.makhachhang,"
                   + "gh.masanpham,"
                   + "nd.tensanpham,"
                   + "gh.soluong,"
                   + "gh.kichco,"
                   + "gh.giaban,"
                   + "gh.tenin,gh.soin,gh.mathietke,gh.phiin,gh.matkmau,gh.phimau,gh.motamau,gh.loaiao,gh.phuthuloai,gh.chucdanh,"
                   + "k.tenkieu AS tenkieuin,k.mauchu AS mauin,k.kieuchu AS fontin,"
                   + "nd.soluongsanpham AS tonkho,nd.hinhanh AS hinhanh "
                   + "FROM giohang gh "
                   + "LEFT JOIN nguoidung nd ON gh.masanpham = nd.masanpham "
                   + "LEFT JOIN kieuin k ON k.makieu = gh.mathietke "
                   + "WHERE gh.makhachhang = ?";


        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setString(1,maKhachHang);


            ResultSet rs = ps.executeQuery();


            while(rs.next()){


                GioHang gh = new GioHang();


                gh.setMagiohang(
                    rs.getInt("magiohang")
                );


                gh.setMakhachhang(
                    rs.getString("makhachhang")
                );


                gh.setMasanpham(
                    rs.getString("masanpham")
                );


                gh.setTensanpham(
                    rs.getString("tensanpham")
                );


                gh.setSoluong(
                    rs.getInt("soluong")
                );


                gh.setKichco(
                    rs.getString("kichco")
                );


                gh.setGiaban(
                    rs.getInt("giaban")
                );
                gh.setTenin(rs.getString("tenin"));
                gh.setSoin(rs.getString("soin"));
                gh.setMathietke(rs.getInt("mathietke"));
                gh.setPhiin(rs.getInt("phiin"));
                // LOẠI ÁO
                gh.setLoaiao(rs.getString("loaiao"));
                gh.setPhuthuloai(rs.getInt("phuthuloai"));
                gh.setChucdanh(rs.getString("chucdanh"));
                // MUA ÁO THIẾT KẾ MÀU
                gh.setMatkmau(rs.getInt("matkmau"));
                gh.setPhimau(rs.getInt("phimau"));
                gh.setMotamau(rs.getString("motamau"));
                gh.setTenkieuin(rs.getString("tenkieuin"));
                gh.setMauin(rs.getString("mauin"));
                gh.setFontin(rs.getString("fontin"));

                // Tồn kho hiện tại (để giỏ hàng hiển thị & giới hạn số lượng mua)
                gh.setTonKho(
                    rs.getInt("tonkho")
                );

                // Ảnh sản phẩm (hiện ở trang thanh toán)
                gh.setHinhanh(rs.getString("hinhanh"));

                list.add(gh);

            }


        }catch(Exception e){

            e.printStackTrace();

        }


        return list;

    }

    // FIX MỚI: Lấy danh sách size THỰC TẾ đang có trong bảng nguoidung cho
    // 1 tên sản phẩm - dùng để đổ vào dropdown size ở giỏ hàng, thay vì
    // hardcode cứng S/M/L/XL như trước (sản phẩm nguoidung có size gì thì
    // giỏ hàng chỉ được hiện đúng size đó).
    public ArrayList<String> layDanhSachSizeTheoTen(String tenSanPham){

        ArrayList<String> list = new ArrayList<>();

        String sql = "SELECT DISTINCT kichco FROM nguoidung "
                   + "WHERE tensanpham = ? "
                   + "ORDER BY kichco";

        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setString(1, tenSanPham);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){
                list.add(rs.getString("kichco"));
            }

        }catch(Exception e){

            e.printStackTrace();

        }

        return list;

    }
    // FIX MỚI: Tra đúng "masanpham" (mã đầy đủ, VD mu1-XXL) tương ứng với
    // 1 tên sản phẩm + 1 size cụ thể. Dùng khi khách ĐỔI SIZE trong giỏ
    // hàng, để cập nhật lại đúng masanpham khớp với size mới chọn -
    // tránh tình trạng giỏ hiển thị size mới nhưng kho vẫn bị trừ theo
    // masanpham (size) cũ.
    public String layMaSanPhamTheoSize(String tenSanPham, String kichCo) {

        String sql = "SELECT masanpham FROM nguoidung "
                   + "WHERE tensanpham = ? "
                   + "AND kichco = ?";

        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setString(1, tenSanPham);
            ps.setString(2, kichCo);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getString("masanpham");
            }

        }catch(Exception e){

            e.printStackTrace();

        }

        return null;
    }

    // IN ÁO THEO YÊU CẦU: phụ kiện (danh mục PhuKienDAO.DANH_MUC) không có in tên / số.
    public java.util.Set<String> layMaPhuKien() {

        java.util.Set<String> kq = new java.util.HashSet<>();

        try (
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT masanpham FROM nguoiban WHERE danhmuc = ?")
        ) {

            ps.setString(1, PhuKienDAO.DANH_MUC);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    kq.add(rs.getString(1));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return kq;
    }

    public boolean laDongPhuKien(int maGioHang, String maKhachHang) {

        String sql = "SELECT 1 FROM giohang gh JOIN nguoiban nb ON nb.masanpham = gh.masanpham "
                   + "WHERE gh.magiohang = ? AND gh.makhachhang = ? AND nb.danhmuc = ?";

        try (
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setInt(1, maGioHang);
            ps.setString(2, maKhachHang);
            ps.setString(3, PhuKienDAO.DANH_MUC);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
    // ==== IN ÁO THEO YÊU CẦU: khách chọn / bỏ in NGAY TRONG GIỎ HÀNG (lúc chuẩn bị thanh toán) ====
    // giaban = giá sản phẩm + phí in, nên khi đổi in chỉ cần trừ phí in cũ rồi cộng phí in mới.
    // Luôn kèm makhachhang để khách không sửa được giỏ của người khác.
    public boolean datIn(int maGioHang, String maKhachHang, String tenIn, String soIn,
            model.KieuIn kieu, Integer phiMauThietKe) {

        String sqlPhiCu = "SELECT ISNULL(gh.phiin,0) - ISNULL(k.phi,0) AS phimau "
                + "FROM giohang gh LEFT JOIN kieuin k ON k.makieu = gh.mathietke "
                + "WHERE gh.magiohang = ? AND gh.makhachhang = ?";
        String sqlUpdate = "UPDATE giohang "
                + "SET giaban = giaban - ISNULL(phiin,0) + ?, "
                + "tenin = ?, soin = ?, mathietke = ?, phiin = ? "
                + "WHERE magiohang = ? AND makhachhang = ?";

        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int phiMau = 0;
                try (PreparedStatement psCu = conn.prepareStatement(sqlPhiCu)) {
                    psCu.setInt(1, maGioHang);
                    psCu.setString(2, maKhachHang);
                    try (ResultSet rs = psCu.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        // Không chọn dropdown nghĩa là giữ khoản thiết kế đã lưu; giá 0 là bỏ khoản đó.
                        phiMau = phiMauThietKe == null ? Math.max(0, rs.getInt("phimau")) : phiMauThietKe;
                    }
                }

                long phiTong = (long) kieu.getPhi() + phiMau;
                if (phiMau < 0 || phiTong > Integer.MAX_VALUE) {
                    conn.rollback();
                    return false;
                }

                try (PreparedStatement ps = conn.prepareStatement(sqlUpdate)) {
                    ps.setInt(1, (int) phiTong);
                    ps.setString(2, tenIn == null || tenIn.isEmpty() ? null : tenIn);
                    ps.setString(3, soIn == null || soIn.isEmpty() ? null : soIn);
                    ps.setInt(4, kieu.getMakieu());
                    ps.setInt(5, (int) phiTong);
                    ps.setInt(6, maGioHang);
                    ps.setString(7, maKhachHang);
                    boolean ok = ps.executeUpdate() > 0;
                    if (ok) {
                        conn.commit();
                    } else {
                        conn.rollback();
                    }
                    return ok;
                }
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean boIn(int maGioHang, String maKhachHang) {

        String sql = "UPDATE giohang "
                   + "SET giaban = giaban - ISNULL(phiin,0), "
                   + "tenin = NULL, soin = NULL, mathietke = NULL, phiin = 0 "
                   + "WHERE magiohang = ? AND makhachhang = ?";

        try (
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setInt(1, maGioHang);
            ps.setString(2, maKhachHang);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
    // ==== LOẠI ÁO: dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in tên và số ====
    // Phụ thu theo loại nằm trong giaban (giống phiin / phimau): đổi loại = trừ phụ thu cũ, cộng phụ thu mới.
    // Luôn kèm makhachhang để khách không sửa được giỏ của người khác.

    /** Đọc nhanh 1 dòng giỏ (kèm tên / số in và loại áo) để servlet kiểm tra quy tắc; null nếu không có. */
    public GioHang layMotDong(int maGioHang, String maKhachHang) {
        String sql = "SELECT magiohang, masanpham, soluong, tenin, soin, loaiao, phuthuloai, chucdanh "
                + "FROM giohang WHERE magiohang = ? AND makhachhang = ?";
        try (Connection conn = dbconnect.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maGioHang);
            ps.setString(2, maKhachHang);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    GioHang g = new GioHang();
                    g.setMagiohang(rs.getInt("magiohang"));
                    g.setMasanpham(rs.getString("masanpham"));
                    g.setSoluong(rs.getInt("soluong"));
                    g.setTenin(rs.getString("tenin"));
                    g.setSoin(rs.getString("soin"));
                    g.setLoaiao(rs.getString("loaiao"));
                    g.setPhuthuloai(rs.getInt("phuthuloai"));
                    g.setChucdanh(rs.getString("chucdanh"));
                    return g;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Đặt / đổi / bỏ loại áo cho 1 dòng giỏ.
     *
     * @param loai     null = bỏ loại (về áo cầu thủ thường). Loại KHONGIN sẽ xóa luôn nội dung in của dòng.
     * @param chucDanh chỉ lưu khi loại là BANHUANLUYEN.
     */
    public boolean datLoaiAo(int maGioHang, String maKhachHang, model.LoaiAo loai, String chucDanh) {
        boolean khongIn = loai != null && model.LoaiAo.KHONG_IN.equals(loai.getMa());
        boolean banHuanLuyen = loai != null && model.LoaiAo.BAN_HUAN_LUYEN.equals(loai.getMa());
        int phuThu = loai == null ? 0 : loai.getPhuthu();
        String sql = "UPDATE giohang SET giaban = giaban - ISNULL(phuthuloai,0)"
                + (khongIn ? " - ISNULL(phiin,0)" : "") + " + ?, "
                + (khongIn ? "tenin = NULL, soin = NULL, mathietke = NULL, phiin = 0, " : "")
                + "loaiao = ?, phuthuloai = ?, chucdanh = ? "
                + "WHERE magiohang = ? AND makhachhang = ?";
        try (Connection conn = dbconnect.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, phuThu);
            ps.setString(2, loai == null ? null : loai.getMa());
            ps.setInt(3, phuThu);
            ps.setString(4, banHuanLuyen && chucDanh != null && !chucDanh.isEmpty() ? chucDanh : null);
            ps.setInt(5, maGioHang);
            ps.setString(6, maKhachHang);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Thêm áo DỰ PHÒNG: tạo dòng giỏ mới sao chép sản phẩm / size / nội dung in của dòng nguồn,
     * gắn loại DUBI. Chỉ nhân bản được từ dòng áo thường hoặc dòng đã là dự phòng.
     */
    public boolean nhanBanDuPhong(int maGioHang, String maKhachHang, int phuThuDuPhong, int soLuong) {
        String sql = "INSERT INTO giohang "
                + "(makhachhang,masanpham,soluong,kichco,giaban,tenin,soin,mathietke,phiin,matkmau,phimau,motamau,loaiao,phuthuloai,chucdanh) "
                + "SELECT makhachhang,masanpham,?,kichco,giaban - ISNULL(phuthuloai,0) + ?,tenin,soin,mathietke,phiin,matkmau,phimau,motamau,'DUBI',?,NULL "
                + "FROM giohang WHERE magiohang = ? AND makhachhang = ? AND (loaiao IS NULL OR loaiao = 'DUBI')";
        try (Connection conn = dbconnect.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, soLuong);
            ps.setInt(2, phuThuDuPhong);
            ps.setInt(3, phuThuDuPhong);
            ps.setInt(4, maGioHang);
            ps.setString(5, maKhachHang);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Tổng số lượng của 1 mã sản phẩm trong giỏ (gồm cả các dòng áo dự phòng / dòng in khác nhau),
    // loại trừ 1 dòng (truyền -1 nếu không cần loại trừ). Dùng để kiểm tra tồn kho theo TỔNG.
    public int tongSoLuongTrongGio(String maKhachHang, String maSanPham, int loaiTruMaGioHang) {
        String sql = "SELECT ISNULL(SUM(soluong),0) FROM giohang "
                   + "WHERE makhachhang=? AND masanpham=? AND magiohang<>?";
        try (Connection conn = dbconnect.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, maKhachHang);
            ps.setString(2, maSanPham);
            ps.setInt(3, loaiTruMaGioHang);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 4. Cập nhật số lượng + kích cỡ trong giỏ hàng
    // FIX: trước đây chỉ update soluong + kichco, KHÔNG update masanpham
    // (mã sản phẩm gắn với size cụ thể, VD mu1-L / mu1-XXL). Hậu quả: khi
    // khách đổi size trong giỏ, cột kichco đổi đúng nhưng masanpham vẫn
    // là mã của size CŨ -> lúc kiểm tra tồn kho / trừ kho khi thanh toán
    // (đều dựa vào masanpham) bị trừ NHẦM sang size cũ thay vì size mới
    // khách vừa chọn. Nay update thêm cả masanpham cho khớp với size mới.
    public boolean updateGioHang(int maGioHang, int soLuongMoi, String kichCo, String maSanPhamMoi){

        String sql = "UPDATE giohang "
                   + "SET soluong = ?, kichco = ?, masanpham = ? "
                   + "WHERE magiohang = ?";


        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setInt(1, soLuongMoi);
            ps.setString(2, kichCo);
            ps.setString(3, maSanPhamMoi);
            ps.setInt(4, maGioHang);


            return ps.executeUpdate() > 0;


        }catch(Exception e){

            e.printStackTrace();

        }


        return false;
    }



    // 5. Cập nhật số lượng (giữ tương thích code cũ)
    public boolean updateSoLuong(int maGioHang, int soLuongMoi){

        String sql = "UPDATE giohang "
                   + "SET soluong = ? "
                   + "WHERE magiohang = ?";


        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setInt(1,soLuongMoi);
            ps.setInt(2,maGioHang);


            return ps.executeUpdate() > 0;


        }catch(Exception e){

            e.printStackTrace();

        }


        return false;
    }



    // 6. Xóa sản phẩm khỏi giỏ hàng
    public boolean deleteSanPhamKhoiGio(int maGioHang){

        String sql = "DELETE FROM giohang "
                   + "WHERE magiohang = ?";


        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setInt(1,maGioHang);


            return ps.executeUpdate() > 0;


        }catch(Exception e){

            e.printStackTrace();

        }


        return false;
    }




    // 6b. Xóa sản phẩm khỏi giỏ hàng CỦA ĐÚNG khách hàng đó.
    // FIX: bản deleteSanPhamKhoiGio(int) chỉ lọc theo magiohang nên khách này xóa được giỏ của khách khác.
    public boolean deleteSanPhamKhoiGio(int maGioHang, String maKhachHang){

        String sql = "DELETE FROM giohang "
                   + "WHERE magiohang = ? AND makhachhang = ?";

        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setInt(1,maGioHang);
            ps.setString(2,maKhachHang);

            return ps.executeUpdate() > 0;

        }catch(Exception e){

            e.printStackTrace();

        }

        return false;
    }

    // 7. Lấy tồn kho sản phẩm
    public int getTonKho(String maSanPham){

        String sql = "SELECT soluongsanpham "
                   + "FROM nguoidung "
                   + "WHERE masanpham = ?";


        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setString(1,maSanPham);


            ResultSet rs = ps.executeQuery();


            if(rs.next()){

                return rs.getInt("soluongsanpham");

            }


        }catch(Exception e){

            e.printStackTrace();

        }


        return 0;
    }




    // 8. Trừ tồn kho khi mua hàng
    // FIX: chỉ update bảng nguoiban. Bảng nguoidung được trigger DB
    // (nguoiban -> nguoidung) tự đồng bộ. Trước đây code update cả 2 bảng
    // thủ công => nguoidung bị trừ 2 lần (1 lần update trực tiếp + 1 lần do
    // trigger kích hoạt khi update nguoiban), khiến mua 1 sản phẩm bị trừ 2.
    // Nếu DB của bạn KHÔNG có trigger đồng bộ nguoiban -> nguoidung, hãy bật
    // lại đoạn update nguoidung bên dưới (đã comment) và xoá trigger ở DB.
    //
    // FIX MỚI: bảng khohang (Quản lý kho hàng) trước đây KHÔNG hề bị trừ khi
    // có đơn hàng, nên "SL Tồn" ở đó luôn giữ nguyên số nhập ban đầu dù đã
    // bán hết, nhìn như tồn kho ảo/gấp đôi so với thực tế (Quản lý size).
    // Nay trừ luôn soluongton bên khohang, đồng bộ đúng số thực đã bán.
    public boolean truTonKho(String maSanPham,int soLuongMua){

        String sqlNguoiBan = "UPDATE nguoiban "
                   + "SET soluongsanpham = soluongsanpham - ?, "
                   // FIX: giữ nguyên "Ngừng bán" ('0'); trước đây mọi đơn mua đều đặt lại thành '1'/'2'.
                   + "trangthai = CASE WHEN trangthai = '0' THEN '0' "
                   + "WHEN soluongsanpham - ? <= 0 "
                   + "THEN '2' ELSE '1' END "
                   + "WHERE masanpham = ? "
                   + "AND soluongsanpham >= ?";

        String sqlKhoHang = "UPDATE khohang "
                   + "SET soluongton = CASE WHEN soluongton - ? < 0 THEN 0 ELSE soluongton - ? END "
                   + "WHERE masanpham = ?";

        /* Không dùng nữa vì trigger DB đã tự đồng bộ nguoiban -> nguoidung.
           Chỉ bật lại nếu chắc chắn DB KHÔNG có trigger này.
        String sqlNguoiDung = "UPDATE nguoidung "
                   + "SET soluongsanpham = soluongsanpham - ?, "
                   + "trangthai = CASE "
                   + "WHEN soluongsanpham - ? <= 0 "
                   + "THEN '2' ELSE '1' END "
                   + "WHERE masanpham = ? "
                   + "AND soluongsanpham >= ?";
        */

        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement psNb = conn.prepareStatement(sqlNguoiBan)
        ){

            psNb.setInt(1,soLuongMua);
            psNb.setInt(2,soLuongMua);
            psNb.setString(3,maSanPham);
            psNb.setInt(4,soLuongMua);
            boolean okNb = psNb.executeUpdate() > 0;

            if (okNb) {
                try (PreparedStatement psKho = conn.prepareStatement(sqlKhoHang)) {
                    psKho.setInt(1, soLuongMua);
                    psKho.setInt(2, soLuongMua);
                    psKho.setString(3, maSanPham);
                    psKho.executeUpdate();
                }
            }

            return okNb;

        }catch(Exception e){

            e.printStackTrace();

        }


        return false;

    }




    // 9. Cộng lại tồn kho khi hủy đơn
    // FIX: chỉ update bảng nguoiban. Bảng nguoidung được trigger DB
    // (nguoiban -> nguoidung) tự đồng bộ. Trước đây code cộng thủ công cả 2
    // bảng => nguoidung bị cộng 2 lần (1 lần update trực tiếp + 1 lần do
    // trigger), khiến tồn kho khách nhìn thấy bị đội lên nhiều hơn cả số
    // lượng đã nhập mỗi khi có đơn bị hủy.
    //
    // FIX MỚI: cộng lại đúng bên khohang (SL Tồn) khi đơn bị hủy, đồng bộ
    // với việc trừ ở truTonKho() phía trên.
    public boolean congTonKho(String maSanPham,int soLuong){

        // FIX: chỉ chuyển "Hết hàng" ('2') -> "Còn hàng" ('1'). Trước đây điều kiện "soluongsanpham + ? > 0"
        // luôn đúng nên sản phẩm "Ngừng bán" ('0') bị bật lại thành "Còn hàng" mỗi khi có đơn bị hủy.
        String sqlNguoiBan = "UPDATE nguoiban "
                   + "SET soluongsanpham = soluongsanpham + ?, "
                   + "trangthai = CASE WHEN trangthai = '2' THEN '1' ELSE trangthai END "
                   + "WHERE masanpham = ?";

        String sqlKhoHang = "UPDATE khohang "
                   + "SET soluongton = soluongton + ? "
                   + "WHERE masanpham = ?";


        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement psNb = conn.prepareStatement(sqlNguoiBan)
        ){

            psNb.setInt(1,soLuong);
            psNb.setString(2,maSanPham);
            boolean okNb = psNb.executeUpdate() > 0;

            if (okNb) {
                try (PreparedStatement psKho = conn.prepareStatement(sqlKhoHang)) {
                    psKho.setInt(1, soLuong);
                    psKho.setString(2, maSanPham);
                    psKho.executeUpdate();
                }
            }

            return okNb;



        }catch(Exception e){

            e.printStackTrace();

        }


        return false;

    }    // 10. Xóa toàn bộ giỏ hàng sau khi đặt hàng
    public boolean clearCart(String maKhachHang){

        String sql = "DELETE FROM giohang "
                   + "WHERE makhachhang = ?";


        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){

            ps.setString(1,maKhachHang);


            return ps.executeUpdate() > 0;


        }catch(Exception e){

            e.printStackTrace();

        }


        return false;

    }




    // 11. Tạo dữ liệu trạng thái đơn hàng
    // FIX: trước đây trả về boolean nên khi đặt nhiều sản phẩm trong 1 lần
    // thanh toán, servlet không biết được TỪNG mã trạng thái (matrangthai)
    // vừa được tạo ra là mã nào -> thông báo "Đặt hàng thành công" chỉ hiện
    // được đúng 1 mã (madonhang) dù bảng danh sách bên dưới hiển thị nhiều
    // dòng #ORD-x khác nhau (mỗi dòng là 1 matrangthai). Nay trả về đúng
    // matrangthai vừa insert (dùng RETURN_GENERATED_KEYS) để servlet gom đủ
    // tất cả mã và hiển thị hết trong thông báo. Trả về -1 nếu insert lỗi.
    public int taoDonHang(GioHang item,int maDonHang,int giaSauGiam){


        // IN THEO YÊU CẦU: dòng có in thì lưu NGUYÊN BẢN nội dung in (kể cả tên / màu / font kiểu in lúc đặt).
        String sql = "INSERT INTO trangthai "
                   + "(madonhang,"
                   + "magiohang,"
                   + "makhachhang,"
                   + "masanpham,"
                   + "soluong,"
                   + "kichco,"
                   + "giaban,"
                   + "ngaymua,"
                   + "tinhtrang"
                   + (item.isCoIn() ? ",tenin,soin,mathietke,tenkieuin,mauin,fontin,phiin,trangthaiin" : "")
                   // MUA ÁO THIẾT KẾ MÀU: dòng áo thiết kế lưu NGUYÊN BẢN màu / logo lúc đặt
                   + (item.isCoMau() ? ",matkmau,phimau,motamau,trangthaimau" : "")
                   + (item.isCoLoai() ? ",loaiao,phuthuloai,chucdanh" : "")
                   + ")"
                   + " VALUES(?,?,?,?,?,?,?,GETDATE(),0"
                   + (item.isCoIn() ? ",?,?,?,?,?,?,?,0" : "")
                   + (item.isCoMau() ? ",?,?,?,0" : "") + (item.isCoLoai() ? ",?,?,?" : "")   // trangthaimau = 0: CHỜ QTV DUYỆT thiết kế
                   + ")";



        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)
        ){


            ps.setInt(1,maDonHang);

            ps.setInt(2,item.getMagiohang());

            ps.setString(3,item.getMakhachhang());

            ps.setString(4,item.getMasanpham());

            ps.setInt(5,item.getSoluong());

            ps.setString(6,item.getKichco());

            ps.setInt(7,giaSauGiam);

            if (item.isCoIn()) {
                ps.setString(8,item.getTenin() == null || item.getTenin().isEmpty() ? null : item.getTenin());
                ps.setString(9,item.getSoin() == null || item.getSoin().isEmpty() ? null : item.getSoin());
                ps.setInt(10,item.getMathietke());
                ps.setString(11,item.getTenkieuin());
                ps.setString(12,item.getMauin());
                ps.setString(13,item.getFontin());
                ps.setInt(14,item.getPhiin());
            }

            if (item.isCoMau()) {
                int vt = item.isCoIn() ? 15 : 8;   // sau các tham số in (nếu có)
                if (item.getMatkmau() > 0) {
                    ps.setInt(vt, item.getMatkmau());
                } else {
                    ps.setNull(vt, java.sql.Types.INTEGER);
                }
                ps.setInt(vt + 1, item.getPhimau());
                ps.setString(vt + 2, item.getMotamau());
            }
            if (item.isCoLoai()) {
                int vl = 8 + (item.isCoIn() ? 7 : 0) + (item.isCoMau() ? 3 : 0);   // sau các tham số in / màu (nếu có)
                ps.setString(vl, item.getLoaiao());
                ps.setInt(vl + 1, item.getPhuthuloai());
                ps.setString(vl + 2, item.getChucdanh() == null || item.getChucdanh().isEmpty() ? null : item.getChucdanh());
            }



            int soDongAnhHuong = ps.executeUpdate();

            if (soDongAnhHuong > 0) {

                ResultSet rs = ps.getGeneratedKeys();

                if (rs.next()) {

                    return rs.getInt(1);

                }

            }



        }catch(Exception e){

            e.printStackTrace();

        }



        return -1;

    }




    // 12. Tính tổng tiền giỏ hàng
    public int getTongTienGioHang(String maKhachHang){


        int tongTien = 0;


        String sql = "SELECT SUM(giaban * soluong) AS tong "
                   + "FROM giohang "
                   + "WHERE makhachhang = ?";



        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){


            ps.setString(1,maKhachHang);


            ResultSet rs = ps.executeQuery();



            if(rs.next()){

                tongTien = rs.getInt("tong");

            }



        }catch(Exception e){

            e.printStackTrace();

        }



        return tongTien;

    }





    // 13. Đếm số lượng sản phẩm trong giỏ
    public int countCart(String maKhachHang){


        int count = 0;


        String sql = "SELECT COUNT(*) AS soluong "
                   + "FROM giohang "
                   + "WHERE makhachhang = ?";



        try(
            Connection conn = dbconnect.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ){


            ps.setString(1,maKhachHang);


            ResultSet rs = ps.executeQuery();



            if(rs.next()){

                count = rs.getInt("soluong");

            }



        }catch(Exception e){

            e.printStackTrace();

        }



        return count;

    }

    // ==== Các method chạy trong 1 transaction (gói GiaoHang_Shipper) ====
    public boolean deleteSanPhamKhoiGio(Connection conn, int maGioHang, String maKhachHang) throws SQLException {
        String sql = "DELETE FROM giohang WHERE magiohang=? AND makhachhang=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maGioHang);
            ps.setString(2, maKhachHang);
            return ps.executeUpdate() == 1;
        }
    }

    public boolean verifyCartItem(Connection conn, GioHang item, String maKhachHang) throws SQLException {
        String sql = "SELECT masanpham,soluong,kichco,giaban FROM giohang WITH(UPDLOCK,HOLDLOCK) "
                + "WHERE magiohang=? AND makhachhang=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, item.getMagiohang());
            ps.setString(2, maKhachHang);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next()
                        && java.util.Objects.equals(item.getMasanpham(), rs.getString("masanpham"))
                        && item.getSoluong() == rs.getInt("soluong")
                        && java.util.Objects.equals(item.getKichco(), rs.getString("kichco"))
                        && item.getGiaban() == rs.getInt("giaban");
            }
        }
    }

    public boolean truTonKho(Connection conn, String maSanPham, int soLuongMua) throws SQLException {
        if (soLuongMua <= 0) {
            return false;
        }
        String sqlNguoiBan = "UPDATE nguoiban SET soluongsanpham=soluongsanpham-?, "
                + "trangthai=CASE WHEN trangthai='0' THEN '0' WHEN soluongsanpham-?<=0 THEN '2' ELSE '1' END "
                + "WHERE masanpham=? AND soluongsanpham>=?";
        try (PreparedStatement ps = conn.prepareStatement(sqlNguoiBan)) {
            ps.setInt(1, soLuongMua);
            ps.setInt(2, soLuongMua);
            ps.setString(3, maSanPham);
            ps.setInt(4, soLuongMua);
            if (ps.executeUpdate() != 1) {
                return false;
            }
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE khohang SET soluongton=CASE WHEN soluongton-?<0 THEN 0 ELSE soluongton-? END WHERE masanpham=?")) {
            ps.setInt(1, soLuongMua);
            ps.setInt(2, soLuongMua);
            ps.setString(3, maSanPham);
            if (ps.executeUpdate() != 1) {
                throw new SQLException("Không cập nhật được tồn kho khohang cho " + maSanPham);
            }
        }
        return true;
    }

    public void congTonKho(Connection conn, String maSanPham, int soLuong) throws SQLException {
        if (soLuong <= 0) {
            throw new SQLException("Số lượng hoàn kho không hợp lệ");
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE nguoiban SET soluongsanpham=soluongsanpham+?,"
                + "trangthai=CASE WHEN trangthai='2' THEN '1' ELSE trangthai END WHERE masanpham=?")) {
            ps.setInt(1, soLuong);
            ps.setString(2, maSanPham);
            if (ps.executeUpdate() != 1) {
                throw new SQLException("Không cập nhật được tồn người bán cho " + maSanPham);
            }
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE khohang SET soluongton=soluongton+? WHERE masanpham=?")) {
            ps.setInt(1, soLuong);
            ps.setString(2, maSanPham);
            if (ps.executeUpdate() != 1) {
                throw new SQLException("Không cập nhật được tồn kho khohang cho " + maSanPham);
            }
        }
    }

    public int taoDonHang(Connection conn, GioHang item, int maDonHang, int giaSauGiam) throws SQLException {
        // Cùng logic với taoDonHang(item, ...) bên trên nhưng chạy trong transaction của DonHangServlet.
        // IN THEO YÊU CẦU: dòng có in thì lưu NGUYÊN BẢN nội dung in (kể cả tên / màu / font kiểu in lúc đặt).
        String sql = "INSERT INTO trangthai "
                + "(madonhang,magiohang,makhachhang,masanpham,soluong,kichco,giaban,ngaymua,tinhtrang"
                + (item.isCoIn() ? ",tenin,soin,mathietke,tenkieuin,mauin,fontin,phiin,trangthaiin" : "")
                // MUA ÁO THIẾT KẾ MÀU: dòng áo thiết kế lưu NGUYÊN BẢN màu / logo lúc đặt
                + (item.isCoMau() ? ",matkmau,phimau,motamau,trangthaimau" : "")
                   + (item.isCoLoai() ? ",loaiao,phuthuloai,chucdanh" : "")
                + ") VALUES(?,?,?,?,?,?,?,GETDATE(),0"
                + (item.isCoIn() ? ",?,?,?,?,?,?,?,0" : "")
                + (item.isCoMau() ? ",?,?,?,0" : "") + (item.isCoLoai() ? ",?,?,?" : "")   // trangthaimau = 0: CHỜ QTV DUYỆT thiết kế
                + ")";
        try (PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, maDonHang);
            ps.setInt(2, item.getMagiohang());
            ps.setString(3, item.getMakhachhang());
            ps.setString(4, item.getMasanpham());
            ps.setInt(5, item.getSoluong());
            ps.setString(6, item.getKichco());
            ps.setInt(7, giaSauGiam);
            if (item.isCoIn()) {
                ps.setString(8, item.getTenin() == null || item.getTenin().isEmpty() ? null : item.getTenin());
                ps.setString(9, item.getSoin() == null || item.getSoin().isEmpty() ? null : item.getSoin());
                ps.setInt(10, item.getMathietke());
                ps.setString(11, item.getTenkieuin());
                ps.setString(12, item.getMauin());
                ps.setString(13, item.getFontin());
                ps.setInt(14, item.getPhiin());
            }
            if (item.isCoMau()) {
                int vt = item.isCoIn() ? 15 : 8;   // sau các tham số in (nếu có)
                if (item.getMatkmau() > 0) {
                    ps.setInt(vt, item.getMatkmau());
                } else {
                    ps.setNull(vt, java.sql.Types.INTEGER);
                }
                ps.setInt(vt + 1, item.getPhimau());
                ps.setString(vt + 2, item.getMotamau());
            }
            if (item.isCoLoai()) {
                int vl = 8 + (item.isCoIn() ? 7 : 0) + (item.isCoMau() ? 3 : 0);   // sau các tham số in / màu (nếu có)
                ps.setString(vl, item.getLoaiao());
                ps.setInt(vl + 1, item.getPhuthuloai());
                ps.setString(vl + 2, item.getChucdanh() == null || item.getChucdanh().isEmpty() ? null : item.getChucdanh());
            }
            if (ps.executeUpdate() != 1) {
                return -1;
            }
            try (ResultSet rs = ps.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : -1;
            }
        }
    }
}
