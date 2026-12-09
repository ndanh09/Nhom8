package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import model.ThongBaoKhach;
import model.nguoidung;
import modeldao.GioHangDAO;
import modeldao.TaiKhoanViPhamDAO;
import modeldao.ThongBaoDAO;
import modeldao.nguoidungdao;
import util.JsonLiteral;

/**
 * LUỒNG KHÁCH HÀNG - thông báo trong tài khoản (cảnh cáo vi phạm, khóa / mở khóa tài khoản).
 *
 *  GET  /thongbao                : trang danh sách thông báo (xem trang = đánh dấu các thông báo đang hiển thị là đã đọc)
 *  GET  /thongbao?action=json    : dữ liệu cho chuông thông báo ở thanh menu (số chưa đọc + vài thông báo mới nhất)
 *  POST /thongbao action=docTatCa: đánh dấu tất cả đã đọc
 *
 * Chỉ khách hàng đã đăng nhập; mỗi khách chỉ thấy / sửa thông báo của CHÍNH tài khoản trong session.
 */
@WebServlet(name = "ThongBaoServlet", urlPatterns = {"/thongbao"})
public class ThongBaoServlet extends HttpServlet {

    private static final int SO_THONG_BAO_CHUONG = 6;

    private final ThongBaoDAO dao = new ThongBaoDAO();
    private final TaiKhoanViPhamDAO taiKhoanDao = new TaiKhoanViPhamDAO();
    private final nguoidungdao spDao = new nguoidungdao();
    private final GioHangDAO ghDAO = new GioHangDAO();

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static boolean laAjax(HttpServletRequest request) {
        return "XMLHttpRequest".equals(request.getHeader("X-Requested-With"));
    }

    private static int soTrang(String s) {
        try {
            return Math.max(1, Integer.parseInt(trim(s)));
        } catch (NumberFormatException e) {
            return 1;
        }
    }

    private void napHeader(HttpServletRequest request, String email) {
        LinkedHashMap<String, nguoidung> theoTen = new LinkedHashMap<>();
        for (nguoidung sp : spDao.sp()) {
            if (!theoTen.containsKey(sp.getTensanpham())) {
                theoTen.put(sp.getTensanpham(), sp);
            }
        }
        request.setAttribute("listsp", new ArrayList<>(theoTen.values()));
        request.setAttribute("cartCount", ghDAO.countCart(email));
    }

    private static void guiJson(HttpServletResponse response, int trangThai, String json) throws IOException {
        response.setStatus(trangThai);
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String email = DanhGiaServlet.emailKhach(request);
        boolean json = "json".equals(trim(request.getParameter("action")));

        if (email == null) {
            if (json) {
                guiJson(response, HttpServletResponse.SC_UNAUTHORIZED, "{\"chuaDoc\":0,\"ds\":[]}");
            } else {
                response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            }
            return;
        }
        if (json) {
            hienJson(request, response, email);
        } else {
            hienTrang(request, response, email);
        }
    }

    private void hienJson(HttpServletRequest request, HttpServletResponse response, String email) throws IOException {
        SimpleDateFormat dinhDang = new SimpleDateFormat("dd/MM/yyyy HH:mm");
        StringBuilder sb = new StringBuilder();
        sb.append("{\"chuaDoc\":").append(dao.demChuaDoc(email));
        sb.append(",\"csrf\":").append(JsonLiteral.quote(util.CsrfToken.getOrCreate(request)));
        sb.append(",\"ds\":[");
        List<ThongBaoKhach> ds = dao.layMoiNhat(email, SO_THONG_BAO_CHUONG);
        for (int i = 0; i < ds.size(); i++) {
            ThongBaoKhach t = ds.get(i);
            if (i > 0) {
                sb.append(',');
            }
            sb.append("{\"id\":").append(t.getMaThongBao())
                    .append(",\"loai\":").append(JsonLiteral.quote(t.getLoai()))
                    .append(",\"tieuDe\":").append(JsonLiteral.quote(t.getTieuDe()))
                    .append(",\"noiDung\":").append(JsonLiteral.quote(t.getNoiDung()))
                    .append(",\"thoiGian\":").append(JsonLiteral.quote(t.getNgayTao() == null ? "" : dinhDang.format(t.getNgayTao())))
                    .append(",\"daDoc\":").append(t.isDaDoc()).append('}');
        }
        sb.append("]}");
        guiJson(response, HttpServletResponse.SC_OK, sb.toString());
    }

    private void hienTrang(HttpServletRequest request, HttpServletResponse response, String email)
            throws ServletException, IOException {
        int tong = dao.demTatCa(email);
        int tongTrang = Math.max(1, (int) Math.ceil(tong / (double) ThongBaoDAO.KICH_THUOC_TRANG));
        int trang = Math.min(soTrang(request.getParameter("trang")), tongTrang);

        List<ThongBaoKhach> ds = dao.layTrang(email, trang, ThongBaoDAO.KICH_THUOC_TRANG);
        request.setAttribute("dsThongBao", ds);
        request.setAttribute("tongThongBao", tong);
        request.setAttribute("chuaDoc", dao.demChuaDoc(email));
        request.setAttribute("trang", trang);
        request.setAttribute("tongTrang", tongTrang);
        request.setAttribute("soCanhCao", taiKhoanDao.laySoCanhCao(email));
        request.setAttribute("toiDaCanhCao", TaiKhoanViPhamDAO.TOI_DA_CANH_CAO);
        request.setAttribute("csrfToken", util.CsrfToken.getOrCreate(request));
        napHeader(request, email);

        // Xem trang = đã đọc các thông báo đang hiển thị. Danh sách ở trên đã nạp xong với cờ "mới" nên JSP vẫn tô
        // nổi bật các thông báo mới của lần xem này; đánh dấu TRƯỚC khi hiển thị để chuông thông báo không còn đếm lại.
        List<Integer> ids = new ArrayList<>();
        for (ThongBaoKhach t : ds) {
            if (!t.isDaDoc()) {
                ids.add(t.getMaThongBao());
            }
        }
        dao.danhDauDaDoc(email, ids);
        request.getRequestDispatcher("/view/thongbao.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!util.CsrfToken.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ.");
            return;
        }
        String email = DanhGiaServlet.emailKhach(request);
        if (email == null) {
            if (laAjax(request)) {
                guiJson(response, HttpServletResponse.SC_UNAUTHORIZED, "{\"ok\":false}");
            } else {
                response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            }
            return;
        }
        if ("docTatCa".equals(trim(request.getParameter("action")))) {
            dao.danhDauTatCaDaDoc(email);
        }
        if (laAjax(request)) {
            guiJson(response, HttpServletResponse.SC_OK, "{\"ok\":true}");
        } else {
            response.sendRedirect(request.getContextPath() + "/thongbao");
        }
    }

    @Override
    public String getServletInfo() {
        return "Servlet thông báo trong tài khoản khách hàng";
    }
}
