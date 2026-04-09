-- 1. Inserción de la primera categoría (CT CONVENCIONAL 34,5KVA)
EXEC DESIGN.API_Insert_Category 
    @Description = 'CT CONVENCIONAL 34,5KVA', 
    @UserInsert = 'admin_user',
    @Eliminado = 0;

-- 2. Inserción de la segunda categoría (BT AEREO MONO)
EXEC DESIGN.API_Insert_Category 
    @Description = 'BT AEREO MONO', 
    @UserInsert = 'admin_user',
    @Eliminado = 0;

-- 3. Inserción de una categoría adicional de la imagen para validar el correlativo
EXEC DESIGN.API_Insert_Category 
    @Description = 'TRAFO 1F AUTOP TP, 34,5 KV/ 120/240 V, 25 KVA', 
    @UserInsert = 'developer_test',
    @Eliminado = 0;

-- 4. Verificación de los resultados
EXEC DESIGN.API_Select_Categories @IncluirEliminados = 0;