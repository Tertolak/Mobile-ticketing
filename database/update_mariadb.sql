USE passly_db;

ALTER TABLE events
  ADD COLUMN poster_path VARCHAR(255) NOT NULL DEFAULT '' AFTER price,
  ADD COLUMN duration VARCHAR(50) DEFAULT NULL AFTER poster_path,
  ADD COLUMN rating VARCHAR(20) DEFAULT NULL AFTER duration;

ALTER TABLE bookings
  ADD COLUMN bank_name VARCHAR(20) DEFAULT NULL AFTER payment_method;

-- Aplikasi memakai 1 nomor invoice untuk semua item di keranjang
-- (1 booking per item), jadi invoice_number tidak boleh unik.
ALTER TABLE bookings DROP INDEX invoice_number;

-- Email dipakai saat daftar akun baru.
ALTER TABLE user
  ADD COLUMN email VARCHAR(100) DEFAULT NULL AFTER username;

UPDATE events SET poster_path = CASE id
  WHEN 'bio-1'            THEN 'poster/images/evil_dead.jpg'
  WHEN 'bio-2'            THEN 'poster/images/summer_pretty.jpg'
  WHEN 'konser-taylor'    THEN 'poster/images/eras_tour.jpg'
  WHEN 'konser-olivia'    THEN 'poster/images/olivia.jpg'
  WHEN 'konser-coldplay'  THEN 'poster/images/coldplay.jpg'
  WHEN 'f1-sg-2026'       THEN 'poster/images/f1_singapore.jpg'
  WHEN 'f1-gb-2026'       THEN 'poster/images/f1_silverstone.jpg'
  WHEN 'f1-it-2026'       THEN 'poster/images/f1_monza.jpg'
  WHEN 'sport-wc-2026'    THEN 'poster/images/football.jpg'
  WHEN 'sport-wmb-2026'   THEN 'poster/images/tennis.jpg'
  ELSE poster_path
END;

UPDATE events SET duration = '1h 42m', rating = '17+' WHERE id = 'bio-1';
UPDATE events SET duration = '2h 05m', rating = '13+' WHERE id = 'bio-2';

UPDATE events
SET packages_json = JSON_ARRAY(
  JSON_OBJECT('name', 'Regular', 'description', 'Tiket reguler', 'price', price),
  JSON_OBJECT('name', 'VIP', 'description', 'Akses prioritas & posisi terbaik', 'price', ROUND(price * 1.8))
)
WHERE packages_json IS NULL;