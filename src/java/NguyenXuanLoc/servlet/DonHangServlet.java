package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import model.DonHang;
import model.GioHang;
import model.MaGiamGiaVanChuyen;
import NguyenXuanLoc.model.ShippingFeeCalculator;
import model.dangkytaikhoan;
import modeldao.DonHangDAO;
import modeldao.FlashSaleDAO;
import modeldao.InAnDAO;
import modeldao.MaVanChuyenDAO;
import modeldao.GioHangDAO;
import modeldao.ThanhToanOnlineDAO;
import modeldao.dangkydao;
import NguyenXuanLoc.modeldao.DiemThuongDao;
import connect.dbconnect;

@WebServlet("/donhangservlet")
public class DonHangServlet extends HttpServlet {

    private DonHangDAO donHangDAO = new DonHangDAO();
    private FlashSaleDAO flashDAO = new FlashSaleDAO();   // FLASH SALE
    private GioHangDAO ghDAO = new GioHangDAO();
    private modeldao.PhieuGiamGiaDAO pggDAO = new modeldao.PhieuGiamGiaDAO();   // MÃ GIẢM GIÁ: trừ lượt khi đặt hàng thành công
    private dangkydao dkDAO = new dangkydao();
    private ThanhToanOnlineDAO ttDAO = new ThanhToanOnlineDAO();   // THANH TOÁN ONLINE (chuyển khoản QR)
    private modeldao.QuaTangKemDAO quaTangDAO = new modeldao.QuaTangKemDAO();
    private MaVanChuyenDAO maVanChuyenDAO = new MaVanChuyenDAO();   // MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh)
    private modeldao.DiaChiKhachHangDAO diaChiDAO = new modeldao.DiaChiKhachHangDAO();   // SỔ ĐỊA CHỈ (mặc định + địa chỉ phụ)

    // FIX (mua nhiều sản phẩm bị tách thành nhiều đơn / đơn bị tạo trùng): mỗi khách chỉ được xử lý
    // MỘT yêu cầu thanh toán tại một thời điểm. Trước đây bấm "Xác nhận đặt hàng" 2 lần liên tiếp
    // (hoặc 2 tab) làm 2 request chạy song song cùng đọc 1 giỏ hàng -> tạo 2 đơn cho cùng sản phẩm.
    private static final ConcurrentHashMap<String, Object> KHOA_THANH_TOAN = new ConcurrentHashMap<>();

    // Danh sách sản phẩm KHÁCH ĐÃ TÍCH CHỌN ở giỏ hàng (giohangservlet lưu vào session "listCart" khi
    // bấm "TIẾN HÀNH THANH TOÁN"). Không còn rơi về "lấy toàn bộ giỏ hàng" như trước: khi session đã
    // hết/đã đặt xong, một request gửi lặp sẽ mua nhầm cả những sản phẩm khách KHÔNG chọn.
    @SuppressWarnings("unchecked")
    private ArrayList<GioHang> layDanhSachDaChon(HttpSession session) {

        List<GioHang> selected = (List<GioHang>) session.getAttribute("listCart");

        if (selected == null || selected.isEmpty()) {
            return new ArrayList<>();
        }

        return new ArrayList<>(selected);
    }

