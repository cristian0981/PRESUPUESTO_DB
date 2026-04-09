-- CONSULTA PARA REPORTE 
SELECT 
    bd2.budget_detail_id ,
    ca.name AS category_name,
    u2.code_uucc,
    u2.name AS uucc_name,
    ROUND(bd2.uucc_cost, 2) * ed.quantity  AS uucc_cost, 
    ROUND(bd2.labor_cost, 2) * ed.quantity AS labor_cost,
    ed.quantity,
    ed.support_id -- Ahora sabemos a qué apoyo pertenece cada ítem
FROM DESIGN.budget b
INNER JOIN DESIGN.extraction e 
    ON b.extraction_id = e.extraction_id
INNER JOIN DESIGN.budget_detail bd2 
    ON b.budget_id = bd2.budget_id
-- UNIÓN CLAVE: Conectamos el detalle del presupuesto con el detalle de la extracción
INNER JOIN DESIGN.extraction_detail ed 
    ON e.extraction_id = ed.extraction_id 
    AND bd2.uucc_id = ed.uucc_id 
    AND bd2.support_id = ed.support_id -- Cruce por material y por apoyo (PP01, PP02...)
INNER JOIN DESIGN.uucc u2 
    ON bd2.uucc_id = u2.uucc_id
INNER JOIN DESIGN.categories ca 
    ON u2.category_id = ca.category_id
WHERE b.budget_id = 14
ORDER BY ed.support_id, ca.name, bd2.budget_detail_id ASC;