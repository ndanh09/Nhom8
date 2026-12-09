package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.LinkedHashMap;
import java.util.Map;
import model.GioHang;
import model.nguoidung;
import modeldao.GioHangDAO;
import modeldao.NhomAoClbDAO;
import modeldao.nguoidungdao;

/**
 * Đặt nhiều áo CLB cùng lúc: mỗi mẫu áo có thể chia nhiều size với số lượng khác nhau
 * (vd 12 áo = 3 size L + 4 size XL + 5 size XXL). Mỗi (áo + size) thành 1 dòng trong giỏ hàng,
 * khách vẫn đổi size / số lượng từng dòng ở giỏ hàng như bình thường.
 *
 * Tham số POST (lặp lại theo cặp): ma = mã sản phẩm đầy đủ (đã gồm size), sl = số lượng.
 * Giá, trạng thái, tồn kho luôn lấy lại từ DB - không tin dữ liệu trình duyệt gửi lên.
 */
@WebServlet(name = "DatNhieuClbServlet", urlPatterns = {"/datnhieuclbservlet"})
public class DatNhieuClbServlet extends HttpServlet {

    /** Tối đa số áo cho 1 lần đặt (chặn gửi số lượng quá lớn). */
    private static final int TOI_DA_MOI_LAN = 200;

    private final nguoidungdao dao = new nguoidungdao();
    private final GioHangDAO ghDAO = new GioHangDAO();

    private static String esc(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray()) {
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '"': sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': break;
                case '\t': sb.append(' '); break;
                default: sb.append(c);
            }
        }
        return sb.toString();
    }

    private static String loi(String msg) {
        return "{\"success\":false,\"message\":\"" + esc(msg) + "\"}";
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        try (PrintWriter out = response.getWriter()) {

            HttpSession session = request.getSession();
            String makhachhang = (String) session.getAttribute("email");

            if (makhachhang == null || makhachhang.trim().isEmpty()) {
                out.print(loi("Bạn cần đăng nhập trước khi thêm vào giỏ hàng!"));
                return;
            }

            String[] dsMa = request.getParameterValues("ma");
            String[] dsSl = request.getParameterValues("sl");

            if (dsMa == null || dsSl == null || dsMa.length != dsSl.length || dsMa.length == 0) {
                out.print(loi("Bạn chưa chọn áo nào!"));
                return;
            }

            // Gộp cùng 1 mã (nếu trình duyệt gửi trùng) và kiểm tra số lượng.
            Map<String, Integer> yeuCau = new LinkedHashMap<>();
            int tong = 0;
            for (int i = 0; i < dsMa.length; i++) {
                String ma = dsMa[i] == null ? "" : dsMa[i].trim();
                int sl;
                try {
                    sl = Integer.parseInt(dsSl[i].trim());
                } catch (Exception e) {
                    sl = 0;
                }
                if (ma.isEmpty() || sl <= 0) {
                    continue;
                }
                tong += sl;
                if (tong > TOI_DA_MOI_LAN) {
                    out.print(loi("Mỗi lần chỉ đặt tối đa " + TOI_DA_MOI_LAN + " áo. Hãy chia thành nhiều lần đặt."));
                    return;
                }
                yeuCau.merge(ma, sl, Integer::sum);
            }

            if (yeuCau.isEmpty()) {
                out.print(loi("Hãy nhập số lượng ít nhất cho 1 size!"));
                return;
            }

            // BƯỚC 1: kiểm tra TOÀN BỘ trước, có 1 dòng lỗi thì không thêm dòng nào (tránh giỏ hàng bị thêm dở).
            Map<String, nguoidung> sanPham = new LinkedHashMap<>();
            for (Map.Entry<String, Integer> e : yeuCau.entrySet()) {

                nguoidung sp = dao.layTheoMa(e.getKey());
                int sl = e.getValue();

                if (sp == null) {
                    out.print(loi("Có sản phẩm không tồn tại, vui lòng tải lại trang và chọn lại."));
                    return;
                }

                String ten = sp.getTensanpham() + " (size " + sp.getKichco() + ")";

                if (!NhomAoClbDAO.laDanhMucClb(sp.getDanhmuc())) {
                    out.print(loi(ten + " không thuộc nhóm áo CLB."));
                    return;
                }
                if ("0".equals(sp.getTrangthai())) {
                    out.print(loi(ten + " đã ngừng bán!"));
                    return;
                }

                int tonKho = sp.getSoluongsanpham();
                if ("2".equals(sp.getTrangthai()) || tonKho <= 0) {
                    out.print(loi(ten + " đã hết hàng!"));
                    return;
                }

                int dangCo = ghDAO.getSoLuongTrongGio(makhachhang, sp.getMasanpham(), sp.getKichco());
                if (dangCo + sl > tonKho) {
                    out.print(loi("Không đủ hàng cho " + ten + ": bạn đặt " + sl
                            + (dangCo > 0 ? " (đã có " + dangCo + " trong giỏ)" : "")
                            + ", kho chỉ còn " + tonKho + "."));
                    return;
                }

                if (sp.isFlash() && sp.getConlaiflash() >= 0 && sl > sp.getConlaiflash()) {
                    out.print(loi("Flash Sale của " + ten + " chỉ còn " + sp.getConlaiflash() + " suất!"));
                    return;
                }

                sanPham.put(e.getKey(), sp);
            }

            // BƯỚC 2: thêm vào giỏ (mỗi áo + size 1 dòng, cùng dòng thì cộng dồn số lượng).
            int daThem = 0;
            int soDong = 0;
            for (Map.Entry<String, Integer> e : yeuCau.entrySet()) {

                nguoidung sp = sanPham.get(e.getKey());

                GioHang item = new GioHang(makhachhang, sp.getMasanpham(), e.getValue(),
                        sp.getKichco(), sp.getGiasanpham());

                if (!ghDAO.activeThemGioHang(item)) {
                    out.print(loi("Đã thêm " + daThem + " áo nhưng lỗi ở " + sp.getTensanpham()
                            + " (size " + sp.getKichco() + "). Hãy kiểm tra lại giỏ hàng."));
                    return;
                }
                daThem += e.getValue();
                soDong++;
            }

            out.print("{\"success\":true,\"added\":" + daThem + ",\"lines\":" + soDong
                    + ",\"cartCount\":" + ghDAO.countCart(makhachhang) + "}");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/thietkeaoservlet#datNhieu");
    }
}
