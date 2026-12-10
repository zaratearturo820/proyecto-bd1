# Etapa III: Implementación Física (Scripts SQL)

**Sistema de Gestión de Ventas de Productos Electronicos — "NovaByte"** · Base de Datos I ·  FaCENA (UNNE)

> Lo marcado como **`[COMPLETAR]`** es un placeholder pendiente.

## 1. Alumno

Zarate Arturo Alan

## 2. Objetivo

Implementar en **SQL Server** el modelo relacional de las etapas anteriores mediante:

- **Script DDL:** tablas, PK/FK con reglas de borrado/modificación, tipos de datos y restricciones (NOT NULL, UNIQUE, CHECK).
- **Script DML:** poblado inicial con **8 a 10 registros coherentes por tabla**.

## 3. Archivos y ejecución

| Archivo | Contenido |
|---|---|
| `DDL_Script_Proyecto_integrador.sql` | Creación de tablas, restricciones e índices |
| `DML_Script_Proyecto_integrador.sql` | Datos de prueba |

**Orden:** crear la base → ejecutar el DDL → ejecutar el DML. El DDL usa `USE [Proyecto integrador]` pero no crea la base, así que primero:

```sql
CREATE DATABASE [Proyecto integrador];
GO
```

Entorno: SQL Server 2022 · Cliente: SSMS / Azure Data Studio

## 4. Script DDL

### 4.1 Tablas (14)

- **Personas:** `persona`, `cliente`, `vendedor`, `vendedor`, `direccion_cliente`
- **Catálogo:** `producto`
- **Proveedores:** `proveedor`, `direccion_proveedor`, `provision_motocicleta`
- **Ventas:** `venta`, `detalles_venta`
- **Servicio tecnico:** `garantia`
- **Reglas de negocio:** `cotizacion`, `historial_precio`

### 4.2 Claves y reglas de borrado

- **PK:** simples (`dni`, `sku`, `cuit_proveedor` o `IDENTITY` en venta, garantía, cotización e historial de precios) y compuestas en las tablas asociativas (`detalles_venta`, `provision_producto`).
- **`ON DELETE CASCADE`:** solo en `vendedor`, `cliente` y `tecnico` (hacia `persona`), y en `direccion_cliente` y `direccion_proveedor`, porque no tienen sentido sin su entidad principal.
- **`NO ACTION`:** en el resto, para preservar el historial (RN11). Por eso no se puede borrar una persona, un producto o una venta que ya tiene ventas, detalles, cotizaciones o garantías asociadas.
- **`ON UPDATE`:** no declarado (por defecto, `NO ACTION`), ya que los identificadores principales representan valores de negocio estables y
normalizados (DNI, CUIT, SKU, código de venta) que no deberían cambiar una vez registrados.


### 4.3 Tipos y restricciones

| Tema | Detalle |
|---|---|
| Tipos | `INT`, `BIGINT` (CUIL y CUIT, 11 dígitos), `VARCHAR(n)`, `DECIMAL(12,2)` (precios y montos), `DATE` |
| `UNIQUE` | `tecnico.matricula` (`uq_tecnico_matricula`). La unicidad de DNI, CUIT y SKU está dada por sus claves primarias |
| `CHECK` de estados | `venta.estado` (efectuada / cancelada / reembolsada) y `garantia.estado` (en_revision / reparado / reemplazado / rechazado) |
| `CHECK` de valores | `stock_disponible` ≥ 0, `meses_garantia` ≥ 0, `precio_lista` ≥ 0, `monto_total` ≥ 0, `cantidad` > 0, precios ≥ 0 (detalle, cotización e historial), cotización con vencimiento a 7 días corridos, garantía con `fecha_resolucion` nula o mayor o igual a `fecha_ingreso` |
| `DEFAULT` | `stock_disponible = 0`, `venta.estado = 'efectuada'`, `garantia.estado = 'en_revision'` |
| `NULL` permitido | `garantia.fecha_resolucion` (una garantía recién ingresada todavía no tiene resolución) |


### 4.4 Reglas de negocio que NO cubre el DDL

