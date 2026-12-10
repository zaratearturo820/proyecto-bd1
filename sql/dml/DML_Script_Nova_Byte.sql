-- ============================================================================
-- ETAPA III - SCRIPT DML (poblado inicial / lote de prueba) - NOVABYTE
-- Motor: SQL Server. Requiere el script DDL ya ejecutado sobre la base [NovaByte] vacia.
--
-- NOTAS
--  * Datos ficticios (DNI, CUIL y CUIT con digito verificador valido, telefonos, emails).
--  * Sin tildes ni enie a proposito, para evitar problemas de encoding.
--  * Las columnas IDENTITY (venta, garantia, cotizacion, historial_precio) NO se
--    insertan: los ids salen 1..N en el orden de insercion y las FK dependen de eso.
--  * Como el DDL no tiene triggers, la consistencia esta calculada a mano:
--      - venta.monto_total = suma de cantidad x precio_venta_producto de sus renglones.
--      - stock_disponible = stock inicial - unidades de ventas 'efectuada' - 1 por
--        cada garantia 'reemplazado' (canceladas / reembolsadas reintegran stock).
--  * Todo corre en una transaccion: si algo falla, no queda nada cargado.
--  * TOTAL: 24 personas, 10 vendedores, 10 clientes, 8 tecnicos, 10 direcciones cli,
--    10 proveedores, 10 direcciones prov, 12 productos, 16 provision_producto,
--    10 ventas, 14 detalles, 8 garantias, 10 cotizaciones, 10 historiales.
--  * Roles solapados: 4 personas son a la vez cliente y vendedor (un vendedor nunca
--    figura vendiendose a si mismo).
-- ============================================================================

USE [NovaByte];
GO

SET XACT_ABORT ON; -- revertir automaticamente la transaccion ante errores
BEGIN TRANSACTION;

-- ==========================================================================
-- 1. PERSONA 
-- ==========================================================================
INSERT INTO persona (dni, nombre, apellido, cuil, telefono, email) VALUES
  (34866024, 'Lucia', 'Fernandez', 27348660247, '3794129815', 'lucia.fernandez@novabyte.com'),
  (29061658, 'Martin', 'Gonzalez', 20290616582, '3794993473', 'martin.gonzalez@novabyte.com'),
  (37248078, 'Camila', 'Rojas', 27372480780, '3794234083', 'camila.rojas@novabyte.com'),
  (45841736, 'Sebastian', 'Acosta', 27458417364, '3794661259', 'sebastian.acosta@novabyte.com'),
  (25620223, 'Valentina', 'Benitez', 27256202234, '3794657911', 'valentina.benitez@novabyte.com'),
  (26430558, 'Diego', 'Romero', 20264305587, '3794611316', 'diego.romero@novabyte.com'),
  (41981216, 'Florencia', 'Sosa', 27419812167, '3794993744', 'florencia.sosa@novabyte.com'),
  (27158480, 'Nicolas', 'Duarte', 20271584807, '3794064867', 'nicolas.duarte@novabyte.com'),
  (36270483, 'Ana', 'Villalba', 27362704834, '3794605136', 'ana.villalba@novabyte.com'),
  (43555120, 'Carlos', 'Medina', 20435551204, '3794613984', 'carlos.medina@novabyte.com'),
  (25946120, 'Julieta', 'Ramirez', 27259461206, '3794415949', 'julieta.ramirez@novabyte.com'),
  (41026717, 'Federico', 'Aguirre', 27410267174, '3794051998', 'federico.aguirre@novabyte.com'),
  (31204075, 'Micaela', 'Cabrera', 27312040757, '3794231821', 'micaela.cabrera@novabyte.com'),
  (25258145, 'Pablo', 'Ortiz', 20252581457, '3794048845', 'pablo.ortiz@novabyte.com'),
  (26883910, 'Romina', 'Silva', 27268839106, '3794583705', 'romina.silva@novabyte.com'),
  (38550734, 'Gonzalo', 'Vera', 20385507349, '3794900169', 'gonzalo.vera@novabyte.com'),
  (38031529, 'Juan', 'Perez', 27380315292, '3794139643', 'juan.perez@novabyte.com'),
  (26343959, 'Maria', 'Gomez', 20263439598, '3794303677', 'maria.gomez@novabyte.com'),
  (32075310, 'Luis', 'Lopez', 20320753105, '3794439499', 'luis.lopez@example.com'),
  (27043823, 'Sofia', 'Martinez', 20270438238, '3794151262', 'sofia.martinez@example.com'),
  (42490077, 'Tobias', 'Balenzuela', 27424900775, '3794566950', 'tobias.balenzuela@example.com'),
  (38244500, 'Santiago', 'Ruiz', 20382445008, '3794123514', 'santiago.ruiz@example.com'),
  (25983419, 'Cyntia', 'Dorrego', 27259834193, '3794598646', 'cyntia.dorrego@example.com'),
  (42973477, 'Octavio', 'Arce', 20429734771, '3794323466', 'octavio.arce@example.com');

