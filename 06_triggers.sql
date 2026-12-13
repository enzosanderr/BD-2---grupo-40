USE Servicio_Tecnico_BD2;
GO

-- 1. trigger para auditar el alta de un nuevo cliente

CREATE TRIGGER TR_Cliente_Insert
ON Cliente
AFTER INSERT
AS
BEGIN
    INSERT INTO Auditoria (tabla, accion, detalle)
    SELECT 'Cliente', 'INSERT', 'Se insertó el cliente ID ' + CAST(idCliente AS VARCHAR(10)) + ' - CUIT: ' + cuit
    FROM inserted;
END;
GO

-- 2. trigger para auditar el alta de un nuevo equipo

CREATE TRIGGER TR_Equipo_Insert
ON Equipo
AFTER INSERT
AS
BEGIN
    INSERT INTO Auditoria (tabla, accion, detalle)
    SELECT 'Equipo', 'INSERT', 'Se insertó el equipo Nro ' + CAST(nroEquipo AS VARCHAR(10)) + ' - Marca: ' + marca
    FROM inserted;
END;
GO

-- 3. trigger para realizar baja logica en lugar de eliminar fisicamente un detalle

CREATE TRIGGER TR_DetalleReparacion_Delete
ON Detalle_Reparacion
INSTEAD OF DELETE
AS
BEGIN
    UPDATE Detalle_Reparacion
    SET eliminado = 1
    WHERE idDetalle IN (SELECT idDetalle FROM deleted);

    INSERT INTO Auditoria (tabla, accion, detalle)
    SELECT 'Detalle_Reparacion', 'DELETE', 'Se eliminó (baja lógica) detalle ID ' + CAST(idDetalle AS VARCHAR(10))
    FROM deleted;
END;
GO

-- 4. trigger al insertar un detalle: valida que la reparacion no este entregada, actualiza el estado y audita

CREATE TRIGGER TR_DetalleReparacion_Insert
ON Detalle_Reparacion
AFTER INSERT
AS
BEGIN
    DECLARE @idDetalle INT;
    DECLARE @nroReparacion INT;
    DECLARE @importe DECIMAL(10,2);
    DECLARE @estadoActual INT;

    SELECT @idDetalle = idDetalle, @nroReparacion = nroReparacion, @importe = importe
    FROM inserted;

    SELECT @estadoActual = estado
    FROM Reparacion
    WHERE nroReparacion = @nroReparacion;

    -- Si la reparacion ya fue entregada (estado 4), no se permite agregar detalles
    IF @estadoActual = 4
    BEGIN
        RAISERROR('No se pueden agregar detalles a una reparación ya entregada.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Si la reparacion estaba PENDIENTE (1), pasa a EN PROCESO (2)
    IF @estadoActual = 1
    BEGIN
        UPDATE Reparacion
        SET estado = 2
        WHERE nroReparacion = @nroReparacion;
    END

    INSERT INTO Auditoria (tabla, accion, detalle)
    VALUES ('Detalle_Reparacion', 'INSERT', 'Se agregó detalle ID ' + CAST(@idDetalle AS VARCHAR(10)) + ' con importe $' + CAST(@importe AS VARCHAR(20)));
END;
GO

-- 5. trigger al modificar una reparacion: asigna fechaEntrega cuando pasa a ENTREGADO (4) y audita el cambio

CREATE TRIGGER TR_Reparacion_Update
ON Reparacion
AFTER UPDATE
AS
BEGIN
    DECLARE @nroReparacion INT;
    DECLARE @estadoAnterior INT;
    DECLARE @estadoNuevo INT;

    SELECT @nroReparacion = nroReparacion, @estadoNuevo = estado FROM inserted;
    SELECT @estadoAnterior = estado FROM deleted;
    IF @estadoNuevo = 4
    BEGIN
        UPDATE Reparacion
        SET fechaEntrega = GETDATE()
        WHERE nroReparacion = @nroReparacion AND fechaEntrega IS NULL;
    END
    IF @estadoAnterior <> @estadoNuevo
    BEGIN
        INSERT INTO Auditoria (tabla, accion, detalle)
        VALUES ('Reparacion', 'UPDATE', 'Reparación Nro ' + CAST(@nroReparacion AS VARCHAR(10)) + ' cambió de estado ' + CAST(@estadoAnterior AS VARCHAR(5)) + ' a ' + CAST(@estadoNuevo AS VARCHAR(5)));
    END
END;
GO