package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import model.KhieuNai;
import modeldao.KhieuNaiDAO;
import util.AdminGuard;

/**
 * Quản lý khiếu nại đơn hàng (/quanlykhieunai), vai trò QUANLY hoặc CSKH. Nằm trong luồng Quản lý sản phẩm:
 * vào từ tab "Khiếu nại đơn hàng" (cạnh "Áo đấu" và "Phụ kiện").
 *
 * GET : danh sách + thẻ thống kê + lọc (q, loai, tt = cho | dang | xong | tuchoi, tu, den);
 *       action=chitiet&id=... trả JSON (khiếu nại + thông tin đơn + các dòng sản phẩm của đơn) cho cửa sổ xử lý.
 * POST: action=capnhat (id, trangthai, huongxuly, phanhoi).
 * Khách gửi khiếu nại ở /khieunaiservlet.
 */
@WebServlet(name = "QuanLyKhieuNaiServlet", urlPatterns = {"/quanlykhieunai"})
public class QuanLyKhieuNaiServlet extends HttpServlet {

    private static final int PHAN_HOI_TOI_THIEU = 5;
    private static final int PHAN_HOI_TOI_DA = 1000;

    private final KhieuNaiDAO dao = new KhieuNaiDAO();

    private static String lam(String s) {
        return s == null ? "" : s.trim();
    }

    private static String ngayLoc(String s) {
        String v = lam(s);
        if (v.isEmpty()) {
            return "";
        }
        try {
            return LocalDate.parse(v).toString();
        } catch (DateTimeParseException e) {
            return "";
        }
    }