-- ==========================================================================
-- 2a. VENDEDOR (10)
-- ==========================================================================
INSERT INTO vendedor (dni_vendedor) VALUES
  (36270483), (43555120), (25946120), (41026717), (31204075),
  (25258145), (26883910), (38550734), (38031529), (26343959);

-- ==========================================================================
-- 2b. CLIENTE (10)
-- ==========================================================================
INSERT INTO cliente (dni_cliente) VALUES
  (26883910), (38550734), (38031529), (26343959), (32075310),
  (27043823), (42490077), (38244500), (25983419), (42973477);

-- ==========================================================================
-- 2c. TECNICO (8)
-- ==========================================================================
INSERT INTO tecnico (dni_tecnico, matricula, especialidad) VALUES
  (34866024, 'MAT-TEC-0001', 'Notebooks y PC'),
  (29061658, 'MAT-TEC-0002', 'Celulares'),
  (37248078, 'MAT-TEC-0003', 'Audio y video'),
  (45841736, 'MAT-TEC-0004', 'Monitores y TV'),
  (25620223, 'MAT-TEC-0005', 'Perifericos'),
  (26430558, 'MAT-TEC-0006', 'Redes y almacenamiento'),
  (41981216, 'MAT-TEC-0007', 'Impresion'),
  (27158480, 'MAT-TEC-0008', 'Accesorios y wearables');

-- ==========================================================================
-- 3. DIRECCION_CLIENTE (10)
-- ==========================================================================
INSERT INTO direccion_cliente (dni_cliente, calle, numero, ciudad, provincia, codigo_postal) VALUES
  (26883910, 'Junin', 2344, 'Corrientes', 'Corrientes', 'W3400'),
  (38550734, 'Salta', 790, 'Resistencia', 'Chaco', 'H3500'),
  (38031529, 'Mitre', 472, 'Goya', 'Corrientes', 'W3450'),
  (26343959, 'Belgrano', 2432, 'Posadas', 'Misiones', 'N3300'),
  (32075310, 'San Martin', 2389, 'Paso de los Libres', 'Corrientes', 'W3230'),
  (27043823, 'Rivadavia', 819, 'Formosa', 'Formosa', 'P3600'),
  (42490077, 'Sarmiento', 1575, 'Cordoba', 'Cordoba', 'X5000'),
  (38244500, 'Espana', 449, 'Rosario', 'Santa Fe', 'S2000'),
  (25983419, '9 de Julio', 2293, 'Parana', 'Entre Rios', 'E3100'),
  (42973477, 'Av. Armenia', 307, 'Mendoza', 'Mendoza', 'M5500');

