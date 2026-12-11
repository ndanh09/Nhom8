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
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.Set;
import model.ThietKeMauAo;
import model.nguoidung;
import modeldao.GioHangDAO;
import modeldao.ThietKeMauAoDAO;
import modeldao.nguoidungdao;
import util.CsrfToken;
import util.ImageStorage;

/**
 * LUỒNG KHÁCH HÀNG - THIẾT KẾ MÀU SẮC ÁO.
 *
 *  GET  /thietkemauao            : trang thiết kế (ai cũng xem trước được; cần đăng nhập mới LƯU)
 *  GET  /thietkemauao?sua=<mã>   : nạp lại 1 thiết kế của mình vào trình thiết kế để sửa
 *  POST action=luu               : thêm mới (mathietke = 0) hoặc cập nhật (mathietke > 0) - multipart vì có file logo
 *  POST action=xoa               : xóa thiết kế của mình
 *  POST action=muangay           : MUA NGAY thiết kế (mathietke) với size (kichco) + soluong: chỉ mua đúng số áo vừa chọn,
 *                                  chuyển thẳng sang bước thanh toán (không cần vào giỏ hàng, không cộng dồn vào hàng đã có trong giỏ)
 *
 * Khách chọn màu cho THÂN, TAY, CỔ, BO TAY, VIỀN, HỌA TIẾT (kiểu + màu), nhập mã HEX, tải LOGO (vị trí + cỡ).
 * Phần xem trước vẽ ở trình duyệt (js/lodi-thietkemau.js); server kiểm tra lại toàn bộ dữ liệu (xem ThietKeMauAoDAO).
 * Logo lưu bằng util.ImageStorage (thư mục upload bền vững) và hiển thị qua /image/<tên file>.
 */
@MultipartConfig(
        fileSizeThreshold = 512 * 1024,
        maxFileSize = ThietKeMauAoServlet.LOGO_TOI_DA,
        maxRequestSize = ThietKeMauAoServlet.LOGO_TOI_DA + 512 * 1024
)
@WebServlet(name = "ThietKeMauAoServlet", urlPatterns = {"/thietkemauao"})
public class ThietKeMauAoServlet extends HttpServlet {

    static final int LOGO_TOI_DA = 2 * 1024 * 1024;   // 2MB
    private static final int TOI_DA_MOI_KHACH = 20;

    private final ThietKeMauAoDAO dao = new ThietKeMauAoDAO();
    private final nguoidungdao spDao = new nguoidungdao();
    private final GioHangDAO ghDAO = new GioHangDAO();

    /** Email khách hàng đang đăng nhập; null nếu chưa đăng nhập hoặc đang ở phiên quản trị. */
    private static String emailKhach(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null
                || Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            return null;
        }
        String email = (String) session.getAttribute("email");
        return (email == null || email.trim().isEmpty()) ? null : email.trim();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = emailKhach(request);
        HttpSession session = request.getSession();

