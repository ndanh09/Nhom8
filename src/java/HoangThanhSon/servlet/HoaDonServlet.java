package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import model.DonHang;
import model.TrangThai;
import modeldao.DonHangDAO;
import modeldao.TrangThaiDAO;
import util.AdminGuard;

/**
 * Servlet hiển thị hóa đơn của một đơn hàng (theo madonhang).
 * - Khách hàng: chỉ xem được hóa đơn của chính đơn hàng mình đã đặt.
 * - Quản trị viên: xem được hóa đơn của bất kỳ đơn hàng nào.
 */
@WebServlet("/hoadonservlet")
public class HoaDonServlet extends HttpServlet {

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final TrangThaiDAO trangThaiDAO = new TrangThaiDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        String email = (String) session.getAttribute("email");

        if (email == null || email.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        int maDonHang;

        try {
            maDonHang = Integer.parseInt(request.getParameter("madonhang"));
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/trangthaiservlet");
            return;
        }

        DonHang donHang = donHangDAO.getDonHangTheoMa(maDonHang);

        if (donHang == null) {
            session.setAttribute("error", "Không tìm thấy đơn hàng #ORD-" + maDonHang);
            response.sendRedirect(request.getContextPath() + "/trangthaiservlet");
            return;
        }

        // Nhân viên (QUANLY) và ADMIN xem được mọi hóa đơn.
        boolean isAdmin = AdminGuard.laAdminHoacQuanLy(request);
        boolean isChuDonHang = email.equalsIgnoreCase(donHang.getMakhachhang());

        if (!isAdmin && !isChuDonHang) {
            response.sendRedirect(request.getContextPath() + "/trangthaiservlet?error=khongcoquyen");
            return;
        }

        List<TrangThai> chiTiet = trangThaiDAO.getChiTietHoaDon(maDonHang);

        // Giá từng dòng trong trangthai ĐÃ trừ giảm giá (phiếu + điểm). Số tiền khách phải trả = donhang.tongtien
        // (= tiền hàng sau giảm + phí vận chuyển sau giảm), cũng là số tiền thanh toán online dùng.
        int tienHangSauGiam = 0;
        for (TrangThai ct : chiTiet) {
            tienHangSauGiam += ct.getGiaban() * ct.getSoluong();
        }

        // "Tổng tiền hàng" hiển thị = tiền hàng TRƯỚC giảm = sau giảm + giảm phiếu + giảm điểm
        // (trước đây cộng nhầm cả phí vận chuyển và bỏ sót giảm điểm).
        int tongTienHang = tienHangSauGiam + donHang.getSotiengiam() + donHang.getTiengiamdiem();

        // Phí vận chuyển hiển thị: phí GỐC nếu có mã giảm phí vận chuyển, ngược lại là phí đã lưu.
        java.math.BigDecimal phiVanChuyenHienThi = (donHang.getTiengiamvc() > 0 && donHang.getPhiVanChuyenGoc() != null)
                ? donHang.getPhiVanChuyenGoc() : donHang.getPhiVanChuyen();

        request.setAttribute("phiVanChuyenHienThi", phiVanChuyenHienThi);
        request.setAttribute("tongThanhToan", donHang.getTongtien());
        request.setAttribute("donHang", donHang);
        request.setAttribute("chiTiet", chiTiet);
        request.setAttribute("tongTienHang", tongTienHang);
        request.setAttribute("isAdmin", isAdmin);
        request.setAttribute("quaTangDonHang", new modeldao.QuaTangKemDAO().layQuaTangCuaDon(maDonHang));

        request.getRequestDispatcher("/view/hoadon.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
