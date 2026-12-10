package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.ArrayList;
import model.QuaTangKem;
import modeldao.QuaTangKemDAO;
import util.AdminGuard;

@WebServlet(name = "QuanLyQuaTangServlet", urlPatterns = {"/quanlyquatang"})
public class QuanLyQuaTangServlet extends HttpServlet {
    private final QuaTangKemDAO dao = new QuaTangKemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) return;
        HttpSession session = request.getSession();
        moveFlash(session, request, "qtMsg");
        moveFlash(session, request, "qtError");
        int editId = parseInt(request.getParameter("edit"), 0);
        if (editId > 0) request.setAttribute("quaDangSua", dao.layTheoId(editId));
        String keyword = request.getParameter("q");
        String trangThai = request.getParameter("trangthai");
        ArrayList<QuaTangKem> ds = dao.danhSach(keyword, trangThai);
        int active = 0, stock = 0;
        for (QuaTangKem q : ds) { if (q.isTrangThai()) active++; stock += q.getSoLuongTon(); }
        request.setAttribute("dsQuaTang", ds);
        request.setAttribute("q", keyword == null ? "" : keyword);
        request.setAttribute("locTrangThai", trangThai == null ? "" : trangThai);
        request.setAttribute("tongSo", ds.size());
        request.setAttribute("soDangMo", active);
        request.setAttribute("tongTon", stock);
        request.getRequestDispatcher("/view/quanlyquatang.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) return;
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        try {
            int id = parseInt(request.getParameter("id"), 0);
            if ("delete".equals(action)) {
                flash(session, dao.xoa(id), "Đã xóa quà tặng.", "Không xóa được quà tặng.");
            } else if ("toggle".equals(action)) {
                flash(session, dao.doiTrangThai(id), "Đã cập nhật trạng thái quà tặng.", "Không cập nhật được trạng thái.");
            } else if ("add".equals(action) || "update".equals(action)) {
                QuaTangKem q = readForm(request);
                if ("update".equals(action)) q.setId(id);
                boolean ok = "add".equals(action) ? dao.them(q) : id > 0 && dao.sua(q);
                flash(session, ok, "Đã lưu thông tin quà tặng.", "Không lưu được quà tặng. Kiểm tra migration và dữ liệu nhập.");
            } else {
                session.setAttribute("qtError", "Thao tác không hợp lệ.");
            }
        } catch (IllegalArgumentException ex) {
            session.setAttribute("qtError", ex.getMessage());
        } catch (Exception ex) {
            ex.printStackTrace(); session.setAttribute("qtError", "Dữ liệu không hợp lệ, vui lòng kiểm tra lại.");
        }
        String q = request.getParameter("q");
        response.sendRedirect(request.getContextPath() + "/quanlyquatang" + (q == null || q.isBlank() ? "" : "?q=" + java.net.URLEncoder.encode(q, "UTF-8")));
    }

    private QuaTangKem readForm(HttpServletRequest request) {
        String name = trim(request.getParameter("tenqua"));
        String desc = trim(request.getParameter("mota"));
        if (name.isEmpty() || name.length() > 150) throw new IllegalArgumentException("Tên quà tặng là bắt buộc (tối đa 150 ký tự).");
        if (desc.length() > 500) throw new IllegalArgumentException("Mô tả tối đa 500 ký tự.");
        int stock = nonNegative(request.getParameter("soluongton"), "Số lượng tồn");
        int value = nonNegative(request.getParameter("giatri"), "Giá trị tham khảo");
        int min = nonNegative(request.getParameter("donhangtoithieu"), "Đơn hàng tối thiểu");
        int minQty = nonNegative(request.getParameter("soluongmuatoithieu"), "Số lượng mua tối thiểu");
        Date start = parseDate(request.getParameter("ngaybatdau"));
        Date end = parseDate(request.getParameter("ngayketthuc"));
        if (start != null && end != null && start.after(end)) throw new IllegalArgumentException("Ngày bắt đầu phải trước hoặc bằng ngày kết thúc.");
        QuaTangKem q = new QuaTangKem(); q.setTenQua(name); q.setMoTa(desc); q.setSoLuongTon(stock); q.setGiaTri(value);
        q.setDonHangToiThieu(min); q.setSoLuongMuaToiThieu(minQty); q.setNgayBatDau(start); q.setNgayKetThuc(end); q.setTrangThai(request.getParameter("trangthai") != null);
        return q;
    }

    private static Date parseDate(String s) { return s == null || s.isBlank() ? null : Date.valueOf(s); }
    private static int nonNegative(String s, String label) {
        int n = parseInt(s, -1); if (n < 0) throw new IllegalArgumentException(label + " phải là số nguyên từ 0 trở lên."); return n;
    }
    private static int parseInt(String s, int fallback) { try { return Integer.parseInt(s == null ? "" : s.trim()); } catch (NumberFormatException e) { return fallback; } }
    private static String trim(String s) { return s == null ? "" : s.trim(); }
    private static void flash(HttpSession s, boolean ok, String success, String error) { s.setAttribute(ok ? "qtMsg" : "qtError", ok ? success : error); }
    private static void moveFlash(HttpSession s, HttpServletRequest r, String key) { Object v = s.getAttribute(key); if (v != null) { r.setAttribute(key, v); s.removeAttribute(key); } }
}
