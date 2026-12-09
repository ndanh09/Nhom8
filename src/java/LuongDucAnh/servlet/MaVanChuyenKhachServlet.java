package servlet;

import NguyenXuanLoc.model.ShippingFeeCalculator;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.util.List;
import model.GioHang;
import model.MaGiamGiaVanChuyen;
import modeldao.MaVanChuyenDAO;

/**
 * KHÁCH HÀNG: XEM TRƯỚC MÃ GIẢM GIÁ VẬN CHUYỂN ở trang thanh toán (thongtinkhachhang.jsp).
 *
 *  GET /magiamgiavanchuyenservlet?ma=...&tinhthanh=...&phuongthuc=STANDARD|EXPRESS   -> JSON
 *      {"ok":true,"ma":"FREESHIP","ten":"...","mota":"...","phiGoc":30000,"giam":30000,"phiSau":0,"thongbao":"..."}
 *      {"ok":false,"thongbao":"lý do không áp dụng được"}
 *
 * CHỈ TÍNH, KHÔNG TRỪ LƯỢT và không lưu gì (an toàn khi khách thử nhiều mã / đổi tỉnh). Việc trừ lượt và ghi vào đơn
 * làm trong DonHangServlet, lúc đặt hàng, trong cùng transaction tạo đơn; ở đó server kiểm tra lại toàn bộ từ đầu
 * (không tin kết quả xem trước này).
 */
@WebServlet(name = "MaVanChuyenKhachServlet", urlPatterns = {"/magiamgiavanchuyenservlet"})
public class MaVanChuyenKhachServlet extends HttpServlet {

    private final MaVanChuyenDAO dao = new MaVanChuyenDAO();

    /**
     * Tiền hàng SAU mã giảm giá sản phẩm (trước điểm thưởng, trước phí vận chuyển) của các sản phẩm khách đã chọn
     * ở giỏ - cùng cách tính với DonHangServlet.xuLyDatHang (thanhTienSauPhieu). -1 nếu chưa chọn sản phẩm nào.
     */
    @SuppressWarnings("unchecked")
    static int tienHangSauPhieu(HttpSession session) {
        List<GioHang> chon = (List<GioHang>) session.getAttribute("listCart");
        if (chon == null || chon.isEmpty()) {
            return -1;
        }
        int tongGoc = 0;
        for (GioHang g : chon) {
            tongGoc += g.getGiaban() * g.getSoluong();
        }
        Integer thanhTien = (Integer) session.getAttribute("thanhTien");
        int t = thanhTien == null ? tongGoc : thanhTien;
        if (t > tongGoc) {
            t = tongGoc;
        }
        return Math.max(t, 0);
    }

    private static String esc(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(s.length() + 8);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"':
                    sb.append("\\\"");
                    break;
                case '\\':
                    sb.append("\\\\");
                    break;
                case '\n':
                    sb.append("\\n");
                    break;
                case '\r':
                    sb.append("\\r");
                    break;
                case '\t':
                    sb.append("\\t");
                    break;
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

    private static void loi(PrintWriter out, String thongBao) {
        out.print("{\"ok\":false,\"thongbao\":\"" + esc(thongBao) + "\"}");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession();
        String maKH = (String) session.getAttribute("email");
        if (maKH == null || maKH.trim().isEmpty()) {
            loi(out, "Vui lòng đăng nhập để dùng mã giảm giá vận chuyển.");
            return;
        }
        String ma = request.getParameter("ma") == null ? "" : request.getParameter("ma").trim();
        if (ma.isEmpty()) {
            loi(out, "Vui lòng nhập mã giảm giá vận chuyển.");
            return;
        }
        if (!dao.coBang()) {
            loi(out, "Mã giảm giá vận chuyển chưa sẵn sàng (cửa hàng chưa cập nhật cơ sở dữ liệu).");
            return;
        }
        int tienHang = tienHangSauPhieu(session);
        if (tienHang < 0) {
            loi(out, "Chưa có sản phẩm nào được chọn để thanh toán.");
            return;
        }

        String tinhThanh = request.getParameter("tinhthanh");
        String phuongThuc = request.getParameter("phuongthuc");
        int phiGoc;
        String quanGhn = request.getParameter("quan");
        if (quanGhn != null && !quanGhn.trim().isEmpty()) {
            // Phí gốc lấy từ GHN theo quận/phường khách đã chọn (cùng cách tính với DonHangServlet)
            try {
                int[] phiGhn = util.PhiShipGhn.tinh(util.GhnClient.docInt(quanGhn, 0),
                        request.getParameter("phuong"), (List<GioHang>) session.getAttribute("listCart"));
                phiGoc = util.PhiShipGhn.theoPhuongThuc(phiGhn, phuongThuc);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                loi(out, "Không tính được phí vận chuyển lúc này, vui lòng thử lại.");
                return;
            } catch (IllegalArgumentException | IOException e) {
                loi(out, "Vui lòng chọn địa chỉ và phương thức vận chuyển trước khi áp mã.");
                return;
            }
        } else {
            try {
                BigDecimal phi = ShippingFeeCalculator.calculate(tinhThanh, phuongThuc);
                phiGoc = phi.intValueExact();
            } catch (IllegalArgumentException | ArithmeticException e) {
                loi(out, "Vui lòng chọn tỉnh/thành và phương thức vận chuyển trước khi áp mã.");
                return;
            }
        }

        MaGiamGiaVanChuyen m = dao.layTheoMa(ma);
        if (m == null) {
            loi(out, "Mã giảm giá vận chuyển \"" + ma + "\" không tồn tại.");
            return;
        }
        String khongDuoc = m.kiemTraApDung(tienHang, phuongThuc, phiGoc);
        if (khongDuoc != null) {
            loi(out, khongDuoc);
            return;
        }
        int giam = m.tinhTienGiam(phiGoc);
        out.print("{\"ok\":true"
                + ",\"ma\":\"" + esc(m.getMa()) + "\""
                + ",\"ten\":\"" + esc(m.getTenphieu()) + "\""
                + ",\"mota\":\"" + esc(m.getMoTaUuDai()) + "\""
                + ",\"phiGoc\":" + phiGoc
                + ",\"giam\":" + giam
                + ",\"phiSau\":" + (phiGoc - giam)
                + ",\"thongbao\":\"" + esc("Đã áp dụng mã " + m.getMa() + ": " + m.getMoTaUuDai() + ".") + "\"}");
    }

    @Override
    public String getServletInfo() {
        return "Xem truoc ma giam gia van chuyen (khach hang)";
    }
}
