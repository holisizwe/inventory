-- Database created by Andile Msani, 22/07/2025

-- Force close all connections and drop the DB if it exists
USE master;
GO

IF DB_ID('assetdb') IS NOT NULL
BEGIN
    ALTER DATABASE assetdb SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE assetdb;
END
GO

CREATE DATABASE assetdb;
GO

USE assetdb;
GO

-- ========================================================
-- ADMINISTRATORS TABLE
-- ========================================================
CREATE TABLE administrators (
    id INT IDENTITY(1,1) PRIMARY KEY,
    firstname VARCHAR(255) NOT NULL,
    surname VARCHAR(255) DEFAULT NULL,
    permission_id INT DEFAULT 1,
    email VARCHAR(255) UNIQUE DEFAULT NULL,
    emp_no VARCHAR(255) UNIQUE DEFAULT NULL,
    tel_no VARCHAR(12) DEFAULT NULL,
    cell_no VARCHAR(12) DEFAULT NULL,
    pass_hash VARCHAR(255) DEFAULT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    -- self-referencing FKs added *after* creation to avoid circular issue
);
GO

-- Insert default admin manually before adding FK constraints
INSERT INTO administrators (firstname)
VALUES ('admin');
GO

-- Add foreign key constraints after initial admin exists
ALTER TABLE administrators
ADD CONSTRAINT FK_admin_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_admin_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id);
GO