-- ==========================================================================
-- 4. PROVEEDOR (10)
-- ==========================================================================
INSERT INTO proveedor (cuit_proveedor, razon_social, email, telefono) VALUES
  (30301000002, 'Mayorista Tecno NEA S.R.L.', 'ventas@mayorista0.example.com', '3794591783'),
  (30301371175, 'Lenovo Argentina S.A.', 'ventas@lenovo1.example.com', '1140999941'),
  (30301742343, 'Samsung Electronics Argentina S.R.L.', 'ventas@samsung2.example.com', '3794649078'),
  (30302113528, 'Distribuidora Perifericos del Litoral S.A.', 'ventas@distribuidora3.example.com', '1143455413'),
  (30302484682, 'Importadora Digital Chaco S.R.L.', 'ventas@importadora4.example.com', '3794520528'),
  (30302855850, 'Asus Argentina S.A.', 'ventas@asus5.example.com', '1148920785'),
  (30303227020, 'Motorola Argentina S.R.L.', 'ventas@motorola6.example.com', '3794448363'),
  (30303598193, 'LG Electronics Argentina S.A.', 'ventas@lg7.example.com', '1145270514'),
  (30303969361, 'Logitech Cono Sur S.R.L.', 'ventas@logitech8.example.com', '3794488218'),
  (30304340548, 'Sony Argentina S.A.', 'ventas@sony9.example.com', '1149824097');

-- ==========================================================================
-- 5. DIRECCION_PROVEEDOR (10)
-- ==========================================================================
INSERT INTO direccion_proveedor (cuit_proveedor, calle, numero, ciudad, provincia, codigo_postal) VALUES
  (30301000002, 'Av. Ferre', 2450, 'Corrientes', 'Corrientes', 'W3400'),
  (30301371175, 'Av. Libertador', 4500, 'Vicente Lopez', 'Buenos Aires', 'B1638'),
  (30301742343, 'Ruta 8 Km 34', 20, 'Pilar', 'Buenos Aires', 'B1629'),
  (30302113528, 'Av. Uruguay', 1800, 'Posadas', 'Misiones', 'N3300'),
  (30302484682, 'Av. Alberdi', 1800, 'Resistencia', 'Chaco', 'H3500'),
  (30302855850, 'Av. Cordoba', 2200, 'Capital Federal', 'Buenos Aires', 'C1120'),
  (30303227020, 'Bv. Orono', 950, 'Rosario', 'Santa Fe', 'S2000'),
  (30303598193, 'Av. Colon', 3100, 'Cordoba', 'Cordoba', 'X5000'),
  (30303969361, 'Av. Cabildo', 2050, 'Capital Federal', 'Buenos Aires', 'C1428'),
  (30304340548, 'Panamericana', 2500, 'Vicente Lopez', 'Buenos Aires', 'B1636');

-- ==========================================================================
-- 6. PRODUCTO (12)
-- ==========================================================================
INSERT INTO producto (sku, descripcion, marca, stock_disponible, meses_garantia, precio_lista, categoria) VALUES
  ('NB-LEN-IP15', 'Notebook IdeaPad 15 8GB 512GB', 'Lenovo', 7, 12, 1250000.00, 'Notebooks'),
  ('NB-ASU-VB14', 'Notebook Vivobook 14 16GB 512GB', 'Asus', 9, 12, 1180000.00, 'Notebooks'),
  ('SM-SAM-A55', 'Smartphone Galaxy A55 256GB', 'Samsung', 6, 12, 780000.00, 'Celulares'),
  ('SM-MOT-G84', 'Smartphone Moto G84 256GB', 'Motorola', 3, 12, 420000.00, 'Celulares'),
  ('MN-LG-24', 'Monitor 24 pulgadas Full HD', 'LG', 17, 24, 260000.00, 'Monitores'),
  ('MN-SAM-27', 'Monitor 27 pulgadas Curvo', 'Samsung', 4, 24, 410000.00, 'Monitores'),
  ('TV-TCL-43', 'Smart TV 43 pulgadas 4K', 'TCL', 3, 12, 520000.00, 'Televisores'),
  ('TC-LOG-MXK', 'Teclado inalambrico MX Keys', 'Logitech', 24, 12, 165000.00, 'Perifericos'),
  ('MS-LOG-M170', 'Mouse inalambrico M170', 'Logitech', 16, 6, 24000.00, 'Perifericos'),
  ('AU-SON-CH520', 'Auriculares Bluetooth WH-CH520', 'Sony', 14, 12, 98000.00, 'Audio'),
  ('CB-ANK-USBC', 'Cable USB-C 1 m', 'Anker', 21, 3, 12000.00, 'Accesorios'),
  ('SSD-KIN-1T', 'SSD NVMe 1 TB', 'Kingston', 30, 36, 115000.00, 'Almacenamiento');


