-- =========================================
-- MUSIC FESTIVAL ORGANIZATION DATABASE
-- PostgreSQL
-- =========================================

-- ========================
-- DROP TABLES (rerunnable)
-- ========================

DROP TABLE IF EXISTS performance_equipment CASCADE;
DROP TABLE IF EXISTS festival_sponsor CASCADE;
DROP TABLE IF EXISTS artist_genre CASCADE;
DROP TABLE IF EXISTS ticket CASCADE;
DROP TABLE IF EXISTS performance CASCADE;
DROP TABLE IF EXISTS equipment CASCADE;
DROP TABLE IF EXISTS staff CASCADE;
DROP TABLE IF EXISTS sponsor CASCADE;
DROP TABLE IF EXISTS stage CASCADE;
DROP TABLE IF EXISTS artist CASCADE;
DROP TABLE IF EXISTS genre CASCADE;
DROP TABLE IF EXISTS festival CASCADE;

-- ========================
-- CREATE TABLES
-- ========================

-- Festival table
CREATE TABLE festival (
    festival_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    location VARCHAR(150) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    budget NUMERIC(12,2) CHECK (budget >= 0),
    CHECK (end_date >= start_date)
);

-- Stage table
CREATE TABLE stage (
    stage_id SERIAL PRIMARY KEY,
    festival_id INTEGER NOT NULL,
    name VARCHAR(100) NOT NULL,
    capacity INTEGER CHECK (capacity > 0),
    FOREIGN KEY (festival_id)
        REFERENCES festival(festival_id)
        ON DELETE CASCADE
);

-- Artist table
CREATE TABLE artist (
    artist_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    country VARCHAR(100),
    is_band BOOLEAN NOT NULL DEFAULT FALSE
);

-- Genre table
CREATE TABLE genre (
    genre_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Many-to-Many Artist-Genre
CREATE TABLE artist_genre (
    artist_id INTEGER NOT NULL,
    genre_id INTEGER NOT NULL,
    PRIMARY KEY (artist_id, genre_id),
    FOREIGN KEY (artist_id)
        REFERENCES artist(artist_id)
        ON DELETE CASCADE,
    FOREIGN KEY (genre_id)
        REFERENCES genre(genre_id)
        ON DELETE CASCADE
);

-- Performance table
CREATE TABLE performance (
    performance_id SERIAL PRIMARY KEY,
    artist_id INTEGER NOT NULL,
    stage_id INTEGER NOT NULL,
    performance_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    CHECK (end_time > start_time),
    FOREIGN KEY (artist_id)
        REFERENCES artist(artist_id)
        ON DELETE CASCADE,
    FOREIGN KEY (stage_id)
        REFERENCES stage(stage_id)
        ON DELETE CASCADE
);

-- Ticket table
CREATE TABLE ticket (
    ticket_id SERIAL PRIMARY KEY,
    festival_id INTEGER NOT NULL,
    ticket_type VARCHAR(50) NOT NULL,
    price NUMERIC(8,2) NOT NULL CHECK (price >= 0),
    sale_date DATE NOT NULL DEFAULT CURRENT_DATE,
    is_used BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (festival_id)
        REFERENCES festival(festival_id)
        ON DELETE CASCADE,
    CHECK (ticket_type IN ('VIP', 'Regular', 'Student'))
);

-- Sponsor table
CREATE TABLE sponsor (
    sponsor_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    contact_email VARCHAR(150) UNIQUE
);

-- Many-to-Many Festival-Sponsor
CREATE TABLE festival_sponsor (
    festival_id INTEGER NOT NULL,
    sponsor_id INTEGER NOT NULL,
    contribution_amount NUMERIC(12,2) CHECK (contribution_amount >= 0),
    PRIMARY KEY (festival_id, sponsor_id),
    FOREIGN KEY (festival_id)
        REFERENCES festival(festival_id)
        ON DELETE CASCADE,
    FOREIGN KEY (sponsor_id)
        REFERENCES sponsor(sponsor_id)
        ON DELETE CASCADE
);

-- Staff table (Recursive hierarchy)
CREATE TABLE staff (
    staff_id SERIAL PRIMARY KEY,
    festival_id INTEGER NOT NULL,
    name VARCHAR(150) NOT NULL,
    role VARCHAR(100) NOT NULL,
    salary NUMERIC(10,2) CHECK (salary >= 0),
    manager_id INTEGER,
    FOREIGN KEY (festival_id)
        REFERENCES festival(festival_id)
        ON DELETE CASCADE,
    FOREIGN KEY (manager_id)
        REFERENCES staff(staff_id)
        ON DELETE SET NULL
);

-- Equipment table
CREATE TABLE equipment (
    equipment_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    type VARCHAR(100) NOT NULL,
    quantity_available INTEGER NOT NULL CHECK (quantity_available >= 0)
);

-- Many-to-Many Performance-Equipment
CREATE TABLE performance_equipment (
    performance_id INTEGER NOT NULL,
    equipment_id INTEGER NOT NULL,
    quantity_used INTEGER NOT NULL CHECK (quantity_used > 0),
    PRIMARY KEY (performance_id, equipment_id),
    FOREIGN KEY (performance_id)
        REFERENCES performance(performance_id)
        ON DELETE CASCADE,
    FOREIGN KEY (equipment_id)
        REFERENCES equipment(equipment_id)
        ON DELETE CASCADE
);
