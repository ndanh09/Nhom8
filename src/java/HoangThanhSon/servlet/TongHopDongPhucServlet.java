package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import model.BienTheSize;
import model.TongHopDongPhuc;
import modeldao.TongHopDongPhucDAO;
import util.AdminGuard;
import util.JsonLiteral;
import util.TongHopDongPhucTinhToan;

/**
 * TỔNG HỢP ĐỒNG PHỤC THEO SIZE (/tonghopdongphuc) - Hoàng Thanh Sơn.
 *
 * Nằm trong luồng "Quản lý sản phẩm" (vai trò QUANLY, tab "Tổng hợp đồng phục" cạnh Áo đấu / Phụ kiện / Flash Sale / Nhập hàng).
 * CHỈ ĐỌC:
 *   GET (không tham số)                                  : trang giao diện (JSP).
 *   GET ?ajax=data&q=&danhmuc=&size=&tinhtrang=          : JSON bảng ma trận size + thẻ thống kê (đã lọc).
 * Không có POST / PUT / DELETE (trả 405); DAO chỉ chạy SELECT. Lỗi kỹ thuật chỉ ghi log server, giao diện nhận thông báo chung.
 */
@WebServlet(name = "TongHopDongPhucServlet", urlPatterns = {"/tonghopdongphuc"})
public class TongHopDongPhucServlet extends HttpServlet {

    private static final DateTimeFormatter DMY_HMS = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
    private static final ZoneId VN = ZoneId.of("Asia/Ho_Chi_Minh");

    private final TongHopDongPhucDAO dao = new TongHopDongPhucDAO();

