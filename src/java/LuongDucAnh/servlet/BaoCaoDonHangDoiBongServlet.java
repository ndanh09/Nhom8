package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import model.ThongKeDonHangDoiBong;
import modeldao.DonHangTheoDoiDAO;
import util.AdminGuard;
import util.JsonLiteral;

/** Báo cáo tổng số đơn hàng theo đội bóng dành cho vai trò QUANLY. */
@WebServlet(name = "BaoCaoDonHangDoiBongServlet", urlPatterns = {"/baocaodonhangdoibong"})
public class BaoCaoDonHangDoiBongServlet extends HttpServlet {

    private final DonHangTheoDoiDAO dao = new DonHangTheoDoiDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");
        String tuNgayText = clean(request.getParameter("tuNgay"));
        String denNgayText = clean(request.getParameter("denNgay"));
        Date tuNgay = null;
        Date denNgay = null;
        String loiLoc = null;

        try {
            if (tuNgayText != null) {
                tuNgay = Date.valueOf(LocalDate.parse(tuNgayText));
            }
            if (denNgayText != null) {
                denNgay = Date.valueOf(LocalDate.parse(denNgayText));
            }
            if (tuNgay != null && denNgay != null && tuNgay.after(denNgay)) {
                loiLoc = "Ngày bắt đầu phải nhỏ hơn hoặc bằng ngày kết thúc.";
            }
        } catch (DateTimeParseException | IllegalArgumentException ex) {
            loiLoc = "Ngày lọc không hợp lệ. Vui lòng chọn lại ngày bắt đầu và ngày kết thúc.";
        }

        List<ThongKeDonHangDoiBong> listDoi = new ArrayList<>();
        if (loiLoc == null) {
            listDoi = dao.thongKe(tuNgay, denNgay);
        }

        int tongDon = 0;
        int tongThanhCong = 0;
        int tongDangXuLy = 0;
        int tongHuy = 0;
        int tongSanPham = 0;
        int donChuaXacDinh = 0;
        List<String> labels = new ArrayList<>();
        List<Integer> thanhCong = new ArrayList<>();
        List<Integer> dangXuLy = new ArrayList<>();
        List<Integer> huy = new ArrayList<>();

        for (ThongKeDonHangDoiBong item : listDoi) {
            tongDon += item.getTongDon();
            tongThanhCong += item.getDonThanhCong();
            tongDangXuLy += item.getDonDangXuLy();
            tongHuy += item.getDonHuy();
            tongSanPham += item.getSoLuongSanPham();
            if (DonHangTheoDoiDAO.KHONG_XAC_DINH.equals(item.getTenDoi())) {
                donChuaXacDinh = item.getTongDon();
            }
            labels.add(item.getTenDoi());
            thanhCong.add(item.getDonThanhCong());
            dangXuLy.add(item.getDonDangXuLy());
            huy.add(item.getDonHuy());
        }

        request.setAttribute("tuNgay", tuNgayText == null ? "" : tuNgayText);
        request.setAttribute("denNgay", denNgayText == null ? "" : denNgayText);
        request.setAttribute("loiLoc", loiLoc);
        request.setAttribute("listDoi", listDoi);
        request.setAttribute("soDoi", listDoi.size());
        request.setAttribute("tongDon", tongDon);
        request.setAttribute("tongThanhCong", tongThanhCong);
        request.setAttribute("tongDangXuLy", tongDangXuLy);
        request.setAttribute("tongHuy", tongHuy);
        request.setAttribute("tongSanPham", tongSanPham);
        request.setAttribute("donChuaXacDinh", donChuaXacDinh);
        request.setAttribute("coDuLieuBieuDo", !listDoi.isEmpty());
        request.setAttribute("chartLabelsJson", jsonStrings(labels));
        request.setAttribute("chartThanhCongJson", thanhCong.toString());
        request.setAttribute("chartDangXuLyJson", dangXuLy.toString());
        request.setAttribute("chartHuyJson", huy.toString());

        request.getRequestDispatcher("/view/baocaodonhangdoibong.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    private static String clean(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        return value.trim();
    }

    private static String jsonStrings(List<String> values) {
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) {
                json.append(',');
            }
            json.append(JsonLiteral.quote(values.get(i)));
        }
        return json.append(']').toString();
    }
}
