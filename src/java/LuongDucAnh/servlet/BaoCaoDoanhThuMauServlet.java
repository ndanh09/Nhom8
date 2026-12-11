package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;
import model.BaoCaoMau;
import modeldao.BaoCaoMauDAO;
import util.AdminGuard;

/**
 * LUỒNG QUẢN LÝ SẢN PHẨM (vai trò QUANLY): XEM BÁO CÁO DOANH THU THEO MẪU ÁO và THEO SỐ LƯỢNG ĐẶT.
 *
 *  - sapxep=doanhthu (mặc định): xếp mẫu áo theo doanh thu giảm dần
 *  - sapxep=soluong             : xếp mẫu áo theo số lượng khách đặt giảm dần
 *  - Lọc theo khoảng ngày mua, danh mục, tên / mã gốc; tùy chọn hiện cả mẫu chưa có đơn.
 *
 * Trang riêng: /baocaodoanhthumau  |  Nhúng trong trang Quản lý sản phẩm: /baocaodoanhthumau?fragment=1
 * Chỉ đọc dữ liệu (GET), không sửa gì trong DB.
 */
@WebServlet(name = "BaoCaoDoanhThuMauServlet", urlPatterns = {"/baocaodoanhthumau"})
public class BaoCaoDoanhThuMauServlet extends HttpServlet {

    private final BaoCaoMauDAO dao = new BaoCaoMauDAO();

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

        String tuStr = request.getParameter("tuNgay");
        String denStr = request.getParameter("denNgay");
        LocalDate tu = docNgay(tuStr);
        LocalDate den = docNgay(denStr);
        if (tu != null && den != null && tu.isAfter(den)) {   // nhập ngược thì đổi chỗ
            LocalDate tmp = tu;
            tu = den;
            den = tmp;
        }
        String danhmuc = request.getParameter("danhmuc");
        String keyword = request.getParameter("keyword");
        if (keyword != null && keyword.length() > 100) {
            keyword = keyword.substring(0, 100);
        }
        String sapXep = BaoCaoMauDAO.SAP_XEP_SO_LUONG.equals(request.getParameter("sapxep"))
                ? BaoCaoMauDAO.SAP_XEP_SO_LUONG : BaoCaoMauDAO.SAP_XEP_DOANH_THU;
        boolean hienChuaCoDon = "1".equals(request.getParameter("hienchua"));

        List<BaoCaoMau> ds = dao.layBaoCao(tu, den, danhmuc, keyword, sapXep, hienChuaCoDon);

        long tongDoanhThu = 0;
        long tongSoLuongDat = 0;
        long tongDaBan = 0;
        int soMauCoDon = 0;
        for (BaoCaoMau m : ds) {
            tongDoanhThu += m.getDoanhThu();
            tongSoLuongDat += m.getSoLuongDat();
            tongDaBan += m.getSoLuongDaBan();
            if (m.getSoLuongDat() > 0) {
                soMauCoDon++;
            }
        }
        // Tỷ trọng + độ dài thanh ngang (so với dòng đứng đầu của tiêu chí đang sắp xếp)
        boolean theoSoLuong = BaoCaoMauDAO.SAP_XEP_SO_LUONG.equals(sapXep);
        double max = 0;
        for (BaoCaoMau m : ds) {
            max = Math.max(max, theoSoLuong ? m.getSoLuongDat() : m.getDoanhThu());
        }
        for (BaoCaoMau m : ds) {
            double giaTri = theoSoLuong ? m.getSoLuongDat() : m.getDoanhThu();
            m.setPhanTramThanh(max > 0 ? Math.round(giaTri * 1000.0 / max) / 10.0 : 0);
            m.setTyTrongDoanhThu(tongDoanhThu > 0 ? Math.round(m.getDoanhThu() * 1000.0 / tongDoanhThu) / 10.0 : 0);
            m.setTyTrongSoLuongDat(tongSoLuongDat > 0
                    ? Math.round(m.getSoLuongDat() * 1000.0 / tongSoLuongDat) / 10.0 : 0);
        }

        request.setAttribute("dsBaoCao", ds);
        request.setAttribute("tongDoanhThu", tongDoanhThu);
        request.setAttribute("tongSoLuongDat", tongSoLuongDat);
        request.setAttribute("tongDaBan", tongDaBan);
        request.setAttribute("soMauCoDon", soMauCoDon);
        request.setAttribute("tuNgay", tu == null ? "" : tu.toString());
        request.setAttribute("denNgay", den == null ? "" : den.toString());
        request.setAttribute("danhmucChon", danhmuc == null ? "" : danhmuc);
        request.setAttribute("keyword", keyword == null ? "" : keyword);
        request.setAttribute("sapxep", sapXep);
        request.setAttribute("hienChua", hienChuaCoDon);
        // fragment=1: chỉ trả phần nội dung (thẻ tổng quan + bảng) để trang Quản lý sản phẩm nhúng vào.
        boolean fragment = "1".equals(request.getParameter("fragment"));
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher(fragment ? "/view/_baocaomau_noidung.jsp" : "/view/baocaodoanhthumau.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