    private static void guiJson(HttpServletResponse response, int status, String body) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.getWriter().write(body);
    }

    private static String loiJson(String thongDiep) {
        return "{\"ok\":false,\"loi\":" + JsonLiteral.quote(thongDiep) + "}";
    }

    private static String thamSo(HttpServletRequest request, String ten, int toiDa) {
        String v = request.getParameter(ten);
        if (v == null) {
            return "";
        }
        v = v.trim();
        return v.length() > toiDa ? v.substring(0, toiDa) : v;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String ajax = request.getParameter("ajax");

        if (ajax == null) {
            // Trang giao diện: chưa đăng nhập -> trang đăng nhập; vai trò khác -> trang chủ của vai trò đó.
            if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
                return;
            }
            response.setHeader("Cache-Control", "no-store");
            request.getRequestDispatcher("/view/tonghopdongphuc.jsp").forward(request, response);
            return;
        }

        // API JSON: cùng điều kiện ADMIN hoặc QUANLY nhưng trả 401 JSON thay vì chuyển hướng HTML.
        if (!AdminGuard.laAdminHoacQuanLy(request)) {
            guiJson(response, HttpServletResponse.SC_UNAUTHORIZED, loiJson("Chưa đăng nhập hoặc không đủ quyền."));
            return;
        }
        if (!"data".equals(ajax)) {
            guiJson(response, HttpServletResponse.SC_BAD_REQUEST, loiJson("Yêu cầu không hợp lệ."));
            return;
        }

        String q = thamSo(request, "q", 100);
        String danhmuc = thamSo(request, "danhmuc", 100);
        String size = thamSo(request, "size", 30);
        String tinhtrang = thamSo(request, "tinhtrang", 10);
        if (!tinhtrang.isEmpty() && !TongHopDongPhucTinhToan.TT_CON.equals(tinhtrang)
                && !TongHopDongPhucTinhToan.TT_HET.equals(tinhtrang)) {
            guiJson(response, HttpServletResponse.SC_BAD_REQUEST, loiJson("Tình trạng không hợp lệ."));
            return;
        }

        TongHopDongPhuc kq;
        try {
            List<BienTheSize> rows = dao.layBienThe();
            kq = TongHopDongPhucTinhToan.tinh(rows, dao.layTonKho(), q, danhmuc, size, tinhtrang);
        } catch (Exception e) {
            e.printStackTrace();   // chi tiết lỗi chỉ ở log máy chủ
            guiJson(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    loiJson("Không thể tải bảng tổng hợp lúc này. Vui lòng thử lại sau."));
            return;
        }
        guiJson(response, HttpServletResponse.SC_OK, taoJson(kq, q, danhmuc, size, tinhtrang));
    }

    private static void mangChuoi(StringBuilder sb, List<String> ds) {
        sb.append('[');
        for (int i = 0; i < ds.size(); i++) {
            if (i > 0) {
                sb.append(',');
            }
            sb.append(JsonLiteral.quote(ds.get(i)));
        }
        sb.append(']');
    }

    private static String taoJson(TongHopDongPhuc kq, String q, String danhmuc, String size, String tinhtrang) {
        StringBuilder sb = new StringBuilder(4096 + kq.dong.size() * 200);
        sb.append("{\"ok\":true,\"sizes\":");
        mangChuoi(sb, kq.sizes);
        sb.append(",\"danhMuc\":");
        mangChuoi(sb, kq.danhMuc);
        sb.append(",\"loc\":{\"q\":").append(JsonLiteral.quote(q))
                .append(",\"danhmuc\":").append(JsonLiteral.quote(danhmuc))
                .append(",\"size\":").append(JsonLiteral.quote(size))
                .append(",\"tinhtrang\":").append(JsonLiteral.quote(tinhtrang)).append('}');

        sb.append(",\"the\":{\"soMau\":").append(kq.soMau)
                .append(",\"tongTon\":").append(kq.tongTon)
                .append(",\"bienTheCon\":").append(kq.bienTheCon)
                .append(",\"bienTheHet\":").append(kq.bienTheHet)
                .append(",\"loaiSizeCon\":").append(kq.loaiSizeCon)
                .append(",\"loaiSizeHet\":").append(kq.loaiSizeHet)
                .append(",\"sizeNhieuNhat\":");
        mangChuoi(sb, kq.sizeNhieuNhat);
        sb.append(",\"soLuongNhieuNhat\":").append(kq.soLuongNhieuNhat).append('}');

        sb.append(",\"dong\":[");
        for (int i = 0; i < kq.dong.size(); i++) {
            TongHopDongPhuc.Dong d = kq.dong.get(i);
            if (i > 0) {
                sb.append(',');
            }
            sb.append("{\"ma\":").append(JsonLiteral.quote(d.ma))
                    .append(",\"ten\":").append(JsonLiteral.quote(d.ten))
                    .append(",\"hinh\":").append(JsonLiteral.quote(d.hinh))
                    .append(",\"danhmuc\":").append(JsonLiteral.quote(d.danhmuc))
                    .append(",\"tong\":").append(d.tong).append(",\"sl\":[");
            for (int j = 0; j < d.sl.length; j++) {
                if (j > 0) {
                    sb.append(',');
                }
                sb.append(d.sl[j] == null ? "null" : d.sl[j].toString());
            }
            sb.append("]}");
        }
        sb.append("],\"tongCot\":[");
        for (int j = 0; j < kq.tongCot.length; j++) {
            if (j > 0) {
                sb.append(',');
            }
            sb.append(kq.tongCot[j]);
        }
        sb.append("],\"tongCong\":").append(kq.tongCong)
                .append(",\"ghiChu\":{\"tongSoDong\":").append(kq.tongSoDong)
                .append(",\"thieuSoLuong\":").append(kq.soDongThieuSoLuong)
                .append(",\"soLuongAm\":").append(kq.soDongSoLuongAm)
                .append(",\"trungSize\":").append(kq.soCapTrungSize)
                .append(",\"khongGhiSize\":").append(kq.soDongKhongGhiSize)
                .append(",\"lechKho\":").append(kq.soDongLechKho)
                .append(",\"thieuKho\":").append(kq.soDongThieuKho).append('}')
                .append(",\"taiLuc\":").append(JsonLiteral.quote(LocalDateTime.now(VN).format(DMY_HMS)))
                .append('}');
        return sb.toString();
    }

    // Chỉ để XEM: mọi phương thức ghi bị từ chối ở backend (không chỉ ẩn nút trên giao diện).
    private static void tuChoiGhi(HttpServletResponse response) throws IOException {
        response.setHeader("Allow", "GET");
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Chức năng này chỉ cho phép xem.");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        tuChoiGhi(response);
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
        tuChoiGhi(response);
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws IOException {
        tuChoiGhi(response);
    }
}
