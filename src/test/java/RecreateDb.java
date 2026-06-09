import java.io.File;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class RecreateDb {
    public static void main(String[] args) {
        String baseUrl = "jdbc:mysql://localhost:3306/?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
        String fullUrl = "jdbc:mysql://localhost:3306/exam_system?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
        String username = "root";
        String password = "root";

        System.out.println("Recreating MySQL database from scratch program...");
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // 1. Connect to MySQL server and drop existing database to ensure clean schema rebuild
            try (Connection conn = DriverManager.getConnection(baseUrl, username, password);
                 Statement stmt = conn.createStatement()) {
                stmt.execute("DROP DATABASE IF EXISTS exam_system;");
                stmt.execute("CREATE DATABASE exam_system;");
                System.out.println("Database 'exam_system' dropped and recreated successfully.");
            }

            // 2. Connect to exam_system and execute the new schema.sql
            try (Connection conn = DriverManager.getConnection(fullUrl, username, password)) {
                String schemaSql = "";
                File file = new File("schema.sql");
                if (file.exists()) {
                    schemaSql = new String(Files.readAllBytes(Paths.get("schema.sql")), "UTF-8");
                } else {
                    System.err.println("schema.sql file NOT found!");
                    return;
                }

                try (Statement stmt = conn.createStatement()) {
                    String[] statements = schemaSql.split(";");
                    conn.setAutoCommit(false);
                    int count = 0;
                    for (String sql : statements) {
                        String trimmed = sql.trim();
                        if (trimmed.isEmpty()) continue;
                        
                        // Clean up comments
                        StringBuilder cleanSql = new StringBuilder();
                        for (String line : trimmed.split("\n")) {
                            String l = line.trim();
                            if (!l.startsWith("--") && !l.startsWith("#")) {
                                cleanSql.append(line).append("\n");
                            }
                        }
                        
                        String finalSql = cleanSql.toString().trim();
                        if (finalSql.isEmpty()) continue;
                        
                        try {
                            System.out.println("Executing SQL (" + finalSql.substring(0, Math.min(finalSql.length(), 40)) + "...):");
                            stmt.execute(finalSql);
                            System.out.println("  -> SUCCESS");
                            count++;
                        } catch (Exception ex) {
                            System.err.println("  -> FAILED: " + ex.getMessage());
                            System.err.println("  -> SQL was:\n" + finalSql);
                            throw ex;
                        }
                    }
                    conn.commit();
                    System.out.println("Successfully executed " + count + " SQL statements from schema.sql.");
                } catch (Exception e) {
                    conn.rollback();
                    System.err.println("Error executing SQL script: " + e.getMessage());
                    e.printStackTrace();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
