-- হিসাব খাতা (Hishab Khata) - MySQL Database Schema
-- Compatible with MySQL 5.7+, MySQL 8.0+, and MariaDB (cPanel / phpMyAdmin)

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS `hk_settings` (
  `id` INT NOT NULL PRIMARY KEY DEFAULT 1,
  `workspace_name` VARCHAR(150) NOT NULL DEFAULT 'হিসাব খাতা',
  `custom_logo_url` MEDIUMTEXT NULL,
  `google_client_id` VARCHAR(255) NOT NULL DEFAULT '',
  `initial_capital` DECIMAL(15,2) NOT NULL DEFAULT 500000.00,
  `admin_calculator_json` LONGTEXT NULL,
  `sms_enabled` TINYINT(1) NOT NULL DEFAULT 1,
  `sms_capture_expenses` TINYINT(1) NOT NULL DEFAULT 0,
  `sms_webhook_token` VARCHAR(64) NOT NULL DEFAULT 'hk_live_sms_token_2026',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_users` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `uid` VARCHAR(32) NOT NULL DEFAULT 'UID-1000',
  `name` VARCHAR(120) NOT NULL,
  `username` VARCHAR(80) NOT NULL UNIQUE,
  `phone` VARCHAR(30) NOT NULL DEFAULT '',
  `email` VARCHAR(150) NOT NULL DEFAULT '',
  `auth_provider` ENUM('local', 'google') NOT NULL DEFAULT 'local',
  `password_hash` VARCHAR(255) NOT NULL,
  `display_password` VARCHAR(255) NOT NULL DEFAULT '••••••••',
  `role` ENUM('super_admin', 'admin', 'moderator') NOT NULL DEFAULT 'moderator',
  `role_level` TINYINT NOT NULL DEFAULT 1,
  `status` ENUM('active', 'pending', 'inactive') NOT NULL DEFAULT 'pending',
  `permissions_json` TEXT NOT NULL,
  `avatar_url` MEDIUMTEXT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_accounts` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `name` VARCHAR(120) NOT NULL,
  `type` ENUM('cash', 'bkash', 'nagad', 'rocket', 'bank', 'other') NOT NULL DEFAULT 'cash',
  `account_number` VARCHAR(80) NOT NULL DEFAULT '',
  `initial_balance` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `current_balance` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_transactions` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `type` ENUM('cash_in', 'cash_out', 'transfer', 'investment') NOT NULL,
  `account_id` VARCHAR(64) NOT NULL,
  `to_account_id` VARCHAR(64) NULL,
  `amount` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `party_name` VARCHAR(150) NOT NULL DEFAULT '',
  `party_phone` VARCHAR(30) NOT NULL DEFAULT '',
  `category` VARCHAR(120) NOT NULL DEFAULT 'সাধারণ',
  `trx_id` VARCHAR(80) NOT NULL DEFAULT '',
  `note` TEXT NULL,
  `tx_date` VARCHAR(32) NOT NULL,
  `is_checked` TINYINT(1) NOT NULL DEFAULT 0,
  `is_deleted` TINYINT(1) NOT NULL DEFAULT 0,
  `deleted_at` DATETIME NULL,
  `source` ENUM('manual', 'auto_sms') NOT NULL DEFAULT 'manual',
  `created_by_id` VARCHAR(64) NOT NULL DEFAULT 'usr_super_admin',
  `created_by_name` VARCHAR(120) NOT NULL DEFAULT 'প্রধান অ্যাডমিন',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_tx_date` (`tx_date`),
  INDEX `idx_tx_deleted` (`is_deleted`),
  INDEX `idx_tx_trx` (`trx_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_sms_logs` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `sender` VARCHAR(100) NOT NULL,
  `message` TEXT NOT NULL,
  `message_hash` VARCHAR(64) NOT NULL,
  `provider` VARCHAR(32) NOT NULL DEFAULT 'other',
  `trx_id` VARCHAR(80) NOT NULL DEFAULT '',
  `amount` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `type` ENUM('cash_in', 'cash_out') NOT NULL DEFAULT 'cash_in',
  `status` ENUM('recorded', 'duplicate_skipped', 'expense_ignored', 'parse_failed') NOT NULL DEFAULT 'recorded',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_sms_hash` (`message_hash`),
  INDEX `idx_sms_trx` (`trx_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_calc_history` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `calc_date` VARCHAR(16) NOT NULL UNIQUE,
  `title` VARCHAR(160) NOT NULL DEFAULT 'Bank & Expense Calculation Sheet',
  `rows_json` LONGTEXT NOT NULL,
  `total_accounts` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `total_expense` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `net_balance` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_investments` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `amount` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  `type` ENUM('set', 'add', 'withdraw') NOT NULL DEFAULT 'add',
  `note` VARCHAR(255) NOT NULL DEFAULT '',
  `created_by_id` VARCHAR(64) NOT NULL DEFAULT 'usr_super_admin',
  `created_by_name` VARCHAR(120) NOT NULL DEFAULT 'প্রধান অ্যাডমিন',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_logs` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `user_id` VARCHAR(64) NOT NULL,
  `user_name` VARCHAR(120) NOT NULL,
  `action` VARCHAR(64) NOT NULL,
  `details` TEXT NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_password_resets` (
  `email` VARCHAR(150) NOT NULL PRIMARY KEY,
  `user_id` VARCHAR(64) NOT NULL,
  `otp_hash` VARCHAR(64) NOT NULL,
  `reset_token` VARCHAR(64) NOT NULL DEFAULT '',
  `attempts` TINYINT NOT NULL DEFAULT 0,
  `verified` TINYINT(1) NOT NULL DEFAULT 0,
  `expires_at` DATETIME NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hk_profile_requests` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `user_id` VARCHAR(64) NOT NULL,
  `user_uid` VARCHAR(32) NOT NULL,
  `user_name` VARCHAR(120) NOT NULL,
  `user_role` VARCHAR(32) NOT NULL DEFAULT 'moderator',
  `field_name` ENUM('phone', 'email') NOT NULL,
  `current_value` VARCHAR(150) NOT NULL DEFAULT '',
  `requested_value` VARCHAR(150) NOT NULL,
  `reason` TEXT NOT NULL,
  `document_name` VARCHAR(180) NOT NULL DEFAULT '',
  `document_data_url` MEDIUMTEXT NOT NULL,
  `status` ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
  `rejection_note` TEXT NULL,
  `reviewed_by` VARCHAR(120) NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `reviewed_at` DATETIME NULL,
  INDEX `idx_pcr_user` (`user_id`),
  INDEX `idx_pcr_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `hk_settings` (`id`, `workspace_name`, `initial_capital`, `admin_calculator_json`, `sms_enabled`, `sms_capture_expenses`, `sms_webhook_token`) VALUES
(1, 'হিসাব খাতা', 500000.00, '{"rows":[{"id":"calc_1","label":"ডাচ-বাংলা ব্যাংক রিজার্ভ","amount":193429,"kind":"asset","note":"চলতি হিসাব"},{"id":"calc_2","label":"মাসিক স্টাফ ও অফিস খরচ","amount":23139,"kind":"expense","note":"চলতি হিসাব"}]}', 1, 0, 'hk_live_sms_token_2026')
ON DUPLICATE KEY UPDATE `workspace_name` = VALUES(`workspace_name`);

INSERT IGNORE INTO `hk_users` (`id`, `uid`, `name`, `username`, `phone`, `email`, `auth_provider`, `password_hash`, `display_password`, `role`, `role_level`, `status`, `permissions_json`) VALUES
('usr_super_admin', 'UID-1000', 'MD. ABUL BASHAR', 'bashar', '01700000001', '1brand55555@gmail.com', 'local', '1f64d0f18cd7fe8e3dabcabcc38bf6a854c788a9037161d44f39ed466a19e14b', '••••••••', 'super_admin', 3, 'active', '{"canCashIn":true,"canCashOut":true,"canTransfer":true,"canEditDelete":true,"canManageCapital":true,"canManageAccounts":true,"canViewReports":true,"canViewProfitLoss":true}'),
('usr_admin_1', 'UID-1001', 'ম্যানেজার করিম', 'manager', '01800000002', 'manager@hishabkhata.local', 'local', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '••••••••', 'admin', 2, 'active', '{"canCashIn":true,"canCashOut":true,"canTransfer":true,"canEditDelete":true,"canManageCapital":false,"canManageAccounts":true,"canViewReports":true,"canViewProfitLoss":true}'),
('usr_mod_1', 'UID-1002', 'আশিকুজ্জামান ইমন', 'staff', '01900000003', 'emon@hishabkhata.local', 'local', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '••••••••', 'moderator', 1, 'active', '{"canCashIn":true,"canCashOut":false,"canTransfer":false,"canEditDelete":false,"canManageCapital":false,"canManageAccounts":false,"canViewReports":true,"canViewProfitLoss":false}');

INSERT IGNORE INTO `hk_accounts` (`id`, `name`, `type`, `account_number`, `initial_balance`, `current_balance`) VALUES
('cash_main', 'হাতে নগদ ক্যাশবাক্স', 'cash', 'CASH-01', 150000.00, 141500.00),
('bkash_merchant', 'বিকাশ মার্চেন্ট', 'bkash', '01711-000111', 85000.00, 94500.00),
('nagad_agent', 'নগদ এজেন্ট', 'nagad', '01812-000222', 65000.00, 83200.00),
('rocket_personal', 'রকেট অ্যাকাউন্ট', 'rocket', '01913-000333', 35000.00, 35000.00),
('bank_dbbl', 'ডাচ-বাংলা ব্যাংক', 'bank', '110-200-445588', 220000.00, 223000.00);

INSERT IGNORE INTO `hk_transactions` (`id`, `type`, `account_id`, `to_account_id`, `amount`, `party_name`, `party_phone`, `category`, `trx_id`, `note`, `tx_date`, `is_checked`, `created_by_id`, `created_by_name`) VALUES
('tx_1001', 'cash_in', 'bkash_merchant', NULL, 24500.00, 'রহিম এন্টারপ্রাইজ', '01715223344', 'বিক্রয় আদায়', 'BKS8A92K10', 'দৈনিক পাইকারি বিল পরিশোধ', DATE_FORMAT(NOW(), '%Y-%m-%dT10:15'), 1, 'usr_super_admin', 'MD. ABUL BASHAR'),
('tx_1002', 'cash_out', 'cash_main', NULL, 8500.00, 'সাপ্লায়ার করিম', '01819556677', 'মালামাল ক্রয়', 'INV-409', 'নগদ ক্রয় ও ডেলিভারি খরচ', DATE_FORMAT(NOW(), '%Y-%m-%dT11:40'), 1, 'usr_super_admin', 'MD. ABUL BASHAR'),
('tx_1003', 'transfer', 'bkash_merchant', 'bank_dbbl', 15000.00, 'অভ্যন্তরীণ সেটেলমেন্ট', '', 'অভ্যন্তরীণ স্থানান্তর', 'TRN-8821', 'বিকাশ থেকে ব্যাংকে ফান্ড ট্রান্সফার', DATE_FORMAT(NOW(), '%Y-%m-%dT12:50'), 0, 'usr_super_admin', 'MD. ABUL BASHAR');

INSERT IGNORE INTO `hk_calc_history` (`id`, `calc_date`, `title`, `rows_json`, `total_accounts`, `total_expense`, `net_balance`) VALUES
('day_1', DATE_FORMAT(NOW(), '%Y-%m-%d'), 'Bank & Expense Calculation Sheet', '[{"id":"calc_1","label":"ডাচ-বাংলা ব্যাংক রিজার্ভ","amount":193429,"kind":"asset","note":"চলতি হিসাব"},{"id":"calc_2","label":"মাসিক স্টাফ ও অফিস খরচ","amount":23139,"kind":"expense","note":"চলতি হিসাব"}]', 193429.00, 23139.00, 170290.00);

SET FOREIGN_KEY_CHECKS = 1;
