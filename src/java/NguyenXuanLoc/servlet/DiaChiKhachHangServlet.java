package servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.DiaChiKhachHang;
import modeldao.DiaChiKhachHangDAO;

/**
 * API JSON cho sổ địa chỉ ở trang thanh toán (gọi bằng fetch).
 *   GET  /diachiservlet                       -> danh sách địa chỉ của khách đang đăng nhập
 *   POST /diachiservlet  action=luu           -> thêm (không có id) hoặc sửa (có id)
 *   POST /diachiservlet  action=xoa      id   -> xóa
 *   POST /diachiservlet  action=macdinh  id   -> đặt làm mặc định
 * Luôn trả {"ok":true|false,"loi":"...","ds":[...]} (ds = danh sách mới nhất).
 */
@WebServlet("/diachiservlet")
public class DiaChiKhachHangServlet extends HttpServlet {

    private final DiaChiKhachHangDAO dao = new DiaChiKhachHangDAO();

    private static String q(String s) {
        return s == null ? "null" : "\"" + s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ") + "\"";
    }

    private void tra(HttpServletResponse resp, boolean ok, String loi, String ma) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        List<DiaChiKhachHang> ds = (ma == null) ? new java.util.ArrayList<>() : dao.layDanhSach(ma);
        resp.getWriter().write("{\"ok\":" + ok + ",\"loi\":" + q(loi) + ",\"ds\":" + DiaChiKhachHang.jsonDanhSach(ds) + "}");
    }

    private static Integer soNguyen(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? null : Integer.valueOf(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private String khach(HttpServletRequest req) {
        String ma = (String) req.getSession().getAttribute("email");
        return (ma == null || ma.trim().isEmpty()) ? null : ma;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String ma = khach(req);
        if (ma == null) { tra(resp, false, "Bạn cần đăng nhập.", null); return; }
        if (!dao.coBang()) { tra(resp, false, "Chưa cập nhật cơ sở dữ liệu (migration_diachi_khachhang.sql).", ma); return; }
        tra(resp, true, null, ma);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String ma = khach(req);
        if (ma == null) { tra(resp, false, "Bạn cần đăng nhập.", null); return; }
        if (!dao.coBang()) { tra(resp, false, "Chưa cập nhật cơ sở dữ liệu (migration_diachi_khachhang.sql).", ma); return; }

        String action = req.getParameter("action");
        Integer id = soNguyen(req.getParameter("id"));

        if ("xoa".equals(action)) {
            if (id == null || !dao.xoa(ma, id)) { tra(resp, false, "Không xóa được địa chỉ.", ma); return; }
            tra(resp, true, null, ma);
        } else if ("macdinh".equals(action)) {
            if (id == null || !dao.datMacDinh(ma, id)) { tra(resp, false, "Không đặt được địa chỉ mặc định.", ma); return; }
            tra(resp, true, null, ma);
        } else if ("luu".equals(action)) {
            DiaChiKhachHang d = new DiaChiKhachHang();
            d.setMakhachhang(ma);
            d.setHoten(req.getParameter("hoten"));
            d.setSodienthoai(req.getParameter("sodienthoai"));
            d.setDiachi(req.getParameter("diachi"));
            d.setTinhId(soNguyen(req.getParameter("tinh_id")));
            d.setTinhTen(req.getParameter("tinh_ten"));
            d.setQuanId(soNguyen(req.getParameter("quan_id")));
            d.setQuanTen(req.getParameter("quan_ten"));
            d.setPhuongMa(req.getParameter("phuong_ma"));
            d.setPhuongTen(req.getParameter("phuong_ten"));
            d.setMacdinh("1".equals(req.getParameter("macdinh")));
            String loi = d.chuanHoaVaKiemTra();
            if (loi != null) { tra(resp, false, loi, ma); return; }
            boolean ok;
            if (id == null) {
                ok = dao.them(d) > 0;
            } else {
                d.setId(id);
                ok = dao.sua(d);
            }
            tra(resp, ok, ok ? null : "Không lưu được địa chỉ, vui lòng thử lại.", ma);
        } else {
            tra(resp, false, "Yêu cầu không hợp lệ.", ma);
        }
    }
}