-- ==========================================================================
-- 7. PROVISION_PRODUCTO (16)
-- ==========================================================================
INSERT INTO provision_producto (cuit_proveedor, sku_producto) VALUES
  (30301000002, 'NB-LEN-IP15'), (30301371175, 'NB-LEN-IP15'),
  (30301371175, 'NB-ASU-VB14'), (30301742343, 'SM-SAM-A55'),
  (30302113528, 'SM-SAM-A55'), (30302113528, 'SM-MOT-G84'),
  (30302484682, 'MN-LG-24'), (30302855850, 'MN-SAM-27'),
  (30303227020, 'TV-TCL-43'), (30303598193, 'TC-LOG-MXK'),
  (30303969361, 'TC-LOG-MXK'), (30303969361, 'MS-LOG-M170'),
  (30302855850, 'AU-SON-CH520'), (30304340548, 'AU-SON-CH520'),
  (30301000002, 'CB-ANK-USBC'), (30301371175, 'SSD-KIN-1T');

-- ==========================================================================
-- 8. VENTA (10) - ids 1..10: 7 efectuadas, 2 canceladas, 1 reembolsada
-- monto_total = suma de cantidad x precio_venta_producto de sus filas (detalles_venta)
-- ==========================================================================
INSERT INTO venta (fecha, metodo_pago, monto_total, estado, dni_cliente, dni_vendedor) VALUES
  ('2026-02-10', 'transferencia bancaria', 23000.00, 'efectuada', 26883910, 38031529),
  ('2026-03-07', 'tarjeta de debito', 157000.00, 'reembolsada', 38550734, 43555120),
  ('2026-04-04', 'financiamiento', 1586000.00, 'efectuada', 38031529, 43555120),
  ('2026-05-02', 'tarjeta de debito', 12000.00, 'efectuada', 26343959, 38550734),
  ('2026-05-26', 'tarjeta de debito', 252000.00, 'cancelada', 32075310, 25258145),
  ('2026-06-24', 'tarjeta de debito', 895000.00, 'efectuada', 27043823, 25258145),
  ('2026-07-25', 'efectivo', 1510000.00, 'efectuada', 42490077, 36270483),
  ('2026-08-24', 'tarjeta de debito', 98000.00, 'efectuada', 38244500, 41026717),
  ('2026-09-17', 'tarjeta de debito', 1600000.00, 'efectuada', 25983419, 38550734),
  ('2026-10-21', 'tarjeta de credito', 520000.00, 'cancelada', 42973477, 26883910);


-- ==========================================================================
-- 9. DETALLES_VENTA (14)
-- ==========================================================================
INSERT INTO detalles_venta (cod_venta, sku_producto, cantidad, precio_venta_producto) VALUES
  (1, 'MS-LOG-M170', 1, 23000.00),
  (2, 'TC-LOG-MXK', 1, 157000.00),
  (3, 'MN-SAM-27', 1, 398000.00),
  (3, 'NB-LEN-IP15', 1, 1188000.00),
  (4, 'CB-ANK-USBC', 1, 12000.00),
  (5, 'MN-LG-24', 1, 252000.00),
  (6, 'SSD-KIN-1T', 1, 115000.00),
  (6, 'SM-SAM-A55', 1, 780000.00),
  (7, 'NB-LEN-IP15', 1, 1250000.00),
  (7, 'MN-LG-24', 1, 260000.00),
  (8, 'AU-SON-CH520', 1, 98000.00),
  (9, 'SM-MOT-G84', 1, 420000.00),
  (9, 'NB-ASU-VB14', 1, 1180000.00),
  (10, 'TV-TCL-43', 1, 520000.00);

 -- ==========================================================================
 -- 10. GARANTIA (8) - solo sobre ventas efectuadas y dentro de meses_garantia (RN9)
 -- ==========================================================================