    // ------------------------------------------------------------ GET

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminQuanLyHoacCskh(request, response)) {
            return;
        }
        if ("chitiet".equals(lam(request.getParameter("action")))) {
            traChiTiet(request, response);
            return;
        }

        String tu = ngayLoc(request.getParameter("tu"));
        String den = ngayLoc(request.getParameter("den"));
        String loai = lam(request.getParameter("loai"));
        String tt = lam(request.getParameter("tt"));
        String q = lam(request.getParameter("q"));

        request.setAttribute("dsKhieuNai", dao.layDanhSach(tu, den, loai, tt, q));
        request.setAttribute("thongke", dao.thongKe());
        request.setAttribute("dsLoai", Arrays.asList(KhieuNaiDAO.LOAI));
        request.setAttribute("dsHuong", Arrays.asList(KhieuNaiDAO.HUONG_XU_LY));
        request.setAttribute("ftu", tu);
        request.setAttribute("fden", den);
        request.setAttribute("floai", loai);
        request.setAttribute("ftt", tt);
        request.setAttribute("fq", q);
        request.getRequestDispatcher("/view/quanlykhieunai.jsp").forward(request, response);
    }

    private void traChiTiet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id;
        try {
            id = Integer.parseInt(lam(request.getParameter("id")));
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        KhieuNai k = dao.layTheoMa(id);
        if (k == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Map<String, String> don = dao.layThongTinDon(k.getMadonhang());
        List<Map<String, Object>> dong = dao.layDongDon(k.getMadonhang());

        StringBuilder sb = new StringBuilder("{\"kn\":{");
        sb.append("\"id\":").append(k.getMakhieunai())
                .append(",\"ma\":").append(json(k.getMaHienThi()))
                .append(",\"madon\":").append(k.getMadonhang())
                .append(",\"khach\":").append(json(k.getMakhachhang()))
                .append(",\"loai\":").append(json(k.getLoai()))
                .append(",\"sp\":").append(json(k.getMasanpham()))
                .append(",\"tensp\":").append(json(k.getTensanpham()))
                .append(",\"noidung\":").append(json(k.getNoidung()))
                .append(",\"anh\":").append(json(k.getHinhanh()))
                .append(",\"tt\":").append(json(k.getTrangthai()))
                .append(",\"huong\":").append(json(k.getHuongxuly()))
                .append(",\"phanhoi\":").append(json(k.getPhanhoi()))
                .append(",\"ngaytao\":").append(json(k.getNgaytao()))
                .append(",\"ngayxuly\":").append(json(k.getNgayxuly()))
                .append(",\"nguoixuly\":").append(json(k.getNguoixuly()))
                .append(",\"dangmo\":").append(k.isDangMo())
                .append("},\"don\":{");
        boolean dau = true;
        for (Map.Entry<String, String> e : don.entrySet()) {
            if (!dau) {
                sb.append(',');
            }
            dau = false;
            sb.append(json(e.getKey())).append(':').append(json(e.getValue()));
        }
        sb.append("},\"dong\":[");
        dau = true;
        for (Map<String, Object> d : dong) {
            if (!dau) {
                sb.append(',');
            }
            dau = false;
            sb.append("{\"ma\":").append(json(String.valueOf(d.get("ma"))))
                    .append(",\"ten\":").append(json(String.valueOf(d.get("ten"))))
                    .append(",\"size\":").append(json(String.valueOf(d.get("size"))))
                    .append(",\"sl\":").append(d.get("sl"))
                    .append(",\"gia\":").append(d.get("gia"))
                    .append(",\"tinhtrang\":").append(d.get("tinhtrang"))
                    .append(",\"coin\":").append(d.get("coin"))
                    .append(",\"tenin\":").append(json(String.valueOf(d.get("tenin"))))
                    .append(",\"soin\":").append(json(String.valueOf(d.get("soin"))))
                    .append(",\"kieu\":").append(json(String.valueOf(d.get("kieu"))))
                    .append(",\"mau\":").append(json(String.valueOf(d.get("mau"))))
                    .append(",\"font\":").append(json(String.valueOf(d.get("font"))))
                    .append(",\"tiendo\":").append(d.get("tiendo"))
                    .append('}');
        }
        sb.append("]}");
        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(sb.toString());
    }

    private static String json(String s) {
        if (s == null) {
            return "\"\"";
        }
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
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
                    if (ch < 0x20) {
                        sb.append(String.format("\\u%04x", (int) ch));
                    } else {
                        sb.append(ch);
                    }
            }
        }
        return sb.append('"').toString();
    }

    // ------------------------------------------------------------ POST

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminQuanLyHoacCskh(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        try {
            if (!"capnhat".equals(lam(request.getParameter("action")))) {
                throw new IllegalArgumentException("Thao tác không hợp lệ!");
            }
            int id;
            try {
                id = Integer.parseInt(lam(request.getParameter("id")));
            } catch (NumberFormatException e) {
                throw new IllegalArgumentException("Mã khiếu nại không hợp lệ!");
            }

            String tt = lam(request.getParameter("trangthai"));
            if (!KhieuNaiDAO.DANG.equals(tt) && !KhieuNaiDAO.XONG.equals(tt) && !KhieuNaiDAO.TU_CHOI.equals(tt)) {
                throw new IllegalArgumentException("Vui lòng chọn trạng thái xử lý!");
            }

            String phanHoi = lam(request.getParameter("phanhoi"));
            if (phanHoi.length() > PHAN_HOI_TOI_DA) {
                throw new IllegalArgumentException("Phản hồi tối đa " + PHAN_HOI_TOI_DA + " ký tự!");
            }
            String huong = lam(request.getParameter("huongxuly"));
            if (KhieuNaiDAO.XONG.equals(tt)) {
                if (!Arrays.asList(KhieuNaiDAO.HUONG_XU_LY).contains(huong)) {
                    throw new IllegalArgumentException("Vui lòng chọn hướng xử lý khi đánh dấu \"Đã giải quyết\"!");
                }
            } else {
                huong = "";
            }
            if (!KhieuNaiDAO.DANG.equals(tt) && phanHoi.length() < PHAN_HOI_TOI_THIEU) {
                throw new IllegalArgumentException("Vui lòng nhập phản hồi cho khách (ít nhất " + PHAN_HOI_TOI_THIEU
                        + " ký tự) khi kết thúc khiếu nại!");
            }

            String nguoi = (String) session.getAttribute("email");
            String loi = dao.capNhat(id, tt, huong, phanHoi, nguoi);
            if (loi == null) {
                session.setAttribute("success", String.format("Đã cập nhật khiếu nại KN%05d: %s.", id, tt));
            } else {
                session.setAttribute("error", loi);
            }
        } catch (Exception e) {
            if (!(e instanceof IllegalArgumentException)) {
                e.printStackTrace();
            }
            session.setAttribute("error", (e instanceof IllegalArgumentException)
                    ? e.getMessage() : "Có lỗi xảy ra, chưa cập nhật được. Vui lòng thử lại.");
        }
        response.sendRedirect(request.getContextPath() + "/quanlykhieunai");
    }

    @Override
    public String getServletInfo() {
        return "Quản lý khiếu nại đơn hàng";
    }
}
