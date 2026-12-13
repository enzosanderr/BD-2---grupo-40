USE Servicio_Tecnico_BD2;
GO

-- 1. procedimiento de reporte: devuelve el historial de reparaciones de un cliente

CREATE PROCEDURE sp_ReporteHistorialCliente(
    @idCliente INT
)
AS
BEGIN
    -- se verifica que el cliente exista y tambien que este activo
    IF (SELECT COUNT(*) FROM Cliente WHERE idCliente = @idCliente AND eliminado = 0) = 0
    BEGIN
        RAISERROR('El cliente indicado no existe o está dado de baja.', 16, 1);
        RETURN
    END

    SELECT 
        R.nroReparacion AS NroOrden,
        C.apellido + ', ' + C.nombre AS Cliente,
        C.cuit AS CUIT,
        T.nombreTipo AS TipoEquipo,
        E.marca AS Marca,
        E.descripcion AS Equipo,
        Tec.apellido + ', ' + Tec.nombre AS Tecnico,
        R.fechaIngreso AS FechaIngreso,
        R.fechaEntrega AS FechaEntrega,
        CASE R.estado
            WHEN 1 THEN 'Pendiente'
            WHEN 2 THEN 'En proceso'
            WHEN 3 THEN 'Listo para retirar'
            WHEN 4 THEN 'Entregado'
        END AS Estado,
        dbo.FN_CalcularTotalReparacion(R.nroReparacion) AS ImporteTotal
    FROM Reparacion R
    INNER JOIN Equipo E ON R.nroEquipo = E.nroEquipo
    INNER JOIN tipo T ON E.tipoEquipo = T.tipoEquipo
    INNER JOIN Cliente C ON E.idCliente = C.idCliente
    INNER JOIN Empleado Tec ON R.legajo = Tec.legajo
    WHERE C.idCliente = @idCliente AND R.eliminado = 0
    ORDER BY R.fechaIngreso DESC
END
GO

-- 2. procedimiento de accion: registra una nueva orden de reparacion con su detalle inicial

CREATE PROCEDURE sp_RegistrarOrdenReparacion(
    @nroEquipo INT,
    @legajo VARCHAR(10),
    @detalleFalla VARCHAR(100),
    @importe DECIMAL(10, 2)
)
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        -- valido que el equipo exista y que no este eliminado
        IF (SELECT COUNT(*) FROM Equipo WHERE nroEquipo = @nroEquipo AND eliminado = 0) = 0
        BEGIN
            RAISERROR('El equipo indicado no existe o está dado de baja.', 16, 1);
        END

        -- valido que el tecnico exista y no este eliminado
        IF (SELECT COUNT(*) FROM Empleado WHERE legajo = @legajo AND eliminado = 0) = 0
        BEGIN
            RAISERROR('El técnico indicado no existe o está dado de baja.', 16, 1);
        END

        -- valido que se haya cargado una descripcion de la falla
        IF @detalleFalla IS NULL OR @detalleFalla = ''
        BEGIN
            RAISERROR('Debe ingresar la descripción de la falla.', 16, 1);
        END

        -- inserto la cabecera de la reparacion
        INSERT INTO Reparacion (nroEquipo, legajo, fechaIngreso, fechaEntrega, estado, eliminado)
        VALUES (@nroEquipo, @legajo, GETDATE(), NULL, 1, 0);

        -- se obtiene el numero de reparacion generado automaticamente
        DECLARE @nroReparacion INT;
        SET @nroReparacion = @@IDENTITY;

        -- inserto el primer detalle de la reparacion
        INSERT INTO Detalle_Reparacion (nroReparacion, importe, detalleFalla, eliminado)
        VALUES (@nroReparacion, @importe, @detalleFalla, 0);

        COMMIT TRANSACTION;
        PRINT 'Orden de reparación registrada correctamente.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @mensajeError VARCHAR(200);
        SET @mensajeError = ERROR_MESSAGE();
        RAISERROR(@mensajeError, 16, 1);
    END CATCH
END;
GO

-- 3. procedimiento de accion: registra un nuevo detalle y cambia el estado de la reparacion.

CREATE PROCEDURE sp_AgregarDetalleYActualizarEstado(
    @NroReparacion int,
    @Detalle nvarchar(100),
    @Estado int,
    @Importe decimal(10,2)
)
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO Detalle_Reparacion (nroReparacion, detalleFalla, Importe)
                    VALUES (@NroReparacion, @Detalle, @Importe)

        UPDATE Reparacion
        SET Estado = @Estado
        WHERE nroReparacion = @NroReparacion;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
            ROLLBACK TRANSACTION;
            RAISERROR ('Error en transaccion..',16,1)
    END CATCH
END
