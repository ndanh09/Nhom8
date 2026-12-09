package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import model.TaiKhoanViPham;
import modeldao.TaiKhoanViPhamDAO;
import util.AdminGuard;
import util.BaoCaoSchema;
import util.ThongBaoEmail;

/**
 * LUỒNG ADMIN (chỉ vai trò ADMIN) - tài khoản khách hàng bị cảnh cáo / bị khóa do vi phạm.
 *
 *  GET  /quanlycanhcao                        : danh sách tài khoản có cảnh cáo (tìm kiếm, lọc đang khóa / có cảnh cáo, phân trang)
 *  GET  /quanlycanhcao?action=chitiet&email=  : số lần cảnh cáo, trạng thái khóa, LỊCH SỬ VI PHẠM của tài khoản
 *  POST /quanlycanhcao action=mokhoa          : mở khóa tài khoản (đặt lại số lần cảnh cáo về 0, giữ nguyên lịch sử)
 */
@WebServlet(name = "QuanLyViPhamServlet", urlPatterns = {"/quanlycanhcao"})
public class QuanLyViPhamServlet extends HttpServlet {

    private static final int KICH_THUOC_TRANG = TaiKhoanViPhamDAO.KICH_THUOC_TRANG;

    private final TaiKhoanViPhamDAO dao = new TaiKhoanViPhamDAO();

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8);
    }

    private static int soTrang(String s) {
        try {
            return Math.max(1, Integer.parseInt(trim(s)));
        } catch (NumberFormatException e) {
            return 1;
        }
    }

    /** "khoa" | "canhcao" | "" (tất cả). */
    private static String chuanHoaLoc(String s) {
        s = trim(s);
        return ("khoa".equals(s) || "canhcao".equals(s)) ? s : "";
    }

    private static String quayLaiHopLe(HttpServletRequest request) {
        String quayLai = trim(request.getParameter("quaylai"));
        return quayLai.matches("[A-Za-z0-9%&=._~+-]*") ? quayLai : "";
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        request.setAttribute("csrfToken", util.CsrfToken.getOrCreate(request));
        request.setAttribute("chuaCaiDat", !BaoCaoSchema.daCaiDat());
        request.setAttribute("toiDaCanhCao", TaiKhoanViPhamDAO.TOI_DA_CANH_CAO);

        if ("chitiet".equals(trim(request.getParameter("action")))) {
            hienChiTiet(request, response);
            return;
        }

        String q = trim(request.getParameter("q"));
        String loc = chuanHoaLoc(request.getParameter("loc"));
        int trang = soTrang(request.getParameter("trang"));

        int tongKetQua = dao.dem(q, loc);
        int tongTrang = Math.max(1, (int) Math.ceil(tongKetQua / (double) KICH_THUOC_TRANG));
        if (trang > tongTrang) {
            trang = tongTrang;
        }

        int[] tk = dao.thongKe();
        request.setAttribute("dsTaiKhoan", dao.timKiem(q, loc, trang, KICH_THUOC_TRANG));
        request.setAttribute("tkTaiKhoan", tk[0]);
        request.setAttribute("tkDaKhoa", tk[1]);
        request.setAttribute("tkDangCanhCao", tk[2]);
        request.setAttribute("tkLuotCanhCao", tk[3]);
        request.setAttribute("tongKetQua", tongKetQua);
        request.setAttribute("trang", trang);
        request.setAttribute("tongTrang", tongTrang);
        request.setAttribute("q", q);
        request.setAttribute("loc", loc);
        String queryTrang = "q=" + enc(q) + "&loc=" + loc + "&trang=" + trang;
        request.setAttribute("queryTrang", queryTrang);
        request.setAttribute("queryTrangEnc", enc(queryTrang));

        request.getRequestDispatcher("/view/quanlycanhcao.jsp").forward(request, response);
    }

    private void hienChiTiet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        TaiKhoanViPham tk = dao.layTheoEmail(request.getParameter("email"));
        if (tk == null) {
            if (BaoCaoSchema.daCaiDat()) {
                request.getSession().setAttribute("error", "Không tìm thấy tài khoản này!");
            }
            response.sendRedirect(request.getContextPath() + "/quanlycanhcao");
            return;
        }
        request.setAttribute("tk", tk);
        request.setAttribute("lichSu", dao.layLichSu(tk.getEmail()));
        request.setAttribute("queryQuayLai", quayLaiHopLe(request));
        request.getRequestDispatcher("/view/chitietcanhcao.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        if (!util.CsrfToken.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ.");
            return;
        }

        String action = trim(request.getParameter("action"));
        String email = trim(request.getParameter("email"));
        String ghiChu = trim(request.getParameter("ghichu"));
        String admin = (String) request.getSession().getAttribute("email");

        if (!"mokhoa".equals(action) || email.isEmpty()) {
            request.getSession().setAttribute("error", "Yêu cầu không hợp lệ!");
        } else if (ghiChu.length() > 400) {
            request.getSession().setAttribute("error", "Ghi chú tối đa 400 ký tự.");
        } else {
            int kq = dao.moKhoa(email, admin, ghiChu);
            switch (kq) {
                case TaiKhoanViPhamDAO.MO_OK:
                    request.getSession().setAttribute("success", "Đã mở khóa tài khoản " + email
                            + ". Số lần cảnh cáo được đặt lại về 0/" + TaiKhoanViPhamDAO.TOI_DA_CANH_CAO
                            + " (lịch sử vi phạm vẫn được giữ lại) và đã gửi thông báo cho khách hàng.");
                    ThongBaoEmail.guiNen(email, TaiKhoanViPhamDAO.tieuDeMoKhoa(), TaiKhoanViPhamDAO.noiDungMoKhoa());
                    break;
                case TaiKhoanViPhamDAO.MO_KHONG_BI_KHOA:
                    request.getSession().setAttribute("error", "Tài khoản " + email + " hiện không ở trạng thái khóa.");
                    break;
                case TaiKhoanViPhamDAO.MO_KHONG_TIM_THAY:
                    request.getSession().setAttribute("error", "Không tìm thấy tài khoản " + email + ".");
                    break;
                case TaiKhoanViPhamDAO.MO_CHUA_CAI_DAT:
                    request.getSession().setAttribute("error",
                            "Database chưa chạy migration_baocao_danhgia.sql nên chưa mở khóa được.");
                    break;
                default:
                    request.getSession().setAttribute("error", "Không mở khóa được tài khoản " + email
                            + ". Mọi thay đổi đã được hủy, vui lòng thử lại.");
            }
        }

        String quayLai = quayLaiHopLe(request);
        String ve = request.getContextPath() + "/quanlycanhcao";
        if ("chitiet".equals(trim(request.getParameter("ve"))) && !email.isEmpty()) {
            ve += "?action=chitiet&email=" + enc(email) + (quayLai.isEmpty() ? "" : "&quaylai=" + enc(quayLai));
        } else if (!quayLai.isEmpty()) {
            ve += "?" + quayLai;
        }
        response.sendRedirect(ve);
    }

    @Override
    public String getServletInfo() {
        return "Servlet quản lý tài khoản bị cảnh cáo / khóa do vi phạm (quản trị viên)";
    }
}
