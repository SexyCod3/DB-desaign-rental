-- kode data base ini dirancang oleh sexicod3 & ini dibuat oleh claude

BEGIN;

-- Tipe ENUM (nilainya asumsi, silakan sesuaikan)
CREATE TYPE status_operasional_enum AS ENUM ('tersedia', 'disewa', 'perawatan', 'nonaktif');
CREATE TYPE status_penyewaan_enum   AS ENUM ('dipesan', 'berjalan', 'selesai', 'dibatalkan');
CREATE TYPE status_pembayaran_enum  AS ENUM ('menunggu', 'lunas', 'gagal', 'dikembalikan');
CREATE TYPE status_bayar_enum       AS ENUM ('belum_bayar', 'sebagian', 'lunas');

CREATE TABLE pelanggan (
    id        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nama      VARCHAR(100) NOT NULL,
    nomor_hp  VARCHAR(12),
    email     VARCHAR(255) UNIQUE
);

INSERT INTO pelanggan (nama, nomor_hp, email) VALUES
('Budi Santoso',    '081234567801', 'budi@example.com'),
('Siti Aminah',     '081234567802', 'siti@example.com'),
('Andi Pratama',    '081234567803', 'andi@example.com'),
('Dewi Lestari',    '081234567804', 'dewi@example.com'),
('Rizky Ramadhan',  '081234567805', 'rizky@example.com');


CREATE TABLE kategori (
    id             INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nama_kategori  VARCHAR(100) NOT NULL
);

INSERT INTO kategori (nama_kategori) VALUES
('Mobil MPV'),
('Motor Matic'),
('Minibus');



CREATE TABLE kendaraan (
    id                  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_kategori         INT NOT NULL REFERENCES kategori (id),
    nama                VARCHAR(100) NOT NULL,
    nomor_polisi        VARCHAR(15) NOT NULL UNIQUE,
    tarif               DECIMAL(12,2) NOT NULL CHECK (tarif >= 0),
    status_operasional  status_operasional_enum NOT NULL DEFAULT 'tersedia'
);

INSERT INTO kendaraan (id_kategori, nama, nomor_polisi, tarif, status_operasional) VALUES
(1, 'Toyota Avanza',       'BM 1234 AB', 350000, 'tersedia'),
(1, 'Mitsubishi Xpander',  'BM 2345 CD', 400000, 'perawatan'),
(2, 'Honda Beat',          'BM 3456 EF', 100000, 'tersedia'),
(2, 'Yamaha NMax',         'BM 4567 GH', 120000, 'tersedia'),
(3, 'Toyota Hiace',        'BM 5678 IJ', 900000, 'disewa');



CREATE TABLE kondisi_kendaraan (
    id_kondisi           INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_kendaraan         INT NOT NULL REFERENCES kendaraan (id),
    deskripsi_kondisi    VARCHAR(250),
    tanggal_pemeriksaan  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    catatan              VARCHAR(250)
);

INSERT INTO kondisi_kendaraan (id_kendaraan, deskripsi_kondisi, tanggal_pemeriksaan, catatan) VALUES
(1, 'Baik',                    '2026-12-03 12:00', 'Siap disewakan'),
(2, 'Bumper depan lecet',      '2026-12-11 11:00', 'Masuk bengkel'),
(3, 'Baik',                    '2026-12-06 11:00', 'Siap disewakan'),
(4, 'Baik, bodi agak kotor',   '2026-12-11 11:15', 'Sudah dicuci'),
(5, 'Baik',                    '2026-12-20 07:30', 'Diperiksa sebelum disewa');



CREATE TABLE penyewaan (
    id               INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_pelanggan     INT NOT NULL REFERENCES pelanggan (id),
    tanggal_mulai    TIMESTAMP NOT NULL,
    tanggal_selesai  TIMESTAMP NOT NULL,
    status           status_penyewaan_enum NOT NULL DEFAULT 'dipesan',
    CHECK (tanggal_selesai >= tanggal_mulai)
);

INSERT INTO penyewaan (id_pelanggan, tanggal_mulai, tanggal_selesai, status) VALUES
(1, '2026-12-01 09:00', '2026-12-03 09:00', 'selesai'),
(2, '2026-12-05 09:00', '2026-12-06 09:00', 'selesai'),
(3, '2026-12-08 10:00', '2026-12-11 10:00', 'selesai'),
(4, '2026-12-20 08:00', '2026-12-24 08:00', 'berjalan'),
(5, '2026-12-27 09:00', '2026-12-29 09:00', 'dipesan');


