CREATE DATABASE [NovaByte];
GO
  
USE [NovaByte];
GO

-- ============================================================================
-- 1. ENTIDAD BASE: PERSONA
-- Almacena los datos personales unificados de los actores del sistema.
-- ============================================================================
CREATE TABLE persona (
  dni INT NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  apellido VARCHAR(100) NOT NULL,
  cuil BIGINT NOT NULL,
  telefono VARCHAR(30) NOT NULL,
  email VARCHAR(100) NOT NULL,
  CONSTRAINT pk_persona_dni PRIMARY KEY (dni)
);

-- ============================================================================
-- 2. ROLES HEREDADOS DE PERSONA (ESPECIALIZACIÓN / SUBTIPOS)
-- ============================================================================

-- VENDEDOR: Rol derivado de persona (ON DELETE CASCADE mantiene la integridad).
CREATE TABLE vendedor (
  dni_vendedor INT NOT NULL,
  CONSTRAINT pk_vendedor_dni_vendedor PRIMARY KEY (dni_vendedor),
  CONSTRAINT fk_vendedor_dni_vendedor FOREIGN KEY (dni_vendedor) 
    REFERENCES persona(dni) ON DELETE CASCADE
);

-- CLIENTE: Rol derivado de persona.
CREATE TABLE cliente (
  dni_cliente INT NOT NULL,
  CONSTRAINT pk_cliente_dni_cliente PRIMARY KEY (dni_cliente),
  CONSTRAINT fk_cliente_dni_cliente FOREIGN KEY (dni_cliente) 
    REFERENCES persona(dni) ON DELETE CASCADE
);

-- TECNICO: encargado del servicio técnico de garantías
CREATE TABLE tecnico (
  cuil BIGINT NOT NULL,
  nombre VARCHAR(50) NOT NULL,
  apellido VARCHAR(50) NOT NULL,
  matricula VARCHAR(30) NOT NULL,
  especialidad VARCHAR(50) NOT NULL,
    telefono VARCHAR(30) NOT NULL,
  CONSTRAINT pk_tecnico_dni_tecnico PRIMARY KEY (dni_tecnico),
  CONSTRAINT uq_tecnico_matricula UNIQUE (matricula)
);

-- DIRECCION_CLIENTE: Extensión 1:1 de los datos de domicilio del cliente
CREATE TABLE direccion_cliente (
  dni_cliente INT NOT NULL,
  calle VARCHAR(100) NOT NULL,
  numero INT NOT NULL,
  ciudad VARCHAR(100) NOT NULL,
  provincia VARCHAR(100) NOT NULL,
  codigo_postal VARCHAR(10) NOT NULL,
  CONSTRAINT pk_direccion_cliente PRIMARY KEY (dni_cliente),
  CONSTRAINT fk_direccion_cliente_dni_cliente FOREIGN KEY (dni_cliente)
    REFERENCES cliente(dni_cliente) ON DELETE CASCADE
);

-- ============================================================================
-- 3. CATÁLOGO Y GESTIÓN DE PRODUCTOS
-- ============================================================================

-- PRODUCTO: Catálogo de artículos electrónicos comercializados
CREATE TABLE producto (
  sku VARCHAR(50) NOT NULL,
  marca VARCHAR(100) NOT NULL,
  descripcion VARCHAR(100) NOT NULL,
  categoria VARCHAR(50) NOT NULL,
  meses_garantia INT NOT NULL CONSTRAINT df_producto_meses_garantia DEFAULT 12,
  stock_disponible  INT NOT NULL CONSTRAINT df_producto_stock DEFAULT 0,
  precio_lista DECIMAL(12,2) NOT NULL,
  CONSTRAINT pk_producto PRIMARY KEY (sku),
  CONSTRAINT ck_producto_stock CHECK (stock_disponible >= 0),
  CONSTRAINT ck_producto_meses_garantia CHECK (meses_garantia >= 0)
);

-- ============================================================================
-- 4. TRANSACCIONES PRINCIPALES
-- ============================================================================

-- VENTA: Registro final de la operación comercial
CREATE TABLE venta (
  cod_venta INT NOT NULL IDENTITY(1,1),
  fecha DATE NOT NULL,
  metodo_pago VARCHAR(50) NOT NULL,
  monto_total DECIMAL(12,2) NOT NULL,
  estado VARCHAR(30) NOT NULL CONSTRAINT df_venta_estado DEFAULT 'efectuada',
  dni_cliente INT NOT NULL,
  dni_vendedor INT NOT NULL,
  sku VARCHAR(50) NOT NULL,
  CONSTRAINT pk_venta PRIMARY KEY (cod_venta),
  CONSTRAINT ck_venta_estado CHECK (estado IN ('efectuada', 'cancelada', 'reembolsada')),
  CONSTRAINT fk_venta_cliente FOREIGN KEY (dni_cliente)
    REFERENCES cliente(dni_cliente),
  CONSTRAINT fk_venta_vendedor FOREIGN KEY (dni_vendedor)
    REFERENCES vendedor(dni_vendedor),
  CONSTRAINT fk_venta_producto FOREIGN KEY (sku)
    REFERENCES producto(id_producto)
);

CREATE TABLE detalles_venta (
   cod_venta INT NOT NULL,
   sku VARCHAR(50) NOT NULL,
   cantidad_producto INT NOT NULL,
   precio_unitario DECIMAL(12,2) NOT NULL, -- Congela el precio pactado al vender
   CONSTRAINT pk_venta PRIMARY KEY (cod_venta, sku),
   CONSTRAINT fk_detalles_venta_venta FOREIGN KEY (cod_venta)
    REFERENCES venta(cod_venta),
   CONSTRAINT fk_detalles_venta_producto FOREIGN KEY (sku)
    REFERENCES producto(sku)
);