    private static Integer parseIntOrNull(String v) {
        try {
            return (v == null || v.trim().isEmpty()) ? null : Integer.valueOf(v.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    // Trang giỏ hàng hiển thị thông báo qua session "toastMessage"/"toastType" (không phải "error").
    private void baoLoiGioHang(HttpSession session, String message) {
        session.setAttribute("toastType", "error");
        session.setAttribute("toastMessage", message);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        HttpSession session = request.getSession();

        String maKH = (String) session.getAttribute("email");

        if (maKH == null || maKH.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        ArrayList<GioHang> listCart = layDanhSachDaChon(session);

        if (listCart.isEmpty()) {
            baoLoiGioHang(session, "Vui lòng chọn sản phẩm ở giỏ hàng rồi bấm thanh toán.");
            response.sendRedirect(request.getContextPath() + "/giohangservlet");
            return;
        }

        Integer tongTien = (Integer) session.getAttribute("thanhTien");

        if (tongTien == null) {

            int total = 0;

            for (GioHang item : listCart) {
                total += item.getGiaban() * item.getSoluong();
            }

            tongTien = total;
        }

        request.setAttribute("tongTien", tongTien);
        int soLuongMua = 0;
        int giaTriDonHang = 0;
        java.util.Set<String> maPhuKien = ghDAO.layMaPhuKien();
        for (GioHang item : listCart) {
            giaTriDonHang += item.getGiaban() * item.getSoluong();
            if (!maPhuKien.contains(item.getMasanpham())) soLuongMua += item.getSoluong();
        }
        request.setAttribute("quaTangDuocNhan", quaTangDAO.layQuaTangApDung(soLuongMua, giaTriDonHang));
        request.setAttribute("shippingBaseFees", ShippingFeeCalculator.getBaseFees());

        // ===== VOUCHER SẢN PHẨM (giống bảng chọn voucher ở giỏ hàng) =====
        // Mã đủ điều kiện xếp trước (giảm nhiều nhất trước); mã chưa đủ điều kiện hiện mờ kèm "mua thêm ... để dùng".
        final int tongGocHang = giaTriDonHang;
        request.setAttribute("tongGoc", tongGocHang);
        request.setAttribute("tienGiamSP", Math.max(0, tongGocHang - tongTien));
        ArrayList<model.PhieuGiamGia> dsMaSanPham = pggDAO.getDanhSachMaGiamGiaKhaDung();
        java.util.Map<String, Integer> giamSanPham = new java.util.HashMap<>();
        java.util.Map<String, Integer> thieuSanPham = new java.util.HashMap<>();
        for (model.PhieuGiamGia pg : dsMaSanPham) {
            int thieu = Math.max(0, pg.getDieukien() - tongGocHang);
            thieuSanPham.put(pg.getMagiamgia(), thieu);
            giamSanPham.put(pg.getMagiamgia(), thieu == 0 ? Math.min(pggDAO.tinhTienGiam(pg, tongGocHang), tongGocHang) : 0);
        }
        dsMaSanPham.sort((a, b) -> {
            boolean oa = thieuSanPham.get(a.getMagiamgia()) == 0, ob = thieuSanPham.get(b.getMagiamgia()) == 0;
            if (oa != ob) {
                return oa ? -1 : 1;
            }
            return Integer.compare(giamSanPham.get(b.getMagiamgia()), giamSanPham.get(a.getMagiamgia()));
        });
        request.setAttribute("dsMaSanPham", dsMaSanPham);
        request.setAttribute("giamSanPham", giamSanPham);
        request.setAttribute("thieuSanPham", thieuSanPham);
        // Mã sản phẩm đang chọn (từ giỏ hàng hoặc vừa chọn ở trang này): kiểm tra lại, không còn dùng được thì bỏ
        String maSPChon = (String) session.getAttribute("maGiamGia");
        if (maSPChon != null && !maSPChon.trim().isEmpty()) {
            model.PhieuGiamGia pgChon = pggDAO.kiemTraMa(maSPChon.trim());
            if (pgChon != null && tongGocHang >= pgChon.getDieukien()) {
                request.setAttribute("maSPChon", pgChon.getMagiamgia());
            }
        }

        // MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh): chỉ hiện ô nhập mã khi database đã chạy migration_magiamgia_vanchuyen.sql
        if (maVanChuyenDAO.coBang()) {
            request.setAttribute("choPhepMaVanChuyen", true);
            request.setAttribute("dsMaVanChuyen", maVanChuyenDAO.getKhaDung());
            // Mã vận chuyển khách đã chọn ở giỏ hàng: điền sẵn vào ô mã, trình duyệt tự kiểm tra lại khi chọn địa chỉ / phương thức
            request.setAttribute("maVanChuyenChon", session.getAttribute("maVanChuyenChon"));
        }

        // ĐIỂM THƯỞNG: thông tin để form thanh toán hiện ô "Dùng điểm"
        try {
            int soDu = DiemThuongDao.laySoDu(maKH);
            int diemToiDa = DiemThuongDao.soDiemToiDaDung(soDu, tongTien);
            request.setAttribute("soDuDiem", soDu);
            request.setAttribute("diemToiDa", diemToiDa);
            request.setAttribute("tienGiamToiDa", DiemThuongDao.tinhTienGiam(diemToiDa));
        } catch (SQLException e) {
            e.printStackTrace(); // lỗi đọc điểm thì chỉ ẩn ô dùng điểm, không chặn thanh toán
        }

        // Danh sách "Mã sản phẩm" hiển thị ở form thanh toán = các sản phẩm ĐÃ CHỌN.
        List<String> listMaSP = new ArrayList<>();
        for (GioHang item : listCart) {
            listMaSP.add(item.getMasanpham());
        }

        request.setAttribute("listMaSP", listMaSP);

        // Lấy thông tin khách hàng đã lưu từ lần thanh toán trước (nếu có) để tự điền form
        dangkytaikhoan thongTinKH = dkDAO.layThongTin(maKH);
        request.setAttribute("thongTinKH", thongTinKH);

        // SỔ ĐỊA CHỈ: chỉ hiện khi DB đã chạy migration_diachi_khachhang.sql. Danh sách đã sắp sẵn: mặc định đứng đầu.
        if (diaChiDAO.coBang()) {
            request.setAttribute("coSoDiaChi", true);
            request.setAttribute("diaChiJson", model.DiaChiKhachHang.jsonDanhSach(diaChiDAO.layDanhSach(maKH)));
        }

        // Các ngân hàng đang bật để khách chọn chuyển khoản (rỗng nếu chưa chạy migration -> form chỉ còn COD)
        List<model.PhuongThucThanhToan> dsNganHang = ttDAO.getPhuongThuc(true);
        if (dsNganHang.isEmpty()) {
            // Form vẫn hiện COD; log để biết lý do không thấy lựa chọn chuyển khoản
            System.err.println("[THANH TOAN ONLINE] Khong co ngan hang nao dang bat: hay chay file db_thanhtoan_online.sql tren database datn "
                    + "(hoac kiem tra bang cauhinh_thanhtoan_online co dong nao bat = 1). Xem them loi SQL phia tren neu co.");
        }
        request.setAttribute("dsNganHang", dsNganHang);

        // ĐẶT CỌC: chỉ cho chọn khi DB đã chạy migration_datcoc.sql. Số tiền cọc ở đây chỉ để hiển thị (tạm tính
        // theo tổng chưa trừ điểm thưởng và chưa gồm phí vận chuyển); số tiền thật do server tính lại khi tạo giao dịch.
        request.setAttribute("choPhepDatCoc", ttDAO.coCotDatCoc());
        request.setAttribute("tiLeCoc", model.ThanhToanOnline.TI_LE_COC);
        request.setAttribute("tienCocDuKien", model.ThanhToanOnline.tinhTienCoc(tongTien));

        request.getRequestDispatcher("/view/thongtinkhachhang.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();

        String maKhachHang = (String) session.getAttribute("email");

        if (maKhachHang == null || maKhachHang.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        Object khoa = KHOA_THANH_TOAN.computeIfAbsent(maKhachHang.trim().toLowerCase(), k -> new Object());

        synchronized (khoa) {
            // Chọn / bỏ voucher sản phẩm ngay tại trang thanh toán (AJAX, không tải lại trang để khỏi mất thông tin đã nhập)
            if ("apDungMaSP".equals(request.getParameter("action"))) {
                apDungMaSanPham(request, response, session, maKhachHang);
                return;
            }
            xuLyDatHang(request, response, session, maKhachHang);
        }
    }

    private static String jsonEsc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ");
    }

    private static String vnd(int n) {
        return String.format(java.util.Locale.forLanguageTag("vi-VN"), "%,d", n) + "đ";
    }

    // Áp dụng (hoặc bỏ nếu để trống) mã giảm giá SẢN PHẨM cho các sản phẩm đã chọn. Server kiểm tra lại toàn bộ,
    // cập nhật session "maGiamGia" + "thanhTien" (DonHangServlet.xuLyDatHang đọc đúng 2 giá trị này khi đặt hàng).
    private void apDungMaSanPham(HttpServletRequest request, HttpServletResponse response,
            HttpSession session, String maKhachHang) throws IOException {

        response.setContentType("application/json;charset=UTF-8");
        ArrayList<GioHang> listCart = layDanhSachDaChon(session);
        if (listCart.isEmpty()) {
            response.getWriter().write("{\"ok\":false,\"thongbao\":\"Không có sản phẩm nào để áp mã, vui lòng quay lại giỏ hàng.\"}");
            return;
        }
        int tongGoc = 0;
        for (GioHang item : listCart) {
            tongGoc += item.getGiaban() * item.getSoluong();
        }
        String ma = request.getParameter("magiamgia");
        ma = ma == null ? "" : ma.trim();

        model.PhieuGiamGia pgg = null;
        int tienGiam = 0;
        String loi = null;
        if (!ma.isEmpty()) {
            pgg = pggDAO.kiemTraMa(ma);
            if (pgg == null) {
                loi = "Mã giảm giá sản phẩm không tồn tại hoặc không còn dùng được (hết hạn, hết lượt hoặc bị tắt).";
            } else if (tongGoc < pgg.getDieukien()) {
                loi = "Mã " + pgg.getMagiamgia() + " áp dụng cho đơn từ " + vnd(pgg.getDieukien())
                        + "; các sản phẩm đang chọn hiện là " + vnd(tongGoc) + ".";
            } else {
                tienGiam = Math.min(pggDAO.tinhTienGiam(pgg, tongGoc), tongGoc);
            }
        }
        if (loi != null) {
            response.getWriter().write("{\"ok\":false,\"thongbao\":\"" + jsonEsc(loi) + "\"}");   // giữ nguyên lựa chọn cũ
            return;
        }

        int thanhTien = Math.max(0, tongGoc - tienGiam);
        if (pgg != null) {
            session.setAttribute("maGiamGia", pgg.getMagiamgia());
        } else {
            session.removeAttribute("maGiamGia");
        }
        session.setAttribute("totalCartPrice", tongGoc);
        session.setAttribute("tienGiam", tienGiam);
        session.setAttribute("thanhTien", thanhTien);

        // Điểm thưởng tối đa dùng được phụ thuộc tổng tiền sau phiếu -> trả về để trình duyệt cập nhật
        int diemToiDa = 0;
        int tienGiamToiDa = 0;
        try {
            int soDu = DiemThuongDao.laySoDu(maKhachHang);
            diemToiDa = DiemThuongDao.soDiemToiDaDung(soDu, thanhTien);
            tienGiamToiDa = (int) DiemThuongDao.tinhTienGiam(diemToiDa);
        } catch (SQLException e) {
            e.printStackTrace();
        }

        String tb = pgg == null ? "Đã bỏ mã giảm giá sản phẩm."
                : "Đã áp dụng mã " + pgg.getMagiamgia() + ", giảm " + vnd(tienGiam) + ".";
        response.getWriter().write("{\"ok\":true"
                + ",\"ma\":\"" + jsonEsc(pgg == null ? "" : pgg.getMagiamgia()) + "\""
                + ",\"giam\":" + tienGiam
                + ",\"tongGoc\":" + tongGoc
                + ",\"tamTinh\":" + thanhTien
                + ",\"diemToiDa\":" + diemToiDa
                + ",\"tienGiamToiDa\":" + tienGiamToiDa
                + ",\"tienCoc\":" + model.ThanhToanOnline.tinhTienCoc(thanhTien)
                + ",\"thongbao\":\"" + jsonEsc(tb) + "\"}");
    }

    private void xuLyDatHang(HttpServletRequest request, HttpServletResponse response,
            HttpSession session, String maKhachHang) throws IOException {

        Integer thanhTien = (Integer) session.getAttribute("thanhTien");

        ArrayList<GioHang> listCart = layDanhSachDaChon(session);

        if (listCart.isEmpty()) {
            // Đơn đã được đặt xong ở request trước (bấm đúp / gửi lại form) hoặc phiên thanh toán đã hết.
            baoLoiGioHang(session, "Không có sản phẩm nào để đặt hàng. Nếu bạn vừa đặt hàng, hãy xem ở trang Đơn hàng.");
            response.sendRedirect(request.getContextPath() + "/giohangservlet");
            return;
        }

        // FLASH SALE: giá trong phiên thanh toán có thể đã cũ (Flash Sale vừa bắt đầu / kết thúc / hết suất).
        // Giá lệch hoặc vượt số suất -> quay lại giỏ hàng (giỏ tự cập nhật giá) chứ không đặt với giá sai.
        String loiFlash = flashDAO.kiemTraTruocKhiDat(listCart);
        if (loiFlash != null) {
            baoLoiGioHang(session, loiFlash);
            response.sendRedirect(request.getContextPath() + "/giohangservlet");
            return;
        }

        // IN ÁO THEO YÊU CẦU: kiểu in còn bán, phí in còn đúng, tên / số in còn hợp lệ.
        String loiIn = new InAnDAO().kiemTraTruocKhiDat(listCart);
        if (loiIn != null) {
            baoLoiGioHang(session, loiIn);
            response.sendRedirect(request.getContextPath() + "/giohangservlet");
            return;
        }

        // LOẠI ÁO: loại còn bán, phụ thu còn đúng, nội dung in khớp quy tắc (ban huấn luyện / không in).
        String loiLoai = new modeldao.LoaiAoDAO().kiemTraTruocKhiDat(listCart);
        if (loiLoai != null) {
            baoLoiGioHang(session, loiLoai);
            response.sendRedirect(request.getContextPath() + "/giohangservlet");
            return;
        }

        // MUA ÁO THIẾT KẾ MÀU: bản chụp màu hợp lệ, phí thiết kế còn đúng, thiết kế chưa bị cửa hàng từ chối.
        String loiMau = new modeldao.ThietKeMauAoDAO().kiemTraTruocKhiDat(listCart);
        if (loiMau != null) {
            baoLoiGioHang(session, loiMau);
            response.sendRedirect(request.getContextPath() + "/giohangservlet");
            return;
        }

        int tongGoc = 0;
        int soLuongMua = 0;
        java.util.Set<String> maPhuKien = ghDAO.layMaPhuKien();

        for (GioHang item : listCart) {
            tongGoc += item.getGiaban() * item.getSoluong();
            if (!maPhuKien.contains(item.getMasanpham())) soLuongMua += item.getSoluong();
        }
        model.QuaTangKem quaTangDuocNhan = quaTangDAO.layQuaTangApDung(soLuongMua, tongGoc);

        if (thanhTien == null) {
            thanhTien = tongGoc;
        }

        // Thành tiền lưu trong session có thể cũ -> không được vượt tổng gốc hoặc âm.
        if (thanhTien > tongGoc) {
            thanhTien = tongGoc;
        }
        if (thanhTien < 0) {
            thanhTien = 0;
        }

        // ĐIỂM THƯỞNG: thanhTien lúc này = tổng tiền SAU phiếu giảm giá.
        int thanhTienSauPhieu = thanhTien;
        int tienGiamPhieu = tongGoc - thanhTienSauPhieu;

        // Mã sản phẩm của đơn lấy từ giỏ hàng ĐÃ CHỌN trên server, không tin input hidden từ trình duyệt.
        List<String> dsMaSP = new ArrayList<>();
        for (GioHang item : listCart) {
            if (!dsMaSP.contains(item.getMasanpham())) {
                dsMaSP.add(item.getMasanpham());
            }
        }

        for (String ma : dsMaSP) {
            if (!donHangDAO.kiemTraMaSanPham(ma)) {
                response.sendRedirect(request.getContextPath() + "/donhangservlet?error=masanpham");
                return;
            }
        }

        // Kiểm tra lại số lượng và tồn kho NGAY TRƯỚC KHI lưu đơn (session "listCart" có thể đã cũ).
        // Gộp theo mã sản phẩm: cùng 1 sản phẩm khác size nằm ở 2 dòng giỏ thì tổng số lượng mới phải <= tồn kho.
        java.util.Map<String, Integer> tongTheoSP = new java.util.LinkedHashMap<>();
        for (GioHang item : listCart) {
            if (item.getSoluong() < 1) {
                baoLoiGioHang(session, "Số lượng của sản phẩm " + item.getMasanpham() + " không hợp lệ.");
                response.sendRedirect(request.getContextPath() + "/giohangservlet");
                return;
            }
            tongTheoSP.merge(item.getMasanpham(), item.getSoluong(), Integer::sum);
        }
        for (java.util.Map.Entry<String, Integer> e : tongTheoSP.entrySet()) {
            if (e.getValue() > ghDAO.getTonKho(e.getKey())) {
                baoLoiGioHang(session, "Sản phẩm " + e.getKey()
                        + " không đủ số lượng trong kho, vui lòng kiểm tra lại giỏ hàng.");
                response.sendRedirect(request.getContextPath() + "/giohangservlet");
                return;
            }
        }

        // ĐIỂM THƯỞNG: CHỈ khi khách tích chọn "dungdiem"; không tin số điểm từ trình duyệt,
        // server tự tính số điểm tối đa dùng được theo số dư thật và tổng tiền sau phiếu.
        int diemDung = 0;
        int tienGiamDiem = 0;
        if ("1".equals(request.getParameter("dungdiem"))) {
            try {
                int soDu = DiemThuongDao.laySoDu(maKhachHang);
                diemDung = DiemThuongDao.soDiemToiDaDung(soDu, thanhTienSauPhieu);
                tienGiamDiem = (int) DiemThuongDao.tinhTienGiam(diemDung);
            } catch (SQLException e) {
                e.printStackTrace();
                baoLoiGioHang(session, "Không đọc được điểm thưởng, vui lòng thử lại.");
                response.sendRedirect(request.getContextPath() + "/giohangservlet");
                return;
            }
        }

        // Số tiền khách THỰC TRẢ = sau phiếu giảm giá và sau điểm.
        thanhTien = thanhTienSauPhieu - tienGiamDiem;

        String hoten = request.getParameter("hoten");
        String sodienthoai = request.getParameter("sodienthoai");
        String email = request.getParameter("email");
        String diachi = request.getParameter("diachi");
        final String diachiDuong = diachi;   // số nhà, tên đường khách gõ - lưu vào hồ sơ để lần sau tự điền (không kèm phường/quận)
        String tinhthanh = request.getParameter("tinhthanh");
        String phuongThucVanChuyen = request.getParameter("phuongthucvanchuyen");
        java.math.BigDecimal phiVanChuyen;
        // PHÍ SHIP THEO ĐỊA CHỈ (API GHN): form gửi quận + phường đã chọn thì tính phí GHN, server tự tính lại
        // (khối lượng lấy từ giỏ hàng, không tin số tiền từ trình duyệt). Không có quận/phường -> bảng giá theo tỉnh như cũ.
        String ghnQuan = request.getParameter("ghn_quan");
        String ghnPhuong = request.getParameter("ghn_phuong");
        if (ghnQuan != null && !ghnQuan.trim().isEmpty()) {
            try {
                int[] phiGhn = util.PhiShipGhn.tinh(util.GhnClient.docInt(ghnQuan, 0), ghnPhuong, listCart);
                phiVanChuyen = java.math.BigDecimal.valueOf(util.PhiShipGhn.theoPhuongThuc(phiGhn, phuongThucVanChuyen));
            } catch (IllegalArgumentException ex) {
                session.setAttribute("error", "Vui lòng chọn phương thức vận chuyển hợp lệ.");
                response.sendRedirect(request.getContextPath() + "/donhangservlet");
                return;
            } catch (InterruptedException ex) {
                Thread.currentThread().interrupt();
                session.setAttribute("error", "Không tính được phí vận chuyển lúc này, vui lòng thử lại.");
                response.sendRedirect(request.getContextPath() + "/donhangservlet");
                return;
            } catch (IOException ex) {
                // ex.getMessage() là lời GHN báo (không chứa dữ liệu khách nhập)
                session.setAttribute("error", "Không tính được phí vận chuyển: " + ex.getMessage());
                response.sendRedirect(request.getContextPath() + "/donhangservlet");
                return;
            }
            // Ghép phường/quận vào địa chỉ để shipper đọc được đầy đủ (tên do trình duyệt gửi, chỉ dùng để hiển thị)
            String tenPhuong = request.getParameter("ghn_tenphuong");
            String tenQuan = request.getParameter("ghn_tenquan");
            StringBuilder dc = new StringBuilder(diachi == null ? "" : diachi.trim());
            if (tenPhuong != null && !tenPhuong.trim().isEmpty()) { dc.append(", ").append(tenPhuong.trim()); }
            if (tenQuan != null && !tenQuan.trim().isEmpty()) { dc.append(", ").append(tenQuan.trim()); }
            diachi = dc.toString();
        } else {
            try {
                phiVanChuyen = ShippingFeeCalculator.calculate(tinhthanh, phuongThucVanChuyen);
            } catch (IllegalArgumentException ex) {
                session.setAttribute("error", "Vui lòng chọn tỉnh/thành và phương thức vận chuyển hợp lệ.");
                response.sendRedirect(request.getContextPath() + "/donhangservlet");
                return;
            }
        }

        // MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh): khách nhập ở form thanh toán. Server kiểm tra lại TOÀN BỘ, không tin kết quả
        // xem trước ở trình duyệt: mã tồn tại, còn hạn / còn lượt, đúng phương thức giao hàng, đủ đơn tối thiểu (tính trên
        // tiền hàng sau mã giảm giá sản phẩm). Từ đây phiVanChuyen = phí khách THỰC TRẢ; phiVanChuyenGoc = phí trước khi giảm.
        // Lượt dùng mã chỉ bị trừ ở bước tạo đơn bên dưới, trong cùng transaction.
        final java.math.BigDecimal phiVanChuyenGoc = phiVanChuyen;
        MaGiamGiaVanChuyen maVC = null;
        int tienGiamVC = 0;
        String maVCNhap = request.getParameter("magiamgiavc");
        maVCNhap = maVCNhap == null ? "" : maVCNhap.trim();
        if (!maVCNhap.isEmpty()) {
            String loiVC;
            if (!maVanChuyenDAO.coBang()) {
                loiVC = "Mã giảm giá vận chuyển chưa sẵn sàng (cửa hàng chưa cập nhật cơ sở dữ liệu). Vui lòng bỏ mã rồi đặt hàng.";
            } else {
                maVC = maVanChuyenDAO.layTheoMa(maVCNhap);
                loiVC = maVC == null
                        ? "Mã giảm giá vận chuyển bạn nhập không tồn tại."   // không đưa nguyên văn chuỗi khách gõ vào thông báo (trang in ${sessionScope.error} không escape)
                        : maVC.kiemTraApDung(thanhTienSauPhieu, phuongThucVanChuyen, phiVanChuyenGoc.intValueExact());
            }
            if (loiVC != null) {
                session.setAttribute("error", loiVC);
                response.sendRedirect(request.getContextPath() + "/donhangservlet");
                return;
            }
            tienGiamVC = maVC.tinhTienGiam(phiVanChuyenGoc.intValueExact());
            phiVanChuyen = phiVanChuyenGoc.subtract(java.math.BigDecimal.valueOf(tienGiamVC));
        }
        String ghichu = request.getParameter("ghichu");

        // THANH TOÁN: "COD" (mặc định) hoặc mã ngân hàng đang bật. Kiểm tra ở server, không tin giá trị từ trình duyệt.
        String phuongThucChon = request.getParameter("phuongthuc");
        String nganHangChon = null;
        // Hình thức khi chuyển khoản: toàn bộ (mặc định) hoặc đặt cọc. COD thì bỏ qua hoàn toàn.
        String hinhThucChon = model.ThanhToanOnline.chuanHoaHinhThuc(request.getParameter("hinhthuc"));
        if (phuongThucChon != null && !phuongThucChon.trim().isEmpty() && !"COD".equals(phuongThucChon.trim())) {
            model.PhuongThucThanhToan nh = ttDAO.getPhuongThuc(phuongThucChon.trim());
            if (nh == null || !nh.isBat()) {
                session.setAttribute("error", "Ngân hàng thanh toán bạn chọn hiện không khả dụng, vui lòng chọn lại.");
                response.sendRedirect(request.getContextPath() + "/donhangservlet");
                return;
            }
            nganHangChon = nh.getMaphuongthuc();
        }

        DonHang dh = new DonHang();

        dh.setMakhachhang(maKhachHang);
        dh.setMasanpham(String.join(",", dsMaSP));
        dh.setHoten(hoten);
        dh.setSodienthoai(sodienthoai);
        dh.setEmail(email);
        dh.setDiachi(diachi);
        dh.setTinhthanh(tinhthanh);
        dh.setPhiVanChuyen(phiVanChuyen);
        dh.setPhuongThucVanChuyen(phuongThucVanChuyen);
        dh.setGhichu(ghichu);
        dh.setPhuongthucthanhtoan(nganHangChon == null ? "COD" : "Chuyển khoản " + nganHangChon);
        dh.setTongtien(Math.addExact(thanhTien, phiVanChuyen.intValueExact()));

        // Tổng giảm (phiếu + điểm) chia đều cho các dòng đã chọn.
        int tienGiam = tongGoc - thanhTien;
        int giamMoiDong = tienGiam / listCart.size();
        int tongTienThucTe = 0;
        List<GioHang> dongDatDuoc = new ArrayList<>();
        String loiDatHang = null;
        boolean maPhieuHetLuot = false;
        try (Connection conn = dbconnect.getConnection()) {
            if (conn == null) {
                throw new SQLException("Không mở được kết nối cơ sở dữ liệu");
            }
            conn.setAutoCommit(false);
            try {
                for (GioHang item : listCart) {
                    if (!ghDAO.verifyCartItem(conn, item, maKhachHang)) {
                        loiDatHang = "Giỏ hàng đã thay đổi. Vui lòng kiểm tra lại các sản phẩm đã chọn.";
                        break;
                    }
                }
                if (loiDatHang == null && !donHangDAO.themDonHang(conn, dh, dh.getPhuongthucthanhtoan())) {
                    loiDatHang = "Không tạo được đơn hàng.";
                }
                // LƯƠNG NHÂN VIÊN BÁN HÀNG: tự gán đơn cho nhân viên phụ trách (ưu tiên người đang trong ca, chia đều theo số đơn)
                // để tính 10% hoa hồng; không gán được thì đơn vẫn đặt bình thường.
                if (loiDatHang == null) {
                    new modeldao.LuongNhanVienBanHangDAO().tuDongGanDon(conn, dh.getMadonhang());
                }
                // MÃ GIẢM GIÁ (phiếu): trừ lượt ĐÚNG LÚC đặt hàng thành công, cùng transaction với việc tạo đơn
                // (trước đây trừ ngay khi khách bấm "Áp dụng" nên khách đổi ý không mua vẫn mất 1 lượt của mã).
                String maPhieuDung = (String) session.getAttribute("maGiamGia");
                if (loiDatHang == null && tienGiamPhieu > 0 && maPhieuDung != null && !maPhieuDung.trim().isEmpty()
                        && !pggDAO.truLuotKhiDatHang(conn, maPhieuDung.trim())) {
                    loiDatHang = "Mã giảm giá " + maPhieuDung.trim()
                            + " vừa hết lượt hoặc hết hạn. Đơn chưa được tạo, vui lòng áp dụng mã khác hoặc đặt hàng không dùng mã.";
                    maPhieuHetLuot = true;
                }
                // MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh): trừ lượt + ghi mã vào đơn CÙNG transaction với việc tạo đơn ->
                // các bước sau lỗi thì rollback, lượt dùng mã được trả lại; hết lượt đúng lúc này thì không tạo đơn.
                if (loiDatHang == null && maVC != null) {
                    if (!maVanChuyenDAO.truLuot(conn, maVC.getMa())) {
                        loiDatHang = "Mã giảm giá vận chuyển " + maVC.getMa()
                                + " vừa hết lượt hoặc hết hạn. Đơn chưa được tạo, vui lòng bỏ mã hoặc chọn mã khác.";
                    } else if (!maVanChuyenDAO.luuVaoDon(conn, dh.getMadonhang(), maVC.getMa(), tienGiamVC, phiVanChuyenGoc)) {
                        throw new SQLException("Không ghi được mã giảm giá vận chuyển vào đơn hàng");
                    }
                }
                if (loiDatHang == null && quaTangDuocNhan != null
                        && !quaTangDAO.themQuaVaoDon(conn, quaTangDuocNhan.getId(), dh.getMadonhang(), soLuongMua, tongGoc)) {
                    loiDatHang = "Quà tặng vừa hết hoặc không còn áp dụng. Đơn chưa được tạo, vui lòng thử lại.";
                }
                if (loiDatHang == null && diemDung > 0
                        && !DiemThuongDao.dungDiemChoDon(conn, maKhachHang, dh.getMadonhang(), diemDung)) {
                    loiDatHang = "Số dư điểm đã thay đổi. Vui lòng thử đặt hàng lại.";
                }
                if (loiDatHang == null) {
                    for (GioHang item : listCart) {
                        int tongTienSP = Math.multiplyExact(item.getGiaban(), item.getSoluong());
                        int tongSauGiam = Math.max(0, tongTienSP - giamMoiDong);
                        int giaSauGiam = tongSauGiam / item.getSoluong();
                        if (!ghDAO.truTonKho(conn, item.getMasanpham(), item.getSoluong())) {
                            loiDatHang = "Sản phẩm " + item.getMasanpham()
                                    + " vừa hết số lượng trong kho. Đơn chưa được tạo; giỏ hàng vẫn được giữ nguyên.";
                            break;
                        }
                        int maTrangThai = ghDAO.taoDonHang(conn, item, dh.getMadonhang(), giaSauGiam);
                        if (maTrangThai <= 0) {
                            throw new SQLException("Không tạo được dòng sản phẩm trong đơn hàng");
                        }
                        if (!flashDAO.ghiNhanBanFlash(conn, maTrangThai, item.getMasanpham(),
                                item.getSoluong(), item.getGiaban())) {
                            loiDatHang = "Suất Flash Sale vừa hết. Đơn chưa được tạo; vui lòng kiểm tra lại giỏ hàng.";
                            break;
                        }
                        dongDatDuoc.add(item);
                        tongTienThucTe = Math.addExact(tongTienThucTe,
                                Math.multiplyExact(giaSauGiam, item.getSoluong()));
                    }
                }
                if (loiDatHang == null) {
                    dh.setTongtien(Math.addExact(tongTienThucTe, phiVanChuyen.intValueExact()));
                    if (!donHangDAO.capNhatThongTin(conn, dh)) {
                        throw new SQLException("Không cập nhật được tổng tiền đơn hàng");
                    }
                    for (GioHang item : dongDatDuoc) {
                        if (!ghDAO.deleteSanPhamKhoiGio(conn, item.getMagiohang(), maKhachHang)) {
                            throw new SQLException("Không xóa được dòng giỏ hàng đã đặt");
                        }
                    }
                    conn.commit();
                } else {
                    conn.rollback();
                }
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException | RuntimeException e) {
            e.printStackTrace();
            if (loiDatHang == null) {
                loiDatHang = "Đặt hàng thất bại, vui lòng thử lại. Giỏ hàng của bạn vẫn được giữ nguyên.";
            }
        }
        if (loiDatHang != null) {
            if (maPhieuHetLuot) {
                session.removeAttribute("maGiamGia");   // mã không còn dùng được -> bỏ khỏi giỏ để khách chọn lại
            }
            baoLoiGioHang(session, loiDatHang);
            response.sendRedirect(request.getContextPath() + "/giohangservlet");
            return;
        }

        // Lưu lại thông tin để lần thanh toán sau tự điền sẵn (khách vẫn sửa được nếu muốn)
        dkDAO.capNhatThongTinKhachHang(maKhachHang, hoten, sodienthoai, diachiDuong);

        // SỔ ĐỊA CHỈ: khách chưa có địa chỉ nào -> địa chỉ vừa nhập tự thành địa chỉ MẶC ĐỊNH (lần sau khỏi nhập lại).
        // Lỗi ở bước này không ảnh hưởng đơn đã đặt.
        try {
            if (diaChiDAO.coBang() && diaChiDAO.dem(maKhachHang) == 0) {
                model.DiaChiKhachHang dc = new model.DiaChiKhachHang();
                dc.setMakhachhang(maKhachHang);
                dc.setHoten(hoten);
                dc.setSodienthoai(sodienthoai);
                dc.setDiachi(diachiDuong);
                dc.setTinhTen(tinhthanh);
                dc.setTinhId(parseIntOrNull(request.getParameter("ghn_tinh")));
                dc.setQuanId(parseIntOrNull(ghnQuan));
                dc.setQuanTen(request.getParameter("ghn_tenquan"));
                dc.setPhuongMa(ghnPhuong);
                dc.setPhuongTen(request.getParameter("ghn_tenphuong"));
                dc.setMacdinh(true);
                if (dc.chuanHoaVaKiemTra() == null) {
                    diaChiDAO.them(dc);
                }
            }
        } catch (RuntimeException e) {
            e.printStackTrace();
        }

        // Ghi mã giảm giá đã dùng vào đơn (hóa đơn hiển thị + hoàn lượt dùng mã khi đơn bị hủy).
        String maGiamGia = (String) session.getAttribute("maGiamGia");
        // ĐIỂM THƯỞNG: chỉ ghi phần giảm của PHIẾU (tienGiamPhieu); phần giảm do điểm nằm riêng ở donhang.sotiengiamdiem.
        // FIX: tongtiensaugiam phải là số tiền khách THỰC TRẢ (= tongtien, đã trừ phiếu + điểm, đã gồm phí vận chuyển).
        // Trước đây cộng thêm tienGiamDiem nên hóa đơn / khiếu nại / Excel hiện cao hơn số tiền thật khi khách dùng điểm.
        if (tienGiamPhieu > 0 && maGiamGia != null && !maGiamGia.trim().isEmpty()) {
            donHangDAO.luuThongTinGiamGia(dh.getMadonhang(), maGiamGia.trim(), tienGiamPhieu,
                    dh.getTongtien());
        }

        // Lượt của mã giảm giá đã được trừ ở trên, trong transaction tạo đơn (truLuotKhiDatHang) -> ở đây không trừ lại.
        session.removeAttribute("thanhTien");
        session.removeAttribute("maGiamGia");
        session.removeAttribute("maVanChuyenChon");
        session.removeAttribute("listCart");
        session.removeAttribute("selectedCartIds");
        session.removeAttribute("totalCartPrice");
        session.removeAttribute("tienGiam");

        // Chỉ 1 mã đơn duy nhất cho cả lần mua, bất kể có bao nhiêu sản phẩm.
        String thongBao = "Đặt hàng thành công! Mã đơn hàng của bạn là #ORD-" + dh.getMadonhang()
                + (dongDatDuoc.size() > 1 ? " (gồm " + dongDatDuoc.size() + " sản phẩm)" : "")
                + ". Cảm ơn bạn đã mua sắm tại LODI AUTHENTIC STORE.";

        if (quaTangDuocNhan != null) {
            thongBao += " Quà tặng kèm: " + quaTangDuocNhan.getTenQua() + ".";
        }

        if (diemDung > 0) {
            thongBao += " Bạn đã dùng " + diemDung + " điểm thưởng.";
        }

        if (maVC != null) {
            thongBao += " Đã áp dụng mã giảm giá vận chuyển " + maVC.getMa() + " (giảm "
                    + java.text.NumberFormat.getIntegerInstance(java.util.Locale.forLanguageTag("vi-VN")).format(tienGiamVC)
                    + "đ phí vận chuyển).";
        }

        // THANH TOÁN ONLINE: khách chọn chuyển khoản -> tạo giao dịch "Chờ thanh toán" (số tiền lấy từ các dòng
        // vừa đặt được) rồi chuyển sang trang quét mã QR. Tạo giao dịch lỗi thì đơn vẫn giữ nguyên, khách trả khi nhận hàng.
        boolean taoDuocGiaoDich = false;
        if (nganHangChon != null) {
            String loiThanhToan = ttDAO.taoChoKhach(dh.getMadonhang(), nganHangChon, maKhachHang, hinhThucChon);
            if (loiThanhToan == null) {
                taoDuocGiaoDich = true;
                if (model.ThanhToanOnline.DAT_COC.equals(hinhThucChon)) {
                    thongBao += " Bạn chọn đặt cọc " + model.ThanhToanOnline.TI_LE_COC
                            + "%: vui lòng chuyển khoản tiền cọc theo hướng dẫn bên dưới, phần còn lại thanh toán khi nhận hàng.";
                } else {
                    thongBao += " Vui lòng chuyển khoản theo hướng dẫn bên dưới để hoàn tất thanh toán.";
                }
            } else {
                if (donHangDAO.capNhatPhuongThucThanhToan(dh.getMadonhang(), "COD")) {
                    thongBao += " Không tạo được giao dịch chuyển khoản (" + loiThanhToan
                            + "); phương thức đơn hàng đã được chuyển sang COD.";
                } else {
                    thongBao += " Không tạo được giao dịch chuyển khoản (" + loiThanhToan
                            + ") và chưa xác nhận được phương thức thanh toán dự phòng. Vui lòng liên hệ cửa hàng trước khi thanh toán.";
                }
            }
        }

        session.setAttribute("message", thongBao);

        if (taoDuocGiaoDich) {
            response.sendRedirect(request.getContextPath() + "/thanhtoanservlet?madonhang=" + dh.getMadonhang());
            return;
        }

        response.sendRedirect(request.getContextPath() + "/trangthaiservlet");
    }
}
