\set ON_ERROR_STOP on
-- Запускать в отдельной учебной базе. Пересоздаётся только схема lab8.
BEGIN;
DROP SCHEMA IF EXISTS lab8 CASCADE;
CREATE SCHEMA lab8;
SET search_path TO lab8;
CREATE TABLE clients (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(120) NOT NULL,
    phone varchar(32) NOT NULL UNIQUE
);
CREATE TABLE executors (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(120) NOT NULL,
    specialization varchar(80) NOT NULL,
    phone varchar(32) UNIQUE
);
CREATE TABLE executor_profiles (
    executor_id integer PRIMARY KEY REFERENCES executors ON DELETE CASCADE,
    notes text,
    active boolean NOT NULL DEFAULT true
);
CREATE TABLE repairs (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id integer NOT NULL REFERENCES clients ON DELETE RESTRICT,
    executor_id integer REFERENCES executors ON DELETE SET NULL,
    title varchar(200) NOT NULL CHECK (char_length(btrim(title)) >= 3),
    description text,
    asset_location varchar(120),
    status varchar(20) NOT NULL DEFAULT 'in_progress'
        CHECK (status IN ('in_progress', 'done')),
    priority varchar(10) NOT NULL DEFAULT 'medium'
        CHECK (priority IN ('low', 'medium', 'high')),
    created_at date NOT NULL DEFAULT CURRENT_DATE
);
CREATE TABLE categories (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(80) NOT NULL UNIQUE
);
CREATE TABLE repair_categories (
    repair_id integer REFERENCES repairs ON DELETE CASCADE,
    category_id integer REFERENCES categories ON DELETE RESTRICT,
    PRIMARY KEY (repair_id, category_id)
);
CREATE TABLE repair_comments (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    repair_id integer NOT NULL REFERENCES repairs ON DELETE CASCADE,
    executor_id integer REFERENCES executors ON DELETE SET NULL,
    body text NOT NULL CHECK (btrim(body) <> ''),
    created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);
COMMIT;
