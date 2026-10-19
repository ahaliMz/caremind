-- CareMind Phase 10: Doctor & Admin Schema
-- Database: caremind
-- Character Set: utf8mb4

-- 1. Ensure users has is_active flag for admin disable
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;

-- 2. Doctor Notes
CREATE TABLE IF NOT EXISTS doctor_notes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    care_space_id BIGINT NOT NULL,
    doctor_id BIGINT NOT NULL,
    elderly_id BIGINT NOT NULL,
    note_text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (elderly_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX (care_space_id, elderly_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Reports
CREATE TABLE IF NOT EXISTS reports (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    care_space_id BIGINT NOT NULL,
    generated_by BIGINT NOT NULL,
    report_type ENUM('Adherence', 'Confusion', 'Clinical Summary', 'Comprehensive') NOT NULL,
    report_data JSON,
    file_path VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
    FOREIGN KEY (generated_by) REFERENCES users(id) ON DELETE CASCADE,
    INDEX (care_space_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. AI Prompt Templates (NLG & response templates - strictly bounded, no freeform LLM prompts)
CREATE TABLE IF NOT EXISTS ai_prompt_templates (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    template_key VARCHAR(100) UNIQUE NOT NULL,
    description VARCHAR(255),
    template_text TEXT NOT NULL,
    category ENUM('NLG', 'Summary', 'Abstention', 'Confusion') DEFAULT 'NLG',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed default templates
INSERT IGNORE INTO ai_prompt_templates (template_key, description, template_text, category) VALUES
('location_found', 'Found memory object location', '{object} রাখা আছে {location}-এ। {person} রেখেছিলেন।', 'NLG'),
('location_abstain', 'Honest abstention when location not found', 'এই তথ্য আমার কাছে নেই। নতুন করে বলে রাখুন।', 'Abstention'),
('medicine_taken', 'Confirmation of dose taken', '{elderly} {medicine} খেয়েছেন।', 'NLG'),
('daily_summary_base', 'Daily care overview', 'আজ {total}টির মধ্যে {taken}টি ওষুধ সম্পন্ন হয়েছে। {late_info} {confusion_info}', 'Summary');

-- 5. System Logs
CREATE TABLE IF NOT EXISTS system_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    level ENUM('info', 'warn', 'error', 'debug') DEFAULT 'info',
    source VARCHAR(100) NOT NULL,
    message TEXT NOT NULL,
    meta JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (level, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Audit Logs
CREATE TABLE IF NOT EXISTS audit_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    admin_id BIGINT NOT NULL,
    action VARCHAR(100) NOT NULL,
    target_type VARCHAR(100) NOT NULL,
    target_id BIGINT,
    details JSON,
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX (admin_id, action, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Issue Reports
CREATE TABLE IF NOT EXISTS issue_reports (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    care_space_id BIGINT,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    status ENUM('Open', 'In Progress', 'Resolved', 'Closed') DEFAULT 'Open',
    priority ENUM('Low', 'Medium', 'High', 'Critical') DEFAULT 'Medium',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE SET NULL,
    INDEX (status, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
