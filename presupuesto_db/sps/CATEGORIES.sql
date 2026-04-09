CREATE PROCEDURE DESIGN.API_Insert_Category
    @Description VARCHAR(255),
    @UserInsert VARCHAR(1000),
    @FechaInsert DATETIME = NULL,
    @Eliminado BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRANSACTION;
    BEGIN TRY
        
        -- Insertamos solo la descripción y auditoría. 
        -- El IDENTITY y el Code se generan solos.
        INSERT INTO DESIGN.categories
        (
            description,
            user_insert,
            created_at,
            deleted
        )
        VALUES
        (
            @Description,
            @UserInsert,
            COALESCE(@FechaInsert, GETDATE()),
            @Eliminado
        );

        -- Retornamos el ID generado
        SELECT SCOPE_IDENTITY() AS NewId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;



CREATE PROCEDURE DESIGN.API_Select_Categories
    @IncluirEliminados BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT 
            category_id,
            description,
            code, -- Este campo viene calculado automáticamente por la tabla
            user_insert,
            created_at,
            user_update,
            updated_at,
            deleted
        FROM DESIGN.categories
        WHERE (@IncluirEliminados = 1 OR deleted = 0)
        ORDER BY category_id ASC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;



CREATE PROCEDURE DESIGN.API_Update_Category
    @Category_id INT,
    @Description VARCHAR(255),
    @UserUpdate VARCHAR(1000),
    @FechaUpdate DATETIME = NULL,
    @Eliminado BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRANSACTION;
    BEGIN TRY
        
        UPDATE DESIGN.categories
        SET 
            description = @Description,
            user_update = @UserUpdate,
            updated_at = COALESCE(@FechaUpdate, GETDATE()),
            deleted = @Eliminado
        WHERE category_id = @Category_id;

        SELECT @Category_id AS UpdatedId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;