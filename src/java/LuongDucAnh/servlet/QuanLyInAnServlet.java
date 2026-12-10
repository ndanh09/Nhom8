package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import model.KieuIn;
import modeldao.InAnDAO;
import util.AdminGuard;

/**
 * LUỒNG QUẢN TRỊ VIÊN (vai trò ADMIN): quản lý IN ÁO THEO YÊU CẦU (tên + số áo khách muốn in).
 *
 *  Tab "Danh sách thiết kế" (tab=kieu)  : thêm / sửa / ẩn / xóa các KIỂU IN (màu chữ, font, phí in mỗi áo)
 *  Tab "Đơn in theo yêu cầu" (tab=donin): danh sách áo khách đặt in (tên, số, kiểu) + cập nhật tiến độ in
 *                                         Chờ in -> Đang in -> Đã in xong
 *
 * Phía khách hàng: chọn kiểu in + nhập tên / số ở trang chi tiết sản phẩm; giá, giỏ hàng, đơn hàng tính và lưu
 * đúng theo yêu cầu (xem InAnDAO). Đơn có in phải "Đã in xong" mới duyệt sang Đang giao được.
 */
@WebServlet(name = "QuanLyInAnServlet", urlPatterns = {"/quanlyinan"})
public class QuanLyInAnServlet extends HttpServlet {

    private static final int PHI_TOI_DA = 5_000_000;

    private final InAnDAO dao = new InAnDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        String tab = "kieu".equals(request.getParameter("tab")) ? "kieu" : "donin";
        request.setAttribute("tab", tab);

