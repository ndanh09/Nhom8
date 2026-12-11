package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import util.PasswordHash;

/** Reads and updates the authenticated customer's password in one database transaction. */
public class DoiMatKhauDAO {

    public enum Result {
        SUCCESS,
        WRONG_CURRENT_PASSWORD,
        SAME_AS_CURRENT_PASSWORD,
        ACCOUNT_NOT_FOUND
    }

    public Result doiMatKhau(String email, String matKhauHienTai, String matKhauMoi) throws SQLException {
        String selectSql = "SELECT matkhau FROM dbo.dangky WITH (UPDLOCK, ROWLOCK) "
                + "WHERE email = ? AND (trangthai IS NULL OR trangthai <> N'Đã khóa')";
        String updateSql = "UPDATE dbo.dangky SET matkhau = ? "
                + "WHERE email = ? AND (trangthai IS NULL OR trangthai <> N'Đã khóa')";

        try (Connection connection = dbconnect.getConnection()) {
            connection.setAutoCommit(false);
            try {
                String storedPassword;
                try (PreparedStatement select = connection.prepareStatement(selectSql)) {
                    select.setString(1, email);
                    try (ResultSet result = select.executeQuery()) {
                        if (!result.next()) {
                            connection.rollback();
                            return Result.ACCOUNT_NOT_FOUND;
                        }
                        storedPassword = result.getString("matkhau");
                    }
                }

                if (!PasswordHash.matches(matKhauHienTai, storedPassword)) {
                    connection.rollback();
                    return Result.WRONG_CURRENT_PASSWORD;
                }
                if (PasswordHash.matches(matKhauMoi, storedPassword)) {
                    connection.rollback();
                    return Result.SAME_AS_CURRENT_PASSWORD;
                }

                try (PreparedStatement update = connection.prepareStatement(updateSql)) {
                    update.setString(1, PasswordHash.hash(matKhauMoi));
                    update.setString(2, email);
                    if (update.executeUpdate() != 1) {
                        connection.rollback();
                        return Result.ACCOUNT_NOT_FOUND;
                    }
                }
                connection.commit();
                return Result.SUCCESS;
            } catch (SQLException | RuntimeException e) {
                connection.rollback();
                throw e;
            }
        }
    }
}