-- ============================================================================
-- 5. MÓDULO DE SERVICIO TÉCNICO Y GARANTÍAS
-- ============================================================================

-- GARANTIA: Órdenes de servicio técnico asociadas a una venta y a un técnico
CREATE TABLE garantia (
  id_garantia INT NOT NULL IDENTITY(1,1),
  fecha_ingreso DATE NOT NULL,
  fecha_resolucion DATE NULL,
  descripcion_falla VARCHAR(255) NOT NULL,
  diagnostico VARCHAR(100) NULL,
  estado VARCHAR(30) NOT NULL CONSTRAINT df_garantia_estado DEFAULT 'en_revision',
  cod_venta INT NOT NULL,
  cuil_tecnico BIGINT NOT NULL,
  CONSTRAINT pk_garantia PRIMARY KEY (id_garantia),
  CONSTRAINT ck_garantia_estado CHECK (estado IN ('en_revision', 'reparado', 'reemplazado', 'rechazado')),
  CONSTRAINT ck_garantia_fechas CHECK (fecha_resolucion IS NULL OR fecha_resolucion >= fecha_ingreso),
  CONSTRAINT fk_garantia_venta FOREIGN KEY (cod_venta)
    REFERENCES venta(cod_venta),
  CONSTRAINT fk_garantia_tecnico FOREIGN KEY (cuil_tecnico)
    REFERENCES tecnico(cuil)
);

-- ============================================================================
-- 6. MÓDULO DE PROVEEDORES Y ABASTECIMIENTO
-- ============================================================================

-- PROVEEDOR: Empresas o distribuidores oficiales que suministran productos
CREATE TABLE proveedor (
  cuit_proveedor BIGINT NOT NULL,
  razon_social VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  telefono VARCHAR(30) NOT NULL,
  CONSTRAINT pk_proveedor PRIMARY KEY (cuit_proveedor)
);

-- DIRECCION_PROVEEDOR: Domicilio comercial del proveedor
CREATE TABLE direccion_proveedor (
  cuit_proveedor BIGINT NOT NULL,
  calle VARCHAR(100) NOT NULL,
  numero INT NOT NULL,
  ciudad VARCHAR(100) NOT NULL,
  provincia VARCHAR(100) NOT NULL,
  codigo_postal VARCHAR(10) NOT NULL,
  CONSTRAINT pk_direccion_proveedor PRIMARY KEY (cuit_proveedor),
  CONSTRAINT fk_direccion_proveedor_cuit_proveedor FOREIGN KEY (cuit_proveedor)
    REFERENCES proveedor(cuit_proveedor) ON DELETE CASCADE
);

-- PROVISION_PRODUCTO: Relación N:M entre Proveedores y Productos
CREATE TABLE provision_producto (
  cuit_proveedor BIGINT NOT NULL,
  sku VARCHAR(50) NOT NULL,
  CONSTRAINT pk_provision_producto PRIMARY KEY (cuit_proveedor, sku),
  CONSTRAINT fk_provision_producto_cuit_proveedor FOREIGN KEY (cuit_proveedor)
    REFERENCES proveedor(cuit_proveedor),
  CONSTRAINT fk_provision_producto_id_producto FOREIGN KEY (sku)
    REFERENCES producto(sku)
);

-- ============================================================================
-- 7. REGLAS DE NEGOCIO ADICIONALES Y TRAZABILIDAD DE PRECIOS
-- ============================================================================

-- COTIZACION: Presupuestos previos solicitados por clientes (7 días corridos)
CREATE TABLE cotizacion (
  id_cotizacion INT NOT NULL IDENTITY(1,1),
  fecha_emision DATE NOT NULL,
  fecha_vencimiento DATE NOT NULL,
  precio_cotizado DECIMAL(12,2) NOT NULL,
  dni_cliente INT NOT NULL,
  sku VARCHAR(50) NOT NULL,
  CONSTRAINT pk_cotizacion PRIMARY KEY (id_cotizacion),
  CONSTRAINT fk_cotizacion_dni_cliente FOREIGN KEY (dni_cliente)
    REFERENCES cliente(dni_cliente),
  CONSTRAINT fk_cotizacion_id_producto FOREIGN KEY (sku)
    REFERENCES producto(sku),
  CONSTRAINT ck_cotizacion_precio CHECK (precio_cotizado >= 0),
  CONSTRAINT ck_cotizacion_validez_7_dias CHECK (fecha_vencimiento = DATEADD(day, 7, fecha_emision))
);

-- HISTORIAL_DE_PRECIO: Registro histórico de modificaciones de precios de lista
CREATE TABLE historial_de_precio (
  id_historial INT NOT NULL IDENTITY(1,1),
  precio_nuevo DECIMAL(12,2) NOT NULL,
  precio_anterior DECIMAL(12,2) NOT NULL,
  fecha_modificacion DATE NOT NULL,
  sku VARCHAR(50) NOT NULL,
  CONSTRAINT pk_historial_de_precio PRIMARY KEY (id_historial),
  CONSTRAINT fk_historial_de_precio_id_producto FOREIGN KEY (sku)
    REFERENCES producto(sku),
  CONSTRAINT ck_historial_precio_nuevo CHECK (precio_nuevo >= 0),
  CONSTRAINT ck_historial_precio_anterior CHECK (precio_anterior >= 0)
);

