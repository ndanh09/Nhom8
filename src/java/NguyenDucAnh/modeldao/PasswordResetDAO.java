package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import util.PasswordHash;

/** Updates passwords only after the password-recovery OTP has been consumed. */
public class PasswordResetDAO {
    public boolean updatePassword(String email,String role,String newPassword){
        final String sql;
        switch(role){
            case "CUSTOMER": sql="UPDATE dangky SET matkhau=? WHERE email=? AND ISNULL(trangthai,N'Đang hoạt động')<>N'Đã khóa'";break;
            case "ADMIN":case "QUANLY": sql="UPDATE quantrivien SET matkhau=? WHERE email=? AND ISNULL(trangthai,N'Đang hoạt động')<>N'Đã khóa'";break;
            case "STAFF": sql="UPDATE dbo.nhanvienbanhang SET matkhau=? WHERE email=? AND ISNULL(trangthai,N'Đang hoạt động') NOT IN (N'Khóa',N'Đã khóa')";break;
            default:return false;
        }
        try(Connection c=dbconnect.getConnection();PreparedStatement p=c.prepareStatement(sql)){
            p.setString(1,"CUSTOMER".equals(role)?PasswordHash.hash(newPassword):newPassword);p.setString(2,email);return p.executeUpdate()==1;
        }catch(SQLException|IllegalArgumentException|IllegalStateException e){return false;}
    }
}
