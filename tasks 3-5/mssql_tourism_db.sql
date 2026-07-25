-- =====================================================================
-- Кейс-задача №4. БД для WEB-приложения (Delphi + IIS)
-- СУБД: Microsoft SQL Server (T-SQL)
-- =====================================================================

IF DB_ID('TourismWeb') IS NULL
BEGIN
    CREATE DATABASE TourismWeb;
END
GO

USE TourismWeb;
GO

IF OBJECT_ID('dbo.Orders', 'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.Hotels', 'U') IS NOT NULL DROP TABLE dbo.Hotels;
IF OBJECT_ID('dbo.Services', 'U') IS NOT NULL DROP TABLE dbo.Services;
IF OBJECT_ID('dbo.TourTypes', 'U') IS NOT NULL DROP TABLE dbo.TourTypes;
IF OBJECT_ID('dbo.Countries', 'U') IS NOT NULL DROP TABLE dbo.Countries;
GO

CREATE TABLE dbo.Countries (
    CountryId   INT IDENTITY(1,1) PRIMARY KEY,
    CountryName NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE dbo.TourTypes (
    TourTypeId  INT IDENTITY(1,1) PRIMARY KEY,
    TypeName    NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(255) NULL
);

CREATE TABLE dbo.Hotels (
    HotelId    INT IDENTITY(1,1) PRIMARY KEY,
    HotelName  NVARCHAR(150) NOT NULL,
    CountryId  INT NOT NULL REFERENCES dbo.Countries (CountryId),
    Stars      TINYINT NOT NULL CHECK (Stars BETWEEN 1 AND 5),
    Address    NVARCHAR(255) NULL
);

CREATE TABLE dbo.Services (
    ServiceId   INT IDENTITY(1,1) PRIMARY KEY,
    ServiceName NVARCHAR(150) NOT NULL UNIQUE,
    Price       DECIMAL(10,2) NOT NULL CHECK (Price >= 0)
);

CREATE TABLE dbo.Orders (
    OrderId      INT IDENTITY(1,1) PRIMARY KEY,
    ClientName   NVARCHAR(150) NOT NULL,
    ClientPhone  NVARCHAR(30)  NOT NULL,
    ClientEmail  NVARCHAR(150) NULL,
    TourTypeId   INT NOT NULL REFERENCES dbo.TourTypes (TourTypeId),
    HotelId      INT NOT NULL REFERENCES dbo.Hotels (HotelId),
    ServiceId    INT NULL REFERENCES dbo.Services (ServiceId),
    OrderDate    DATE NOT NULL DEFAULT (CAST(GETDATE() AS DATE)),
    StartDate    DATE NOT NULL,
    EndDate      DATE NOT NULL,
    NumPeople    SMALLINT NOT NULL CHECK (NumPeople > 0),
    TotalPrice   DECIMAL(12,2) NOT NULL CHECK (TotalPrice >= 0),
    Status       NVARCHAR(20) NOT NULL DEFAULT 'NEW'
                 CHECK (Status IN ('NEW','CONFIRMED','PAID','CANCELLED','COMPLETED')),
    CONSTRAINT chk_Orders_Dates CHECK (EndDate >= StartDate)
);
GO

CREATE INDEX idx_Orders_Dates  ON dbo.Orders (StartDate, EndDate);
CREATE INDEX idx_Orders_Status ON dbo.Orders (Status);
GO

-- Тестовые данные
INSERT INTO dbo.Countries (CountryName) VALUES (N'Турция'), (N'Египет'), (N'ОАЭ'), (N'Таиланд');

INSERT INTO dbo.TourTypes (TypeName, Description) VALUES
    (N'Пляжный', N'Отдых на море, all inclusive'),
    (N'Экскурсионный', N'Насыщенная культурная программа');

INSERT INTO dbo.Hotels (HotelName, CountryId, Stars, Address) VALUES
    (N'Sunny Beach Resort', 1, 5, N'Анталья'),
    (N'Red Sea Palace', 2, 4, N'Хургада');

INSERT INTO dbo.Services (ServiceName, Price) VALUES
    (N'Трансфер аэропорт-отель', 25.00),
    (N'Медицинская страховка', 15.00);

INSERT INTO dbo.Orders (ClientName, ClientPhone, ClientEmail, TourTypeId, HotelId, ServiceId,
                         StartDate, EndDate, NumPeople, TotalPrice, Status)
VALUES (N'Иванов Иван', N'+7 900 111-22-33', N'ivanov@example.com', 1, 1, 1,
        '2026-08-01', '2026-08-11', 2, 1200.00, N'CONFIRMED');
GO
