package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import model.SoSanhSanPham;
import model.nguoidung;
import modeldao.GioHangDAO;
import modeldao.SoSanhDAO;
import modeldao.nguoidungdao;

/**
 * SO SÁNH SẢN PHẨM (tối đa 2 sản phẩm) - dành cho cả khách đăng nhập và khách vãng lai.
 *
 *  GET  /sosanh                              : trang so sánh
 *  POST /sosanh  action=them    ma=...       : thêm sản phẩm
 *  POST /sosanh  action=xoa     ma=...       : xóa 1 sản phẩm khỏi danh sách
 *  POST /sosanh  action=thaythe cu=.. moi=.. : thay sản phẩm cu bằng sản phẩm moi
 *
 * Danh sách chỉ lưu trong SESSION (không ghi DB) nên khách vãng lai vẫn giữ được khi chuyển trang.
 * Thêm ajax=1 để nhận kết quả dạng JSON (dùng cho nút "So sánh" ở trang Sản phẩm / Chi tiết).
 * Mọi kiểm tra (trùng, quá 2, ngừng bán, không tồn tại) đều làm ở server.
 */
@WebServlet(name = "SoSanhServlet", urlPatterns = {"/sosanh"})
public class SoSanhServlet extends HttpServlet {

    public static final int TOI_DA = 2;
    public static final String SESSION_DS = "dsSoSanh";
    private static final String FLASH_OK = "ssThongBao";
    private static final String FLASH_LOI = "ssLoi";

    private final SoSanhDAO dao = new SoSanhDAO();
    private final nguoidungdao spDao = new nguoidungdao();
    private final GioHangDAO ghDAO = new GioHangDAO();

    /** Kết quả 1 thao tác. */
    private static class KetQua {

        final boolean ok;
        final String msg;

        KetQua(boolean ok, String msg) {
            this.ok = ok;
            this.msg = msg;
        }
    }

    // =====================================================================
    // Danh sách trong session
    // =====================================================================
    @SuppressWarnings("unchecked")
    private static List<String> layDs(HttpSession session) {
        synchronized (session) {
            Object o = session.getAttribute(SESSION_DS);
            if (o instanceof List) {
                return (List<String>) o;
            }
            List<String> ds = new ArrayList<>();
            session.setAttribute(SESSION_DS, ds);
            return ds;
        }
    }

    /**
     * Loại khỏi danh sách những sản phẩm đã bị xóa khỏi DB.
     * @return thông báo (rỗng nếu không có gì bị loại)
     */
    private static String donSanPhamDaXoa(List<String> ds, LinkedHashMap<String, SoSanhSanPham> tatCa) {
        List<String> daXoa = new ArrayList<>();
        for (String ma : new ArrayList<>(ds)) {
            if (!tatCa.containsKey(ma)) {
                ds.remove(ma);
                daXoa.add(ma);
            }
        }
        if (daXoa.isEmpty()) {
            return "";
        }
        return "Sản phẩm " + String.join(", ", daXoa)
                + " không còn tồn tại trong cửa hàng nên đã được loại khỏi danh sách so sánh.";
    }

    // =====================================================================
    // Các thao tác
    // =====================================================================
    private KetQua them(List<String> ds, LinkedHashMap<String, SoSanhSanPham> tatCa, String ma) {
        String key = SoSanhDAO.chuanHoaMa(tatCa, ma);
        if (key == null) {
            return new KetQua(false, "Sản phẩm không tồn tại hoặc đã bị xóa.");
        }
        SoSanhSanPham sp = tatCa.get(key);
        if (sp.isNgungBan()) {
            return new KetQua(false, "Sản phẩm \"" + sp.getTen() + "\" đã ngừng kinh doanh nên không thể thêm vào so sánh.");
        }
        if (ds.contains(key)) {
            return new KetQua(false, "Sản phẩm \"" + sp.getTen() + "\" đã có trong danh sách so sánh.");
        }
        if (ds.size() >= TOI_DA) {
            return new KetQua(false, "Chỉ so sánh được tối đa " + TOI_DA
                    + " sản phẩm. Hãy xóa hoặc thay thế một sản phẩm trong danh sách so sánh.");
        }
        ds.add(key);
        return new KetQua(true, "Đã thêm \"" + sp.getTen() + "\" vào danh sách so sánh.");
    }

    private KetQua xoa(List<String> ds, LinkedHashMap<String, SoSanhSanPham> tatCa, String ma) {
        String key = ds.contains(ma == null ? "" : ma.trim()) ? ma.trim() : SoSanhDAO.chuanHoaMa(tatCa, ma);
        if (key == null || !ds.remove(key)) {
            return new KetQua(false, "Sản phẩm này không có trong danh sách so sánh.");
        }
        SoSanhSanPham sp = tatCa.get(key);
        return new KetQua(true, "Đã xóa \"" + (sp == null ? key : sp.getTen()) + "\" khỏi danh sách so sánh.");
    }

