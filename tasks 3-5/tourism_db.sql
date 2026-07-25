-- =====================================================================
-- Кейс-задача №3. База данных «Туризм»
-- СУБД: MySQL 8.0 (совместимо с экспортом из MySQL Workbench)
--
-- Состав (5 таблиц):
--   Справочники (4):
--     countries   — страны
--     tour_types  — типы туров (пляжный, экскурсионный, горнолыжный ...)
--     hotels      — отели (ссылается на countries)
--     services    — дополнительные услуги (трансфер, страховка ...)
--   Таблица переменной информации (1):
--     orders      — заказы туров (ссылается на tour_types, hotels, services)
-- =====================================================================

DROP DATABASE IF EXISTS tourism;
CREATE DATABASE tourism
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE tourism;

-- ---------------------------------------------------------------------
-- Справочник 1: страны
-- ---------------------------------------------------------------------
CREATE TABLE countries (
    country_id   INT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_countries_name (country_name)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Справочник 2: типы туров
-- ---------------------------------------------------------------------
CREATE TABLE tour_types (
    tour_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name    VARCHAR(100) NOT NULL,
    description  VARCHAR(255),
    UNIQUE KEY uq_tour_types_name (type_name)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Справочник 3: отели (ссылается на countries)
-- ---------------------------------------------------------------------
CREATE TABLE hotels (
    hotel_id    INT AUTO_INCREMENT PRIMARY KEY,
    hotel_name  VARCHAR(150) NOT NULL,
    country_id  INT NOT NULL,
    stars       TINYINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
    address     VARCHAR(255),
    CONSTRAINT fk_hotels_country
        FOREIGN KEY (country_id) REFERENCES countries (country_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Справочник 4: дополнительные услуги
-- ---------------------------------------------------------------------
CREATE TABLE services (
    service_id   INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(150) NOT NULL,
    price        DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    UNIQUE KEY uq_services_name (service_name)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Таблица переменной информации: заказы туров
-- Ссылается на все 4 справочника через внешние ключи.
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id      INT AUTO_INCREMENT PRIMARY KEY,
    client_name   VARCHAR(150) NOT NULL,
    client_phone  VARCHAR(30)  NOT NULL,
    client_email  VARCHAR(150),
    tour_type_id  INT NOT NULL,
    hotel_id      INT NOT NULL,
    service_id    INT NULL,                 -- дополнительная услуга (необязательна)
    order_date    DATE NOT NULL DEFAULT (CURRENT_DATE),
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    num_people    SMALLINT NOT NULL CHECK (num_people > 0),
    total_price   DECIMAL(12, 2) NOT NULL CHECK (total_price >= 0),
    status        ENUM('NEW', 'CONFIRMED', 'PAID', 'CANCELLED', 'COMPLETED')
                  NOT NULL DEFAULT 'NEW',

    CONSTRAINT fk_orders_tour_type
        FOREIGN KEY (tour_type_id) REFERENCES tour_types (tour_type_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_orders_hotel
        FOREIGN KEY (hotel_id) REFERENCES hotels (hotel_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_orders_service
        FOREIGN KEY (service_id) REFERENCES services (service_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    CONSTRAINT chk_orders_dates CHECK (end_date >= start_date)
) ENGINE = InnoDB;

-- Индексы для ускорения типичных выборок (по датам и статусу заказа)
CREATE INDEX idx_orders_dates  ON orders (start_date, end_date);
CREATE INDEX idx_orders_status ON orders (status);

-- =====================================================================
-- Тестовые данные
-- =====================================================================

INSERT INTO countries (country_name) VALUES
    ('Турция'), ('Египет'), ('ОАЭ'), ('Таиланд'), ('Италия');

INSERT INTO tour_types (type_name, description) VALUES
    ('Пляжный', 'Отдых на море, all inclusive'),
    ('Экскурсионный', 'Насыщенная культурная программа'),
    ('Горнолыжный', 'Отдых на горнолыжных курортах'),
    ('Круиз', 'Морской круиз с заходами в порты');

INSERT INTO hotels (hotel_name, country_id, stars, address) VALUES
    ('Sunny Beach Resort', 1, 5, 'Анталья, побережье'),
    ('Red Sea Palace',     2, 4, 'Хургада, набережная'),
    ('Palm Jumeirah Hotel',3, 5, 'Дубай, Palm Jumeirah'),
    ('Bangkok City Hotel', 4, 3, 'Бангкок, центр');

INSERT INTO services (service_name, price) VALUES
    ('Трансфер аэропорт-отель', 25.00),
    ('Медицинская страховка',    15.00),
    ('Экскурсия по городу',      40.00),
    ('Аренда авто',              60.00);

INSERT INTO orders
    (client_name, client_phone, client_email, tour_type_id, hotel_id,
     service_id, start_date, end_date, num_people, total_price, status)
VALUES
    ('Иванов Иван', '+7 900 111-22-33', 'ivanov@example.com', 1, 1, 1,
     '2026-08-01', '2026-08-11', 2, 1200.00, 'CONFIRMED'),
    ('Петрова Анна', '+7 900 222-33-44', 'petrova@example.com', 2, 3, 3,
     '2026-09-05', '2026-09-12', 1, 900.00, 'NEW'),
    ('Сидоров Пётр', '+7 900 333-44-55', NULL, 1, 2, NULL,
     '2026-07-20', '2026-07-27', 4, 2100.00, 'PAID');

-- =====================================================================
-- Примеры выборок (демонстрация связей через FK)
-- =====================================================================

-- Заказы с расшифровкой страны, отеля и типа тура
SELECT
    o.order_id,
    o.client_name,
    tt.type_name  AS tour_type,
    h.hotel_name,
    c.country_name,
    o.start_date,
    o.end_date,
    o.total_price,
    o.status
FROM orders o
JOIN tour_types tt ON tt.tour_type_id = o.tour_type_id
JOIN hotels h       ON h.hotel_id     = o.hotel_id
JOIN countries c    ON c.country_id   = h.country_id
ORDER BY o.start_date;
