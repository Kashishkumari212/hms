package com.hms.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Single place that creates JDBC connections.
 * Settings are read from db.properties on the classpath
 * (src/main/resources/db.properties -> WEB-INF/classes/db.properties).
 * Change url/user/password there only - no Java code change needed.
 */
public class DBConnection {

    private static String url;
    private static String user;
    private static String password;

    static {
        try (InputStream in = DBConnection.class.getClassLoader()
                .getResourceAsStream("db.properties")) {
            Properties p = new Properties();
            if (in != null) {
                p.load(in);
            }
            // System properties (if given) override db.properties - useful for tests.
            url = System.getProperty("hms.db.url",
                    p.getProperty("db.url", "jdbc:mysql://localhost:3306/hms_db"));
            user = System.getProperty("hms.db.user",
                    p.getProperty("db.user", "root"));
            password = System.getProperty("hms.db.password",
                    p.getProperty("db.password", ""));
            Class.forName(p.getProperty("db.driver", "com.mysql.cj.jdbc.Driver"));
        } catch (Exception e) {
            throw new ExceptionInInitializerError("Could not load db.properties: " + e.getMessage());
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, user, password);
    }
}
