-- 1. Create Database
CREATE DATABASE IF NOT EXISTS music_streaming_db;
USE music_streaming_db;

-- 2. Tables

-- Artists
CREATE TABLE artists (
    artist_id INT AUTO_INCREMENT PRIMARY KEY,
    artist_name VARCHAR(100)
);

-- Songs
CREATE TABLE songs (
    song_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100),
    artist_id INT,
    genre VARCHAR(50),
    FOREIGN KEY (artist_id) REFERENCES artists(artist_id)
);

-- Users
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100)
);

-- Play History
CREATE TABLE play_history (
    play_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    song_id INT,
    play_time DATETIME,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (song_id) REFERENCES songs(song_id)
);

-- 3. Dummy INSERT Data

-- Artists
INSERT INTO artists (artist_name) VALUES
('Arijit Singh'),
('Taylor Swift'),
('The Weeknd');

-- Songs
INSERT INTO songs (title, artist_id, genre) VALUES
('Love You Zindagi', 1, 'Romantic'),
('Perfect', 2, 'Romantic'),
('Blinding Lights', 3, 'Pop'),
('Love Story', 2, 'Romantic'),
('Channa Mereya', 1, 'Romantic'),
('Save Your Tears', 3, 'Pop');

-- Users
INSERT INTO users (name, email) VALUES
('Aarav Mehta', 'aarav@example.com'),
('Sara Khan', 'sara@example.com'),
('John Dsouza', 'john@example.com');

-- Play History
INSERT INTO play_history (user_id, song_id, play_time) VALUES
(1, 1, '2025-07-01 10:00:00'),
(1, 2, '2025-07-01 10:05:00'),
(1, 3, '2025-07-01 10:10:00'),
(1, 4, '2025-07-02 11:00:00'),
(1, 1, '2025-07-03 12:00:00'),
(2, 1, '2025-07-01 09:00:00'),
(2, 5, '2025-07-01 09:05:00'),
(2, 4, '2025-07-02 09:10:00'),
(2, 4, '2025-07-03 09:15:00'),
(2, 4, '2025-07-04 09:20:00'),
(2, 4, '2025-07-05 09:25:00'),
(2, 4, '2025-07-06 09:30:00'),
(2, 4, '2025-07-07 09:35:00'),
(2, 4, '2025-07-08 09:40:00'),
(2, 4, '2025-07-09 09:45:00'),
(2, 4, '2025-07-10 09:50:00'),
(2, 4, '2025-07-11 09:55:00'),
(3, 6, '2025-07-01 08:00:00'),
(3, 3, '2025-07-01 08:05:00'),
(3, 3, '2025-07-02 08:10:00');

SELECT 
    u.name AS user_name,
    s.title AS song_title,
    a.artist_name,
    ph.play_time
FROM play_history ph
JOIN users u ON ph.user_id = u.user_id
JOIN songs s ON ph.song_id = s.song_id
JOIN artists a ON s.artist_id = a.artist_id;

SELECT 
    s.title,
    COUNT(*) AS play_count
FROM play_history ph
JOIN songs s ON ph.song_id = s.song_id
GROUP BY s.song_id
ORDER BY play_count DESC
LIMIT 5;

SELECT 
    a.artist_name,
    COUNT(*) AS total_plays
FROM play_history ph
JOIN songs s ON ph.song_id = s.song_id
JOIN artists a ON s.artist_id = a.artist_id
GROUP BY a.artist_id
ORDER BY total_plays DESC;

SELECT DISTINCT u.name, a.artist_name
FROM play_history ph
JOIN users u ON ph.user_id = u.user_id
JOIN songs s ON ph.song_id = s.song_id
JOIN artists a ON s.artist_id = a.artist_id
WHERE (
    SELECT COUNT(*)
    FROM play_history ph2
    JOIN songs s2 ON ph2.song_id = s2.song_id
    WHERE ph2.user_id = ph.user_id AND s2.artist_id = a.artist_id
) > 10;

SELECT 
    u.name,
    COUNT(ph.play_id) AS total_plays,
    CASE 
        WHEN COUNT(ph.play_id) >= 15 THEN 'Heavy Listener'
        WHEN COUNT(ph.play_id) >= 5 THEN 'Moderate Listener'
        ELSE 'Light Listener'
    END AS listener_type
FROM users u
LEFT JOIN play_history ph ON u.user_id = ph.user_id
GROUP BY u.user_id;

SELECT title, genre
FROM songs
WHERE title LIKE '%Love%';
