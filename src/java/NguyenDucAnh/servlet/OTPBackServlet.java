package servlet;
import jakarta.servlet.annotation.WebServlet;import jakarta.servlet.http.*;import jakarta.servlet.*;import java.io.IOException;
@WebServlet("/otpback") public class OTPBackServlet extends HttpServlet {
 @Override protected void doGet(HttpServletRequest q,HttpServletResponse p)throws IOException{HttpSession s=q.getSession(false);if(s!=null){s.removeAttribute("otpPendingEmail");s.removeAttribute("otpPendingRole");s.removeAttribute("otpPendingUntil");s.removeAttribute("otpResendAt");}p.sendRedirect(q.getContextPath()+"/forgotpassword");}
}
