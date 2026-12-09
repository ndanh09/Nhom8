package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import modeldao.OTPLoginDAO;
import util.CsrfToken;
import util.OTPManager;

/** Verifies a password-recovery code; it never creates an authenticated login session. */
@WebServlet("/verifyotp")
public class VerifyOTPServlet extends HttpServlet {
    private final OTPLoginDAO accounts=new OTPLoginDAO();
    private final OTPManager manager=new OTPManager();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        HttpSession s=req.getSession(false);
        if(!pending(s)){resp.sendRedirect(req.getContextPath()+"/forgotpassword");return;}
        prepareTimer(req,s);req.getRequestDispatcher("/WEB-INF/otp/verify-otp.jsp").forward(req,resp);
    }

    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        req.setCharacterEncoding("UTF-8");HttpSession s=req.getSession(false);
        if(!CsrfToken.isValid(req)||!pending(s)){resp.sendRedirect(req.getContextPath()+"/forgotpassword");return;}
        prepareTimer(req,s);
        String email=(String)s.getAttribute("otpPendingEmail"),role=(String)s.getAttribute("otpPendingRole"),otp=req.getParameter("otp");
        if(otp==null||!otp.matches("\\d{6}")){req.setAttribute("error","Nhập đủ 6 chữ số của mã xác thực.");req.getRequestDispatcher("/WEB-INF/otp/verify-otp.jsp").forward(req,resp);return;}
        try{
            int result=manager.verify(email,role,otp);
            if(result!=OTPLoginDAO.OK){req.setAttribute("error",result==OTPLoginDAO.WRONG?"Mã xác thực không chính xác.":result==OTPLoginDAO.EXPIRED?"Mã đã hết hạn. Hãy gửi mã mới.":result==OTPLoginDAO.LOCKED?"Mã đã bị vô hiệu hóa. Hãy gửi mã mới.":"Không thể xác thực mã. Hãy gửi mã mới.");req.getRequestDispatcher("/WEB-INF/otp/verify-otp.jsp").forward(req,resp);return;}
            OTPLoginDAO.Account current=accounts.findAccount(email);
            if(current==null||!role.equals(current.role)){clearOtp(s);req.setAttribute("error","Không thể tiếp tục đặt lại mật khẩu. Vui lòng yêu cầu mã mới.");req.getRequestDispatcher("/view/forgot-password.jsp").forward(req,resp);return;}
            clearOtp(s);s.setAttribute("resetPendingEmail",email);s.setAttribute("resetPendingRole",role);s.setAttribute("resetPendingUntil",System.currentTimeMillis()+300_000L);
            req.changeSessionId();CsrfToken.rotate(req);resp.sendRedirect(req.getContextPath()+"/resetpassword");
        }catch(Exception e){getServletContext().log("Password recovery OTP verification failed",e);req.setAttribute("error","Không thể xác thực mã lúc này.");req.getRequestDispatcher("/WEB-INF/otp/verify-otp.jsp").forward(req,resp);}
    }
    private static void prepareTimer(HttpServletRequest req,HttpSession s){long now=System.currentTimeMillis();req.setAttribute("otpRemainingMillis",Math.max(0L,(Long)s.getAttribute("otpPendingUntil")-now));Object r=s.getAttribute("otpResendAt");req.setAttribute("resendRemainingMillis",r instanceof Long?Math.max(0L,(Long)r-now):0L);}
    private static boolean pending(HttpSession s){return s!=null&&s.getAttribute("otpPendingEmail") instanceof String&&s.getAttribute("otpPendingRole") instanceof String&&s.getAttribute("otpPendingUntil") instanceof Long&&(Long)s.getAttribute("otpPendingUntil")>System.currentTimeMillis();}
    private static void clearOtp(HttpSession s){s.removeAttribute("otpPendingEmail");s.removeAttribute("otpPendingRole");s.removeAttribute("otpPendingUntil");s.removeAttribute("otpResendAt");}
}