        if ("kieu".equals(tab)) {
            request.setAttribute("dsKieu", dao.layTatKieu());
            request.setAttribute("fonts", KieuIn.FONTS);
            int sua = docSo(request.getParameter("sua"), 0);
            if (sua > 0) {
                request.setAttribute("kSua", dao.layKieu(sua));
            }
        } else {
            String loc = request.getParameter("loc");
            if (loc == null || !loc.matches("0|1|2|huy")) {
                loc = "all";
            }
            String q = request.getParameter("q") == null ? "" : request.getParameter("q").trim();
            request.setAttribute("loc", loc);
            request.setAttribute("q", q);
            request.setAttribute("dsYeuCau", dao.layDanhSachYeuCau(loc, q));
            request.setAttribute("tk", dao.thongKe());
        }
        request.getRequestDispatcher("/view/quanlyinan.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String action = request.getParameter("action") == null ? "" : request.getParameter("action");
        String quayVe = request.getContextPath() + "/quanlyinan?tab=kieu";

        try {
            switch (action) {
                case "taokieu": {
                    KieuIn k = docKieu(request, session);
                    if (k != null) {
                        if (dao.themKieu(k) > 0) {
                            session.setAttribute("success", "Đã thêm kiểu in \"" + k.getTenkieu() + "\". Khách thấy ngay ở trang chi tiết sản phẩm.");
                        } else {
                            session.setAttribute("error", "Không thêm được kiểu in. Hãy kiểm tra đã chạy migration_inan.sql chưa.");
                        }
                    }
                    break;
                }
                case "suakieu": {
                    int ma = docSo(request.getParameter("makieu"), 0);
                    KieuIn k = docKieu(request, session);
                    if (k != null) {
                        k.setMakieu(ma);
                        if (ma > 0 && dao.suaKieu(k)) {
                            session.setAttribute("success", "Đã cập nhật kiểu in. Giỏ hàng của khách tự cập nhật phí in mới khi họ mở giỏ.");
                        } else {
                            session.setAttribute("error", "Không cập nhật được kiểu in!");
                        }
                    } else {
                        quayVe += "&sua=" + ma;   // giữ lại form sửa để chỉnh tiếp
                    }
                    break;
                }
                case "batkieu":
                case "tatkieu": {
                    int ma = docSo(request.getParameter("makieu"), 0);
                    boolean ban = "batkieu".equals(action);
                    if (ma > 0 && dao.datTrangThaiKieu(ma, ban)) {
                        session.setAttribute("success", ban ? "Đã MỞ BÁN kiểu in." : "Đã ẨN kiểu in - khách không còn chọn được (đơn cũ giữ nguyên).");
                    } else {
                        session.setAttribute("error", "Không đổi được trạng thái kiểu in!");
                    }
                    break;
                }
                case "xoakieu": {
                    int ma = docSo(request.getParameter("makieu"), 0);
                    int kq = ma > 0 ? dao.xoaKieu(ma) : 0;
                    if (kq == 1) {
                        session.setAttribute("success", "Đã xóa kiểu in.");
                    } else if (kq == -1) {
                        session.setAttribute("error", "Kiểu in này đã có trong giỏ hàng / đơn hàng của khách nên không xóa được. Hãy bấm ẨN thay vì xóa.");
                    } else {
                        session.setAttribute("error", "Không xóa được kiểu in!");
                    }
                    break;
                }
                case "capnhatin": {
                    String loc = request.getParameter("loc") == null ? "all" : request.getParameter("loc");
                    String q = request.getParameter("q") == null ? "" : request.getParameter("q");
                    quayVe = request.getContextPath() + "/quanlyinan?tab=donin&loc=" + URLEncoder.encode(loc, StandardCharsets.UTF_8)
                            + "&q=" + URLEncoder.encode(q, StandardCharsets.UTF_8);
                    int kq = dao.capNhatTrangThaiIn(docSo(request.getParameter("matrangthai"), 0),
                            docSo(request.getParameter("trangthaiin"), -1), request.getParameter("ghichuin"));
                    switch (kq) {
                        case 1:
                            session.setAttribute("success", "Đã cập nhật tiến độ in.");
                            break;
                        case -1:
                            session.setAttribute("error", "Đơn này đã bị hủy - không cần in nữa.");
                            break;
                        case -2:
                            session.setAttribute("error", "Đơn đã được duyệt giao đi nên không thể lùi tiến độ in.");
                            break;
                        case -3:
                            session.setAttribute("error", "Trạng thái in không hợp lệ!");
                            break;
                        default:
                            session.setAttribute("error", "Không cập nhật được tiến độ in!");
                    }
                    break;
                }
                default:
                    session.setAttribute("error", "Thao tác không hợp lệ!");
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
        }
        response.sendRedirect(quayVe);
    }

    /** Đọc + kiểm tra form kiểu in. @return null (và đã ghi lỗi vào session) nếu không hợp lệ. */
    private KieuIn docKieu(HttpServletRequest request, HttpSession session) {
        KieuIn k = new KieuIn();
        k.setTenkieu(cat(request.getParameter("tenkieu"), 100));
        k.setMota(cat(request.getParameter("mota"), 255));
        k.setPhi(docSo(request.getParameter("phi"), -1));
        String mau = request.getParameter("mauchu") == null ? "" : request.getParameter("mauchu").trim();
        k.setMauchu(mau.toUpperCase());
        k.setKieuchu(request.getParameter("kieuchu") == null ? "" : request.getParameter("kieuchu").trim());
        k.setThutu(docSo(request.getParameter("thutu"), 0));
        k.setTrangthai(true);

        if (k.getTenkieu().isEmpty()) {
            session.setAttribute("error", "Vui lòng nhập tên kiểu in!");
            return null;
        }
        if (k.getPhi() < 0 || k.getPhi() > PHI_TOI_DA) {
            session.setAttribute("error", "Phí in phải là số từ 0 đến " + PHI_TOI_DA + "đ!");
            return null;
        }
        if (!InAnDAO.mauHopLe(mau)) {
            session.setAttribute("error", "Màu chữ không hợp lệ (cần dạng #RRGGBB)!");
            return null;
        }
        if (!KieuIn.FONTS.containsKey(k.getKieuchu())) {
            session.setAttribute("error", "Font chữ không hợp lệ!");
            return null;
        }
        return k;
    }

    private static String cat(String s, int max) {
        if (s == null) {
            return "";
        }
        s = s.trim();
        return s.length() > max ? s.substring(0, max) : s;
    }

    private static int docSo(String s, int macDinh) {
        try {
            return Integer.parseInt(s == null ? "" : s.trim());
        } catch (NumberFormatException e) {
            return macDinh;
        }
    }

    @Override
    public String getServletInfo() {
        return "Quản lý in áo theo yêu cầu - luồng quản trị viên (ADMIN)";
    }
}
