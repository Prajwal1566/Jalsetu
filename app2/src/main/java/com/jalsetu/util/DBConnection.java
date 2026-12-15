package com.jalsetu.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.flywaydb.core.Flyway;

import java.net.URI;
import java.net.URISyntaxException;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;

/** Pools connections to Render Postgres via DATABASE_URL or to MySQL via JALSETU2_DB_* variables. */
public class DBConnection {

    private static final String POSTGRES_URL = env("DATABASE_URL", null);
    private static volatile HikariDataSource pool;

    private DBConnection() {}

    public static boolean usesPostgres() {
        return POSTGRES_URL != null;
    }

    static void initialize() {
        if (usesPostgres()) pool();
    }

    private static HikariDataSource pool() {
        if (pool == null) {
            synchronized (DBConnection.class) {
                if (pool == null) {
                    pool = createPool();
                }
            }
        }
        return pool;
    }

    private static HikariDataSource createPool() {
        HikariConfig config = new HikariConfig();
        if (usesPostgres()) {
            configurePostgres(config);
        } else {
            String password = System.getenv("JALSETU2_DB_PASSWORD");
            if (password == null) {
                throw new IllegalStateException("JALSETU2_DB_PASSWORD is not set. Set it before starting Tomcat.");
            }
            config.setDriverClassName("com.mysql.cj.jdbc.Driver");
            config.setJdbcUrl(env("JALSETU2_DB_URL",
                    "jdbc:mysql://localhost:3306/jalsetu2?sslMode=DISABLED&allowPublicKeyRetrieval=true"));
            config.setUsername(env("JALSETU2_DB_USER", "root"));
            config.setPassword(password);
        }
        config.setPoolName("JalSetu2Pool");
        config.setMaximumPoolSize(2);
        config.setMinimumIdle(0);
        config.setConnectionTimeout(10000);
        config.setIdleTimeout(60000);

        HikariDataSource dataSource = new HikariDataSource(config);
        try {
            if (usesPostgres()) {
                Flyway.configure(DBConnection.class.getClassLoader()).dataSource(dataSource).load().migrate();
            }
            return dataSource;
        } catch (RuntimeException e) {
            dataSource.close();
            throw e;
        }
    }

    private static void configurePostgres(HikariConfig config) {
        String invalidUrl = "DATABASE_URL must be a PostgreSQL URL with a username, password, host and database.";
        URI uri;
        try {
            uri = new URI(POSTGRES_URL);
        } catch (URISyntaxException e) {
            // The parser exception includes the original URL and its credentials.
            throw new IllegalArgumentException(invalidUrl);
        }
        String scheme = uri.getScheme();
        String path = uri.getRawPath();
        String userInfo = uri.getRawUserInfo();
        if (!("postgresql".equals(scheme) || "postgres".equals(scheme)) || uri.getHost() == null
                || path == null || path.length() <= 1 || userInfo == null || uri.getRawFragment() != null) {
            throw new IllegalArgumentException(invalidUrl);
        }
        String[] credentials = userInfo.split(":", 2);
        if (credentials.length != 2 || credentials[0].isEmpty() || credentials[1].isEmpty()) {
            throw new IllegalArgumentException(invalidUrl);
        }

        String port = uri.getPort() == -1 ? "" : ":" + uri.getPort();
        String query = uri.getRawQuery() == null ? "" : "?" + uri.getRawQuery();
        config.setDriverClassName("org.postgresql.Driver");
        config.setJdbcUrl("jdbc:postgresql://" + uri.getHost() + port + path + query);
        config.setUsername(decodeCredential(credentials[0]));
        config.setPassword(decodeCredential(credentials[1]));
    }

    private static String decodeCredential(String value) {
        return URLDecoder.decode(value.replace("+", "%2B"), StandardCharsets.UTF_8);
    }

    /** Borrow a connection. Closing it (try-with-resources) returns it to the pool. */
    public static Connection getConnection() throws Exception {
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
