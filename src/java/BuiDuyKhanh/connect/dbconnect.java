package connect;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import javax.naming.Context;
import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.sql.DataSource;

public final class dbconnect {
    public static final String HOSTNAME = settingOrDefault("DB_HOST", "localhost");
    public static final String PORT = settingOrDefault("DB_PORT", "1433");
    public static final String DBNAME = settingOrDefault("DB_NAME", "datn");

    private static volatile DataSource pool;
    private static volatile boolean poolDaThu;

    private static DataSource pool() {
        if (!poolDaThu) {
            synchronized (dbconnect.class) {
                if (!poolDaThu) {
                    try {
                        Context env = (Context) new InitialContext().lookup("java:comp/env");
                        pool = (DataSource) env.lookup("jdbc/datn");
                    } catch (NamingException | ClassCastException e) {
                        System.err.println("JNDI datasource jdbc/datn unavailable; using a direct connection: " + e.getMessage());
                        pool = null;
                    }
                    poolDaThu = true;
                }
            }
        }
        return pool;
    }

    public static Connection getConnection() {
        DataSource ds = pool();
        if (ds != null) {
            try {
                return ds.getConnection();
            } catch (SQLException e) {
                System.err.println("JNDI datasource connection failed; trying a direct connection: " + e.getMessage());
            }
        }

        String username = requiredSetting("DB_USERNAME");
        String password = requiredSetting("DB_PASSWORD");
        String connectionUrl = "jdbc:sqlserver://" + HOSTNAME + ":" + PORT + ";"
                + "databaseName=" + DBNAME + ";encrypt=false";
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            return DriverManager.getConnection(connectionUrl, username, password);
        } catch (ClassNotFoundException | SQLException e) {
            throw new IllegalStateException("Unable to connect to the configured SQL Server database.", e);
        }
    }

    private static String settingOrDefault(String name, String defaultValue) {
        String value = System.getenv(name);
        return value == null || value.isBlank() ? defaultValue : value;
    }

    private static String requiredSetting(String name) {
        String value = System.getenv(name);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("Required environment variable " + name + " is not set.");
        }
        return value;
    }

    public static void main(String[] args) {
        try (Connection connection = getConnection()) {
            System.out.println(connection);
        } catch (SQLException e) {
            throw new IllegalStateException("Unable to close the SQL Server connection.", e);
        }
    }
}