CREATE TABLE detail_penyewaan (
    id            INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_penyewaan  INT NOT NULL REFERENCES penyewaan (id) ON DELETE CASCADE,
    id_kendaraan  INT NOT NULL REFERENCES kendaraan (id),
    harga_sewa    DECIMAL(12,2) NOT NULL CHECK (harga_sewa >= 0),
    UNIQUE (id_penyewaan, id_kendaraan)
);


INSERT INTO detail_penyewaan (id_penyewaan, id_kendaraan, harga_sewa) VALUES
(1, 1,  700000),
(2, 3,  100000),+
(3, 2, 1200000),
(3, 4,  360000),
(4, 5, 3600000),
(5, 1,  700000);

CREATE TABLE pembayaran (
    id            INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_penyewaan  INT NOT NULL REFERENCES penyewaan (id),
    jumlah        INT NOT NULL CHECK (jumlah > 0),
    metode        VARCHAR(100) NOT NULL,
    status        status_pembayaran_enum NOT NULL DEFAULT 'menunggu'
);


INSERT INTO pembayaran (id_penyewaan, jumlah, metode, status) VALUES
(1,  700000, 'Transfer Bank', 'lunas'),
(2,  100000, 'Tunai',         'lunas'),
(3, 1560000, 'QRIS',          'lunas'),
(4, 1000000, 'Transfer Bank', 'lunas'),
(5,  700000, 'QRIS',          'menunggu');


CREATE TABLE denda (
    id                  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_penyewaan        INT NOT NULL REFERENCES penyewaan (id),
    status_denda        VARCHAR(250),
    alasan              TEXT,
    jumlah              DECIMAL(12,2) NOT NULL CHECK (jumlah >= 0),
    jumlah_akhir        DECIMAL(12,2) CHECK (jumlah_akhir >= 0),
    status_bayar_denda  status_bayar_enum NOT NULL DEFAULT 'belum_bayar'
);

INSERT INTO denda (id_penyewaan, status_denda, alasan, jumlah, jumlah_akhir, status_bayar_denda) VALUES
(1, 'Selesai',  'Terlambat 2 jam',              100000, 100000, 'lunas'),
(2, 'Selesai',  'Terlambat 1 jam',               25000,  25000, 'lunas'),
(3, 'Diproses', 'Bumper lecet dan motor kotor', 350000, 350000, 'sebagian');


CREATE TABLE detail_denda (
    id_detail_denda    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_denda           INT NOT NULL REFERENCES denda (id) ON DELETE CASCADE,
    jenis_denda        VARCHAR(100) NOT NULL,
    deskripsi          VARCHAR(250),
    jumlah             DECIMAL(12,2) NOT NULL CHECK (jumlah >= 0),
    status_pembayaran  status_bayar_enum NOT NULL DEFAULT 'belum_bayar'
);

INSERT INTO detail_denda (id_denda, jenis_denda, deskripsi, jumlah, status_pembayaran) VALUES
(1, 'Keterlambatan', '2 jam x Rp50.000',       100000, 'lunas'),
(2, 'Keterlambatan', '1 jam x Rp25.000',        25000, 'lunas'),
(3, 'Kerusakan',     'Perbaikan bumper depan', 300000, 'belum_bayar'),
(3, 'Kebersihan',    'Biaya cuci motor',        50000, 'lunas');


CREATE TABLE pengembalian (
    id                    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_penyewaan          INT NOT NULL UNIQUE REFERENCES penyewaan (id),
    tanggal_pengembalian  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    kondisi_kendaraan     VARCHAR(250)
);


INSERT INTO pengembalian (id_penyewaan, tanggal_pengembalian, kondisi_kendaraan) VALUES
(1, '2026-12-03 11:00', 'Baik'),
(2, '2026-12-06 10:00', 'Baik'),
(3, '2026-12-11 10:00', 'Bumper mobil lecet, motor kotor');


-- Index untuk foreign key
CREATE INDEX idx_kendaraan_kategori   ON kendaraan (id_kategori);
CREATE INDEX idx_kondisi_kendaraan    ON kondisi_kendaraan (id_kendaraan);
CREATE INDEX idx_penyewaan_pelanggan  ON penyewaan (id_pelanggan);
CREATE INDEX idx_detail_kendaraan     ON detail_penyewaan (id_kendaraan);
CREATE INDEX idx_pembayaran_penyewaan ON pembayaran (id_penyewaan);
CREATE INDEX idx_denda_penyewaan      ON denda (id_penyewaan);
CREATE INDEX idx_detail_denda_denda   ON detail_denda (id_denda);

COMMIT;