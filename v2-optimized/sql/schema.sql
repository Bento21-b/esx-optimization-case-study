-- [FIX #3] Optimized Schema with Composite Index for O(log N) lookups
-- Eliminates full table scans when aggregating or querying player sales history.

CREATE TABLE IF NOT EXISTS `kuro_farm_sales_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `item_name` VARCHAR(50) NOT NULL,
    `amount` SMALLINT UNSIGNED NOT NULL,
    `total_price` INT UNSIGNED NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_identifier_created` (`identifier`, `created_at` DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
