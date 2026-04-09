
ALTER TABLE formap.DESIGN.categories ADD code bigint NOT NULL;




-- ALTER 

/* 1. Eliminamos la columna 'code' existente para recrearla 
   como columna calculada persistida.
*/
ALTER TABLE DESIGN.categories
DROP COLUMN IF EXISTS code;
GO

/* 2. Agregamos la columna calculada. 
   Esta toma el 'category_id' (que es su IDENTITY) y lo formatea a 4 dígitos.
   PERSISTED significa que el valor se calcula al insertar y se almacena en disco.
*/
ALTER TABLE DESIGN.categories
ADD code AS RIGHT('0000' + CAST(category_id AS VARCHAR(4)), 4) PERSISTED;
GO

/* 3. Garantizamos la unicidad del código mediante un Constraint.
   Esto protege la integridad incluso ante eliminaciones lógicas.
*/
ALTER TABLE DESIGN.categories
ADD CONSTRAINT UQ_Categories_Code UNIQUE (code);
GO