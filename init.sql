

/* =========================
   TABLA: categories
========================= */
CREATE TABLE DESIGN.categories(
	category_id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	name VARCHAR(255) NULL,
	deleted BIT DEFAULT 0,
	user_insert VARCHAR(100) NOT NULL,
	created_at DATETIME DEFAULT GETDATE(),
	user_update VARCHAR(100) NULL,
	updated_at DATETIME NULL
);
GO

/* =========================
   TABLA: extraction
========================= */
CREATE TABLE DESIGN.extraction(
	extraction_id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	name VARCHAR(255) NULL,
	deleted BIT DEFAULT 0,
	user_insert VARCHAR(100) NOT NULL,
	created_at DATETIME DEFAULT GETDATE(),
	user_update VARCHAR(100) NULL,
	updated_at DATETIME NULL
);
GO

/* =========================
   TABLA: uucc
========================= */
CREATE TABLE DESIGN.uucc(
	uucc_id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	code_uucc VARCHAR(50) NOT NULL,
	name VARCHAR(255) NOT NULL,
	project_id BIGINT NOT NULL,
	uucc_cost DECIMAL(18,2) NOT NULL,
	labor_cost DECIMAL(18,3) NOT NULL,
	deleted BIT DEFAULT 0,
	user_insert VARCHAR(100) NOT NULL,
	created_at DATETIME DEFAULT GETDATE(),
	user_update VARCHAR(100) NULL,
	updated_at DATETIME NULL,
	category_id BIGINT NULL
);
GO

/* =========================
   TABLA: extraction_detail
========================= */
CREATE TABLE DESIGN.extraction_detail(
	extraction_detail_id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	extraction_id BIGINT NOT NULL,
	uucc_id BIGINT NOT NULL,
	project_id BIGINT NOT NULL,
	support_id VARCHAR(50) NOT NULL,
	quantity BIGINT NOT NULL,
	unit_material_cost DECIMAL(18,2) NULL,
	unit_labor_cost DECIMAL(18,2) NULL,
	deleted BIT DEFAULT 0,
	user_insert VARCHAR(100) NOT NULL,
	created_at DATETIME DEFAULT GETDATE(),
	user_update VARCHAR(100) NULL,
	updated_at DATETIME NULL
);
GO

/* =========================
   TABLA: budget
========================= */
CREATE TABLE DESIGN.budget(
	budget_id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	extraction_id BIGINT NOT NULL,
	total_material_cost DECIMAL(18,2) NULL,
	total_labor_cost DECIMAL(18,2) NULL,
	total_cost DECIMAL(18,2) NULL,
	created_at DATETIME DEFAULT GETDATE()
);
GO

/* =========================
   TABLA: budget_detail
========================= */
CREATE TABLE DESIGN.budget_detail(
	budget_detail_id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	budget_id BIGINT NOT NULL,
	support_id VARCHAR(50) NOT NULL,
	uucc_cost DECIMAL(18,2) NULL,
	labor_cost DECIMAL(18,2) NULL,
	total_cost DECIMAL(18,2) NULL,
	uucc_id BIGINT NULL
);
GO

/* =========================
   FOREIGN KEYS
========================= */
ALTER TABLE DESIGN.uucc
ADD CONSTRAINT FK_uucc_category
FOREIGN KEY (category_id) REFERENCES DESIGN.categories(category_id);
GO

ALTER TABLE DESIGN.extraction_detail
ADD CONSTRAINT FK_extraction_detail_extraction
FOREIGN KEY (extraction_id) REFERENCES DESIGN.extraction(extraction_id);
GO

ALTER TABLE DESIGN.extraction_detail
ADD CONSTRAINT FK_extraction_detail_uucc
FOREIGN KEY (uucc_id) REFERENCES DESIGN.uucc(uucc_id);
GO

ALTER TABLE DESIGN.budget
ADD CONSTRAINT FK_budget_extraction
FOREIGN KEY (extraction_id) REFERENCES DESIGN.extraction(extraction_id);
GO

ALTER TABLE DESIGN.budget_detail
ADD CONSTRAINT FK_budget_detail_budget
FOREIGN KEY (budget_id) REFERENCES DESIGN.budget(budget_id);
GO