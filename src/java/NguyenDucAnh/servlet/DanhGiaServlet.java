package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import model.DanhGia;
import model.ThongKeDanhGia;
import model.nguoidung;
import modeldao.BaoCaoDanhGiaDAO;
import modeldao.DanhGiaDAO;
import modeldao.GioHangDAO;
import modeldao.TaiKhoanViPhamDAO;
import modeldao.nguoidungdao;

/**
 * LUỒNG KHÁCH HÀNG - đánh giá & nhận xét sản phẩm.
 *
 *  GET  /danhgia?ma=...&sao=...          : về mục đánh giá ở trang chi tiết sản phẩm (ai cũng xem được)
 *  GET  /danhgia?action=form&ma=...      : form đánh giá một đơn đã nhận (mỗi đơn/sản phẩm một lần)
 *  POST /danhgia  action=gui             : gửi đánh giá
 *  GET  /danhgia?action=cuatoi           : "Đánh giá của tôi" (gồm cả đánh giá đã bị ẩn)
 *
 * Mọi điều kiện đánh giá đều kiểm tra lại từ Database (DanhGiaDAO), không tin dữ liệu form.
 * Danh sách đánh giá hiển thị trong trang chi tiết sản phẩm được nạp bởi
 * {@link #napDanhGiaSanPham(HttpServletRequest, String, String)} (gọi từ ChiTietSanPhamServlet).
 */
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5L * 1024 * 1024, maxRequestSize = 20L * 1024 * 1024)
@WebServlet(name = "DanhGiaServlet", urlPatterns = {"/danhgia"})
public class DanhGiaServlet extends HttpServlet {

    /** Khóa flash message lưu trong session (hiển thị 1 lần rồi xóa ở JSP). */
    private static final String FLASH_LOI = "dgLoi";

    private final DanhGiaDAO dao = new DanhGiaDAO();
    private final nguoidungdao spDao = new nguoidungdao();
    private final GioHangDAO ghDAO = new GioHangDAO();

