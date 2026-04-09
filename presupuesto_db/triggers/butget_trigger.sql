CREATE TRIGGER DESIGN.API_trg_AfterInsertExtractionDetail
ON DESIGN.extraction_detail
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @extraction_id INT = (SELECT TOP 1 extraction_id FROM inserted);
    DECLARE @new_budget_id INT;

    -- Insertar cabecera
    INSERT INTO DESIGN.budget (extraction_id, total_material_cost, total_labor_cost, total_cost, created_at)
    SELECT extraction_id, SUM(quantity * unit_material_cost), SUM(quantity * unit_labor_cost), 
           SUM((quantity * unit_material_cost) + (quantity * unit_labor_cost)), GETDATE()
    FROM DESIGN.extraction_detail WHERE extraction_id = @extraction_id AND deleted = 0
    GROUP BY extraction_id;

    SET @new_budget_id = SCOPE_IDENTITY();

    -- INSERTAR DETALLE (Ahora con uucc_id)
    INSERT INTO DESIGN.budget_detail (budget_id, support_id, uucc_cost, labor_cost, total_cost, uucc_id)
    SELECT @new_budget_id, support_id, unit_material_cost, unit_labor_cost, 
           (quantity * unit_material_cost) + (quantity * unit_labor_cost), uucc_id -- <--- AQUÍ ESTÁ LA MAGIA
    FROM inserted;
END