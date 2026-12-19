package com.ares.shop.config;

import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.sql.Connection;
import java.util.List;

/**
 * Schema compatibility helper:
 * - On H2 (tests/legacy): widens legacy ENUM columns on orders.payment_method.
 * - On Microsoft SQL Server: ensures filtered unique indexes for nullable columns (allows multiple NULLs).
 */
@Component
public class PaymentSchemaRepair {
    private static final Logger log = LoggerFactory.getLogger(PaymentSchemaRepair.class);
    private final JdbcTemplate jdbc;

    public PaymentSchemaRepair(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @PostConstruct
    public void repairSchema() {
        String dbProduct = detectDbProduct();
        if (dbProduct.contains("sql server")) {
            ensureMssqlFilteredUniqueIndex("users", "google_id", "ux_users_google_id_notnull");
            ensureMssqlFilteredUniqueIndex("users", "facebook_id", "ux_users_facebook_id_notnull");
            ensureMssqlFilteredUniqueIndex("users", "garage_slug", "ux_users_garage_slug_notnull");
            ensureMssqlFilteredUniqueIndex("product", "sku", "ux_product_sku_notnull");
            try {
                jdbc.execute("IF OBJECT_ID(N'dbo.[auction]', N'U') IS NOT NULL " +
                        "AND COL_LENGTH(N'dbo.[auction]', N'stock_reserved') IS NOT NULL " +
                        "UPDATE dbo.[auction] SET [stock_reserved] = 0 WHERE [stock_reserved] IS NULL");
            } catch (Exception e) {
                log.debug("MSSQL auction.stock_reserved backfill skipped: {}", e.getMessage());
            }
            return;
        }
        if (dbProduct.contains("h2")) {
            repairLegacyH2PaymentMethodColumn();
        }
    }

    private String detectDbProduct() {
        DataSource ds = jdbc.getDataSource();
        if (ds == null) return "";
        try (Connection c = ds.getConnection()) {
            String name = c.getMetaData().getDatabaseProductName();
            return name == null ? "" : name.toLowerCase();
        } catch (Exception e) {
            return "";
        }
    }

    private void ensureMssqlFilteredUniqueIndex(String table, String column, String indexName) {
        try {
            String sql = "IF OBJECT_ID(N'dbo.[" + table + "]', N'U') IS NOT NULL " +
                    "AND COL_LENGTH(N'dbo.[" + table + "]', N'" + column + "') IS NOT NULL " +
                    "AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'" + indexName + "' AND object_id = OBJECT_ID(N'dbo.[" + table + "]')) " +
                    "CREATE UNIQUE NONCLUSTERED INDEX [" + indexName + "] ON dbo.[" + table + "] ([" + column + "]) WHERE [" + column + "] IS NOT NULL";
            jdbc.execute(sql);
        } catch (Exception e) {
            log.debug("MSSQL filtered index {} skipped: {}", indexName, e.getMessage());
        }
    }

    private void repairLegacyH2PaymentMethodColumn() {
        try {
            jdbc.execute("ALTER TABLE orders ALTER COLUMN payment_method VARCHAR(32)");
            log.info("Verified orders.payment_method column is VARCHAR(32)");
        } catch (Exception e) {
            log.debug("orders.payment_method alter skipped: {}", e.getMessage());
        }

        try {
            List<String> constraints = jdbc.queryForList(
                    "SELECT CONSTRAINT_NAME FROM INFORMATION_SCHEMA.CONSTRAINTS " +
                    "WHERE UPPER(TABLE_NAME) = 'ORDERS' AND CONSTRAINT_TYPE = 'CHECK' " +
                    "AND UPPER(CHECK_EXPRESSION) LIKE '%PAYMENT_METHOD%'",
                    String.class
            );
            for (String c : constraints) {
                if (c != null && c.matches("[A-Za-z0-9_]+")) {
                    jdbc.execute("ALTER TABLE orders DROP CONSTRAINT " + c);
                    log.info("Dropped legacy check constraint {} on orders.payment_method", c);
                }
            }
        } catch (Exception ignored) {
            // Non-H2 or already clean
        }
    }
}
