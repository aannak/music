-- 1. INSERT
-- Добавление нового тестового прослушивания и связи плейлист-трек

INSERT INTO listens (user_id, track_id, listened_at, device, seconds_played)
SELECT
    1,
    1,
    NOW(),
    'Week 07 test device',
    120
WHERE NOT EXISTS (
    SELECT 1 FROM listens
    WHERE device = 'Week 07 test device'
      AND listened_at::date = CURRENT_DATE
);

INSERT INTO playlist_tracks (playlist_id, track_id, position, added_at)
SELECT
    1,
    2,
    99,
    NOW()
WHERE NOT EXISTS (
    SELECT 1 FROM playlist_tracks
    WHERE playlist_id = 1
      AND track_id = 2
      AND position = 99
);


-- 2. UPDATE
-- Изменение устройства прослушивания и позиции связи

UPDATE listens
SET device = 'Week 07 updated device'
WHERE device = 'Week 07 test device';

UPDATE playlist_tracks
SET position = 100
WHERE playlist_id = 1
  AND track_id = 2
  AND position = 99;


-- 3. DELETE
-- Удаление тестового прослушивания и связи

DELETE FROM listens
WHERE device = 'Week 07 updated device';

DELETE FROM playlist_tracks
WHERE playlist_id = 1
  AND track_id = 2
  AND position = 100;


-- 4. TRANSACTION
-- Изменение seconds_played с последующей отменой

BEGIN;

UPDATE listens
SET seconds_played = seconds_played + 30
WHERE listen_id = 1;

SELECT
    listen_id,
    user_id,
    track_id,
    seconds_played
FROM listens
WHERE listen_id = 1;

ROLLBACK;

SELECT
    listen_id,
    user_id,
    track_id,
    seconds_played
FROM listens
WHERE listen_id = 1;


-- 5. VIEW
-- Представление истории прослушиваний

CREATE OR REPLACE VIEW yakimenko_listening_history AS
SELECT
    l.listen_id,
    l.user_id,
    u.username,
    l.track_id,
    t.title AS track_title,
    l.listened_at,
    l.device,
    l.seconds_played
FROM listens l
LEFT JOIN users u
    ON l.user_id = u.user_id
LEFT JOIN tracks t
    ON l.track_id = t.track_id;


-- 6. VIEW
-- Представление содержимого плейлистов

CREATE OR REPLACE VIEW yakimenko_playlist_contents AS
SELECT
    pt.playlist_id,
    p.title AS playlist_title,
    pt.position,
    pt.track_id,
    t.title AS track_title,
    pt.added_at
FROM playlist_tracks pt
LEFT JOIN playlists p
    ON pt.playlist_id = p.playlist_id
LEFT JOIN tracks t
    ON pt.track_id = t.track_id
ORDER BY pt.playlist_id, pt.position;