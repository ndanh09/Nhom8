package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import modeldao.DoiTraDAO;
import util.AdminGuard;

@WebServlet("/quanlydoitraservlet")
public class QuanLyDoiTraServlet extends HttpServlet {

    private static final int DO_DAI_PHAN_HOI_TOI_DA = 500;

    private final DoiTraDAO dao = new DoiTraDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        HttpSession session = request.getSession();
        request.setAttribute("doiTraThongBao", session.getAttribute("doiTraThongBao"));
        request.setAttribute("doiTraLoi", session.getAttribute("doiTraLoi"));
        session.removeAttribute("doiTraThongBao");
        session.removeAttribute("doiTraLoi");

        String loc = request.getParameter("loc");
        if (loc == null) {
            loc = DoiTraDAO.CHO_DUYET;
        }

        request.setAttribute("loc", loc);
        request.setAttribute("dsYeuCau", dao.layTatCa(loc));
        request.setAttribute("soChoDuyet", dao.demChoDuyet());
        request.getRequestDispatcher("/view/quanlydoitra.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String loc = request.getParameter("loc");
        String quayLai = request.getContextPath() + "/quanlydoitraservlet"
                + (loc == null || loc.isEmpty() ? "" : "?loc=" + java.net.URLEncoder.encode(loc, "UTF-8"));

        int id;
        try {
            id = Integer.parseInt(request.getParameter("id"));
        } catch (NumberFormatException e) {
            session.setAttribute("doiTraLoi", "Yêu cầu không hợp lệ.");
            response.sendRedirect(quayLai);
            return;
        }

        String action = request.getParameter("action");

        if ("duyet".equals(action)) {
            int kq = dao.duyet(id);
            switch (kq) {
                case DoiTraDAO.OK:
                    session.setAttribute("doiTraThongBao",
                            "Đã duyệt hoàn tiền #" + id + ": đã thu hồi điểm thưởng (nếu có), hàng lỗi KHÔNG cộng lại kho. Hãy hoàn tiền cho khách.");
                    break;
                case DoiTraDAO.OK_DOI:
                    session.setAttribute("doiTraThongBao",
                            "Đã duyệt đổi sản phẩm mới cho yêu cầu #" + id + ": đã trừ kho 1 sản phẩm mới (hàng lỗi không cộng lại kho). "
                            + "Hãy gửi sản phẩm mới cho khách.");
                    break;
                case DoiTraDAO.HET_HANG:
                    session.setAttribute("doiTraLoi",
                            "Không duyệt được #" + id + ": sản phẩm cần đổi đã hết hàng. Hãy từ chối kèm lý do hoặc nhờ khách chọn hoàn tiền.");
                    break;
                case DoiTraDAO.KHONG_HOP_LE:
                    session.setAttribute("doiTraLoi", "Yêu cầu #" + id + " không còn ở trạng thái chờ duyệt.");
                    break;
                case DoiTraDAO.DON_DA_THAY_DOI:
                    session.setAttribute("doiTraLoi",
                            "Không duyệt được #" + id + ": sản phẩm không còn ở trạng thái Đã nhận hoặc đơn đang bị khóa.");
                    break;
                default:
                    session.setAttribute("doiTraLoi", "Lỗi hệ thống khi duyệt yêu cầu #" + id + ".");
            }
        } else if ("tuchoi".equals(action)) {
            String phanHoi = request.getParameter("phanhoi");
            phanHoi = phanHoi == null ? "" : phanHoi.trim();
            if (phanHoi.isEmpty()) {
                session.setAttribute("doiTraLoi", "Vui lòng nhập lý do từ chối.");
            } else if (phanHoi.length() > DO_DAI_PHAN_HOI_TOI_DA) {
                session.setAttribute("doiTraLoi", "Lý do từ chối quá dài (tối đa " + DO_DAI_PHAN_HOI_TOI_DA + " ký tự).");
            } else if (dao.tuChoi(id, phanHoi)) {
                session.setAttribute("doiTraThongBao", "Đã từ chối yêu cầu #" + id + ".");
            } else {
                session.setAttribute("doiTraLoi", "Yêu cầu #" + id + " không còn ở trạng thái chờ duyệt.");
            }
        }

        response.sendRedirect(quayLai);
    }
}
