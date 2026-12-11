package servlet;

import java.io.IOException;
import java.net.URLEncoder;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.CaLam;
import model.NhanVienBanHang;
import modeldao.CaLamDAO;
import modeldao.NhanVienBanHangDAO;
import util.AdminGuard;
import util.CsrfToken;

/**
 * Trang admin: Quản lý ca làm của nhân viên bán hàng.
 *
 *  - Chia ca theo ngày/giờ (có thể chia 1 lần cho nhiều ngày liên tiếp).
 *  - Sửa giờ, thêm giờ / bớt giờ (dời giờ kết thúc), xóa ca.
 *  - Xem chấm công (tự ghi khi nhân viên đăng nhập trong ca) và tiền phạt đi muộn:
 *    cứ muộn đủ 30 phút trừ 50.000đ, cộng dồn trong tháng và trừ vào lương khi chốt lương.
 */
@WebServlet(name = "QuanLyCaLamServlet", urlPatterns = {"/quanlycalam"})
public class QuanLyCaLamServlet extends HttpServlet {

    private final CaLamDAO dao = new CaLamDAO();
    private final NhanVienBanHangDAO nvDao = new NhanVienBanHangDAO();

    private static LocalDate docNgay(String s, LocalDate macDinh) {
        try {
            return (s == null || s.trim().isEmpty()) ? macDinh : LocalDate.parse(s.trim());
        } catch (DateTimeParseException e) {
            return macDinh;
        }
    }

