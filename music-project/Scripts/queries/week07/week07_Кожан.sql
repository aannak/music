-- 1. INSERT
-- Добавление нового тестового пользователя и трека

INSERT INTO users (username, email, password, birth_date, country, registration_date, subscription_id)
SELECT
    'Week 07 test user',
    'week07_test_user@example.com',
    'test_pass',
    '2000-01-01',
    'Россия',
    CURRENT_DATE,
    1
WHERE NOT EXISTS (
    SELECT 1 FROM users WHERE email = 'week07_test_user@example.com'
);

INSERT INTO tracks (title, duration_sec, track_number, explicit, play_count, album_id)
SELECT
    'Week 07 test track',
    210,
    99,
    FALSE,
    0,
    2
WHERE NOT EXISTS (
    SELECT 1 FROM tracks WHERE title IN ('Week 07 test track', 'Week 07 updated track')
);


-- 2. UPDATE
-- Изменение названия тестового трека и страны пользователя

UPDATE tracks
SET title = 'Week 07 updated track'
WHERE title = 'Week 07 test track'
  AND album_id = 2;

UPDATE users
SET country = 'Казахстан'
WHERE email = 'week07_test_user@example.com';


-- 3. DELETE
-- Удаление тестового трека и пользователя

DELETE FROM tracks
WHERE title = 'Week 07 updated track'
  AND album_id = 2;

DELETE FROM users
WHERE email = 'week07_test_user@example.com';


-- 4. TRANSACTION
-- Изменение количества прослушиваний с последующей отменой

BEGIN;

UPDATE tracks
SET play_count = COALESCE(play_count, 0) + 1
WHERE track_id = 1;

SELECT
    track_id,
    title,
    play_count
FROM tracks
WHERE track_id = 1;

ROLLBACK;

SELECT
    track_id,
    title,
    play_count
FROM tracks
WHERE track_id = 1;


-- 5. VIEW
-- Представление пользователей и их треков

CREATE OR REPLACE VIEW kozhan_user_tracks AS
SELECT
    u.user_id,
    u.username,
    u.country,
    t.track_id,
    t.title AS track_title,
    t.play_count
FROM users u
LEFT JOIN listens l
    ON u.user_id = l.user_id
LEFT JOIN tracks t
    ON l.track_id = t.track_id;


-- 6. VIEW
-- Представление активных пользователей

CREATE OR REPLACE VIEW kozhan_active_users AS
SELECT
    u.user_id,
    u.username,
    COUNT(l.listen_id) AS total_listens,
    MAX(t.title) AS last_track_title
FROM users u
LEFT JOIN listens l
    ON u.user_id = l.user_id
LEFT JOIN tracks t
    ON l.track_id = t.track_id
GROUP BY u.user_id, u.username;