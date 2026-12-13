USE Servicio_Tecnico_BD2;
GO
CREATE FUNCTION FN_CalcularTotalReparacion (@nroReparacion INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @total DECIMAL(10,2);

    SELECT @total = ISNULL(SUM(importe), 0)
    FROM Detalle_Reparacion
    WHERE nroReparacion = @nroReparacion AND eliminado = 0;

    RETURN @total;
END;
GO
-- funcion para calcular el importe total de una reparacion sumando sus detalles