-- ========================================================
-- PERMISSIONS TABLE
-- ========================================================
CREATE TABLE permissions (
    id INT IDENTITY(1,1) PRIMARY KEY,
    permission INT NOT NULL,
    alias VARCHAR(255) NOT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_permissions_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_permissions_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO

INSERT INTO permissions (permission, alias)
VALUES (1, 'Administrator'),
       (2, 'User'),
       (3, 'Client'),
       (4, 'External');
GO


-- ========================================================
-- USERS TABLE
-- ========================================================
CREATE TABLE users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    firstname VARCHAR(255) NOT NULL,
    surname VARCHAR(255) NOT NULL,
    permission_id INT DEFAULT 2,
    email VARCHAR(255) UNIQUE NOT NULL,
    emp_no VARCHAR(255) UNIQUE NOT NULL,
    tel_no VARCHAR(12) NOT NULL,
    cell_no VARCHAR(12) NOT NULL,
    pass_hash VARCHAR(255) NOT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_users_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_users_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- PLANTS TABLE
-- ========================================================
CREATE TABLE plants (
    id INT IDENTITY(1,1) PRIMARY KEY,
    alias VARCHAR(255) NOT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_plants_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_plants_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- PLANT SUBSECTIONS
-- ========================================================
CREATE TABLE plant_subsections (
    id INT IDENTITY(1,1) PRIMARY KEY,
    alias VARCHAR(255) NOT NULL,
    plant_id INT DEFAULT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_plant_subsections_plant FOREIGN KEY (plant_id) REFERENCES plants(id),
    CONSTRAINT FK_plant_subsections_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_plant_subsections_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- COST CODES
-- ========================================================
CREATE TABLE cost_codes (
    id INT IDENTITY(1,1) PRIMARY KEY,
    cost_code VARCHAR(255) NOT NULL,
    plant_id INT,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_cost_codes_plant FOREIGN KEY (plant_id) REFERENCES plants(id),
    CONSTRAINT FK_cost_codes_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_cost_codes_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- CLIENTS
-- ========================================================
CREATE TABLE clients (
    id INT IDENTITY(1,1) PRIMARY KEY,
    firstname VARCHAR(255) NOT NULL,
    surname VARCHAR(255) NOT NULL,
    rights INT DEFAULT 3,
    is_rep BIT DEFAULT 0,
    rep_id INT DEFAULT NULL,
    plant_id INT DEFAULT NULL,
    cost_code_id INT DEFAULT NULL,
    email VARCHAR(255) UNIQUE DEFAULT NULL,
    emp_no VARCHAR(255) UNIQUE DEFAULT NULL,
    tel_no VARCHAR(12) DEFAULT NULL,
    cell_no VARCHAR(12) DEFAULT NULL,
    pass_hash VARCHAR(255) DEFAULT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_clients_rep FOREIGN KEY (rep_id) REFERENCES clients(id),
    CONSTRAINT FK_clients_plant FOREIGN KEY (plant_id) REFERENCES plants(id),
    CONSTRAINT FK_clients_cost_code FOREIGN KEY (cost_code_id) REFERENCES cost_codes(id),
    CONSTRAINT FK_clients_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_clients_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- CATEGORIES
-- ========================================================
CREATE TABLE categories (
    id INT IDENTITY(1,1) PRIMARY KEY,
    alias VARCHAR(255),
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_categories_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_categories_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- MAKERS
-- ========================================================
CREATE TABLE makers (
    id INT IDENTITY(1,1) PRIMARY KEY,
    alias VARCHAR(255),
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_makers_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_makers_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- MODELS
-- ========================================================
CREATE TABLE models (
    id INT IDENTITY(1,1) PRIMARY KEY,
    maker_id INT NOT NULL,
    alias VARCHAR(255) NOT NULL,
    category_id INT NOT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_models_maker FOREIGN KEY (maker_id) REFERENCES makers(id),
    CONSTRAINT FK_models_category FOREIGN KEY (category_id) REFERENCES categories(id),
    CONSTRAINT FK_models_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_models_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- ASSETS
-- ========================================================
CREATE TABLE assets (
    id INT IDENTITY(1,1) PRIMARY KEY,
    model_id INT NOT NULL,
    serial_no VARCHAR(255) UNIQUE NOT NULL,
    asset_no VARCHAR(255) UNIQUE NOT NULL,
    category_id INT DEFAULT NULL,
    descrip VARCHAR(MAX) DEFAULT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_assets_model FOREIGN KEY (model_id) REFERENCES models(id),
    CONSTRAINT FK_assets_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_assets_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- ACCESSORIES
-- ========================================================
CREATE TABLE accessories (
    id INT IDENTITY(1,1) PRIMARY KEY,
    alias VARCHAR(255) NOT NULL,
    descrip VARCHAR(MAX) DEFAULT NULL,
    serial_no VARCHAR(255) UNIQUE DEFAULT NULL,
    category_id INT DEFAULT NULL,
    make_id INT DEFAULT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_accessories_make FOREIGN KEY (make_id) REFERENCES makers(id),
    CONSTRAINT FK_accessories_category FOREIGN KEY (category_id) REFERENCES categories(id),
    CONSTRAINT FK_accessories_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_accessories_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- QUOTES
-- ========================================================
CREATE TABLE quotes (
    id INT IDENTITY(1,1) PRIMARY KEY,
    reference VARCHAR(255) NOT NULL
);
GO


-- ========================================================
-- SPARES
-- ========================================================
CREATE TABLE spares (
    id INT IDENTITY(1,1) PRIMARY KEY,
    alias VARCHAR(255),
    category_id INT DEFAULT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_spares_category FOREIGN KEY (category_id) REFERENCES categories(id),
    CONSTRAINT FK_spares_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_spares_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO


-- ========================================================
-- REPAIRS
-- ========================================================
CREATE TABLE repairs (
    id INT IDENTITY(1,1) PRIMARY KEY,
    reference VARCHAR(255),
    summary VARCHAR(MAX),
    maker_id INT NOT NULL,
    model_id INT NOT NULL,
    asset_id INT DEFAULT NULL,
    status_id INT DEFAULT NULL,
    client_id INT DEFAULT NULL,
    created_by INT DEFAULT 1,
    date_created DATETIME DEFAULT GETDATE(),
    modified_by INT DEFAULT NULL,
    date_modified DATETIME DEFAULT NULL,
    CONSTRAINT FK_repairs_asset FOREIGN KEY (asset_id) REFERENCES assets(id),
    CONSTRAINT FK_repairs_maker FOREIGN KEY (maker_id) REFERENCES makers(id),
    CONSTRAINT FK_repairs_model FOREIGN KEY (model_id) REFERENCES models(id),
    CONSTRAINT FK_repairs_created_by FOREIGN KEY (created_by) REFERENCES administrators(id),
    CONSTRAINT FK_repairs_modified_by FOREIGN KEY (modified_by) REFERENCES administrators(id)
);
GO
