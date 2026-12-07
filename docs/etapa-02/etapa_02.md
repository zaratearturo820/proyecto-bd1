# Etapa II: Modelado de Datos - Sistema de Gestión "NovaByte"

**Materia:** Base de Datos I  
**Facultad:** Facultad de Ciencias Exactas y Naturales y Agrimensura (UNNE)  
**Alumno:** Zarate Arturo Alan  

## Material de esta etapa

| Archivo | Descripción |
|---|---|
| [BDI Proyecto Integrador.pdf](BDI%20Proyecto%20Integrador%20.pdf) | PDF archivado en esta carpeta |
| [esquema_relacional_etapa_02.png](esquema_relacional_etapa_02.png) | Diagrama relacional (ver imagen abajo) |
| [archivos_erdplus/archivo_erdplus_relacional.erdplus](archivos_erdplus/archivo_erdplus_relacional.erdplus) | Fuente editable para [ERDPlus](https://erdplus.com) |
| [notacion_chen_RS.txt](notacion_chen_RS.txt) | DER en notación Chen (texto) |

> Cómo leer: este MD es la lectura rápida. El diagrama válido es el PNG + `.erdplus`. El `.txt` detalla entidades, atributos y cardinalidades.
> Volver al [README general](../../README.md) · Anterior: [Etapa I](../etapa-01/ETAPA_01.md).

## Contenido

* [Presentación de la Etapa II](#-presentación-de-la-etapa-ii)
* [1. Descripción del Dominio del Negocio](#1-descripción-del-dominio-del-negocio)
* [2. Justificación del Modelado Relacional (3FN)](#2-justificación-del-modelado-relacional-3fn)
* [3. Alcance del Sistema](#3-alcance-del-sistema)
* [4. Reglas de Negocio (RN)](#4-reglas-de-negocio-rn)
* [5. Requerimientos de Sistema](#5-requerimientos-de-sistema)
* [6. Diagramas y archivos](#6-diagramas-y-archivos)
* [7. Notas de diseño](#7-notas-de-diseño)

---

## 📌 Presentación de la Etapa II

La **Etapa II: Modelado** tiene como objetivo responder a la pregunta central: **¿Cómo representamos la información del negocio?** 

A partir de los requerimientos y reglas de negocio relevados en la Etapa I, en esta fase construimos y validamos:
1. **Diagrama Entidad-Relación (DER) / Diagrama Relacional:** Modelado gráfico que representa las entidades, atributos, relaciones y cardinalidades del sistema.
2. **Normalización hasta la Tercera Forma Normal (3FN):** Garantía de eliminación de redundancias, anomalías de inserción, actualización y borrado.
3. **Integridad de Datos y Precios Históricos:** Estructuración de tablas de detalle, históricos de precios y cotizaciones con vencimiento para congelar montos pactados y garantizar auditorías.

---

## 1. Descripción del Dominio del Negocio

Se informatiza la gestión de ventas de **NovaByte**, una tienda física de productos electrónicos y tecnología. El sistema gestiona el catálogo y el stock por producto (identificado por su SKU), las ventas con su detalle de productos, cantidades y precios pactados, las cotizaciones con vencimiento, el historial de precios de lista, el servicio técnico para garantías, el control de vendedores responsables y la trazabilidad de proveedores (empresas).


---

## 2. Justificación del Modelado Relacional (3FN)

El diseño relacional presentado en esta etapa cumple de forma estricta con la **Tercera Forma Normal (3FN)**:

* **1FN (Primera Forma Normal):** todos los atributos son atómicos. Las direcciones de clientes y proveedores se desglosan en tablas dependientes (`DIRECCION_CLIENTE`, `DIRECCION_PROVEEDOR`) para mantener la granularidad. Los productos de una venta no forman un grupo repetitivo dentro de `VENTA`: se guardan en `DETALLES_VENTA`.
* **2FN (Segunda Forma Normal):** Todos los atributos no clave dependen funcionalmente de la totalidad de la clave primaria. En `DETALLES_VENTA` (clave `cod_venta` + `sku`), `cantidad` y `precio_unitario` dependen de la clave completa. Los datos descriptivos del producto quedan en `PRODUCTO`. `PROVISION_PRODUCTO` solo contiene las dos claves.
* **3FN (Tercera Forma Normal):** no existen dependencias transitivas.
  * Los datos personales no se repiten en `VENTA`: dependen de `PERSONA` a través de `CLIENTE` y `VENDEDOR`.
  * El congelamiento de precios se resuelve guardando `precio_unitario` en `DETALLES_VENTA` y `precio_cotizado` en `COTIZACION`, independientes de futuros cambios en `PRODUCTO.precio_lista`. Los cambios se registran en `HISTORIAL_PRECIO`.
  * `GARANTIA` referencia el producto vendido mediante una clave foránea compuesta a `DETALLES_VENTA`, sin copiar datos de la venta ni del producto.
  * El monto total no se almacena: se calcula desde `DETALLES_VENTA`.


---

## 3. Alcance del Sistema

### Administración de Productos e Inventario
* Catálogo de productos (SKU, marca, descripción, categoría, meses de garantía, precio de lista).
* Historial de modificaciones del precio de lista.
* Control de stock disponible por producto.

### Gestión de Clientes, Vendedores, Técnicos y Proveedores
* Registro de clientes (personas fisicas), vendedores y técnicos y de proveedores (personas jurídicas / CUIT).

### Procesamiento de Ventas
* Registro de comprobantes que vinculan cliente, vendedor, productos, cantidades, precio unitario pactado y método de pago.

### Cotizaciones
* Cotizaciones de un producto con precio congelado por un plazo máximo de 7 días corridos.

### Servicio Técnico y Garantías
* Órdenes de garantía asociadas a un producto de una venta previa.


---

## 4. Reglas de Negocio (RN)

* **RN1:** el stock disponible es siempre mayor o igual a cero. Cada venta concretada lo descuenta automáticamente.
* **RN2:** prohibición de vender un producto sin stock suficiente.
* **RN3:** el cliente debe estar registrado con DNI único antes de comprar.
* **RN4:** historial de múltiples compras por cliente a lo largo del tiempo.
* **RN5:** el detalle de venta guarda el precio unitario pactado, independiente del precio de lista y sin actualización retroactiva.
* **RN6:** toda modificación del precio de lista genera un registro en `HISTORIAL_PRECIO`.
* **RN7:** trazabilidad de origen: cada producto tiene al menos un proveedor (CUIT) en `PROVISION_PRODUCTO`.
* **RN8:** toda venta tiene un único vendedor responsable.
* **RN9:** toda garantía se asocia a un producto de una venta previa en estado `efectuada` o `en garantía`, y a un técnico, dentro del plazo de garantía contado desde la fecha de venta.
* **RN10:** si la garantía se resuelve con reemplazo (`reemplazado`), se descuenta 1 unidad del stock (si hay stock) y queda registrado en la orden.
* **RN11:** estado de la venta (`efectuada`, `cancelada`, `reembolsada`, `en garantía`). El paso a cancelada o reembolsada reintegra el stock y la venta se conserva.
* **RN12:** cada cotización corresponde a un único producto y su precio queda congelado como máximo 7 días corridos desde su emisión.
* **RN13:** cada cliente y cada proveedor registra una única dirección.
* **RN14:** cada venta registra un único método de pago. El total se calcula sumando cantidad por precio unitario y aplicando el descuento o recargo fijo del método de pago; no se almacena.


---

## 5. Requerimientos de Sistema

### Funcionales (RF)
* **RF#1 - RF#5:** registro de clientes, historial de compras, proveedores (empresa), vendedores y vinculación vendedor-venta.
* **RF#6 - RF#8:** registro de productos con stock automático, ventas con precio unitario pactado y venta de al menos un producto.
* **RF#9 - RF#10:** registro de técnicos y de órdenes de garantía por producto de una venta.
* **RF#11 - RF#13:** estado de la venta, cotizaciones e historial de precios de lista.

### No Funcionales (RNF)
* **RNF#1:** acceso directo a la BD restringido a administradores.
* **RNF#2:** sin visibilidad ni acceso a la base de datos para clientes (herramienta de gestión interna).
* **RNF#3:** autenticación de vendedores mediante usuarios del RDBMS.

### De Dominio (RD)
* **RD#1 - RD#2:** `stock_disponible >= 0` y bloqueo de ventas sin stock suficiente.
* **RD#3:** unicidad y formato numérico de DNI y CUIT; el SKU es único.
* **RD#4:** `meses_garantia >= 0`; la fecha de ingreso de una garantía es mayor o igual a la fecha de venta y no supera el vencimiento de la garantía.


---

## 6. Diagramas y archivos

### Esquema relacional

![Esquema relacional Etapa 2](Esquema_relacional_etapa_02.png)

Fuente editable: [archivo_erdplus_relacional.v2.erdplus](archivos_erdplus/archivo_erdplus_relacional.v2.erdplus) (abrir en [ERDPlus](https://erdplus.com)).

Tablas del diagrama: `PERSONA`, `CLIENTE`, `VENDEDOR`,`TECNICO`, `DIRECCION_CLIENTE`, `PROVEEDOR`, `DIRECCION_PROVEEDOR`, `PRODUCTO`, `PROVISION_PRODUCTO`, `VENTA`, `DETALLES_VENTA`, `GARANTIA`, `HISTORIAL_PRECIO`, `COTIZACION`.

### DER en notación Chen

Ver [notacion_chen_RS.txt](notacion_chen_RS.txt): entidades, atributos (PK con `*`), relaciones y cardinalidades (1:1, 1:N, M:N), incluida la herencia `PERSONA → CLIENTE / VENDEDOR / TECNICO`.

## 7. Notas de diseño

* En este modelo `VENTA.metodo_pago` es un `VARCHAR`. La tabla normalizada `METODO_PAGO` se crea en Etapa III.

---

> Navegación: [README general](../../README.md) · [Etapa I](../etapa-01/ETAPA_01.md)
