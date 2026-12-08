-- 1. INSERT
-- Добавление нового тестового артиста и альбома

INSERT INTO artists (name, country, formed_year, bio)
SELECT
    'Week 07 test artist',
    'Россия',
    2024,
    'Тестовый артист для недели 07'
WHERE NOT EXISTS (
    SELECT 1 FROM artists WHERE name IN ('Week 07 test artist', 'Week 07 updated artist')
);

INSERT INTO albums (title, release_date, album_type, artist_id)
SELECT
    'Week 07 test album',
    CURRENT_DATE,
    'Studio',
    a.artist_id
FROM artists a
WHERE a.name = 'Week 07 test artist'
  AND NOT EXISTS (
      SELECT 1 FROM albums WHERE title IN ('Week 07 test album', 'Week 07 updated album')
  );


-- 2. UPDATE
-- Изменение названия тестового альбома и биографии артиста

UPDATE albums
SET title = 'Week 07 updated album'
WHERE title = 'Week 07 test album';

UPDATE artists
SET bio = 'Обновлённая биография'
WHERE name = 'Week 07 test artist';


-- 3. DELETE
-- Удаление тестового альбома и артиста

DELETE FROM albums
WHERE title = 'Week 07 updated album';

DELETE FROM artists
WHERE name = 'Week 07 test artist';


-- 4. TRANSACTION
-- Изменение года основания артиста с последующей отменой

BEGIN;

UPDATE artists
SET formed_year = formed_year + 1
WHERE artist_id = 1;

SELECT
    artist_id,
    name,
    formed_year
FROM artists
WHERE artist_id = 1;

ROLLBACK;

SELECT
    artist_id,
    name,
    formed_year
FROM artists
WHERE artist_id = 1;


-- 5. VIEW
-- Представление артистов и их альбомов

CREATE OR REPLACE VIEW kuchinskaya_artist_albums AS
SELECT
    a.artist_id,
    a.name AS artist_name,
    a.country,
    a.formed_year,
    al.album_id,
    al.title AS album_title,
    al.release_date,
    al.album_type
FROM artists a
LEFT JOIN albums al
    ON a.artist_id = al.artist_id;


-- 6. VIEW
-- Представление статистики альбомов

CREATE OR REPLACE VIEW kuchinskaya_album_stats AS
SELECT
    al.album_id,
    al.title AS album_title,
    a.name AS artist_name,
    COUNT(t.track_id) AS track_count,
    COALESCE(SUM(t.duration_sec), 0) AS total_duration_sec
FROM albums al
LEFT JOIN artists a
    ON al.artist_id = a.artist_id
LEFT JOIN tracks t
    ON al.album_id = t.album_id
GROUP BY al.album_id, al.title, a.name;