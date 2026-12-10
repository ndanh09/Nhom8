package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import model.BaoCaoFontInKetQua;
import modeldao.BaoCaoFontInDAO;
import util.AdminGuard;

/**
 * LUỒNG QUẢN TRỊ VIÊN (vai trò ADMIN): XEM BÁO CÁO MẪU ÁO, FONT CHỮ ĐƯỢC SỬ DỤNG NHIỀU NHẤT
 * (thuộc nhóm "In áo theo yêu cầu", đi cùng /quanlyinan).
 *
 *  - Bảng 1: font chữ nào được khách chọn in nhiều nhất
 *  - Bảng 2: kiểu in (mẫu in: tên + màu + font) nào được chọn nhiều nhất
 *  - Bảng 3: mẫu áo nào được đặt in nhiều nhất, kèm font hay dùng nhất cho mẫu áo đó
 *
 * Tham số: tuNgay, denNgay (theo ngày mua), sapxep = soluong (mặc định) | daban | doanhthu.
 * Chỉ ĐỌC dữ liệu (GET), không sửa gì trong DB. Số liệu lấy từ đơn hàng thật - xem BaoCaoFontInDAO.
 */
@WebServlet(name = "BaoCaoFontInServlet", urlPatterns = {"/baocaofontin"})
public class BaoCaoFontInServlet extends HttpServlet {

    private final BaoCaoFontInDAO dao = new BaoCaoFontInDAO();

    private static LocalDate docNgay(String s) {
        if (s == null || s.trim().isEmpty()) {
            return null;
        }
        try {
            return LocalDate.parse(s.trim());
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");

        LocalDate tu = docNgay(request.getParameter("tuNgay"));
        LocalDate den = docNgay(request.getParameter("denNgay"));
        if (tu != null && den != null && tu.isAfter(den)) {   // nhập ngược thì đổi chỗ
            LocalDate tmp = tu;
            tu = den;
            den = tmp;
        }
        String sapXep = BaoCaoFontInDAO.chuanHoaSapXep(request.getParameter("sapxep"));

        try {
            BaoCaoFontInKetQua kq = dao.layBaoCao(tu, den, sapXep);
            request.setAttribute("kq", kq);
        } catch (SQLException e) {
            e.printStackTrace();
            // Không hiện báo cáo rỗng khi lỗi, để admin không hiểu nhầm là "chưa có đơn in nào".
            request.setAttribute("loi", "Không đọc được dữ liệu báo cáo. Hãy kiểm tra đã chạy migration_inan.sql "
                    + "và kết nối SQL Server chưa. Chi tiết: " + e.getMessage());
        }
        request.setAttribute("tuNgay", tu == null ? "" : tu.toString());
        request.setAttribute("denNgay", den == null ? "" : den.toString());
        request.setAttribute("sapxep", sapXep);
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("/view/baocaofontin.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
