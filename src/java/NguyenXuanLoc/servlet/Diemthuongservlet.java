package NguyenXuanLoc.servlet;

import java.io.IOException;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import NguyenXuanLoc.modeldao.DiemThuongDao;

@WebServlet("/diemthuong")
public class Diemthuongservlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String SESSION_EMAIL = "email";
    private static final String TRANG_DANG_NHAP = "/view/dangnhap.jsp";
    private static final String TRANG_XEM_DIEM = "/view/diemthuong.jsp";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object giaTri = (session == null) ? null : session.getAttribute(SESSION_EMAIL);
        String email = (giaTri == null) ? null : giaTri.toString();

        if (email == null || email.isEmpty()) {
            response.sendRedirect(request.getContextPath() + TRANG_DANG_NHAP);
            return;
        }

        try {
            request.setAttribute("soDu", DiemThuongDao.laySoDu(email));
            request.setAttribute("dsLichSu", DiemThuongDao.layLichSu(email));
            request.setAttribute("tienMoiDiem", DiemThuongDao.TIEN_MOI_DIEM);
            request.setAttribute("giaTriMotDiem", DiemThuongDao.GIA_TRI_MOT_DIEM);
        } catch (SQLException e) {
            throw new ServletException("Không đọc được điểm thưởng", e);
        }

        request.getRequestDispatcher(TRANG_XEM_DIEM).forward(request, response);
    }
}
