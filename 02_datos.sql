USE Servicio_Tecnico_BD2;
GO

-- Carga de tipos de equipo (IDs 1 al 4)
INSERT INTO tipo (nombreTipo) VALUES
('Notebook'),
('PC'),
('Celular'),
('Tablet');
GO

-- Carga de clientes (IDs 1 al 10, con ID 6 dado de baja lógica)
INSERT INTO Cliente (cuit, nombre, apellido, telefono, email, direccion, tipoCliente, eliminado) VALUES
('20-30456789-2', 'Juan', 'Pérez', '1143210987', 'juan.perez@email.com', 'Av. Corrientes 1234', 1, 0),
('27-35123456-4', 'María', 'Gómez', '1156781234', 'maria.gomez@email.com', 'Rivadavia 543', 1, 0),
('30-71458963-9', 'Empresa', 'Alfa S.A.', '1122334455', 'contacto@alfa.com', 'San Martín 987', 2, 0),
('20-28987654-1', 'Carlos', 'Rodríguez', NULL, 'carlos.rod@email.com', NULL, 1, 0),
('27-40123987-5', 'Ana', 'Martínez', '3414987654', NULL, 'Pellegrini 1500', 1, 0),
('20-32456123-8', 'Diego', 'Fernández', '2614567890', 'diego.f@email.com', 'San Martín 456', 3, 1),
('27-29456781-3', 'Laura', 'López', NULL, NULL, 'Belgrano 789', 1, 0),
('33-65432109-9', 'Distribuidora', 'Sur SRL', '1133221100', 'info@distsur.com', 'Av. Mitre 3210', 2, 0),
('20-38112233-4', 'Santiago', 'Álvarez', '3517654321', 'santi.alvarez@email.com', 'Colón 123', 1, 0),
('27-33445566-2', 'Florencia', 'Díaz', '1165439876', 'flor.diaz@email.com', 'Santa Fe 2345', 1, 0);
GO

-- Carga de empleados (E004 dado de baja lógica para probar validaciones)
INSERT INTO Empleado (legajo, nombre, apellido, eliminado) VALUES
('E001', 'Carlos', 'Giménez', 0),
('E002', 'Patricia', 'Sosa', 0),
('E003', 'Martín', 'Palermo', 0),
('E004', 'Lucía', 'Fernández', 1);
GO

-- Carga de equipos (IDs 1 al 8, respetando 1 notebook / 2 PC / 3 celular / 4 tablet)
INSERT INTO Equipo (idCliente, tipoEquipo, marca, descripcion, eliminado) VALUES
(1, 3, 'Samsung', 'Celular Galaxy S23 Ultra Black', 0),
(2, 4, 'Apple', 'Tablet iPad Air 64GB Silver', 0),
(3, 1, 'Lenovo', 'Notebook ThinkPad L14 Core i5', 0),
(5, 3, 'Motorola', 'Celular Moto G84 5G Blue', 0),
(4, 1, 'ASUS', 'Notebook Zenbook Oled 14', 0),
(6, 4, 'Xiaomi', 'Tablet Redmi Pad SE 128GB', 1),
(1, 1, 'HP', 'Notebook HP ProBook 450 G9', 0),
(8, 2, 'Dell', 'PC Escritorio OptiPlex 7090', 0);
GO

-- Carga de reparaciones (IDENTITY arranca en 100 y genera órdenes 100 a 104 cubriendo estados 1, 2, 3 y 4)
INSERT INTO Reparacion (nroEquipo, legajo, fechaIngreso, fechaEntrega, estado, eliminado) VALUES
(1, 'E001', '2026-10-15', '2026-10-18', 4, 0),
(2, 'E002', '2026-10-20', NULL, 1, 0),
(3, 'E001', '2026-10-22', NULL, 2, 0),
(5, 'E002', '2026-10-25', NULL, 3, 0),
(8, 'E003', '2026-10-28', NULL, 2, 0);
GO

-- Carga de detalles de reparación
INSERT INTO Detalle_Reparacion (nroReparacion, importe, detalleFalla, eliminado) VALUES
(100, 45000.00, 'Cambio de módulo de pantalla táctil astillada', 0),
(100, 15000.00, 'Cambio de pin de carga USB-C', 0),
(101, 0.00, 'Diagnóstico inicial: No enciende tras caída al agua', 0),
(102, 18500.50, 'Limpieza interna de ventiladores y cambio de pasta térmica', 0),
(102, 9500.00, 'Formateo e instalación de sistema operativo', 0),
(103, 0.00, 'Revisión por falla en micrófono principal', 0),
(104, 32000.00, 'Cambio de batería interna degradada', 0)
GO


