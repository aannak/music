
-- 1. INSERT
-- Добавление нового тестового плейлиста

INSERT INTO playlists (title, is_public, created_at, user_id)
SELECT
    'Week 07 test playlist',
    TRUE,
    CURRENT_DATE,
    1
WHERE NOT EXISTS (
    SELECT 1
    FROM playlists
    WHERE title IN (
        'Week 07 test playlist',
        'Week 07 updated playlist'
    )
);

-- 2. UPDATE
-- Изменение названия тестового плейлиста

UPDATE playlists
SET title = 'Week 07 updated playlist'
WHERE title = 'Week 07 test playlist'
  AND user_id = 1;


-- 3. DELETE
-- Удаление тестового плейлиста

DELETE FROM playlists
WHERE title = 'Week 07 updated playlist'
  AND user_id = 1;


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
-- Представление истории прослушиваний пользователей

CREATE OR REPLACE VIEW user_listening_history AS
SELECT
    u.user_id,
    u.username,
    l.listen_id,
    t.title AS track_title,
    l.listened_at,
    l.device,
    l.seconds_played
FROM users u
LEFT JOIN listens l
    ON u.user_id = l.user_id
LEFT JOIN tracks t
    ON l.track_id = t.track_id;


-- 6. VIEW
-- Представление музыкального каталога

CREATE OR REPLACE VIEW music_catalog AS
SELECT
    a.artist_id,
    a.name AS artist_name,
    a.country,
    al.album_id,
    al.title AS album_title,
    al.album_type,
    t.track_id,
    t.title AS track_title,
    t.duration_sec
FROM artists a
LEFT JOIN albums al
    ON a.artist_id = al.artist_id
LEFT JOIN tracks t
    ON al.album_id = t.album_id;