Descuento y reintegro automático de stock (RN1, RN2, RN10, RN11), alta automática en `historial_precio` (RN6), producto con al menos un proveedor (RN7), validación de la garantía (RN9) y cálculo de `monto_total` (RN14).
Las reglas que no pueden resolverse únicamente con restricciones estáticas (`CHECK` o `FOREIGN KEY`) se implementan mediante Procedimientos Almacenados combinados con Transacciones explícitas, y en algunos casos mediante la Capa de Aplicación o Triggers en SQL Server:

- **RN1 y RN2 (descuento y control de stock):** se implementan con un Procedimiento Almacenado de Venta que valida que cada producto tenga stock suficiente (`stock_disponible >= cantidad`), inserta la venta y sus renglones en `detalles_venta` y descuenta el stock de `producto`, todo de forma atómica.

- **RN6 (alta automática en `historial_precio`):** se implementa con un Trigger `AFTER UPDATE` sobre la columna `precio_lista` de `producto`, que inserta un registro con el precio anterior, el precio nuevo y la fecha actual.

- **RN7 (producto con al menos un proveedor):** se asegura en la Capa de Aplicación al dar de alta un producto, exigiendo que se registre al menos una fila en `provision_producto`.

- **RN9 (validez de la garantía):** el DDL garantiza que el producto pertenece a esa venta (clave foránea compuesta hacia `detalles_venta`), pero no que la venta esté en estado `efectuada` ni que la `fecha_ingreso` caiga dentro de los `meses_garantia` contados desde la fecha de venta. Esa validación se hace en el Procedimiento Almacenado de alta de garantía o con un Trigger `AFTER INSERT` sobre `garantia`.

- **RN10 (reemplazo de producto):** cuando una garantía pasa a estado `reemplazado`, un Trigger `AFTER UPDATE` o el procedimiento de resolución descuenta 1 unidad del stock del producto, si hay stock disponible.

- **RN11 (reintegro por cancelación o reembolso):** cuando una venta pasa a `cancelada` o `reembolsada`, un Trigger `AFTER UPDATE` sobre `venta.estado` (o el procedimiento de anulación) devuelve al stock las cantidades de sus renglones.

- **RN14 (monto total):** `venta.monto_total` es un dato derivado que se guarda por conveniencia. El procedimiento de registro de ventas lo calcula como la suma de `cantidad × precio_venta_producto` de las columnas, y una consulta de control permite verificar que ambos valores coincidan.


## 5. Script DML

**Criterios:** 8 a 10 registros coherentes por tabla; columnas `IDENTITY` sin valor explícito; stock de cada producto consistente con sus ventas y garantías; `monto_total` de cada venta igual a la suma de sus filas.

**Orden de inserción:** `persona` → `vendedor`, `cliente`, `tecnico` → `direccion_cliente` → `proveedor` → `direccion_proveedor` → `producto` → `provision_producto` → `venta` → `detalles_venta` → `garantia` → `cotizacion` → `historial_precio`

**Registros cargados por tabla:** los técnicos, vendedores y clientes son subtipos de personas, salvo 4 personas que son a la vez cliente y vendedor. Por eso `persona` tiene más filas que cada rol.

| Tabla | Registros |
|---|---|
| persona | 24 |
| vendedor | 10 |
| cliente | 10 |
| tecnico | 8 |
| direccion_cliente | 10 |
| proveedor | 10 |
| direccion_proveedor | 10 |
| producto | 12 |
| provision_producto | 16 |
| venta | 10 |
| detalles_venta | 14 |
| garantia | 8 |
| cotizacion | 10 |
| historial_precio | 10 |

## 6. Pruebas

Se realizaron pruebas para verificar el funcionamiento de las restricciones implementadas.

