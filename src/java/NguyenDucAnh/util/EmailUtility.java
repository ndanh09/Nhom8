package util;

import jakarta.mail.*;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import java.util.Properties;

public final class EmailUtility {
    private EmailUtility() { }
    public static void sendOtp(String recipient, String otp) throws MessagingException {
        sendOtp(recipient, otp, "PASSWORD_RESET");
    }
    public static void sendOtp(String recipient, String otp, String purpose) throws MessagingException {
        String username = System.getenv("GMAIL_SMTP_USERNAME");
        String password = System.getenv("GMAIL_SMTP_APP_PASSWORD");
        if (username == null || username.isBlank() || password == null || password.isBlank()) throw new MessagingException("SMTP is not configured");
        Properties p = new Properties();
        p.put("mail.smtp.host", "smtp.gmail.com"); p.put("mail.smtp.port", "587");
        p.put("mail.smtp.auth", "true"); p.put("mail.smtp.starttls.enable", "true");
        p.put("mail.smtp.connectiontimeout", "10000"); p.put("mail.smtp.timeout", "10000"); p.put("mail.smtp.writetimeout", "10000");
        Session session = Session.getInstance(p, new Authenticator() { protected PasswordAuthentication getPasswordAuthentication() { return new PasswordAuthentication(username, password); } });
        MimeMessage message = new MimeMessage(session);
        message.setFrom(new InternetAddress(username)); message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipient, false));
        boolean register = "REGISTER".equals(purpose);
        message.setSubject(register ? "Mã xác thực đăng ký tài khoản LODI" : "Mã xác thực đặt lại mật khẩu LODI", "UTF-8");
        message.setText((register ? "Mã OTP xác thực Gmail đăng ký tài khoản của bạn là: " : "Mã OTP đặt lại mật khẩu của bạn là: ")
                + otp + "\nMã có hiệu lực trong 5 phút. Không chia sẻ mã này với bất kỳ ai.", "UTF-8");
        Transport.send(message);
    }

    /**
     * Gửi 1 thư thông báo thường (không phải OTP), ví dụ thông báo cảnh cáo / khóa tài khoản.
     * Dùng cùng cấu hình Gmail (biến môi trường GMAIL_SMTP_USERNAME, GMAIL_SMTP_APP_PASSWORD) như gửi OTP.
     */
    public static void sendThongBao(String recipient, String subject, String body) throws MessagingException {
        String username = System.getenv("GMAIL_SMTP_USERNAME");
        String password = System.getenv("GMAIL_SMTP_APP_PASSWORD");
        if (username == null || username.isBlank() || password == null || password.isBlank()) throw new MessagingException("SMTP is not configured");
        Properties p = new Properties();
        p.put("mail.smtp.host", "smtp.gmail.com"); p.put("mail.smtp.port", "587");
        p.put("mail.smtp.auth", "true"); p.put("mail.smtp.starttls.enable", "true");
        p.put("mail.smtp.connectiontimeout", "10000"); p.put("mail.smtp.timeout", "10000"); p.put("mail.smtp.writetimeout", "10000");
        Session session = Session.getInstance(p, new Authenticator() { protected PasswordAuthentication getPasswordAuthentication() { return new PasswordAuthentication(username, password); } });
        MimeMessage message = new MimeMessage(session);
        message.setFrom(new InternetAddress(username)); message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipient, false));
        message.setSubject(subject, "UTF-8");
        message.setText(body, "UTF-8");
        Transport.send(message);
    }
}
