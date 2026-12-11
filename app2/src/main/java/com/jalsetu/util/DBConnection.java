package com.jalsetu.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.sql.Connection;

/**
 * Database settings come from environment variables, so no password is stored in the code:
 *   JALSETU2_DB_PASSWORD  (required)
 *   JALSETU2_DB_USER      (default: root)
 *   JALSETU2_DB_URL       (default: jdbc:mysql://localhost:3306/jalsetu2)
 *
 * Connections are kept in a pool, so a page no longer waits to open a new MySQL connection for every query.
 */
public class DBConnection {

    private static final String URL = env("JALSETU2_DB_URL",
            "jdbc:mysql://localhost:3306/jalsetu2?sslMode=DISABLED&allowPublicKeyRetrieval=true");
    private static final String USER = env("JALSETU2_DB_USER", "root");
    private static final String PASSWORD = System.getenv("JALSETU2_DB_PASSWORD");

    private static volatile HikariDataSource pool;

    private DBConnection() {}

    private static HikariDataSource pool() {
        if (pool == null) {
            synchronized (DBConnection.class) {
                if (pool == null) {
                    HikariConfig c = new HikariConfig();
                    c.setDriverClassName("com.mysql.cj.jdbc.Driver");
                    c.setJdbcUrl(URL);
                    c.setUsername(USER);
                    c.setPassword(PASSWORD);
                    c.setPoolName("JalSetu2Pool");
                    c.setMaximumPoolSize(2);
                    c.setMinimumIdle(0);
                    c.setConnectionTimeout( 10000);
                    c.setIdleTimeout(60000);
                    pool = new HikariDataSource(c);

                }
            }
        }
        return pool;
    }

    /** Borrow a connection. Closing it (try-with-resources) returns it to the pool. */
    public static Connection getConnection() throws Exception {
        if (PASSWORD == null) {
            throw new IllegalStateException("JALSETU2_DB_PASSWORD is not set. Set it before starting Tomcat.");
        }
        return pool().getConnection();
    }

    public static void shutdown() {
        if (pool != null) pool.close();
    }

    private static String env(String key, String fallback) {
        String v = System.getenv(key);
        return (v == null || v.isBlank()) ? fallback : v;
    }
}
