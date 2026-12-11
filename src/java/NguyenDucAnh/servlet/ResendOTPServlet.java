package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import modeldao.OTPLoginDAO;
import util.CsrfToken;
import util.OTPManager;

@WebServlet("/resendotp")
public class ResendOTPServlet extends HttpServlet {
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        HttpSession s=req.getSession(false);
        if(!CsrfToken.isValid(req)||s==null||!(s.getAttribute("otpPendingEmail") instanceof String)||!(s.getAttribute("otpPendingRole") instanceof String)||!(s.getAttribute("otpPendingUntil") instanceof Long)||(Long)s.getAttribute("otpPendingUntil")<=System.currentTimeMillis()){resp.sendRedirect(req.getContextPath()+"/view/dangnhap.jsp");return;}
        try{String email=(String)s.getAttribute("otpPendingEmail"),role=(String)s.getAttribute("otpPendingRole");if(new OTPLoginDAO().findAccount(email)==null)throw new IllegalStateException();new OTPManager().issue(email,role,req.getRemoteAddr());s.setAttribute("otpPendingUntil",System.currentTimeMillis()+300_000L);s.setAttribute("otpResendAt",System.currentTimeMillis()+60_000L);s.setAttribute("otpSuccess","Mã xác thực mới đã được gửi.");}
        catch(OTPLoginDAO.RateLimitException e){s.setAttribute("otpResendAt",System.currentTimeMillis()+60_000L);s.setAttribute("otpError","Vui lòng chờ trước khi gửi lại mã.");}
        catch(Exception e){getServletContext().log("OTP resend failed",e);s.setAttribute("otpResendAt",System.currentTimeMillis()+60_000L);s.setAttribute("otpError","Không gửi được mã mới. Vui lòng thử lại sau.");}
        resp.sendRedirect(req.getContextPath()+"/verifyotp");
    }
}
