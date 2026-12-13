USE Servicio_Tecnico_BD2;
GO
-- Vista 1: listado de trabajos pendientes o en proceso que siguen en el taller

CREATE VIEW VW_TrabajosPendientes AS
SELECT 
    R.nroReparacion AS NroOrden,
    C.apellido + ', ' + C.nombre AS Apellido_nombre_Cliente,
    T.nombreTipo AS TipoEquipo,
    E.marca AS Marca,
    E.descripcion AS Descripcion,
    R.fechaIngreso AS FechaIngreso,
    DATEDIFF(DAY, R.fechaIngreso, GETDATE()) AS DiasEnTaller,
    Tec.apellido + ', ' + Tec.nombre AS Tecnico,
    CASE R.estado
        WHEN 1 THEN 'Pendiente'
        WHEN 2 THEN 'En proceso'
        WHEN 3 THEN 'Listo para retirar'
    END AS Estado
FROM Reparacion R
INNER JOIN Equipo E ON R.nroEquipo = E.nroEquipo
INNER JOIN tipo T ON E.tipoEquipo = T.tipoEquipo
INNER JOIN Empleado Tec ON R.legajo = Tec.legajo
INNER JOIN Cliente C ON E.idCliente = C.idCliente
WHERE R.estado IN (1, 2, 3) AND R.fechaEntrega IS NULL AND R.eliminado = 0;
GO

-- Vista 2: Resumen general de reparaciones con su importe total calculado con la funcion

CREATE VIEW VW_ResumenReparaciones AS
SELECT 
    R.nroReparacion AS NroOrden,
    C.cuit AS CuitCliente,
    C.apellido + ', ' + C.nombre AS Cliente,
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
    END AS EstadoActual,
    dbo.FN_CalcularTotalReparacion(R.nroReparacion) AS ImporteTotal
FROM Reparacion R
INNER JOIN Equipo E ON R.nroEquipo = E.nroEquipo
INNER JOIN tipo T ON E.tipoEquipo = T.tipoEquipo
INNER JOIN Cliente C ON E.idCliente = C.idCliente
INNER JOIN Empleado Tec ON R.legajo = Tec.legajo
WHERE R.eliminado = 0;
GO

-- Vista 3: cantidad de reparaciones en curso y finalizadas por cada tecnico

CREATE VIEW VW_RendimientoTecnicos AS
SELECT 
    Emp.legajo AS Legajo,
    Emp.apellido + ', ' + Emp.nombre AS Tecnico,
    (
        SELECT COUNT(*) 
        FROM Reparacion R 
        WHERE R.legajo = Emp.legajo AND R.estado IN (1, 2) AND R.eliminado = 0
    ) AS ReparacionesEnCurso,
    (
        SELECT COUNT(*) 
        FROM Reparacion R 
        WHERE R.legajo = Emp.legajo AND R.estado IN (3, 4) AND R.eliminado = 0
    ) AS ReparacionesFinalizadas,
    (
        SELECT COUNT(*) 
        FROM Reparacion R 
        WHERE R.legajo = Emp.legajo AND R.eliminado = 0
    ) AS TotalAsignadas
FROM Empleado Emp
WHERE Emp.eliminado = 0;
GO

-- Vista 4: Reparaciones con los detalles agrupados en una sola columna

CREATE VIEW VW_DetallesReparaciones as
SELECT R.nroReparacion, R.eliminado, E.tipoEquipo, E.nroEquipo, E.marca, E.descripcion, T.nombreTipo, 
       R.fechaIngreso, R.fechaEntrega,
       CASE R.Estado 
             WHEN 1 THEN 'Pendiente' 
             WHEN 2 THEN 'En reparacion' 
             WHEN 3 THEN 'Listo para retirar' 
             WHEN 4 THEN 'Entregado' 
       END 
       AS Estado, 
       EM.Nombre AS EmpNombre, 
       EM.Apellido AS EmpApellido, 
       EM.Legajo AS EmpLegajo,
       STRING_AGG(DREP.detalleFalla, ', ') AS DetalleReparacion,
       SUM(DREP.importe) AS ImporteTotal
FROM Reparacion R 
INNER JOIN Equipo E ON E.NroEquipo = R.nroEquipo 
INNER JOIN Empleado EM ON EM.legajo = R.legajo 
INNER JOIN tipo T ON E.tipoEquipo = T.tipoEquipo
LEFT JOIN Detalle_Reparacion DREP ON R.nroReparacion = DREP.nroReparacion
GROUP BY 
    R.nroReparacion, R.eliminado, E.tipoEquipo, E.nroEquipo, E.marca, E.descripcion, 
    T.nombreTipo, R.fechaIngreso, R.fechaEntrega, R.Estado, EM.Nombre, EM.Apellido, 
    EM.Legajo
GO

-- Vista 5: Equipos que no fueron entregaron.

CREATE VIEW VW_EquiposEnTaller as
SELECT DISTINCT 
        eq.nroEquipo as NumeroEquipo, cli.apellido +', ' + cli.nombre as NombreCliente,
		T.nombreTipo, marca, descripcion, estado
		FROM equipo as eq 
		inner join Reparacion as R on r.nroEquipo = eq.nroEquipo and estado != 4
        inner join Cliente as Cli 
		on eq.idCliente = cli.idCliente inner join tipo as T on eq.tipoEquipo = t.tipoEquipo


