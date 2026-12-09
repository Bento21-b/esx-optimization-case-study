-- [ISSUE #3] Missing composite index on (identifier, created_at)
-- Queries filtering by identifier & sorting by created_at cause full table scans
-- once the log table grows past tens of thousands of rows.

CREATE TABLE IF NOT EXISTS `kuro_farm_sales_log` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `item_name` VARCHAR(50) NOT NULL,
    `amount` INT NOT NULL,
    `total_price` INT NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