| N° | Prueba | Resultado esperado | Resultado obtenido |
|---|---|---|---|
| N1 | DNI repetido en `persona` | Error de clave primaria | Correcto: SQL Server rechazó la inserción por la clave primaria `pk_persona_dni`. |
| N2 | Matrícula de técnico repetida | Error de restricción `UNIQUE` | Correcto: SQL Server impidió la matrícula duplicada mediante `uq_tecnico_matricula`. |
| N3 | Segunda dirección para el mismo cliente (relación 1:1) | Error de clave primaria | Correcto: SQL Server rechazó la inserción por la clave primaria `pk_direccion_cliente`. |
| N4 | Eliminación de una persona relacionada con ventas | Error de clave foránea | Correcto: SQL Server impidió eliminar la persona debido a la existencia de registros relacionados en la tabla `venta` (`fk_venta_cliente` / `fk_venta_vendedor`). |
| N5 | Stock negativo en producto | Error de restricción `CHECK` | Correcto: SQL Server rechazó la operación por la restricción `ck_producto_stock` (stock mayor o igual a 0). |
| N6 | Meses de garantía negativos en producto | Error de restricción `CHECK` | Correcto: SQL Server rechazó la operación por la restricción `ck_producto_meses_garantia`. |
| N7 | Estado inválido en venta | Error de restricción `CHECK` | Correcto: SQL Server rechazó la operación porque el valor del estado no pertenece a los valores permitidos (`ck_venta_estado`). |
| N8 | Venta con un cliente inexistente | Error de clave foránea | Correcto: SQL Server rechazó la operación por incumplimiento de la clave foránea `fk_venta_cliente`. |
| N9 | Venta con una persona que es cliente pero no vendedor | Error de clave foránea | Correcto: SQL Server rechazó la operación por incumplimiento de la clave foránea `fk_venta_vendedor`. |
| N10 | Monto total negativo en venta | Error de restricción `CHECK` | Correcto: SQL Server rechazó la operación por la restricción `ck_venta_monto_total`. |
| N11 | Mismo producto dos veces en la misma venta | Error de clave primaria | Correcto: SQL Server impidió el renglón repetido por la clave primaria compuesta `pk_detalles_venta`. |
| N12 | Renglón de venta con cantidad cero | Error de restricción `CHECK` | Correcto: SQL Server rechazó la inserción por la restricción `ck_detalles_venta_cantidad` (cantidad mayor a 0). |
| N13 | Renglón de venta con un producto inexistente | Error de clave foránea | Correcto: SQL Server rechazó la operación por incumplimiento de la clave foránea `fk_detalles_venta_sku_producto`. |
| N14 | Garantía sobre un producto que no pertenece a esa venta | Error de clave foránea | Correcto: SQL Server rechazó la operación por la clave foránea compuesta `fk_garantia_detalles_venta` hacia `detalles_venta`. |
| N15 | Estado inválido en garantía | Error de restricción `CHECK` | Correcto: SQL Server rechazó la inserción porque el valor del estado no pertenece a los valores permitidos (`ck_garantia_estado`). |
| N16 | Garantía con fecha de resolución anterior a la de ingreso | Error de restricción `CHECK` | Correcto: SQL Server rechazó la inserción por la restricción `ck_garantia_fechas`. |
| N17 | Garantía asignada a una persona que no es técnico | Error de clave foránea | Correcto: SQL Server rechazó la operación por incumplimiento de la clave foránea `fk_garantia_dni_tecnico`. |
| N18 | Cotización con vencimiento distinto de 7 días | Error de restricción `CHECK` | Correcto: SQL Server rechazó la inserción por la restricción `ck_cotizacion_validez_7_dias`. |
| N19 | Cotización con precio negativo | Error de restricción `CHECK` | Correcto: SQL Server rechazó la inserción por la restricción `ck_cotizacion_precio`. |
| N20 | Precio nuevo negativo en el historial de precios | Error de restricción `CHECK` | Correcto: SQL Server rechazó la inserción por la restricción `ck_historial_precio_nuevo`. |

Consultas de los reportes (stock actual, historial de compras, ventas por vendedor, abastecimiento por proveedor, garantías por técnico):

- Stock actual de productos:

```sql
SELECT sku, categoria, marca, descripcion, stock_disponible, precio_lista
FROM producto;
```

- Historial de compras de un cliente (ej. DNI 26883910):

```sql
SELECT v.cod_venta, v.fecha, v.estado, v.metodo_pago, v.monto_total,
       p.marca, p.descripcion, d.cantidad, d.precio_venta_producto
FROM venta v
JOIN detalles_venta d ON d.cod_venta = v.cod_venta
JOIN producto p ON p.sku = d.sku_producto
WHERE v.dni_cliente = 26883910;
```

- Ventas totales agrupadas por vendedor:

