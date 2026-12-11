package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.Locale;
import java.util.regex.Pattern;
import modeldao.OTPLoginDAO;
import util.CsrfToken;
import util.OTPManager;

/** Starts the password-recovery OTP flow; ordinary login remains password-only. */
@WebServlet("/sendotp")
public class SendOTPServlet extends HttpServlet {
    private static final Pattern GMAIL=Pattern.compile("^[A-Z0-9._%+-]+@gmail\\.com$",Pattern.CASE_INSENSITIVE);
    private final OTPLoginDAO dao=new OTPLoginDAO();
    private final OTPManager manager=new OTPManager();

    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        req.setCharacterEncoding("UTF-8");
        if(!CsrfToken.isValid(req)){req.setAttribute("error","Yêu cầu không hợp lệ. Vui lòng thử lại.");req.getRequestDispatcher("/view/forgot-password.jsp").forward(req,resp);return;}
        String email=req.getParameter("email");email=email==null?"":email.trim().toLowerCase(Locale.ROOT);
        if(!GMAIL.matcher(email).matches()){req.setAttribute("error","Vui lòng nhập địa chỉ Gmail hợp lệ.");req.getRequestDispatcher("/view/forgot-password.jsp").forward(req,resp);return;}
        try{
            OTPLoginDAO.Account account=dao.findAccount(email);
            if(account!=null){
                manager.issue(account.email,account.role,req.getRemoteAddr());
                HttpSession session=req.getSession();session.setAttribute("otpPendingEmail",account.email);session.setAttribute("otpPendingRole",account.role);session.setAttribute("otpPendingUntil",System.currentTimeMillis()+300_000L);session.setAttribute("otpResendAt",System.currentTimeMillis()+60_000L);
                resp.sendRedirect(req.getContextPath()+"/verifyotp");return;
            }
            req.setAttribute("message","Nếu Gmail thuộc một tài khoản đủ điều kiện, mã xác thực sẽ được gửi.");
            req.getRequestDispatcher("/view/forgot-password.jsp").forward(req,resp);
        }catch(OTPLoginDAO.RateLimitException e){req.setAttribute("message","Nếu Gmail thuộc một tài khoản đủ điều kiện, mã xác thực sẽ được gửi. Vui lòng chờ trước khi thử lại.");req.getRequestDispatcher("/view/forgot-password.jsp").forward(req,resp);}
        catch(Exception e){HttpSession s=req.getSession(false);if(s!=null){s.removeAttribute("otpPendingEmail");s.removeAttribute("otpPendingRole");s.removeAttribute("otpPendingUntil");s.removeAttribute("otpResendAt");}getServletContext().log("Password recovery OTP request failed",e);req.setAttribute("message","Không thể xử lý yêu cầu lúc này. Vui lòng thử lại sau.");req.getRequestDispatcher("/view/forgot-password.jsp").forward(req,resp);}
    }
}