INSERT INTO garantia (descripcion_falla, estado, fecha_ingreso, fecha_resolucion, dni_tecnico, sku_producto, cod_venta) VALUES
  ('Pantalla con lineas', 'reparado', '2026-09-28', '2026-10-03', 34866024, 'SM-SAM-A55', 6),
  ('No enciende, falla en placa', 'reemplazado', '2026-11-15', '2026-11-26', 29061658, 'NB-ASU-VB14', 9),
  ('No enciende, falla en placa', 'rechazado', '2026-10-27', '2026-11-09', 37248078, 'NB-LEN-IP15', 7),
  ('No carga el equipo', 'reparado', '2026-05-23', '2026-06-02', 45841736, 'CB-ANK-USBC', 4),
  ('Panel con pixeles muertos', 'reemplazado', '2026-11-04', '2026-11-17', 25620223, 'MN-SAM-27', 3),
  ('No conecta por Bluetooth', 'reparado', '2026-07-18', '2026-07-27', 26430558, 'MS-LOG-M170', 1),
  ('Sin sonido en un auricular', 'reparado', '2026-10-28', '2026-11-06', 41981216, 'AU-SON-CH520', 8),
  ('No detecta el disco', 'rechazado', '2026-10-17', '2026-10-21', 27158480, 'SSD-KIN-1T', 6);


-- ==========================================================================
-- 11. COTIZACION (10) - vencimiento = emision + 7 dias (CHECK del DDL)
-- ==========================================================================
INSERT INTO cotizacion (fecha_emision, fecha_vencimiento, precio_cotizado, dni_cliente, sku_producto) VALUES
  ('2025-12-01', '2025-12-08', 1250000.00, 26883910, 'NB-LEN-IP15'),
  ('2026-01-01', '2026-01-08', 95000.00, 38550734, 'AU-SON-CH520'),
  ('2026-02-01', '2026-02-08', 1145000.00, 38031529, 'NB-ASU-VB14'),
  ('2026-03-01', '2026-03-08', 1250000.00, 26343959, 'NB-LEN-IP15'),
  ('2026-04-03', '2026-04-10', 98000.00, 32075310, 'AU-SON-CH520'),
  ('2026-05-02', '2026-05-09', 12000.00, 27043823, 'CB-ANK-USBC'),
  ('2026-06-03', '2026-06-10', 410000.00, 42490077, 'MN-SAM-27'),
  ('2026-06-29', '2026-07-06', 165000.00, 38244500, 'TC-LOG-MXK'),
  ('2026-08-01', '2026-08-08', 165000.00, 25983419, 'TC-LOG-MXK'),
  ('2026-08-30', '2026-09-06', 165000.00, 42973477, 'TC-LOG-MXK');

-- ==========================================================================
-- 12. HISTORIAL_PRECIO (10) - el precio_nuevo coincide con el precio_lista actual del producto
-- ==========================================================================
INSERT INTO historial_precio (precio_nuevo, precio_anterior, fecha_modificacion, sku_producto) VALUES
  (1250000.00, 1188000.00, '2025-10-03', 'NB-LEN-IP15'),
  (1180000.00, 1121000.00, '2025-10-30', 'NB-ASU-VB14'),
  (780000.00, 741000.00, '2025-12-01', 'SM-SAM-A55'),
  (420000.00, 399000.00, '2025-12-28', 'SM-MOT-G84'),
  (260000.00, 247000.00, '2026-01-28', 'MN-LG-24'),
  (410000.00, 390000.00, '2026-02-20', 'MN-SAM-27'),
  (520000.00, 494000.00, '2026-03-26', 'TV-TCL-43'),
  (165000.00, 157000.00, '2026-04-15', 'TC-LOG-MXK'),
  (98000.00, 93000.00, '2026-05-16', 'AU-SON-CH520'),
  (115000.00, 109000.00, '2026-06-18', 'SSD-KIN-1T');

COMMIT TRANSACTION;  -- confirmacion de transacción! (usamos la herramienta de transacciones como buena práctica, a pesar de ser una base de datos de prueba)
GO