    // =====================================================================
    // Hỗ trợ
    // =====================================================================
    /** Email khách hàng đang đăng nhập; null nếu chưa đăng nhập hoặc đang ở phiên quản trị. */
    static String emailKhach(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null
                || Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            return null;
        }
        String email = (String) session.getAttribute("email");
        return (email == null || email.trim().isEmpty()) ? null : email.trim();
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8);
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static Integer soDuong(String s) {
        try {
            int n = Integer.parseInt(trim(s));
            return n > 0 ? Integer.valueOf(n) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static void flash(HttpServletRequest request, String key, String msg) {
        request.getSession().setAttribute(key, msg);
    }

    /** Dữ liệu dùng chung cho header khách hàng: ô tìm kiếm gợi ý + badge giỏ hàng. */
    private void napHeader(HttpServletRequest request, String email) {
        LinkedHashMap<String, nguoidung> theoTen = new LinkedHashMap<>();
        for (nguoidung sp : spDao.sp()) {
            if (!theoTen.containsKey(sp.getTensanpham())) {
                theoTen.put(sp.getTensanpham(), sp);
            }
        }
        request.setAttribute("listsp", new ArrayList<>(theoTen.values()));
        request.setAttribute("cartCount", email == null ? 0 : ghDAO.countCart(email));
    }

    /** Trang chi tiết tương ứng: phụ kiện (không có size) dùng /chitietphukien, áo dùng /chitietsanpham. */
    private String trangChiTiet(String maSanPham) {
        try {
            if (maSanPham != null && !maSanPham.trim().isEmpty()) {
                nguoidung sp = spDao.layTheoMa(maSanPham.trim());
                if (sp != null && sp.getDanhmuc() != null
                        && modeldao.PhuKienDAO.DANH_MUC.equalsIgnoreCase(sp.getDanhmuc().trim())) {
                    return "/chitietphukien";
                }
            }
        } catch (Exception ignore) {
            // không xác định được -> dùng trang chi tiết áo (trang này tự chuyển hướng nếu là phụ kiện)
        }
        return "/chitietsanpham";
    }

    /** Đường dẫn tới mục đánh giá trong trang chi tiết sản phẩm. */
    private String linkSanPham(HttpServletRequest request, String maSanPham) {
        return linkSanPham(request, maSanPham, null);
    }

    private String linkSanPham(HttpServletRequest request, String maSanPham, Integer maDonHang) {
        return request.getContextPath() + trangChiTiet(maSanPham) + "?ma=" + enc(maSanPham)
                + (maDonHang == null ? "" : "&madonhang=" + maDonHang) + "#danhgia";
    }

    /** Mã sản phẩm (size) dùng để mở trang chi tiết: ưu tiên size khách đang xem, không có thì size đại diện. */
    private String maSanPhamDeMoTrang(String maThamSo, DanhGia sp) {
        if (maThamSo != null && !maThamSo.trim().isEmpty() && dao.magocTuMaSanPham(maThamSo) != null) {
            return maThamSo.trim();
        }
        return sp == null ? null : sp.getMaSanPhamDaiDien();
    }

    /** Xác định mã gốc từ tham số: ưu tiên "magoc", nếu không có thì suy từ "ma" (mã size). */
    private String xacDinhMaGoc(HttpServletRequest request) {
        String magoc = trim(request.getParameter("magoc"));
        if (!magoc.isEmpty()) {
            return dao.laySanPhamTheoMaGoc(magoc) != null ? magoc : null;
        }
        return dao.magocTuMaSanPham(request.getParameter("ma"));
    }

    // =====================================================================
    // Nạp dữ liệu mục đánh giá cho trang chi tiết sản phẩm (ai cũng xem được)
    // =====================================================================
    /**
     * Gắn vào request mọi thứ mà danhGia.jsp cần: điểm trung bình, số lượt, phân bố sao,
     * danh sách đánh giá ĐANG HIỂN THỊ (có thể lọc theo số sao) và trạng thái nút "Viết đánh giá".
     *
     * @param maSanPham mã sản phẩm (size) đang xem ở trang chi tiết
     * @param saoLoc    tham số lọc sao (1..5) hoặc null/rỗng = tất cả
     */
    public static void napDanhGiaSanPham(HttpServletRequest request, String maSanPham, String saoLoc) {
        DanhGiaDAO d = new DanhGiaDAO();
        String magoc = d.magocTuMaSanPham(maSanPham);
        if (magoc == null) {
            return;
        }
        Integer sao = null;
        try {
            int v = Integer.parseInt(saoLoc == null ? "" : saoLoc.trim());
            if (v >= 1 && v <= 5) {
                sao = v;
            }
        } catch (NumberFormatException ignore) {
            // tham số lọc sai -> bỏ qua, hiện tất cả
        }

        ThongKeDanhGia tk = d.thongKeSanPham(magoc);
        request.setAttribute("dgMaGoc", magoc);
        request.setAttribute("dgMaSanPham", maSanPham);
        request.setAttribute("dgThongKe", tk);
        request.setAttribute("dgSaoLoc", sao);
        ArrayList<DanhGia> dsHienThi = d.layDanhGiaSanPham(magoc, sao);
        request.setAttribute("dgDanhSach", dsHienThi);

        // Nút "Báo cáo" từng đánh giá: chỉ cho khách hàng đã đăng nhập (và database đã có bảng báo cáo)
        String emailXem = emailKhach(request);
        boolean baoCaoDuoc = emailXem != null && util.BaoCaoSchema.daCaiDat();
        if (baoCaoDuoc) {
            java.util.Set<Integer> daBaoCao = new BaoCaoDanhGiaDAO().layMaDanhGiaDaBaoCao(emailXem);
            for (DanhGia dg : dsHienThi) {
                dg.setLaCuaToi(dg.getMaKhachHang() != null && dg.getMaKhachHang().trim().equalsIgnoreCase(emailXem));
                dg.setDaBaoCao(daBaoCao.contains(dg.getMaDanhGia()));
            }
            request.setAttribute("dgCsrf", util.CsrfToken.getOrCreate(request));
            request.setAttribute("dgLyDoBaoCao", BaoCaoDanhGiaDAO.LY_DO);
            request.setAttribute("dgToiDaMoTaBaoCao", BaoCaoDanhGiaDAO.TOI_DA_MO_TA);
        }
        request.setAttribute("dgBaoCaoDuoc", baoCaoDuoc);

        // Bình luận dưới từng đánh giá + trả lời bình luận (khách đã đăng nhập mới gửi được)
        java.util.ArrayList<Integer> dsMa = new java.util.ArrayList<>();
        for (DanhGia dg : dsHienThi) {
            dsMa.add(dg.getMaDanhGia());
        }
        request.setAttribute("dgAnh", new modeldao.DanhGiaAnhDAO().layTheoDanhGia(dsMa));
        request.setAttribute("dgBinhLuan", new modeldao.BinhLuanDAO().layTheoDanhGia(dsMa, emailXem));
        request.setAttribute("dgBinhLuanDuoc", emailXem != null);
        request.setAttribute("dgBinhLuanToiDa", modeldao.BinhLuanDAO.TOI_DA_KY_TU);
        if (emailXem != null) {
            request.setAttribute("dgCsrf", util.CsrfToken.getOrCreate(request));
        }

        // Trạng thái nút gửi đánh giá
        HttpSession session = request.getSession(false);
        boolean quanTri = session != null && Boolean.TRUE.equals(session.getAttribute("isAdmin"));
        String email = emailKhach(request);
        String nut;
        String thongBao = null;
        if (quanTri) {
            nut = "an";                      // tài khoản quản trị không đánh giá
        } else if (email == null) {
            nut = "dangnhap";                // khách chưa đăng nhập -> yêu cầu đăng nhập
        } else {
            Integer donHangYeuCau = soDuong(request.getParameter("madonhang"));
            if (donHangYeuCau != null) {
                int dk = d.kiemTraDieuKienDanhGia(email, magoc, donHangYeuCau);
                if (dk == DanhGiaDAO.DK_DU_DIEU_KIEN) {
                    nut = "duoc";
                    request.setAttribute("dgMaDonHang", donHangYeuCau);
                } else if (dk == DanhGiaDAO.DK_DA_DANH_GIA) {
                    nut = "dadanhgia";
                    thongBao = "Bạn đã đánh giá sản phẩm này trong đơn hàng đã chọn.";
                } else {
                    nut = "khong";
                    thongBao = DanhGiaDAO.thongBaoDieuKien(dk);
                }
            } else {
                int dk = d.kiemTraDieuKienDanhGia(email, magoc);
                if (dk == DanhGiaDAO.DK_DU_DIEU_KIEN) {
                    nut = "duoc";
                    request.setAttribute("dgMaDonHang", d.layMaDonHangChoDanhGia(email, magoc));
                } else if (dk == DanhGiaDAO.DK_DA_DANH_GIA) {
                    nut = "dadanhgia";
                    thongBao = DanhGiaDAO.thongBaoDieuKien(dk);
                } else {
                    nut = "khong";
                    thongBao = DanhGiaDAO.thongBaoDieuKien(dk);
                }
            }
        }
        request.setAttribute("dgNut", nut);
        request.setAttribute("dgThongBaoNut", thongBao);
    }

    // =====================================================================
    // GET
    // =====================================================================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = trim(request.getParameter("action"));

        if ("cuatoi".equals(action)) {
            hienDanhGiaCuaToi(request, response);
        } else if ("form".equals(action)) {
            hienForm(request, response);
        } else {
            // Mặc định: về mục đánh giá ở trang chi tiết sản phẩm (giữ bộ lọc sao nếu có)
            String ma = trim(request.getParameter("ma"));
            if (ma.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/nguoidungservlet");
                return;
            }
            String sao = trim(request.getParameter("sao"));
            Integer maDon = soDuong(request.getParameter("madonhang"));
            response.sendRedirect(request.getContextPath() + trangChiTiet(ma) + "?ma=" + enc(ma)
                    + (sao.isEmpty() ? "" : "&sao=" + enc(sao))
                    + (maDon == null ? "" : "&madonhang=" + maDon) + "#danhgia");
        }
    }

    private void hienDanhGiaCuaToi(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }
        request.setAttribute("dsDanhGia", dao.layDanhGiaCuaToi(email));
        // Số lần cảnh cáo hiện tại của tài khoản (hiển thị cảnh báo ở đầu trang)
        request.setAttribute("soCanhCao", new TaiKhoanViPhamDAO().laySoCanhCao(email));
        request.setAttribute("toiDaCanhCao", TaiKhoanViPhamDAO.TOI_DA_CANH_CAO);
        napHeader(request, email);
        request.getRequestDispatcher("/view/danhGiaCuaToi.jsp").forward(request, response);
    }

    private void hienForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }
        String magoc = xacDinhMaGoc(request);
        if (magoc == null) {
            flash(request, FLASH_LOI, DanhGiaDAO.thongBaoDieuKien(DanhGiaDAO.DK_SAN_PHAM_KHONG_TON_TAI));
            response.sendRedirect(request.getContextPath() + "/nguoidungservlet");
            return;
        }
        DanhGia sp = dao.laySanPhamTheoMaGoc(magoc);
        Integer maDonHang = soDuong(request.getParameter("madonhang"));
        int dk;
        if (maDonHang != null) {
            dk = dao.kiemTraDieuKienDanhGia(email, magoc, maDonHang);
        } else {
            dk = dao.kiemTraDieuKienDanhGia(email, magoc);
            if (dk == DanhGiaDAO.DK_DU_DIEU_KIEN) {
                maDonHang = dao.layMaDonHangChoDanhGia(email, magoc);
            }
        }
        if (dk == DanhGiaDAO.DK_DU_DIEU_KIEN && maDonHang == null) {
            dk = DanhGiaDAO.DK_LOI;
        }
        if (dk != DanhGiaDAO.DK_DU_DIEU_KIEN) {
            flash(request, FLASH_LOI, DanhGiaDAO.thongBaoDieuKien(dk));
            String ma = maSanPhamDeMoTrang(request.getParameter("ma"), sp);
            response.sendRedirect(ma == null ? request.getContextPath() + "/nguoidungservlet" : linkSanPham(request, ma, maDonHang));
            return;
        }
        request.setAttribute("dgSanPham", sp);
        request.setAttribute("dgMaSanPham", maSanPhamDeMoTrang(request.getParameter("ma"), sp));
        request.setAttribute("dgTrang", trangChiTiet(maSanPhamDeMoTrang(request.getParameter("ma"), sp)));
        request.setAttribute("dgMaDonHang", maDonHang);
        request.setAttribute("csrfToken", util.CsrfToken.getOrCreate(request));
        request.setAttribute("dgToiDaKyTu", DanhGiaDAO.TOI_DA_KY_TU_NOI_DUNG);
        napHeader(request, email);
        request.getRequestDispatcher("/view/formDanhGia.jsp").forward(request, response);
    }

    // =====================================================================
    // POST
    // =====================================================================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!"gui".equals(trim(request.getParameter("action")))) {
            response.sendRedirect(request.getContextPath() + "/nguoidungservlet");
            return;
        }
        if (!util.CsrfToken.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ.");
            return;
        }
        guiDanhGia(request, response);
    }

    private void guiDanhGia(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 1) Danh tính CHỈ lấy từ session, không bao giờ từ form
        String email = emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }
        String magoc = xacDinhMaGoc(request);
        if (magoc == null) {
            flash(request, FLASH_LOI, DanhGiaDAO.thongBaoDieuKien(DanhGiaDAO.DK_SAN_PHAM_KHONG_TON_TAI));
            response.sendRedirect(request.getContextPath() + "/nguoidungservlet");
            return;
        }
        DanhGia sp = dao.laySanPhamTheoMaGoc(magoc);
        String maSanPham = maSanPhamDeMoTrang(request.getParameter("ma"), sp);
        Integer maDonHang = soDuong(request.getParameter("madonhang"));
        int dkDonHang = maDonHang == null ? DanhGiaDAO.DK_CHUA_MUA
                : dao.kiemTraDieuKienDanhGia(email, magoc, maDonHang);
        if (maDonHang == null || dkDonHang != DanhGiaDAO.DK_DU_DIEU_KIEN) {
            String msg = dkDonHang == DanhGiaDAO.DK_DA_DANH_GIA
                    ? "Bạn đã đánh giá sản phẩm này trong đơn hàng đã chọn."
                    : DanhGiaDAO.thongBaoDieuKien(dkDonHang);
            flash(request, FLASH_LOI, msg == null ? "Đơn hàng này chưa đủ điều kiện đánh giá." : msg);
            response.sendRedirect(maSanPham == null ? request.getContextPath() + "/nguoidungservlet"
                    : linkSanPham(request, maSanPham, maDonHang));
            return;
        }

        // 2) Kiểm tra dữ liệu gửi lên
        String saoStr = trim(request.getParameter("sosao"));
        String noiDung = trim(request.getParameter("noidung"));
        String loi = null;
        Integer sao = null;
        if (!saoStr.isEmpty()) {
            try {
                sao = Integer.valueOf(saoStr);
                if (sao < 1 || sao > 5) {
                    loi = "Số sao chỉ được nằm trong khoảng từ 1 đến 5.";
                }
            } catch (NumberFormatException e) {
                loi = "Số sao không hợp lệ.";
            }
        }
        if (loi == null && sao == null && noiDung.isEmpty()) {
            loi = "Vui lòng chọn số sao hoặc viết nhận xét (ít nhất một trong hai).";
        }
        if (loi == null && noiDung.length() > DanhGiaDAO.TOI_DA_KY_TU_NOI_DUNG) {
            loi = "Nhận xét tối đa " + DanhGiaDAO.TOI_DA_KY_TU_NOI_DUNG + " ký tự.";
        }
        // Ảnh khách chụp (KHÔNG BẮT BUỘC): tối đa 3 ảnh, mỗi ảnh <= 5MB, chỉ nhận ảnh png/jpg/jpeg/gif/webp/bmp/avif
        List<Part> dsAnh = new ArrayList<>();
        if (loi == null) {
            try {
                for (Part p : request.getParts()) {
                    if ("anh".equals(p.getName()) && p.getSize() > 0) {
                        dsAnh.add(p);
                    }
                }
            } catch (Exception e) {
                loi = "Ảnh quá lớn hoặc không đọc được (mỗi ảnh tối đa 5MB).";
            }
        }
        if (loi == null && dsAnh.size() > modeldao.DanhGiaAnhDAO.TOI_DA_ANH) {
            loi = "Chỉ được đính kèm tối đa " + modeldao.DanhGiaAnhDAO.TOI_DA_ANH + " ảnh.";
        }
        if (loi == null) {
            for (Part p : dsAnh) {
                String ct = p.getContentType();
                String ten = p.getSubmittedFileName() == null ? "" : p.getSubmittedFileName().toLowerCase();
                boolean duoiOk = ten.matches(".*\\.(png|jpg|jpeg|gif|webp|bmp|avif)$");
                if (ct == null || !ct.toLowerCase().startsWith("image/") || ct.toLowerCase().contains("svg") || !duoiOk) {
                    loi = "Chỉ chấp nhận ảnh định dạng png, jpg, jpeg, gif, webp, bmp hoặc avif.";
                    break;
                }
                if (p.getSize() > modeldao.DanhGiaAnhDAO.TOI_DA_BYTE_MOI_ANH) {
                    loi = "Mỗi ảnh tối đa 5MB.";
                    break;
                }
            }
        }
        if (loi != null) {
            hienFormLoi(request, response, email, sp, maSanPham, maDonHang, loi, saoStr, noiDung);
            return;
        }

        // 3) Thêm đánh giá (DAO kiểm tra lại điều kiện mua/giao hàng ngay trong câu INSERT)
        DanhGia dg = new DanhGia(email, magoc, maDonHang, sao, noiDung.isEmpty() ? null : noiDung);
        int kq = dao.themDanhGia(dg);
        switch (kq) {
            case DanhGiaDAO.THEM_OK:
                if (!dsAnh.isEmpty()) {
                    modeldao.DanhGiaAnhDAO anhDao = new modeldao.DanhGiaAnhDAO();
                    int maDg = anhDao.layMaDanhGia(email, magoc, maDonHang);
                    for (Part p : dsAnh) {
                        try {
                            anhDao.them(maDg, util.ImageStorage.luuAnh(p, "dg_"));
                        } catch (Exception e) {
                            e.printStackTrace();   // 1 ảnh lỗi không làm mất đánh giá đã gửi
                        }
                    }
                }
                flash(request, "dgThanks", "Cảm ơn đã đánh giá!");
                response.sendRedirect(request.getContextPath() + "/trangthaiservlet");
                return;
            case DanhGiaDAO.THEM_TRUNG:
                flash(request, FLASH_LOI, "Bạn đã đánh giá sản phẩm này trong đơn hàng đã chọn.");
                response.sendRedirect(request.getContextPath() + "/danhgia?action=cuatoi");
                return;
            case DanhGiaDAO.THEM_KHONG_DU_DIEU_KIEN:
                // Chưa mua / chưa nhận hàng: lấy đúng lý do từ DB để báo cho khách
                int lyDo = dao.kiemTraDieuKienDanhGia(email, magoc, maDonHang);
                String msg = lyDo == DanhGiaDAO.DK_DA_DANH_GIA
                        ? "Bạn đã đánh giá sản phẩm này trong đơn hàng đã chọn."
                        : DanhGiaDAO.thongBaoDieuKien(lyDo);
                flash(request, FLASH_LOI, msg == null ? "Đơn hàng này chưa đủ điều kiện đánh giá." : msg);
                response.sendRedirect(maSanPham == null ? request.getContextPath() + "/nguoidungservlet" : linkSanPham(request, maSanPham, maDonHang));
                return;
            case DanhGiaDAO.THEM_KHONG_HOP_LE:
                hienFormLoi(request, response, email, sp, maSanPham, maDonHang,
                        "Dữ liệu đánh giá không hợp lệ, vui lòng kiểm tra lại.", saoStr, noiDung);
                return;
            default:
                hienFormLoi(request, response, email, sp, maSanPham, maDonHang,
                        "Hệ thống đang gặp lỗi, vui lòng thử lại sau.", saoStr, noiDung);
        }
    }

    /** Hiện lại form kèm thông báo lỗi và giữ nguyên nội dung khách đã nhập. */
    private void hienFormLoi(HttpServletRequest request, HttpServletResponse response, String email,
            DanhGia sp, String maSanPham, Integer maDonHang, String loi, String saoStr, String noiDung)
            throws ServletException, IOException {
        request.setAttribute("dgSanPham", sp);
        request.setAttribute("dgMaSanPham", maSanPham);
        request.setAttribute("dgTrang", trangChiTiet(maSanPham));
        request.setAttribute("dgMaDonHang", maDonHang);
        request.setAttribute("csrfToken", util.CsrfToken.getOrCreate(request));
        request.setAttribute("dgToiDaKyTu", DanhGiaDAO.TOI_DA_KY_TU_NOI_DUNG);
        request.setAttribute("dgLoiForm", loi);
        request.setAttribute("dgSaoDaChon", saoStr);
        request.setAttribute("dgNoiDungDaNhap", noiDung);
        napHeader(request, email);
        request.getRequestDispatcher("/view/formDanhGia.jsp").forward(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Servlet đánh giá và nhận xét sản phẩm (khách hàng)";
    }
}
