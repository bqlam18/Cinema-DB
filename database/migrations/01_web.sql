BEGIN;

CREATE EXTENSION IF NOT EXISTS unaccent WITH SCHEMA public;
CREATE SCHEMA IF NOT EXISTS cinema_web;

UPDATE cinema.phim AS p SET poster_url = x.poster_url
FROM (VALUES ('PH001','/images/ph001.webp'), ('PH002','/images/ph002.webp'),
             ('PH003','/images/ph003.webp')) AS x(ma_phim, poster_url)
WHERE p.ma_phim = x.ma_phim AND p.poster_url IS NULL;

CREATE TABLE IF NOT EXISTS cinema_web.phien (
    token_hash text PRIMARY KEY,
    vai_tro text NOT NULL CHECK (vai_tro IN ('admin', 'customer')),
    ma_khach varchar(20) REFERENCES cinema.khach_hang(ma_tai_khoan),
    het_han timestamptz NOT NULL,
    CHECK ((vai_tro = 'customer') = (ma_khach IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS ix_phien_het_han ON cinema_web.phien(het_han);

CREATE TABLE IF NOT EXISTS cinema_web.xac_nhan_don (
    ma_don varchar(20) PRIMARY KEY REFERENCES cinema.don_hang(ma_don),
    idempotency_key text NOT NULL,
    ma_nhap varchar(50),
    ma_qua_tang varchar(20) REFERENCES cinema.san_pham(ma_san_pham),
    so_luong_qua_tang integer,
    CHECK ((ma_qua_tang IS NULL AND so_luong_qua_tang IS NULL)
        OR (ma_qua_tang IS NOT NULL AND so_luong_qua_tang IS NOT NULL AND so_luong_qua_tang > 0))
);

COMMIT;
