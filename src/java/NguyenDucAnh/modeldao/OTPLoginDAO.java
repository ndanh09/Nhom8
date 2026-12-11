package modeldao;

import connect.dbconnect;
import java.sql.*;
import java.time.Instant;

public class OTPLoginDAO {
    public static final int INVALID=0, WRONG=1, OK=2, EXPIRED=3, LOCKED=4;

    public static final class Account {
        public final String email, role;
        public Account(String email, String role) { this.email=email; this.role=role; }
    }

    public Account findAccount(String email) {
        try (Connection c=dbconnect.getConnection()) {
            Account found=queryAccount(c,"SELECT email FROM quantrivien WHERE email=? AND ISNULL(trangthai,N'Đang hoạt động')<>N'Đã khóa'",email,"ADMIN");
            if(found!=null)return found;
            boolean staffTable=false;
            try(PreparedStatement p=c.prepareStatement("SELECT CASE WHEN OBJECT_ID(N'dbo.nhanvienbanhang',N'U') IS NULL THEN 0 ELSE 1 END");ResultSet r=p.executeQuery()){r.next();staffTable=r.getBoolean(1);}
            if(staffTable){found=queryAccount(c,"SELECT email FROM dbo.nhanvienbanhang WHERE email=? AND ISNULL(trangthai,N'Đang hoạt động') NOT IN (N'Khóa',N'Đã khóa')",email,"STAFF");if(found!=null)return found;}
            found=queryAccount(c,"SELECT email FROM dangky WHERE email=? AND ISNULL(trangthai,N'Đang hoạt động')<>N'Đã khóa'",email,"CUSTOMER");
            if(found!=null)return found;
        } catch(Exception e) { throw new IllegalStateException("Account lookup failed",e); }
        return null;
    }

    private static Account queryAccount(Connection c,String sql,String email,String defaultRole)throws SQLException{
        try(PreparedStatement p=c.prepareStatement(sql)){p.setString(1,email);try(ResultSet r=p.executeQuery()){if(!r.next())return null;return new Account(r.getString(1),defaultRole);}}
    }

    /** Rate limit + OTP replacement are committed atomically before email delivery. */
    public long issue(String email, String role, String ip, String hash) throws Exception {
        return issue(email, role, "PASSWORD_RESET", ip, hash);
    }
    public long issue(String email, String role, String purpose, String ip, String hash) throws Exception {
        try(Connection c=dbconnect.getConnection()) {
            c.setAutoCommit(false);
            try {
                String lock="SELECT COUNT(*) FROM OTPLogin WITH (UPDLOCK,HOLDLOCK) WHERE Email=? AND Purpose=? AND CreatedAt>DATEADD(MINUTE,-15,SYSUTCDATETIME())";
                int sends; try(PreparedStatement p=c.prepareStatement(lock)){p.setString(1,email);p.setString(2,purpose);try(ResultSet r=p.executeQuery()){r.next();sends=r.getInt(1);}}
                try(PreparedStatement p=c.prepareStatement("SELECT COUNT(*) FROM OTPLogin WITH (UPDLOCK,HOLDLOCK) WHERE Email=? AND Purpose=? AND CreatedAt>DATEADD(SECOND,-60,SYSUTCDATETIME())")){p.setString(1,email);p.setString(2,purpose);try(ResultSet r=p.executeQuery()){r.next();if(r.getInt(1)>0)throw new RateLimitException("wait");}}
                try(PreparedStatement p=c.prepareStatement("SELECT COUNT(*) FROM OTPLogin WITH (UPDLOCK,HOLDLOCK) WHERE ClientIP=? AND CreatedAt>DATEADD(MINUTE,-15,SYSUTCDATETIME())")){p.setString(1,ip);try(ResultSet r=p.executeQuery()){r.next();if(r.getInt(1)>=10)throw new RateLimitException("rate");}}
                if(sends>=5) throw new RateLimitException("rate");
                try(PreparedStatement p=c.prepareStatement("UPDATE OTPLogin SET Status=3 WHERE Email=? AND Purpose=? AND Status=0")){p.setString(1,email);p.setString(2,purpose);p.executeUpdate();}
                try(PreparedStatement p=c.prepareStatement("INSERT INTO OTPLogin(Email,AccountRole,Purpose,OTPHash,CreatedAt,ExpiresAt,Status,ClientIP) OUTPUT INSERTED.OTPId VALUES(?,?,?, ?,SYSUTCDATETIME(),DATEADD(MINUTE,5,SYSUTCDATETIME()),0,?)")){p.setString(1,email);p.setString(2,role);p.setString(3,purpose);p.setString(4,hash);p.setString(5,ip);long id;try(ResultSet r=p.executeQuery()){r.next();id=r.getLong(1);}c.commit();return id;}
            } catch(Exception e){c.rollback();throw e;} finally {c.setAutoCommit(true);}
        }
    }
    public void invalidate(long id) { updateStatus(id,3); }
    private void updateStatus(long id,int status){try(Connection c=dbconnect.getConnection();PreparedStatement p=c.prepareStatement("UPDATE OTPLogin SET Status=? WHERE OTPId=? AND Status=0")){p.setInt(1,status);p.setLong(2,id);p.executeUpdate();}catch(Exception ignored){}}