    private KetQua thayThe(List<String> ds, LinkedHashMap<String, SoSanhSanPham> tatCa, String cu, String moi) {
        String keyCu = ds.contains(cu == null ? "" : cu.trim()) ? cu.trim() : SoSanhDAO.chuanHoaMa(tatCa, cu);
        if (keyCu == null || !ds.contains(keyCu)) {
            return new KetQua(false, "Sản phẩm cần thay thế không có trong danh sách so sánh.");
        }
        String keyMoi = SoSanhDAO.chuanHoaMa(tatCa, moi);
        if (keyMoi == null) {
            return new KetQua(false, "Sản phẩm thay thế không tồn tại hoặc đã bị xóa.");
        }
        SoSanhSanPham spMoi = tatCa.get(keyMoi);
        if (keyMoi.equals(keyCu)) {
            return new KetQua(false, "Bạn đang so sánh sản phẩm này rồi, hãy chọn sản phẩm khác.");
        }
        if (spMoi.isNgungBan()) {
            return new KetQua(false, "Sản phẩm \"" + spMoi.getTen() + "\" đã ngừng kinh doanh nên không thể thêm vào so sánh.");
        }
        if (ds.contains(keyMoi)) {
            return new KetQua(false, "Sản phẩm \"" + spMoi.getTen() + "\" đã có trong danh sách so sánh.");
        }
        ds.set(ds.indexOf(keyCu), keyMoi);
        return new KetQua(true, "Đã thay thế bằng \"" + spMoi.getTen() + "\".");
    }

    // =====================================================================
    // GET: hiển thị trang so sánh
    // =====================================================================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        LinkedHashMap<String, SoSanhSanPham> tatCa = dao.layTatCa();
        List<String> ds = layDs(session);

        String loiDon;
        List<SoSanhSanPham> hienThi = new ArrayList<>();
        synchronized (session) {
            loiDon = donSanPhamDaXoa(ds, tatCa);     // sản phẩm đã bị xóa khỏi DB -> loại + thông báo
            for (String ma : ds) {
                hienThi.add(tatCa.get(ma));
            }
        }

        // Flash message từ thao tác trước
        String ok = (String) session.getAttribute(FLASH_OK);
        String loi = (String) session.getAttribute(FLASH_LOI);
        session.removeAttribute(FLASH_OK);
        session.removeAttribute(FLASH_LOI);
        if (!loiDon.isEmpty()) {
            loi = (loi == null || loi.isEmpty()) ? loiDon : loi + " " + loiDon;
        }
        request.setAttribute("ssOk", ok);
        request.setAttribute("ssLoi", loi);

        // Làm nổi bật điểm khác biệt (chỉ khi đang có đủ 2 sản phẩm)
        if (hienThi.size() == 2) {
            SoSanhSanPham a = hienThi.get(0);
            SoSanhSanPham b = hienThi.get(1);
            if (a.getGia() != b.getGia()) {
                request.setAttribute("ssGiaRe", a.getGia() < b.getGia() ? a.getMa() : b.getMa());
            }
            if (a.getTongTon() != b.getTongTon()) {
                request.setAttribute("ssTonNhieu", a.getTongTon() > b.getTongTon() ? a.getMa() : b.getMa());
            }
        }

        // Sản phẩm có thể chọn để thêm / thay thế: chưa nằm trong danh sách và còn kinh doanh
        List<SoSanhSanPham> chon = new ArrayList<>();
        for (SoSanhSanPham sp : tatCa.values()) {
            if (!sp.isNgungBan() && !ds.contains(sp.getMa())) {
                chon.add(sp);
            }
        }
        chon.sort(Comparator.comparing(sp -> sp.getTen() == null ? "" : sp.getTen(), String.CASE_INSENSITIVE_ORDER));

        request.setAttribute("ssDs", hienThi);
        request.setAttribute("ssChon", chon);
        napHeader(request, session);
        request.getRequestDispatcher("/view/sosanh.jsp").forward(request, response);
    }

    // =====================================================================
    // POST: thêm / xóa / thay thế
    // =====================================================================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = trim(request.getParameter("action"));
        boolean ajax = "1".equals(trim(request.getParameter("ajax")));

        LinkedHashMap<String, SoSanhSanPham> tatCa = dao.layTatCa();
        List<String> ds = layDs(session);
        KetQua kq;
        String loiDon;
        synchronized (session) {
            loiDon = donSanPhamDaXoa(ds, tatCa);
            switch (action) {
                case "them":
                    kq = them(ds, tatCa, request.getParameter("ma"));
                    break;
                case "xoa":
                    kq = xoa(ds, tatCa, request.getParameter("ma"));
                    break;
                case "thaythe":
                    kq = thayThe(ds, tatCa, request.getParameter("cu"), request.getParameter("moi"));
                    break;
                default:
                    kq = new KetQua(false, "Yêu cầu không hợp lệ.");
            }
        }
        String msg = loiDon.isEmpty() ? kq.msg : kq.msg + " " + loiDon;

        if (ajax) {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.print("{\"success\":" + kq.ok + ",\"message\":\"" + jsonEscape(msg)
                        + "\",\"count\":" + ds.size() + "}");
            }
            return;
        }
        session.setAttribute(kq.ok ? FLASH_OK : FLASH_LOI, msg);
        response.sendRedirect(request.getContextPath() + "/sosanh");
    }

    // =====================================================================
    // Hỗ trợ
    // =====================================================================
    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String jsonEscape(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray()) {
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '"': sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    /** Dữ liệu dùng chung cho header: ô tìm kiếm gợi ý + badge giỏ hàng (giống các trang khác). */
    private void napHeader(HttpServletRequest request, HttpSession session) {
        LinkedHashMap<String, nguoidung> theoTen = new LinkedHashMap<>();
        for (nguoidung sp : spDao.sp()) {
            if (!theoTen.containsKey(sp.getTensanpham())) {
                theoTen.put(sp.getTensanpham(), sp);
            }
        }
        request.setAttribute("listsp", new ArrayList<>(theoTen.values()));
        String email = (String) session.getAttribute("email");
        request.setAttribute("cartCount",
                (email == null || email.trim().isEmpty()) ? 0 : ghDAO.countCart(email));
    }

    @Override
    public String getServletInfo() {
        return "Servlet so sánh sản phẩm (tối đa 2, lưu trong session)";
    }
}