        // Thông báo 1 lần (đặt ở doPost rồi redirect về đây)
        request.setAttribute("tkmThongBao", session.getAttribute("tkmThongBao"));
        request.setAttribute("tkmLoi", session.getAttribute("tkmLoi"));
        session.removeAttribute("tkmThongBao");
        session.removeAttribute("tkmLoi");

        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));
        request.setAttribute("daDangNhap", email != null);
        request.setAttribute("kieuHoaTiet", ThietKeMauAo.KIEU_HOA_TIET);
        request.setAttribute("viTriLogo", ThietKeMauAo.VI_TRI_LOGO);
        request.setAttribute("coLogo", ThietKeMauAo.CO_LOGO);
        request.setAttribute("toiDaThietKe", TOI_DA_MOI_KHACH);
        // MUA ÁO THIẾT KẾ: các size áo nền đang bán + phí thiết kế (server tính lại khi bỏ vào giỏ)
        request.setAttribute("aoNen", dao.layAoNen());
        request.setAttribute("phiThietKe", ThietKeMauAoDAO.PHI_THIET_KE);
        request.setAttribute("phiLogo", ThietKeMauAoDAO.PHI_LOGO);
        request.setAttribute("soLuongToiDa", ThietKeMauAoDAO.SO_LUONG_TOI_DA);

        if (email != null) {
            ArrayList<ThietKeMauAo> ds = dao.layCuaKhach(email);
            request.setAttribute("dsCuaToi", ds);
            // LỊCH SỬ THIẾT KẾ ĐÃ THỰC HIỆN: các lần khách này đã đặt mua áo thiết kế (chỉ của chính khách)
            request.setAttribute("dsLichSuMua", new modeldao.LichSuThietKeDAO().layLichSuDon("all", "", email));
            int sua = docSo(request.getParameter("sua"), 0);
            if (sua > 0) {
                ThietKeMauAo t = dao.layCuaKhachTheoMa(sua, email);
                if (t != null) {
                    request.setAttribute("tkSua", t);
                } else {
                    request.setAttribute("tkmLoi", "Không tìm thấy thiết kế cần sửa.");
                }
            }
        }

        // Dữ liệu cho ô tìm kiếm gợi ý + badge giỏ hàng ở header (giống các trang khách khác).
        LinkedHashMap<String, nguoidung> theoTen = new LinkedHashMap<>();
        for (nguoidung sp : spDao.sp()) {
            if (!theoTen.containsKey(sp.getTensanpham())) {
                theoTen.put(sp.getTensanpham(), sp);
            }
        }
        request.setAttribute("listsp", new ArrayList<>(theoTen.values()));
        request.setAttribute("cartCount", email != null ? ghDAO.countCart(email) : 0);

        request.getRequestDispatcher("/view/thietkemauao.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String quayVe = request.getContextPath() + "/thietkemauao";

        String email = emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        // Form lưu là multipart (có file logo): đọc hết các phần trước để bắt lỗi file quá lớn.
        boolean multipart = request.getContentType() != null
                && request.getContentType().toLowerCase().startsWith("multipart/");
        if (multipart) {
            try {
                request.getParts();
            } catch (IllegalStateException e) {
                session.setAttribute("tkmLoi", "Ảnh logo quá lớn! Tối đa " + (LOGO_TOI_DA / 1024 / 1024) + "MB.");
                response.sendRedirect(quayVe);
                return;
            }
        }

        if (!CsrfToken.isValid(request)) {
            session.setAttribute("tkmLoi", "Phiên làm việc không hợp lệ, vui lòng tải lại trang rồi thử lại.");
            response.sendRedirect(quayVe);
            return;
        }

        String action = request.getParameter("action") == null ? "" : request.getParameter("action");
        try {
            switch (action) {
                case "luu":
                    quayVe = xuLyLuu(request, session, email, quayVe);
                    break;
                case "xoa": {
                    int ma = docSo(request.getParameter("mathietke"), 0);
                    if (ma > 0 && dao.xoa(ma, email)) {
                        session.setAttribute("tkmThongBao", "Đã xóa thiết kế.");
                    } else {
                        session.setAttribute("tkmLoi", "Không xóa được thiết kế!");
                    }
                    break;
                }
                case "muangay": {
                    ThietKeMauAoDAO.KetQuaGio kq = dao.themVaoGio(email, docSo(request.getParameter("mathietke"), 0),
                            request.getParameter("kichco"), docSo(request.getParameter("soluong"), 1), true);
                    if (!kq.isOk()) {
                        session.setAttribute("tkmLoi", kq.getLoi());
                        break;
                    }
                    if (kq.getMagiohang() <= 0) {   // không lấy được mã dòng giỏ: để khách chọn trong giỏ
                        response.sendRedirect(request.getContextPath() + "/giohangservlet");
                        return;
                    }
                    // Chỉ tích chọn ĐÚNG dòng vừa mua, rồi gửi luôn yêu cầu thanh toán (giohangservlet action=checkout)
                    // giống bấm "Tiến hành thanh toán" ở giỏ hàng -> khách đi thẳng tới bước nhập thông tin đơn.
                    Set<Integer> chon = new java.util.HashSet<>();
                    chon.add(kq.getMagiohang());
                    session.setAttribute("selectedCartIds", chon);
                    // Đánh dấu "mua ngay": trang thanh toán (thongtinkhachhang.jsp) dùng để không hiện menu giỏ hàng.
                    session.setAttribute("muaNgayGio", kq.getMagiohang());
                    String ctx = request.getContextPath();
                    response.setContentType("text/html;charset=UTF-8");
                    response.getWriter().write("<!DOCTYPE html><html lang=\"vi\"><head><meta charset=\"UTF-8\"><title>Đang chuyển tới thanh toán...</title></head>"
                            + "<body onload=\"document.getElementById('f').submit()\">"
                            + "<form id=\"f\" method=\"post\" action=\"" + ctx + "/giohangservlet\">"
                            + "<input type=\"hidden\" name=\"action\" value=\"checkout\">"
                            + "<noscript><button type=\"submit\">Tiếp tục thanh toán</button></noscript></form></body></html>");
                    return;
                }
                default:
                    session.setAttribute("tkmLoi", "Thao tác không hợp lệ!");
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("tkmLoi", "Có lỗi xảy ra, vui lòng thử lại.");
        }
        response.sendRedirect(quayVe);
    }

    /** @return địa chỉ để redirect sau khi xử lý (đã gắn ?sua= nếu đang sửa mà bị lỗi). */
    private String xuLyLuu(HttpServletRequest request, HttpSession session, String email, String quayVe)
            throws IOException, ServletException {
        int ma = docSo(request.getParameter("mathietke"), 0);
        String quayLaiLoi = ma > 0 ? quayVe + "?sua=" + ma : quayVe;

        ThietKeMauAo t = new ThietKeMauAo();
        t.setMakhachhang(email);
        t.setMathietke(ma);
        t.setTenthietke(cat(request.getParameter("ten"), ThietKeMauAoDAO.TEN_TOI_DA));
        t.setGhichu(cat(request.getParameter("ghichu"), ThietKeMauAoDAO.GHICHU_TOI_DA));
        if (t.getTenthietke().isEmpty()) {
            session.setAttribute("tkmLoi", "Vui lòng nhập tên thiết kế!");
            return quayLaiLoi;
        }

        // ----- Màu các bộ phận (mã HEX) -----
        String[][] bo = {
            {"mauthan", "Thân áo"}, {"mautay", "Tay áo"}, {"mauco", "Cổ áo"},
            {"maubotay", "Bo tay"}, {"mauvien", "Viền"}, {"mauhoatiet", "Họa tiết"}
        };
        String[] mau = new String[bo.length];
        for (int i = 0; i < bo.length; i++) {
            mau[i] = ThietKeMauAoDAO.chuanHoaMau(request.getParameter(bo[i][0]));
            if (mau[i] == null) {
                session.setAttribute("tkmLoi", "Mã màu của \"" + bo[i][1] + "\" không hợp lệ (cần dạng #RRGGBB, vd #C8102E)!");
                return quayLaiLoi;
            }
        }
        t.setMauthan(mau[0]);
        t.setMautay(mau[1]);
        t.setMauco(mau[2]);
        t.setMaubotay(mau[3]);
        t.setMauvien(mau[4]);
        t.setMauhoatiet(mau[5]);

        // ----- Họa tiết / logo: chỉ nhận khóa có trong danh sách -----
        String kieu = request.getParameter("kieuhoatiet");
        String vitri = request.getParameter("vitrilogo");
        String co = request.getParameter("cologo");
        if (kieu == null || !ThietKeMauAo.KIEU_HOA_TIET.containsKey(kieu)) {
            session.setAttribute("tkmLoi", "Kiểu họa tiết không hợp lệ!");
            return quayLaiLoi;
        }
        if (vitri == null || !ThietKeMauAo.VI_TRI_LOGO.containsKey(vitri)) {
            session.setAttribute("tkmLoi", "Vị trí logo không hợp lệ!");
            return quayLaiLoi;
        }
        if (co == null || !ThietKeMauAo.CO_LOGO.containsKey(co)) {
            session.setAttribute("tkmLoi", "Cỡ logo không hợp lệ!");
            return quayLaiLoi;
        }
        t.setKieuhoatiet(kieu);
        t.setVitrilogo(vitri);
        t.setCologo(co);

        // ----- Thiết kế cũ (khi sửa) -----
        ThietKeMauAo cu = null;
        if (ma > 0) {
            cu = dao.layCuaKhachTheoMa(ma, email);
            if (cu == null) {
                session.setAttribute("tkmLoi", "Không tìm thấy thiết kế cần sửa.");
                return quayVe;
            }
        } else if (dao.dem(email) >= TOI_DA_MOI_KHACH) {
            session.setAttribute("tkmLoi", "Bạn đã lưu tối đa " + TOI_DA_MOI_KHACH + " thiết kế. Hãy xóa bớt thiết kế cũ.");
            return quayVe;
        }

        // ----- Logo: file mới > giữ logo cũ (trừ khi tích "Xóa logo") -----
        String logo = cu != null ? cu.getLogo() : null;
        if ("1".equals(request.getParameter("xoalogo"))) {
            logo = null;
        }
        Part p = request.getPart("logofile");
        if (p != null && p.getSize() > 0) {
            if (p.getSize() > LOGO_TOI_DA) {
                session.setAttribute("tkmLoi", "Ảnh logo quá lớn! Tối đa " + (LOGO_TOI_DA / 1024 / 1024) + "MB.");
                return quayLaiLoi;
            }
            try {
                logo = ImageStorage.luuAnh(p, "logo_");
            } catch (IllegalArgumentException ex) {
                session.setAttribute("tkmLoi", ex.getMessage());
                return quayLaiLoi;
            }
        }
        t.setLogo(logo);

        if (ma > 0) {
            if (dao.sua(t)) {
                session.setAttribute("tkmThongBao", "Đã cập nhật thiết kế \"" + t.getTenthietke() + "\". Thiết kế chuyển về trạng thái Mới để cửa hàng duyệt lại.");
            } else {
                session.setAttribute("tkmLoi", "Không cập nhật được thiết kế!");
                return quayLaiLoi;
            }
        } else if (dao.them(t) > 0) {
            session.setAttribute("tkmThongBao", "Đã lưu thiết kế \"" + t.getTenthietke() + "\".");
        } else {
            session.setAttribute("tkmLoi", "Không lưu được thiết kế. Hãy kiểm tra đã chạy migration_thietkemau.sql chưa.");
            return quayLaiLoi;
        }
        return quayVe;
    }

    private static String cat(String s, int max) {
        if (s == null) {
            return "";
        }
        s = s.trim();
        return s.length() > max ? s.substring(0, max) : s;
    }

    private static int docSo(String s, int macDinh) {
        try {
            return Integer.parseInt(s == null ? "" : s.trim());
        } catch (NumberFormatException e) {
            return macDinh;
        }
    }

    @Override
    public String getServletInfo() {
        return "Thiết kế màu sắc áo - luồng khách hàng";
    }
}