    public int verify(String email,String role,String hash) throws Exception {
        return verify(email, role, "PASSWORD_RESET", hash);
    }
    public int verify(String email,String role,String purpose,String hash) throws Exception {
        try(Connection c=dbconnect.getConnection()) {
            c.setAutoCommit(false);
            try(PreparedStatement p=c.prepareStatement("SELECT TOP 1 OTPId,OTPHash,WrongAttempts,CASE WHEN ExpiresAt<=SYSUTCDATETIME() THEN 1 ELSE 0 END AS IsExpired,Status FROM OTPLogin WITH (UPDLOCK,ROWLOCK) WHERE Email=? AND AccountRole=? AND Purpose=? ORDER BY OTPId DESC")){
                p.setString(1,email);p.setString(2,role);p.setString(3,purpose);
                try(ResultSet r=p.executeQuery()){
                    if(!r.next()){c.commit();return INVALID;} long id=r.getLong(1); String expected=r.getString(2); int wrong=r.getInt(3); boolean expired=r.getBoolean(4); int status=r.getInt(5);
                    if(status!=0){c.commit();return status==1?INVALID:status==2?EXPIRED:LOCKED;}
                    if(expired){try(PreparedStatement u=c.prepareStatement("UPDATE OTPLogin SET Status=2 WHERE OTPId=? AND Status=0")){u.setLong(1,id);u.executeUpdate();}c.commit();return EXPIRED;}
                    if(!java.security.MessageDigest.isEqual(expected.getBytes(java.nio.charset.StandardCharsets.UTF_8),hash.getBytes(java.nio.charset.StandardCharsets.UTF_8))){int n=wrong+1;try(PreparedStatement u=c.prepareStatement("UPDATE OTPLogin SET WrongAttempts=?,Status=? WHERE OTPId=? AND Status=0")){u.setInt(1,n);u.setInt(2,n>=5?3:0);u.setLong(3,id);u.executeUpdate();}c.commit();return n>=5?LOCKED:WRONG;}
                    try(PreparedStatement u=c.prepareStatement("UPDATE OTPLogin SET Status=1,UsedAt=SYSUTCDATETIME() WHERE OTPId=? AND Status=0")){u.setLong(1,id);if(u.executeUpdate()!=1){c.rollback();return INVALID;}}
                    c.commit();return OK;
                }
            } catch(Exception e){c.rollback();throw e;} finally {c.setAutoCommit(true);}
        }
    }
    public static final class RateLimitException extends Exception { public RateLimitException(String m){super(m);} }
}