USE [NovaByte];
SELECT 'persona' AS tabla, COUNT(*) AS filas FROM persona
UNION ALL SELECT 'vendedor', COUNT(*) FROM vendedor
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL SELECT 'tecnico', COUNT(*) FROM tecnico
UNION ALL SELECT 'direccion_cliente', COUNT(*) FROM direccion_cliente
UNION ALL SELECT 'proveedor', COUNT(*) FROM proveedor
UNION ALL SELECT 'direccion_proveedor', COUNT(*) FROM direccion_proveedor
UNION ALL SELECT 'producto', COUNT(*) FROM producto
UNION ALL SELECT 'provision_producto', COUNT(*) FROM provision_producto
UNION ALL SELECT 'venta', COUNT(*) FROM venta
UNION ALL SELECT 'detalles_venta', COUNT(*) FROM detalles_venta
UNION ALL SELECT 'garantia', COUNT(*) FROM garantia
UNION ALL SELECT 'cotizacion', COUNT(*) FROM cotizacion
UNION ALL SELECT 'historial_precio', COUNT(*) FROM historial_precio;


-- ============================================================================
-- PRUEBAS NEGATIVAS (descomentar de a UNA; cada una debe fallar)
-- ============================================================================

-- ---------- PERSONA / ROLES ----------
-- N1. DNI repetido (34866024 ya existe) -> error pk_persona_dni
-- INSERT INTO persona (dni, nombre, apellido, cuil, telefono, email)
-- VALUES (34866024, 'Test', 'Duplicado', 20348660240, '0000000000', 'test@example.com');

-- N2. Matricula de tecnico repetida (MAT-TEC-0001 ya existe; 36270483 es vendedora, no tecnica)
--     -> error uq_tecnico_matricula
-- INSERT INTO tecnico (dni_tecnico, matricula, especialidad)
-- VALUES (36270483, 'MAT-TEC-0001', 'Notebooks y PC');

-- N3. Segunda direccion para el mismo cliente (relacion 1:1) -> error pk_direccion_cliente
-- INSERT INTO direccion_cliente (dni_cliente, calle, numero, ciudad, provincia, codigo_postal)
-- VALUES (26883910, 'Calle Falsa', 123, 'Corrientes', 'Corrientes', 'W3400');

-- N4. Borrar una persona que ya tiene ventas -> error de FK (fk_venta_cliente / fk_venta_vendedor)
-- DELETE FROM persona WHERE dni = 26883910;

-- ---------- PRODUCTO ----------
-- N5. Stock negativo -> error ck_producto_stock
-- UPDATE producto SET stock_disponible = -1 WHERE sku = 'NB-LEN-IP15';

-- N6. Meses de garantia negativos -> error ck_producto_meses_garantia
-- UPDATE producto SET meses_garantia = -1 WHERE sku = 'NB-LEN-IP15';

-- ---------- VENTA / DETALLES_VENTA ----------
-- N7. Estado de venta invalido -> error ck_venta_estado
-- UPDATE venta SET estado = 'pendiente' WHERE cod_venta = 1;

-- N8. Venta con cliente inexistente -> error de FK fk_venta_cliente
-- INSERT INTO venta (fecha, metodo_pago, monto_total, estado, dni_cliente, dni_vendedor)
-- VALUES ('2026-12-01', 'efectivo', 1000.00, 'efectuada', 99999999, 38031529);

-- N9. Venta con un vendedor que solo es cliente (32075310 no figura en vendedor)
--     -> error de FK fk_venta_vendedor
-- INSERT INTO venta (fecha, metodo_pago, monto_total, estado, dni_cliente, dni_vendedor)
-- VALUES ('2026-12-01', 'efectivo', 1000.00, 'efectuada', 26883910, 32075310);

-- N10. Monto total negativo -> error ck_venta_monto_total
-- UPDATE venta SET monto_total = -1 WHERE cod_venta = 1;

