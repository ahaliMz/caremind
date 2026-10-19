-- CareMind Phase 9: Confusion Detection and Daily Summary Schema
-- Database: caremind
-- Character Set: utf8mb4

CREATE TABLE IF NOT EXISTS question_topics (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    care_space_id BIGINT NOT NULL,
    topic_name VARCHAR(150) NOT NULL,
    sample_question TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
    INDEX (care_space_id, topic_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS confusion_events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    care_space_id BIGINT NOT NULL,
    elderly_id BIGINT NOT NULL,
    topic_name VARCHAR(150) NOT NULL,
    question_count INT DEFAULT 3,
    status ENUM('Active', 'Acknowledged', 'Resolved') DEFAULT 'Active',
    details TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
    FOREIGN KEY (elderly_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX (care_space_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS daily_summaries (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    care_space_id BIGINT NOT NULL,
    elderly_id BIGINT NOT NULL,
    summary_date DATE NOT NULL,
    summary_text TEXT NOT NULL,
    doses_taken INT DEFAULT 0,
    doses_total INT DEFAULT 0,
    doses_late INT DEFAULT 0,
    confusion_count INT DEFAULT 0,
    sos_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (care_space_id, elderly_id, summary_date),
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
    FOREIGN KEY (elderly_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX (care_space_id, summary_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS behavior_analyses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    care_space_id BIGINT NOT NULL,
    elderly_id BIGINT NOT NULL,
    analysis_date DATE NOT NULL,
    confusion_score FLOAT DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
    FOREIGN KEY (elderly_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS ai_model_registry (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    model_name VARCHAR(100) NOT NULL,
    version VARCHAR(50) NOT NULL,
    task VARCHAR(100) NOT NULL,
    status ENUM('active', 'inactive', 'deprecated') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Initial registry seed
INSERT IGNORE INTO ai_model_registry (model_name, version, task, status) VALUES
('paraphrase-multilingual-MiniLM-L12-v2', '1.0.0', 'embeddings', 'active'),
('tfidf-logistic-regression', '1.0.0', 'intent_classification', 'active'),
('tfidf-random-forest', '1.0.0', 'category_classification', 'active'),
('bm25-cosine-hybrid', '1.0.0', 'grounded_retrieval', 'active'),
('confusion-topic-tracker', '1.0.0', 'confusion_detection', 'active');
