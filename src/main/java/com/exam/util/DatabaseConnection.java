package com.exam.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.Properties;

public class DatabaseConnection {
    private static HikariDataSource dataSource;

    static {
        try {
            // Load db.properties
            Properties props = new Properties();
            try (InputStream input = DatabaseConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (input == null) {
                    throw new RuntimeException("Unable to find db.properties in resources");
                }
                props.load(input);
            }

            String url = props.getProperty("db.url");
            String username = props.getProperty("db.username");
            String password = props.getProperty("db.password");
            int maxPoolSize = Integer.parseInt(props.getProperty("db.pool.maxSize", "10"));
            long idleTimeout = Long.parseLong(props.getProperty("db.pool.idleTimeout", "300000"));
            long connTimeout = Long.parseLong(props.getProperty("db.pool.connectionTimeout", "20000"));

            // Auto-initialize the database by first connecting to mysql server generally
            initializeDatabase(url, username, password);

            // Configure HikariCP connection pool
            HikariConfig config = new HikariConfig();
            config.setDriverClassName("com.mysql.cj.jdbc.Driver");
            config.setJdbcUrl(url);
            config.setUsername(username);
            config.setPassword(password);
            config.setMaximumPoolSize(maxPoolSize);
            config.setIdleTimeout(idleTimeout);
            config.setConnectionTimeout(connTimeout);
            
            // Performance optimizations for MySQL
            config.addDataSourceProperty("cachePrepStmts", "true");
            config.addDataSourceProperty("prepStmtCacheSize", "250");
            config.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
            config.addDataSourceProperty("useServerPrepStmts", "true");

            dataSource = new HikariDataSource(config);
            System.out.println("HikariCP Connection pool successfully initialized.");
        } catch (Exception e) {
            e.printStackTrace();
            throw new ExceptionInInitializerError("Database pool initialization failed: " + e.getMessage());
        }
    }

    private static void initializeDatabase(String fullUrl, String username, String password) {
        // We extract base URL to connect to the MySQL server (without database name) to ensure the DB itself exists
        try {
            String baseUrl = "jdbc:mysql://localhost:3306/?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
            if (fullUrl.contains("://") && fullUrl.contains("/index")) {
                // simple extraction
            }
            
            // Register MySQL Driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connect to server
            try (Connection conn = DriverManager.getConnection(baseUrl, username, password);
                 Statement stmt = conn.createStatement()) {
                
                // Create database if not exists
                stmt.execute("CREATE DATABASE IF NOT EXISTS exam_system;");
                System.out.println("Database 'exam_system' checked/created successfully.");
            }

            // Now connect to the exam_system database and execute schema.sql if tables are not initialized
            try (Connection conn = DriverManager.getConnection(fullUrl, username, password)) {
                // Check if user table exists
                boolean schemaInitialized = false;
                try (Statement stmt = conn.createStatement()) {
                    stmt.executeQuery("SELECT 1 FROM users LIMIT 1");
                    schemaInitialized = true;
                    System.out.println("Database schema is already initialized. Skipping SQL import.");
                } catch (Exception e) {
                    System.out.println("Database schema not initialized. Initializing schema...");
                }

                if (!schemaInitialized) {
                    // Load schema.sql contents
                    // Path to schema.sql relative to the project root is schema.sql
                    String schemaSql = "";
                    java.io.File file = new java.io.File("schema.sql");
                    if (file.exists()) {
                        schemaSql = new String(Files.readAllBytes(Paths.get("schema.sql")), "UTF-8");
                    } else {
                        // try classloader just in case
                        try (InputStream is = DatabaseConnection.class.getClassLoader().getResourceAsStream("schema.sql")) {
                            if (is != null) {
                                BufferedReader reader = new BufferedReader(new InputStreamReader(is, "UTF-8"));
                                StringBuilder sb = new StringBuilder();
                                String line;
                                while ((line = reader.readLine()) != null) {
                                    sb.append(line).append("\n");
                                }
                                schemaSql = sb.toString();
                            }
                        }
                    }

                    if (schemaSql.isEmpty()) {
                        System.err.println("WARNING: schema.sql could not be found or loaded!");
                        return;
                    }

                    // Split statements by semicolon and execute (handling comments and multi-line commands basic parsing)
                    try (Statement stmt = conn.createStatement()) {
                        String[] statements = schemaSql.split(";");
                        conn.setAutoCommit(false);
                        for (String sql : statements) {
                            String trimmed = sql.trim();
                            if (trimmed.isEmpty()) continue;

                            // Strip comments line by line
                            StringBuilder cleanSql = new StringBuilder();
                            for (String line : trimmed.split("\n")) {
                                String l = line.trim();
                                if (!l.startsWith("--") && !l.startsWith("#")) {
                                    cleanSql.append(line).append("\n");
                                }
                            }

                            String finalSql = cleanSql.toString().trim();
                            if (!finalSql.isEmpty()) {
                                stmt.execute(finalSql);
                            }
                        }
                        conn.commit();
                        System.out.println("schema.sql executed successfully. Database is now fully populated.");
                    } catch (Exception e) {
                        conn.rollback();
                        System.err.println("Error executing schema.sql: " + e.getMessage());
                        e.printStackTrace();
                    }
                    
                }
                
                // --- Safe Schema Updates for Existing Databases ---
                System.out.println("Checking and applying any schema updates...");
                try (Statement stmt = conn.createStatement()) {
                    // Update users table
                    try {
                        stmt.execute("ALTER TABLE users ADD COLUMN status VARCHAR(20) DEFAULT 'ACTIVE'");
                        System.out.println("Added 'status' column to 'users' table.");
                    } catch (Exception e) {
                        // Ignore if column already exists
                    }

                    // Update exams table
                    try {
                        stmt.execute("ALTER TABLE exams ADD COLUMN status VARCHAR(20) DEFAULT 'ACTIVE'");
                        System.out.println("Added 'status' column to 'exams' table.");
                    } catch (Exception e) { }
                    
                    try {
                        stmt.execute("ALTER TABLE exams ADD COLUMN start_time TIMESTAMP NULL");
                        System.out.println("Added 'start_time' column to 'exams' table.");
                    } catch (Exception e) { }
                    
                    try {
                        stmt.execute("ALTER TABLE exams ADD COLUMN end_time TIMESTAMP NULL");
                        System.out.println("Added 'end_time' column to 'exams' table.");
                    } catch (Exception e) { }
                } catch (Exception e) {
                    System.err.println("Error applying schema updates: " + e.getMessage());
                }

            }

        } catch (Exception e) {
            System.err.println("Database auto-initialization error: " + e.getMessage());
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws java.sql.SQLException {
        if (dataSource == null) {
            throw new java.sql.SQLException("DataSource is not initialized.");
        }
        return dataSource.getConnection();
    }

    public static void close() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
        }
    }
}
