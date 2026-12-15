-- Скрипт создания БД «FishingFirm» (MS SQL Server 2019+)
-- Сформирован по физической модели данных (ЛР3–4)
IF DB_ID(N'FishingFirm') IS NULL CREATE DATABASE FishingFirm;
GO
USE FishingFirm;
GO

-- Тип катера
CREATE TABLE dbo.VesselType (
    type_id INT IDENTITY(1,1) NOT NULL,
    type_name NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_VesselType PRIMARY KEY (type_id),
    CONSTRAINT AK_VesselType_type_name UNIQUE (type_name)
);
GO

-- Катер
CREATE TABLE dbo.Vessel (
    vessel_id INT IDENTITY(1,1) NOT NULL,
    type_id INT NOT NULL,
    vessel_name NVARCHAR(60) NOT NULL,
    reg_number NVARCHAR(20) NOT NULL,
    displacement_t DECIMAL(8,2) NOT NULL,
    build_date DATE NOT NULL,
    notes NVARCHAR(255) NULL,
    CONSTRAINT PK_Vessel PRIMARY KEY (vessel_id),
    CONSTRAINT AK_Vessel_reg_number UNIQUE (reg_number)
);
GO

-- Должность
CREATE TABLE dbo.Position (
    position_id INT IDENTITY(1,1) NOT NULL,
    position_name NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Position PRIMARY KEY (position_id),
    CONSTRAINT AK_Position_position_name UNIQUE (position_name)
);
GO

-- Сотрудник
CREATE TABLE dbo.Employee (
    employee_id INT IDENTITY(1,1) NOT NULL,
    position_id INT NOT NULL,
    last_name NVARCHAR(50) NOT NULL,
    first_name NVARCHAR(50) NOT NULL,
    middle_name NVARCHAR(50) NULL,
    address NVARCHAR(200) NULL,
    phone NVARCHAR(20) NULL,
    hire_date DATE NOT NULL,
    CONSTRAINT PK_Employee PRIMARY KEY (employee_id)
);
GO

-- Рейс
CREATE TABLE dbo.Trip (
    trip_id INT IDENTITY(1,1) NOT NULL,
    vessel_id INT NOT NULL,
    departure_date DATETIME2 NOT NULL,
    return_date DATETIME2 NULL,
    status NVARCHAR(20) NOT NULL,
    notes NVARCHAR(255) NULL,
    CONSTRAINT PK_Trip PRIMARY KEY (trip_id),
    CONSTRAINT CK_Trip_status CHECK (status IN (N'Запланирован', N'В море', N'Завершён', N'Отменён')),
    CONSTRAINT CK_Trip_dates CHECK (return_date IS NULL OR return_date >= departure_date)
);
GO

-- Член команды рейса
CREATE TABLE dbo.CrewMember (
    trip_id INT NOT NULL,
    employee_id INT NOT NULL,
    position_id INT NOT NULL,
    CONSTRAINT PK_CrewMember PRIMARY KEY (trip_id, employee_id)
);
GO

-- Банка
CREATE TABLE dbo.FishingGround (
    ground_id INT IDENTITY(1,1) NOT NULL,
    ground_name NVARCHAR(60) NOT NULL,
    coordinates NVARCHAR(40) NOT NULL,
    depth_m DECIMAL(5,1) NULL,
    description NVARCHAR(255) NULL,
    CONSTRAINT PK_FishingGround PRIMARY KEY (ground_id),
    CONSTRAINT AK_FishingGround_ground_name UNIQUE (ground_name)
);
GO

-- Посещение банки
CREATE TABLE dbo.GroundVisit (
    visit_id INT IDENTITY(1,1) NOT NULL,
    trip_id INT NOT NULL,
    ground_id INT NOT NULL,
    arrival_date DATETIME2 NOT NULL,
    leave_date DATETIME2 NULL,
    CONSTRAINT PK_GroundVisit PRIMARY KEY (visit_id)
);
GO

-- Сорт рыбы
CREATE TABLE dbo.FishSpecies (
    species_id INT IDENTITY(1,1) NOT NULL,
    species_name NVARCHAR(50) NOT NULL,
    base_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_FishSpecies PRIMARY KEY (species_id),
    CONSTRAINT AK_FishSpecies_species_name UNIQUE (species_name)
);
GO

-- Качество
CREATE TABLE dbo.Quality (
    quality_id INT IDENTITY(1,1) NOT NULL,
    quality_name NVARCHAR(20) NOT NULL,
    price_factor DECIMAL(3,2) NOT NULL,
    CONSTRAINT PK_Quality PRIMARY KEY (quality_id),
    CONSTRAINT AK_Quality_quality_name UNIQUE (quality_name)
);
GO

-- Улов
CREATE TABLE dbo.Catch (
    catch_id INT IDENTITY(1,1) NOT NULL,
    visit_id INT NOT NULL,
    species_id INT NOT NULL,
    quality_id INT NOT NULL,
    weight_kg DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_Catch PRIMARY KEY (catch_id),
    CONSTRAINT CK_Catch_weight CHECK (weight_kg > 0)
);
GO

-- Покупатель
CREATE TABLE dbo.Buyer (
    buyer_id INT IDENTITY(1,1) NOT NULL,
    buyer_name NVARCHAR(100) NOT NULL,
    inn NVARCHAR(12) NOT NULL,
    address NVARCHAR(200) NULL,
    phone NVARCHAR(20) NULL,
    CONSTRAINT PK_Buyer PRIMARY KEY (buyer_id),
    CONSTRAINT AK_Buyer_inn UNIQUE (inn)
);
GO