-- N11. Mismo producto dos veces en la misma venta (la venta 1 ya tiene MS-LOG-M170)
--      -> error pk_detalles_venta
-- INSERT INTO detalles_venta (cod_venta, sku_producto, cantidad, precio_venta_producto)
-- VALUES (1, 'MS-LOG-M170', 1, 23000.00);

-- N12. Renglon con cantidad cero -> error ck_detalles_venta_cantidad
-- INSERT INTO detalles_venta (cod_venta, sku_producto, cantidad, precio_venta_producto)
-- VALUES (1, 'NB-LEN-IP15', 0, 1250000.00);

-- N13. Renglon con producto inexistente -> error de FK fk_detalles_venta_sku_producto
-- INSERT INTO detalles_venta (cod_venta, sku_producto, cantidad, precio_venta_producto)
-- VALUES (1, 'SKU-INEXISTENTE', 1, 1000.00);

-- ---------- GARANTIA ----------
-- N14. Garantia sobre un producto que NO esta en esa venta (la venta 1 solo tiene MS-LOG-M170)
--      -> error de FK fk_garantia_detalles_venta
-- INSERT INTO garantia (descripcion_falla, estado, fecha_ingreso, fecha_resolucion, dni_tecnico, sku_producto, cod_venta)
-- VALUES ('No enciende', 'en_revision', '2026-12-01', NULL, 34866024, 'NB-LEN-IP15', 1);

-- N15. Estado de garantia invalido -> error ck_garantia_estado
-- INSERT INTO garantia (descripcion_falla, estado, fecha_ingreso, fecha_resolucion, dni_tecnico, sku_producto, cod_venta)
-- VALUES ('No conecta', 'perdido', '2026-12-01', NULL, 34866024, 'MS-LOG-M170', 1);

-- N16. Fecha de resolucion anterior a la de ingreso -> error ck_garantia_fechas
-- INSERT INTO garantia (descripcion_falla, estado, fecha_ingreso, fecha_resolucion, dni_tecnico, sku_producto, cod_venta)
-- VALUES ('No conecta', 'reparado', '2026-12-01', '2026-11-20', 34866024, 'MS-LOG-M170', 1);

-- N17. Garantia con una persona que no es tecnico (38031529 es cliente y vendedor)
--      -> error de FK fk_garantia_dni_tecnico
-- INSERT INTO garantia (descripcion_falla, estado, fecha_ingreso, fecha_resolucion, dni_tecnico, sku_producto, cod_venta)
-- VALUES ('No conecta', 'en_revision', '2026-12-01', NULL, 38031529, 'MS-LOG-M170', 1);

-- ---------- COTIZACION ----------
-- N18. Cotizacion con vencimiento a 10 dias -> error ck_cotizacion_validez_7_dias
-- INSERT INTO cotizacion (fecha_emision, fecha_vencimiento, precio_cotizado, dni_cliente, sku_producto)
-- VALUES ('2026-09-01', '2026-09-11', 1000.00, 26883910, 'NB-LEN-IP15');

-- N19. Cotizacion con precio negativo -> error ck_cotizacion_precio
-- INSERT INTO cotizacion (fecha_emision, fecha_vencimiento, precio_cotizado, dni_cliente, sku_producto)
-- VALUES ('2026-09-01', '2026-09-08', -1.00, 26883910, 'NB-LEN-IP15');

-- ---------- HISTORIAL_PRECIO ----------
-- N20. Precio nuevo negativo -> error ck_historial_precio_nuevo
-- INSERT INTO historial_precio (precio_nuevo, precio_anterior, fecha_modificacion, sku_producto)
-- VALUES (-1.00, 1250000.00, '2026-12-01', 'NB-LEN-IP15');


SELECT p.dni, p.nombre, p.apellido,
       COUNT(v.cod_venta) AS total_ventas_efectuadas,
       SUM(v.monto_total) AS recaudacion_total
FROM vendedor ven
JOIN persona p ON ven.dni_vendedor = p.dni
LEFT JOIN venta v ON ven.dni_vendedor = v.dni_vendedor AND v.estado = 'efectuada'
GROUP BY p.dni, p.nombre, p.apellido;