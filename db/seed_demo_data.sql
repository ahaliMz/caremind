-- CareMind Phase 2: Seed Data
-- Database: caremind
-- Character Set: utf8mb4

INSERT INTO care_spaces (id, name) VALUES (1, 'Rahim Family');

-- hash for 'password123'
INSERT INTO users (id, email, password_hash, role, first_name, last_name) VALUES
(1, 'rahim@caremind.app', '$2b$10$5LR4WHpf/mCCSU5uI6EiOuC7gsF7rGGAkaUVcST3QGL62HjyReBN.', 'Elderly', 'Rahim', 'Uddin'),
(2, 'nira@caremind.app', '$2b$10$5LR4WHpf/mCCSU5uI6EiOuC7gsF7rGGAkaUVcST3QGL62HjyReBN.', 'Caregiver', 'Nira', 'Rahman'),
(3, 'dr.kamal@caremind.app', '$2b$10$5LR4WHpf/mCCSU5uI6EiOuC7gsF7rGGAkaUVcST3QGL62HjyReBN.', 'Doctor', 'Kamal', 'Hossain'),
(4, 'admin@caremind.app', '$2b$10$5LR4WHpf/mCCSU5uI6EiOuC7gsF7rGGAkaUVcST3QGL62HjyReBN.', 'Admin', 'System', 'Admin');

-- Memberships (admin is not a member)
INSERT INTO care_space_members (care_space_id, user_id) VALUES
(1, 1),
(1, 2),
(1, 3);

INSERT INTO elderly_profiles (user_id, care_space_id, care_level) VALUES
(1, 1, 'Needs Reminder');

-- Medicines
INSERT INTO medicines (id, care_space_id, elderly_id, name, dosage, instructions) VALUES
(1, 1, 1, 'Napa Extra', '500mg', 'Take after food'),
(2, 1, 1, 'Amlodipine', '5mg', 'Take in the morning'),
(3, 1, 1, 'Metformin', '500mg', 'Take with dinner');

-- Schedules
INSERT INTO medicine_schedules (id, medicine_id, time_of_day) VALUES
(1, 1, '08:00:00'),
(2, 2, '09:00:00'),
(3, 3, '20:00:00');

-- Logs (Today mix of Taken and Pending)
INSERT INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status) VALUES
(1, 1, CONCAT(CURDATE(), ' 08:00:00'), 'Taken'),
(1, 2, CONCAT(CURDATE(), ' 09:00:00'), 'Pending'),
(1, 3, CONCAT(CURDATE(), ' 20:00:00'), 'Pending');

-- Memories (Bangla+English mix)
INSERT INTO memories (id, care_space_id, created_by, raw_text, category, extraction_status) VALUES
(1, 1, 1, 'মেয়ে চশমা ড্রয়ারে রেখেছে', 'Object Location', 'completed'),
(2, 1, 1, 'Hospital report is in the blue folder', 'Document Location', 'completed'),
(3, 1, 1, 'Son will visit on Friday', 'Person', 'completed'),
(4, 1, 1, 'My doctor name is Dr. Kamal', 'Person', 'completed'),
(5, 1, 1, 'ওষুধ খাওয়ার পর একটু বিশ্রাম নিতে হবে', 'Instruction', 'completed');

-- People and Entities for those memories
INSERT INTO people (id, care_space_id, name, relationship) VALUES
(1, 1, 'Nira', 'Daughter'),
(2, 1, 'Kamal', 'Doctor');

INSERT INTO memory_people (memory_id, person_id) VALUES
(1, 1),
(3, 1),
(4, 2);

INSERT INTO memory_entities (memory_id, entity_name, entity_type) VALUES
(1, 'চশমা', 'Object'),
(1, 'ড্রয়ার', 'Location'),
(2, 'Hospital report', 'Document'),
(2, 'blue folder', 'Location');