```sql
SELECT p.dni, p.nombre, p.apellido,
       COUNT(v.cod_venta) AS total_ventas_efectuadas,
       SUM(v.monto_total) AS recaudacion_total
FROM vendedor ven
JOIN persona p ON ven.dni_vendedor = p.dni
LEFT JOIN venta v ON ven.dni_vendedor = v.dni_vendedor AND v.estado = 'efectuada'
GROUP BY p.dni, p.nombre, p.apellido;
```

- Abastecimiento por proveedor (productos que provee cada uno):

```sql
SELECT pr.cuit_proveedor, pr.razon_social, p.sku, p.marca, p.descripcion
FROM proveedor pr
JOIN provision_producto pp ON pr.cuit_proveedor = pp.cuit_proveedor
JOIN producto p ON pp.sku_producto = p.sku;
```

- Garantías atendidas por técnico:

```sql
SELECT t.dni_tecnico, per.nombre, per.apellido, t.especialidad,
       g.id_garantia, g.estado, g.sku_producto, g.fecha_ingreso, g.fecha_resolucion
FROM tecnico t
JOIN persona per ON per.dni = t.dni_tecnico
LEFT JOIN garantia g ON g.dni_tecnico = t.dni_tecnico;
```

## 7. Pendientes y diferencias con etapas anteriores

- **Vendedores y técnicos sin tabla de dirección:** solo clientes y proveedores registran domicilio (`direccion_cliente` y `direccion_proveedor`). Se asumió que vendedores y técnicos operan de forma centralizada en el local de NovaByte y no requieren un domicilio individualizado.

- **Un solo `metodo_pago` por venta, sin valores restringidos:** se modeló como un atributo `VARCHAR(50)` dentro de `venta` para simplificar la primera versión del sistema. El descuento o recargo asociado a cada método de pago no se almacena: queda para una etapa posterior, calculado mediante una subconsulta.

- **Un solo teléfono por persona y proveedor:** se definió una única columna `telefono VARCHAR(30)` de tipo atómico para cumplir con la Primera Forma Normal (1FN), evitando campos multivaluados.

- **Una sola dirección por cliente y por proveedor:** la clave primaria de `direccion_cliente` y de `direccion_proveedor` es a la vez clave foránea, lo que fija la relación 1:1.

- **Cotización: el `CHECK` exige exactamente 7 días, RN12 dice máximo 7:** se implementó una regla estricta (`fecha_vencimiento = DATEADD(day, 7, fecha_emision)`) para estandarizar la validez de los presupuestos, a diferencia de la flexibilidad textual del documento conceptual.

- **`monto_total` es un dato derivado:** se guarda en `venta` por conveniencia, aunque se puede obtener sumando `cantidad × precio_venta_producto` de los renglones de `detalles_venta`. El DDL no incluye triggers que lo mantengan, por lo que el DML lo carga calculado a mano y la consulta de verificación V1 comprueba que coincida.

- **Estados de la venta:** `venta.estado` admite solo `efectuada`, `cancelada` y `reembolsada`. El estado de una garantía se registra en la propia tabla `garantia` (`en_revision`, `reparado`, `reemplazado`, `rechazado`), sin modificar el estado de la venta.

- **`fecha_resolucion` opcional:** una garantía recién ingresada todavía no tiene fecha de resolución. En el poblado inicial todas las garantías figuran ya resueltas.

- **Sin validación de 11 dígitos en CUIL y CUIT:** se asumió la correcta carga de datos desde la interfaz de usuario mediante máscaras de entrada. Solo `tecnico.matricula` tiene restricción `UNIQUE`. Se recomienda incorporar `CHECK` con longitudes exactas en futuras actualizaciones.

- **Nomenclatura distinta a ERD/RS:** en la base, la tabla asociativa se llama `detalles_venta` y el precio pactado por unidad `precio_venta_producto` (en la Etapa II figura como precio unitario). La tabla `provision_producto` implementa la relación N:M entre proveedor y producto. Los nombres de los atributos adoptan la convención en minúsculas con guiones bajos (snake_case) propia de SQL Server para mantener la legibilidad y evitar conflictos con palabras reservadas del motor de base de datos.

## 8. Entregables

- [x] Script DDL
- [x] Script DML (8 a 10 registros por tabla)


