-- CareMind Phase 8: AI Question and Match Schema
-- Database: caremind
-- Character Set: utf8mb4

CREATE TABLE IF NOT EXISTS ai_questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    care_space_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    question_text TEXT NOT NULL,
    intent VARCHAR(50) DEFAULT 'question',
    answer_text TEXT,
    is_grounded TINYINT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX (care_space_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS ai_question_matches (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    question_id BIGINT NOT NULL,
    memory_id BIGINT NOT NULL,
    bm25_score FLOAT DEFAULT 0,
    cosine_score FLOAT DEFAULT 0,
    retrieved_by ENUM('BM25', 'FAISS', 'Both') DEFAULT 'BM25',
    hybrid_score FLOAT DEFAULT 0,
    rank_position INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES ai_questions(id) ON DELETE CASCADE,
    FOREIGN KEY (memory_id) REFERENCES memories(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
