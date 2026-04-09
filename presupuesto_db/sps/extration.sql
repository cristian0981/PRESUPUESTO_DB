CREATE PROCEDURE DESIGN.API_Insert_ExtractionWithDetails
    @json_data NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    -- Variables para extraer del JSON
    DECLARE @project_id INT;
    DECLARE @user NVARCHAR(1000); -- Ajustado a tu estándar de 1000
    DECLARE @name_budget NVARCHAR(255); -- Ajustado a estándar de descripción
    DECLARE @new_extraction_id INT;

    -- Tabla temporal para procesar el detalle
    DECLARE @temp_json_details TABLE (
        support_id NVARCHAR(50),
        code_uucc NVARCHAR(100),
        quantity INT
    );

    BEGIN TRY
        -- 1. Parseo inicial del JSON
        SELECT 
            @project_id = project_id,
            @user = [user],
            @name_budget = name_budget
        FROM OPENJSON(@json_data)
        WITH (
            project_id INT,
            [user] NVARCHAR(1000),
            name_budget NVARCHAR(255)
        );

        INSERT INTO @temp_json_details (support_id, code_uucc, quantity)
        SELECT support_id, code_uucc, quantity
        FROM OPENJSON(@json_data, '$.detail')
        WITH (
            support_id NVARCHAR(50),
            code_uucc NVARCHAR(100),
            quantity INT
        );

        -- Inicia Bloque Transaccional
        BEGIN TRANSACTION;

        -- 2. VALIDACIONES TÉCNICAS
        -- 2.1 Verificar existencia de códigos UUCC
        DECLARE @missing_codes NVARCHAR(MAX);
        SELECT @missing_codes = COALESCE(@missing_codes + ', ', '') + t.code_uucc
        FROM @temp_json_details t
        LEFT JOIN DESIGN.uucc u ON t.code_uucc = u.code_uucc
        WHERE u.uucc_id IS NULL;

        IF @missing_codes IS NOT NULL
        BEGIN
            RAISERROR ('Error: Los siguientes code_uucc no existen: %s', 16, 1, @missing_codes);
        END

        -- 2.2 Validar duplicados en el envío
        IF EXISTS (SELECT 1 FROM @temp_json_details GROUP BY code_uucc HAVING COUNT(*) > 1)
        BEGIN
            RAISERROR ('Error: El JSON contiene códigos UUCC duplicados.', 16, 1);
        END

        -- 3. INSERCIÓN CABECERA (extraction)
        INSERT INTO DESIGN.extraction (
            name, 
            user_insert, 
            created_at,
            deleted
        )
        VALUES (
            @name_budget, 
            @user, 
            GETDATE(),
            0
        );

        SET @new_extraction_id = SCOPE_IDENTITY();

        -- 4. INSERCIÓN DETALLE (extraction_detail)
        -- Nota: Integramos costos directamente de la maestra UUCC para asegurar integridad
        INSERT INTO DESIGN.extraction_detail (
            extraction_id,
            uucc_id,
            project_id,
            support_id,
            quantity,
            unit_material_cost,
            unit_labor_cost,
            user_insert,
            created_at,
            deleted
        )
        SELECT 
            @new_extraction_id,
            u.uucc_id,
            @project_id,
            t.support_id,
            t.quantity,
            u.uucc_cost,
            u.labor_cost,
            @user,
            GETDATE(),
            0
        FROM @temp_json_details t
        INNER JOIN DESIGN.uucc u ON t.code_uucc = u.code_uucc;

        -- 5. RETORNO DE RESULTADO (Igual que en categories)
        SELECT @new_extraction_id AS NewId;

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

-- execute 

DECLARE @mi_json NVARCHAR(MAX) = N'{
"name_budget": "AFINIA",
    "project_id": 4456,
    "user": "admin",
    "detail": [
        { "support_id": "PP01", "code_uucc": 2401000001, "quantity": 1 }

    ]
}';