-- Продажа
CREATE TABLE dbo.Sale (
    sale_id INT IDENTITY(1,1) NOT NULL,
    buyer_id INT NOT NULL,
    employee_id INT NOT NULL,
    sale_date DATE NOT NULL,
    CONSTRAINT PK_Sale PRIMARY KEY (sale_id)
);
GO

-- Позиция продажи
CREATE TABLE dbo.SaleItem (
    sale_id INT NOT NULL,
    line_no INT NOT NULL,
    species_id INT NOT NULL,
    quality_id INT NOT NULL,
    weight_kg DECIMAL(10,2) NOT NULL,
    price_per_kg DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_SaleItem PRIMARY KEY (sale_id, line_no),
    CONSTRAINT CK_SaleItem_weight CHECK (weight_kg > 0),
    CONSTRAINT CK_SaleItem_price CHECK (price_per_kg >= 0)
);
GO

-- Ограничения ссылочной целостности
ALTER TABLE dbo.Vessel ADD CONSTRAINT FK_Vessel_VesselType FOREIGN KEY (type_id) REFERENCES dbo.VesselType (type_id);
ALTER TABLE dbo.Trip ADD CONSTRAINT FK_Trip_Vessel FOREIGN KEY (vessel_id) REFERENCES dbo.Vessel (vessel_id);
ALTER TABLE dbo.Employee ADD CONSTRAINT FK_Employee_Position FOREIGN KEY (position_id) REFERENCES dbo.Position (position_id);
ALTER TABLE dbo.CrewMember ADD CONSTRAINT FK_CrewMember_Trip FOREIGN KEY (trip_id) REFERENCES dbo.Trip (trip_id) ON DELETE CASCADE;
ALTER TABLE dbo.CrewMember ADD CONSTRAINT FK_CrewMember_Employee FOREIGN KEY (employee_id) REFERENCES dbo.Employee (employee_id);
ALTER TABLE dbo.CrewMember ADD CONSTRAINT FK_CrewMember_Position_role FOREIGN KEY (position_id) REFERENCES dbo.Position (position_id);
ALTER TABLE dbo.GroundVisit ADD CONSTRAINT FK_GroundVisit_Trip FOREIGN KEY (trip_id) REFERENCES dbo.Trip (trip_id);
ALTER TABLE dbo.GroundVisit ADD CONSTRAINT FK_GroundVisit_FishingGround FOREIGN KEY (ground_id) REFERENCES dbo.FishingGround (ground_id);
ALTER TABLE dbo.Catch ADD CONSTRAINT FK_Catch_GroundVisit FOREIGN KEY (visit_id) REFERENCES dbo.GroundVisit (visit_id);
ALTER TABLE dbo.Catch ADD CONSTRAINT FK_Catch_FishSpecies FOREIGN KEY (species_id) REFERENCES dbo.FishSpecies (species_id);
ALTER TABLE dbo.Catch ADD CONSTRAINT FK_Catch_Quality FOREIGN KEY (quality_id) REFERENCES dbo.Quality (quality_id);
ALTER TABLE dbo.Sale ADD CONSTRAINT FK_Sale_Buyer FOREIGN KEY (buyer_id) REFERENCES dbo.Buyer (buyer_id);
ALTER TABLE dbo.Sale ADD CONSTRAINT FK_Sale_Employee FOREIGN KEY (employee_id) REFERENCES dbo.Employee (employee_id);
ALTER TABLE dbo.SaleItem ADD CONSTRAINT FK_SaleItem_Sale FOREIGN KEY (sale_id) REFERENCES dbo.Sale (sale_id) ON DELETE CASCADE;
ALTER TABLE dbo.SaleItem ADD CONSTRAINT FK_SaleItem_FishSpecies FOREIGN KEY (species_id) REFERENCES dbo.FishSpecies (species_id);
ALTER TABLE dbo.SaleItem ADD CONSTRAINT FK_SaleItem_Quality FOREIGN KEY (quality_id) REFERENCES dbo.Quality (quality_id);
GO

-- Индексы по внешним ключам
CREATE INDEX IX_Vessel_type_id ON dbo.Vessel (type_id);
CREATE INDEX IX_Trip_vessel_id ON dbo.Trip (vessel_id);
CREATE INDEX IX_Employee_position_id ON dbo.Employee (position_id);
CREATE INDEX IX_CrewMember_trip_id ON dbo.CrewMember (trip_id);
CREATE INDEX IX_CrewMember_employee_id ON dbo.CrewMember (employee_id);
CREATE INDEX IX_CrewMember_position_id ON dbo.CrewMember (position_id);
CREATE INDEX IX_GroundVisit_trip_id ON dbo.GroundVisit (trip_id);
CREATE INDEX IX_GroundVisit_ground_id ON dbo.GroundVisit (ground_id);
CREATE INDEX IX_Catch_visit_id ON dbo.Catch (visit_id);
CREATE INDEX IX_Catch_species_id ON dbo.Catch (species_id);
CREATE INDEX IX_Catch_quality_id ON dbo.Catch (quality_id);
CREATE INDEX IX_Sale_buyer_id ON dbo.Sale (buyer_id);
CREATE INDEX IX_Sale_employee_id ON dbo.Sale (employee_id);
CREATE INDEX IX_SaleItem_sale_id ON dbo.SaleItem (sale_id);
CREATE INDEX IX_SaleItem_species_id ON dbo.SaleItem (species_id);
CREATE INDEX IX_SaleItem_quality_id ON dbo.SaleItem (quality_id);
GO