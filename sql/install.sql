CREATE TABLE IF NOT EXISTS `liveinvader_ads` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(60) NOT NULL,
    `player_name` VARCHAR(50) NOT NULL DEFAULT 'Unbekannt',
    `phone_number` VARCHAR(20) DEFAULT NULL,
    `category` VARCHAR(50) NOT NULL,
    `title` VARCHAR(100) NOT NULL,
    `message` VARCHAR(500) NOT NULL,
    `duration` INT(11) NOT NULL DEFAULT 15,
    `price` INT(11) NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `expires_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `active` TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (`id`),
    INDEX `idx_active_expires` (`active`, `expires_at`),
    INDEX `idx_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