    private static LocalTime docGio(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? null : LocalTime.parse(s.trim());
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    private static int docSo(String s, int macDinh) {
        try {
            return Integer.parseInt(s == null ? "" : s.trim());
        } catch (NumberFormatException e) {
            return macDinh;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");

        LocalDate homNay = LocalDate.now();
        LocalDate ngayXem = docNgay(request.getParameter("ngay"), homNay);
        LocalDate tuanTu = ngayXem.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        LocalDate tuanDen = tuanTu.plusDays(6);
        String emailLoc = request.getParameter("email");

        boolean daMigration = dao.daChayMigration();
        request.setAttribute("thieuMigration", !daMigration);

        List<CaLam> dsCa = new ArrayList<>();
        if (daMigration) {
            dsCa = dao.danhSach(tuanTu, tuanDen, emailLoc);
            request.setAttribute("tongHop", dao.tongHopTheoThang(ngayXem.getMonthValue(), ngayXem.getYear()));
        }

        // Nhân viên đang hoạt động để chia ca (tài khoản khóa không chia ca được).
        List<NhanVienBanHang> dsNhanVien = new ArrayList<>();
        for (NhanVienBanHang nv : nvDao.danhSach(null)) {
            if (!"Khóa".equals(nv.getTrangthai())) {
                dsNhanVien.add(nv);
            }
        }
        dsNhanVien.sort(Comparator.comparing(NhanVienBanHang::getHoten, String.CASE_INSENSITIVE_ORDER));

        request.setAttribute("dsCa", dsCa);
        request.setAttribute("dsNhanVien", dsNhanVien);
        request.setAttribute("ngayXem", ngayXem.toString());
        request.setAttribute("homNay", homNay.toString());
        request.setAttribute("tuanTu", java.sql.Date.valueOf(tuanTu));
        request.setAttribute("tuanDen", java.sql.Date.valueOf(tuanDen));
        request.setAttribute("tuanTruoc", tuanTu.minusDays(7).toString());
        request.setAttribute("tuanSau", tuanTu.plusDays(7).toString());
        request.setAttribute("tuanTuStr", tuanTu.toString());
        request.setAttribute("tuanDenStr", tuanDen.toString());
        request.setAttribute("thang", ngayXem.getMonthValue());
        request.setAttribute("nam", ngayXem.getYear());
        request.setAttribute("emailLoc", emailLoc == null ? "" : emailLoc.trim());
        request.setAttribute("tienPhatMoiBuoc", CaLamDAO.TIEN_PHAT_MOI_BUOC);
        request.setAttribute("buocPhut", CaLamDAO.BUOC_PHUT);
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));

        request.getRequestDispatcher("/view/quanlycalam.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = request.getParameter("action");

        LocalDate ngayXem = docNgay(request.getParameter("ngayXem"), LocalDate.now());
        String emailLoc = request.getParameter("emailLoc");

        try {
            if (!CsrfToken.isValid(request)) {
                session.setAttribute("error", "Phiên làm việc không hợp lệ. Vui lòng tải lại trang và thử lại.");
            } else {
                switch (action == null ? "" : action) {

                    case "them": {
                        String email = request.getParameter("email");
                        LocalDate tu = docNgay(request.getParameter("tungay"), null);
                        LocalDate den = docNgay(request.getParameter("denngay"), tu);
                        LocalTime bd = docGio(request.getParameter("giobatdau"));
                        LocalTime kt = docGio(request.getParameter("gioketthuc"));
                        String ghichu = request.getParameter("ghichu");

                        if (tu == null) {
                            session.setAttribute("error", "Vui lòng chọn ngày làm.");
                            break;
                        }
                        if (den == null || den.isBefore(tu)) {
                            den = tu;
                        }
                        if (den.isAfter(tu.plusDays(61))) {
                            session.setAttribute("error", "Chỉ chia ca tối đa 62 ngày mỗi lần.");
                            break;
                        }

                        // Chỉ chia vào các thứ được tick (không tick gì = tất cả các ngày trong khoảng).
                        Set<Integer> thuChon = new HashSet<>();
                        String[] thu = request.getParameterValues("thu");
                        if (thu != null) {
                            for (String t : thu) {
                                thuChon.add(docSo(t, 0));
                            }
                        }

                        int ok = 0;
                        List<String> loi = new ArrayList<>();
                        for (LocalDate d = tu; !d.isAfter(den); d = d.plusDays(1)) {
                            if (!thuChon.isEmpty() && !thuChon.contains(d.getDayOfWeek().getValue())) {
                                continue;
                            }
                            String e = dao.themCa(email, d, bd, kt, ghichu);
                            if (e == null) {
                                ok++;
                            } else if (loi.size() < 3) {
                                loi.add(e);
                            }
                        }
                        if (ok > 0) {
                            session.setAttribute("success", "Đã chia " + ok + " ca cho " + (email == null ? "" : email.trim()) + ".");
                            ngayXem = tu;
                        }
                        if (!loi.isEmpty()) {
                            session.setAttribute("error", String.join(" ", loi));
                        } else if (ok == 0) {
                            session.setAttribute("error", "Không có ngày nào được chia ca (kiểm tra lại các thứ đã chọn).");
                        }
                        break;
                    }

                    case "sua": {
                        int ma = docSo(request.getParameter("macalam"), 0);
                        String loi = dao.suaGio(ma,
                                docNgay(request.getParameter("ngay"), null),
                                docGio(request.getParameter("giobatdau")),
                                docGio(request.getParameter("gioketthuc")));
                        if (loi == null) {
                            session.setAttribute("success", "Đã cập nhật giờ làm của ca #" + ma + ".");
                        } else {
                            session.setAttribute("error", loi);
                        }
                        break;
                    }

                    case "themgio":
                    case "botgio": {
                        int ma = docSo(request.getParameter("macalam"), 0);
                        int phut = docSo(request.getParameter("phut"), 0);
                        if (phut <= 0 || phut > 720) {
                            session.setAttribute("error", "Số phút thêm/bớt phải từ 1 đến 720.");
                            break;
                        }
                        boolean them = "themgio".equals(action);
                        String loi = dao.dieuChinhGio(ma, them ? phut : -phut);
                        if (loi == null) {
                            session.setAttribute("success", (them ? "Đã thêm " : "Đã bớt ") + phut + " phút cho ca #" + ma + ".");
                        } else {
                            session.setAttribute("error", loi);
                        }
                        break;
                    }

                    case "xoa": {
                        int ma = docSo(request.getParameter("macalam"), 0);
                        String loi = dao.xoaCa(ma);
                        if (loi == null) {
                            session.setAttribute("success", "Đã xóa ca #" + ma + ".");
                        } else {
                            session.setAttribute("error", loi);
                        }
                        break;
                    }

                    default:
                        break;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra khi xử lý yêu cầu.");
        }

        String redirect = request.getContextPath() + "/quanlycalam?ngay=" + ngayXem;
        if (emailLoc != null && !emailLoc.trim().isEmpty()) {
            redirect += "&email=" + URLEncoder.encode(emailLoc.trim(), "UTF-8");
        }
        response.sendRedirect(redirect);
    }
}
