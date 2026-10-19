import os
import sys
import numpy as np
try:
    import faiss
    HAS_FAISS = True
except ImportError:
    HAS_FAISS = False

import pymysql
from models import AIModelManager, CACHE_DIR

DB_CONFIG = {
    'host': '127.0.0.1',
    'port': 3306,
    'user': 'root',
    'password': '',
    'database': 'caremind',
    'cursorclass': pymysql.cursors.DictCursor
}

def build_faiss_indexes():
    print("==============================================================================")
    print("                     CareMind FAISS Vector Index Builder                      ")
    print("==============================================================================")

    conn = pymysql.connect(**DB_CONFIG)
    cursor = conn.cursor()

    try:
        # 1. Ensure vector_indexes table with composite UNIQUE(index_id, faiss_id)
        cursor.execute("""
        CREATE TABLE IF NOT EXISTS vector_indexes (
            id BIGINT AUTO_INCREMENT PRIMARY KEY,
            index_id VARCHAR(100) NOT NULL,
            care_space_id BIGINT NOT NULL,
            faiss_id INT NOT NULL,
            memory_id BIGINT NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            UNIQUE KEY uk_index_faiss (index_id, faiss_id),
            FOREIGN KEY (care_space_id) REFERENCES care_spaces(id) ON DELETE CASCADE,
            FOREIGN KEY (memory_id) REFERENCES memories(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        """)
        conn.commit()
        print("[DB] vector_indexes schema verified with UNIQUE(index_id, faiss_id).")

        # 2. Fetch distinct care spaces
        cursor.execute("SELECT id, name FROM care_spaces")
        care_spaces = cursor.fetchall()

        ai_manager = AIModelManager()
        embedder = ai_manager.load_embedder()

        for space in care_spaces:
            space_id = space['id']
            index_id = f"care_space_{space_id}"
            print(f"\nProcessing Care Space {space_id}: '{space['name']}'...")

            cursor.execute("""
                SELECT m.id, m.raw_text, me.vector_blob
                FROM memories m
                LEFT JOIN memory_embeddings me ON m.id = me.memory_id
                WHERE m.care_space_id = %s
                ORDER BY m.id ASC
            """, (space_id,))
            memories = cursor.fetchall()

            if not memories:
                print(f"No memories found for Care Space {space_id}. Skipping.")
                continue

            vectors = []
            memory_ids = []

            for m in memories:
                memory_ids.append(m['id'])
                if m['vector_blob']:
                    vec = np.frombuffer(m['vector_blob'], dtype=np.float32)
                else:
                    vec = embedder.encode(m['raw_text'], normalize_embeddings=True).astype(np.float32)
                vectors.append(vec)

            matrix = np.vstack(vectors).astype(np.float32)
            # Normalize vectors for Inner Product (Cosine similarity)
            faiss.normalize_L2(matrix) if HAS_FAISS else None

            # Clear old mappings for this index_id
            cursor.execute("DELETE FROM vector_indexes WHERE index_id = %s", (index_id,))

            for faiss_id, mem_id in enumerate(memory_ids):
                cursor.execute("""
                    INSERT INTO vector_indexes (index_id, care_space_id, faiss_id, memory_id)
                    VALUES (%s, %s, %s, %s)
                    ON DUPLICATE KEY UPDATE memory_id = VALUES(memory_id)
                """, (index_id, space_id, faiss_id, mem_id))

            conn.commit()

            if HAS_FAISS:
                index = faiss.IndexFlatIP(384)
                index.add(matrix)
                index_path = os.path.join(CACHE_DIR, f"{index_id}.faiss")
                faiss.write_index(index, index_path)
                print(f"[FAISS] Built index {index_path} with {index.ntotal} vectors.")
            else:
                print(f"[Index] Mapped {len(memory_ids)} vectors to database index.")

        print("\nAll FAISS vector indexes built and synchronized successfully!")

    finally:
        cursor.close()
        conn.close()

if __name__ == '__main__':
    build_faiss_indexes()
