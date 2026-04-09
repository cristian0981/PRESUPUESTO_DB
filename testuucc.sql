EXEC DESIGN.API_Insert_UUCC 
    @Code_uucc = '2002225522', 
    @Name = 'ARMADO B.T. FL NEUTRO FIADOR 1/0 EN POSTE MT', 
    @Project_id = 101, 
    @Uucc_cost = 150.50, 
    @Labor_cost = 45.00, 
    @Category_id = 2, -- Relación con 'BT AEREO MONO'
    @UserInsert = 'ingeniero_diseno';

-- Ejemplo 2: Registro de línea tensada
EXEC DESIGN.API_Insert_UUCC 
    @Code_uucc = '2002225529', 
    @Name = 'METRO DE LINEA TENSADA TRIPLEX 1/0', 
    @Project_id = 101, 
    @Uucc_cost = 12.75, 
    @Labor_cost = 5.20, 
    @Category_id = 2, 
    @UserInsert = 'ingeniero_diseno';


-- Consultar todas las UUCC de la categoría 2 (BT AEREO MONO)
EXEC DESIGN.API_Select_UUCC 
    @Category_id = 2, 
    @IncluirEliminados = 0;