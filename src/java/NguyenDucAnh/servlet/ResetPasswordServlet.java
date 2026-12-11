package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import modeldao.PasswordResetDAO;
import util.CsrfToken;

@WebServlet("/resetpassword")
public class ResetPasswordServlet extends HttpServlet {
    private final PasswordResetDAO dao=new PasswordResetDAO();
    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        HttpSession s=req.getSession(false);if(!pending(s)){resp.sendRedirect(req.getContextPath()+"/forgotpassword");return;}
        req.getRequestDispatcher("/WEB-INF/otp/reset-password.jsp").forward(req,resp);
    }
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        req.setCharacterEncoding("UTF-8");HttpSession s=req.getSession(false);
        if(!CsrfToken.isValid(req)||!pending(s)){resp.sendRedirect(req.getContextPath()+"/forgotpassword");return;}
        String password=req.getParameter("newPassword"),confirm=req.getParameter("confirmPassword");
        if(password==null||password.length()<8||password.length()>100){req.setAttribute("error","Mật khẩu mới cần từ 8 đến 100 ký tự.");req.getRequestDispatcher("/WEB-INF/otp/reset-password.jsp").forward(req,resp);return;}
        if(!password.equals(confirm)){req.setAttribute("error","Hai mật khẩu chưa khớp.");req.getRequestDispatcher("/WEB-INF/otp/reset-password.jsp").forward(req,resp);return;}
        String email=(String)s.getAttribute("resetPendingEmail"),role=(String)s.getAttribute("resetPendingRole");
        if(!dao.updatePassword(email,role,password)){req.setAttribute("error","Không thể cập nhật mật khẩu. Vui lòng yêu cầu mã mới.");s.removeAttribute("resetPendingEmail");s.removeAttribute("resetPendingRole");s.removeAttribute("resetPendingUntil");req.getRequestDispatcher("/view/forgot-password.jsp").forward(req,resp);return;}
        s.removeAttribute("resetPendingEmail");s.removeAttribute("resetPendingRole");s.removeAttribute("resetPendingUntil");
        req.setAttribute("success","Mật khẩu đã được cập nhật. Bạn có thể đăng nhập bằng mật khẩu mới.");req.getRequestDispatcher("/view/dangnhap.jsp").forward(req,resp);
    }
    private static boolean pending(HttpSession s){return s!=null&&s.getAttribute("resetPendingEmail") instanceof String&&s.getAttribute("resetPendingRole") instanceof String&&s.getAttribute("resetPendingUntil") instanceof Long&&(Long)s.getAttribute("resetPendingUntil")>System.currentTimeMillis();}
}
