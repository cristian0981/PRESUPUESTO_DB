CREATE PROCEDURE DESIGN.API_Insert_UUCC
    @Code_uucc VARCHAR(100),
    @Name VARCHAR(255),
    @Project_id INT,
    @Uucc_cost DECIMAL(18,2), -- Usamos Decimal para precisión financiera
    @Labor_cost DECIMAL(18,2),
    @Category_id INT,
    @UserInsert VARCHAR(1000),
    @FechaInsert DATETIME = NULL,
    @Eliminado BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRANSACTION;
    BEGIN TRY
        -- Validación de unicidad para el código técnico
        IF EXISTS (SELECT 1 FROM DESIGN.uucc WHERE code_uucc = @Code_uucc AND deleted = 0)
        BEGIN
            RAISERROR ('El código UUCC ya existe y está activo.', 16, 1);
        END

        INSERT INTO DESIGN.uucc (
            code_uucc,
            name,
            project_id,
            uucc_cost,
            labor_cost,
            category_id,
            user_insert,
            created_at,
            deleted
        )
        VALUES (
            @Code_uucc,
            @Name,
            @Project_id,
            @Uucc_cost,
            @Labor_cost,
            @Category_id,
            @UserInsert,
            COALESCE(@FechaInsert, GETDATE()),
            @Eliminado
        );

        SELECT SCOPE_IDENTITY() AS NewId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR (@ErrorMessage, 16, 1);
    END CATCH
END;

CREATE PROCEDURE DESIGN.API_Update_UUCC
    @Uucc_id INT,
    @Code_uucc VARCHAR(100),
    @Name VARCHAR(255),
    @Project_id INT,
    @Uucc_cost DECIMAL(18,2),
    @Labor_cost DECIMAL(18,2),
    @Category_id INT,
    @UserUpdate VARCHAR(1000),
    @FechaUpdate DATETIME = NULL,
    @Eliminado BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRANSACTION;
    BEGIN TRY
        UPDATE DESIGN.uucc
        SET 
            code_uucc = @Code_uucc,
            name = @Name,
            project_id = @Project_id,
            uucc_cost = @Uucc_cost,
            labor_cost = @Labor_cost,
            category_id = @Category_id,
            user_update = @UserUpdate,
            updated_at = COALESCE(@FechaUpdate, GETDATE()),
            deleted = @Eliminado
        WHERE uucc_id = @Uucc_id;

        SELECT @Uucc_id AS UpdatedId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR (@ErrorMessage, 16, 1);
    END CATCH
END;

CREATE PROCEDURE DESIGN.API_Select_UUCC
    @Category_id INT = NULL, -- Filtro opcional
    @IncluirEliminados BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        u.uucc_id,
        u.code_uucc,
        u.name AS uucc_name,
        u.uucc_cost,
        u.labor_cost,
        u.project_id,
        u.category_id,
        c.description AS category_name,
        c.code AS category_code,
        u.deleted
    FROM DESIGN.uucc u
    LEFT JOIN DESIGN.categories c ON u.category_id = c.category_id
    WHERE (@IncluirEliminados = 1 OR u.deleted = 0)
      AND (@Category_id IS NULL OR u.category_id = @Category_id)
    ORDER BY c.code, u.code_uucc;
END;