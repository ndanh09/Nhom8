package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.IsoFields;
import model.BaoCaoTyLeDonHang;
import modeldao.BaoCaoDonHangDAO;
import util.AdminGuard;
import util.JsonLiteral;
import util.KhoangThoiGianBaoCao;

/**
 * BÁO CÁO TỶ LỆ ĐƠN HÀNG (/baocaotyledonhang) - Hoàng Thanh Sơn.
 *
 * Nằm trong luồng "Quản lý sản phẩm" (vai trò QUANLY, cùng nhóm Quản lý đơn hàng / Cập nhật trạng thái / Kho hàng).
 * CHỈ ĐỌC:
 *   GET (không tham số)               : trang dashboard (JSP).
 *   GET ?ajax=data&loai=ngay|tuan|thang|quy|nam&...  : JSON số liệu thống kê.
 * Không có POST / PUT / DELETE (trả 405). DAO phía sau chỉ chạy SELECT, rollback mọi transaction.
 * Lỗi kỹ thuật (SQL, kết nối) chỉ ghi log phía server, giao diện chỉ nhận thông báo chung.
 */
@WebServlet(name = "BaoCaoTyLeDonHangServlet", urlPatterns = {"/baocaotyledonhang"})
public class BaoCaoTyLeDonHangServlet extends HttpServlet {

    private static final DateTimeFormatter DMY = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter DMY_HMS = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
    private static final DateTimeFormatter ISO_DT = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss");

    private final BaoCaoDonHangDAO dao = new BaoCaoDonHangDAO();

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

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String ajax = request.getParameter("ajax");

        if (ajax == null) {
            // Trang dashboard: chưa đăng nhập -> trang đăng nhập; vai trò khác -> trang chủ của vai trò đó.
            if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
                return;
            }
            LocalDate homNay = KhoangThoiGianBaoCao.homNay();
            int[] namDb = dao.khoangNam();
            int namHienTai = homNay.getYear();
            int namTuan = homNay.get(IsoFields.WEEK_BASED_YEAR);
            int namMin = Math.min(namHienTai, namDb == null ? namHienTai : namDb[0]);
            int namMax = Math.max(Math.max(namHienTai, namTuan), namDb == null ? namHienTai : namDb[1]);
            request.setAttribute("homNay", homNay.toString());
            request.setAttribute("namHienTai", namHienTai);
            request.setAttribute("thangHienTai", homNay.getMonthValue());
            request.setAttribute("quyHienTai", (homNay.getMonthValue() - 1) / 3 + 1);
            request.setAttribute("tuanHienTai", homNay.get(IsoFields.WEEK_OF_WEEK_BASED_YEAR));
            request.setAttribute("namTuanHienTai", namTuan);
            request.setAttribute("namMin", namMin);
            request.setAttribute("namMax", namMax);
            response.setHeader("Cache-Control", "no-store");
            request.getRequestDispatcher("/view/baocaotyledonhang.jsp").forward(request, response);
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

        KhoangThoiGianBaoCao kt;
        try {
            kt = KhoangThoiGianBaoCao.tao(request.getParameter("loai"), request.getParameter("ngay"),
                    request.getParameter("nam"), request.getParameter("thang"), request.getParameter("quy"),
                    request.getParameter("tuan"));
        } catch (IllegalArgumentException e) {
            guiJson(response, HttpServletResponse.SC_BAD_REQUEST, loiJson(e.getMessage()));
            return;
        }

        BaoCaoTyLeDonHang bc;
        try {
            bc = dao.thongKe(kt);
        } catch (Exception e) {
            e.printStackTrace();   // chi tiết lỗi chỉ ở log máy chủ
            guiJson(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    loiJson("Không thể tải báo cáo lúc này. Vui lòng thử lại sau."));
            return;
        }
        guiJson(response, HttpServletResponse.SC_OK, taoJson(kt, bc));
    }

    private static String taoJson(KhoangThoiGianBaoCao kt, BaoCaoTyLeDonHang bc) {
        StringBuilder sb = new StringBuilder(2048);
        sb.append("{\"ok\":true,\"loai\":").append(JsonLiteral.quote(kt.loai))
                .append(",\"moTa\":").append(JsonLiteral.quote(kt.moTa))
                .append(",\"tuNgay\":").append(JsonLiteral.quote(kt.ngayDau.format(DMY)))
                .append(",\"denNgay\":").append(JsonLiteral.quote(kt.ngayCuoi.format(DMY)))
                .append(",\"khoang\":{\"tu\":").append(JsonLiteral.quote(kt.tu.format(ISO_DT)))
                .append(",\"den\":").append(JsonLiteral.quote(kt.den.format(ISO_DT))).append("}")
                .append(",\"tong\":").append(bc.getTong())
                .append(",\"nhom\":{");
        for (int i = 0; i < BaoCaoTyLeDonHang.NHOM.length; i++) {
            String n = BaoCaoTyLeDonHang.NHOM[i];
            if (i > 0) {
                sb.append(',');
            }
            sb.append(JsonLiteral.quote(n)).append(":{\"so\":").append(bc.getSo(n))
                    .append(",\"tyle\":").append(bc.getTyLe(n)).append('}');
        }
        sb.append("},\"truc\":{\"kieu\":").append(JsonLiteral.quote(kt.truc)).append(",\"nhan\":[");
        for (int i = 0; i < kt.nhan.length; i++) {
            if (i > 0) {
                sb.append(',');
            }
            sb.append(JsonLiteral.quote(kt.nhan[i]));
        }
        sb.append("],\"soLieu\":{");
        for (int i = 0; i < BaoCaoTyLeDonHang.NHOM.length; i++) {
            String n = BaoCaoTyLeDonHang.NHOM[i];
            if (i > 0) {
                sb.append(',');
            }
            sb.append(JsonLiteral.quote(n)).append(":[");
            int[] a = bc.getTheoCot(n);
            for (int j = 0; j < a.length; j++) {
                if (j > 0) {
                    sb.append(',');
                }
                sb.append(a[j]);
            }
            sb.append(']');
        }
        sb.append("}},\"ghiChu\":{\"dongKhongCoDon\":").append(bc.getDongKhongCoDon()).append("}")
                .append(",\"taiLuc\":").append(JsonLiteral.quote(LocalDateTime.now(KhoangThoiGianBaoCao.VN).format(DMY_HMS)))
                .append('}');
        return sb.toString();
    }

    // Báo cáo chỉ để XEM: mọi phương thức ghi bị từ chối ở backend.
    private static void tuChoiGhi(HttpServletResponse response) throws IOException {
        response.setHeader("Allow", "GET");
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Báo cáo chỉ cho phép xem.");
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
