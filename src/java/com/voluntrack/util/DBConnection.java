package com.voluntrack.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBConnection - satu tempat sahaja untuk sambung ke MySQL.
 * Tukar USERNAME / PASSWORD ikut MySQL dalam komputer kau.
 */
public class DBConnection {

    // URL: jdbc:mysql://hostname:port/nama_database
    private static final String URL = "jdbc:mysql://localhost:3306/voluntrack_db"
            + "?useSSL=false&serverTimezone=Asia/Kuala_Lumpur&allowPublicKeyRetrieval=true";
    private static final String USERNAME = "root";   // MySQL username
    private static final String PASSWORD = "";       // MySQL password (XAMPP/Laragon biasanya kosong)

    public static Connection createConnection() throws SQLException {
        try {
            // MySQL Connector/J 8.x  (kalau guna 5.x tukar ke "com.mysql.jdbc.Driver")
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver not found. Add mysql-connector-j JAR to Libraries.", e);
        }
        return DriverManager.getConnection(URL, USERNAME, PASSWORD);
    }
}
