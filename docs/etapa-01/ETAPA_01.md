# Etapa I: Requerimientos y Dominio del Negocio

## Material de esta etapa

| Archivo | Descripción |
|---|---|
| [BDI Proyecto Integrador.pdf](BDI%20Proyecto%20Integrador.pdf) | Entregable firmado (fuente autoritativa) |
| `ETAPA_01.md` (este archivo) | Lectura rápida del mismo contenido |

> Cómo leer: este MD resume el caso, requerimientos y reglas. Ante cualquier diferencia, vale el PDF.
> Volver al [README general](../../README.md) · Siguiente: [Etapa II](../etapa-02/ETAPA_02.md).

## Contenido

* [Descripción del caso](#descripción-del-caso)
* [Requerimientos](#requerimientos)
* [Reglas de Negocio](#reglas-de-negocio)

---

## Descripción del caso

Decidir implementar un sistema de gestión de ventas  aplicado al rubro de la electrónica, pensado para ser utilizado en una tienda física  de tecnología. Este rubro se caracteriza por manejar distintas categorías de productos electrónicos junto con sus respectivos stocks, precios sujetos a cambios y la necesidad de gestionar garantías y reparaciones ante fallas.   

El sistema busca registrar a los clientes y las operaciones realizadas en la tienda, contemplando también el registro de proveedores, vendedores, técnicos, métodos de pago, el control del stock disponible por producto y el seguimiento de órdenes de servicio técnico por garantía. Un aspecto central del sistema es la conservación del historial de precios unitarios en el detalle de cada compra, de manera que los valores pactados en una operación no se vean alterados por cambios posteriores en el precio de lista.

## Requerimientos

### Funcionales

- RF#1: La base de datos debe permitir registrar clientes (**dni**, nombre, apellido, **cuil**, teléfonos, email, ciudad, provincia, código postal, dirección).
- RF#2: Un cliente puede comprar de 0 o muchas productos.
- RF#3: Un producto puede ser comprado solamente por uno o muchos clientes.
- RF#4 La base de datos debe permitir registrar proveedores (**cuit**, nombre o razón social, teléfonos, email, direccion). El proveedor es siempre una asociación/empresa, nunca una persona física.
- RF#5 La base de datos debe permitir registrar vendedores (**dni**, nombre, apellido, teléfonos, ciudad, provincia).
- RF#6 Toda venta debe quedar asociada al vendedor que la realizó.
- RF#7 La base de datos debe tener una tabla de métodos de pago posibles, con sus respectivos intereses o descuentos.
- RF#8 La base de datos debe permitir registrar productos  (**id_producto**, nombre, marca, categoría, meses_garantía, precio_lista, precio_costo, stock) y llevar el control de stock por producto.
- RF#9 El sistema debe guardar las compras efectuadas junto con la cantidad y el respectivo precio unitario pactado al momento de la operación de cada producto incluido.
- RF#10 Una compra debe incluir al menos un producto  y puede contener una o más unidades y distintos productos dentro de la misma operación.
- RF#11 La base de datos debe permitir registrar técnicos de servicio técnico (**dni**, nombre, apellido, matricula, teléfonos, especialidad).
- RF#12 El sistema debe permitir registrar y consultar órdenes de servicio técnico por garantía asociadas a una venta previa y a un producto adquirido, indicando fecha de ingreso, descripción de la falla, técnico asignado, estado de la garantía y fecha de resolución.
- RF#13 El sistema debe permitir registrar el estado de una venta (efectuada, cancelada, reembolsada, en_garantia).

### No funcionales

- RNF#1 El sistema debe garantizar que el acceso directo a los datos almacenados esté restringido exclusivamente a administradores del sistema.
- RNF#2 Los clientes no deben tener ningún tipo de acceso ni visibilidad sobre la base de datos: el sistema es una herramienta de gestión interna de la tienda, no un producto de cara al cliente.
- RNF#3 Los vendedores podrían acceder a la información del sistema autenticándose previamente; dado que este es un proyecto de la materia Base de Datos I, este mecanismo de autenticación se plantea a nivel conceptual y no se implementará (no forma parte del alcance ni se desarrollará GUI, backend de autenticación, ni similares).

### De dominio

- RD#1 El stock de un producto electrónico debe ser siempre mayor o igual a cero.
- RD#2 No se puede registrar una compra sobre un producto  cuyo stock disponible sea igual a cero.
- RD#3 El DNI de clientes, vendedores y técnicos, el CUIT de proveedores y el código SKU de cada producto deben ser únicos dentro de sus respectivas tablas (siendo DNI y CUIT numéricos).
- RD#4 Los meses de garantía de un producto deben ser mayores o iguales a cero, y la fecha de ingreso de una orden de garantía debe ser mayor o igual a la fecha de la venta original y no superar el vencimiento de la garantía.

## Reglas de Negocio

A continuación se detallan las reglas de negocio que rigen las operaciones del sistema.

**Gestión de stock**

1. Cada producto  tiene asociado un stock actual, el cual debe ser siempre un valor mayor o igual a cero; toda venta concretada descuenta automáticamente del stock la cantidad correspondiente del producto vendido.
2.  No se puede registrar una venta sobre un producto cuyo stock disponible sea igual a cero.

**Registro de clientes**

3. Un cliente debe estar registrado con su DNI (dato único e irrepetible) antes de poder asociarse a cualquier compra.
4. Un cliente puede realizar múltiples compras a lo largo del tiempo, quedando registradas las cantidades adquiridas de cada producto.

**Historial de precios unitarios**

5. El detalle de una compra debe almacenar el precio unitario efectivamente pactado en el momento de la operación; este valor es independiente del precio de lista vigente del producto y no se actualiza retroactivamente aunque el precio de lista cambie con posterioridad.
6. Toda modificación al precio de lista de un producto actualiza el valor vigente para futuras ventas, sin alterar ni eliminar los precios ya asociados a compras previas.

**Métodos de pago**

7. Toda compra debe estar asociada a un único método de pago vigente al momento de la operación, el cual puede aplicar un recargo o descuento porcentual sobre el precio unitario.

**Proveedores**

8. Todo producto  ingresado a stock debe estar asociado al menos a un proveedor registrado, identificado de forma unívoca por su CUIT, a fin de mantener la trazabilidad del origen de cada unidad. Dado que un proveedor es siempre una empresa o asociación comercial (nunca una persona física), el CUIT corresponde a la sociedad y es único dentro del sistema.

**Vendedores**

9. Toda venta debe estar asociada a un único vendedor responsable de la operación, a fin de permitir el seguimiento de desempeño y el eventual cálculo de comisiones.

**Servicio tecnico**

10. Toda orden de servicio técnico por garantía debe estar asociada a un comprobante de venta previo en estado "efectuada", a un producto incluido en dicha venta y a un técnico asignado, siempre que la solicitud se realice dentro del plazo de garantía estipulado desde la fecha de venta.
11. Si el servicio técnico resuelve una garantía mediante el reemplazo del producto por una unidad nueva, se descuenta 1 unidad del stock disponible del producto (siempre que exista stock mayor a cero) y queda registrado el recambio en la orden de garantía.

**Composición de la compra**

12. Una venta debe incluir al menos un producto : no puede existir una venta sin productos asociados, y una misma venta puede incluir uno o más productos en distintas cantidades, cada uno con su precio unitario registrado en el detalle de la venta.

**Estado de la compra**

13. Toda compra debe registrar un estado que puede ser: efectuada, cancelada, reembolsada o en_garantia. El estado inicial de toda compra concretada es "efectuada". Si una compra pasa a estado "cancelada" o "reembolsada", el stock de los productos involucrados debe reintegrarse, y la operación no se elimina del sistema sino que se conserva con su estado actualizado, preservando el historial completo.

---

> Nota: la tabla normalizada `METODO_PAGO` se implementa en Etapa III. No altera esta etapa.
> Navegación: [README general](../../README.md) · [Etapa II](../etapa-02/ETAPA_02.md)