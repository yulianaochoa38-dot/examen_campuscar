CREATE DATABASE IF NOT EXISTS concesionario_campuscar
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE concesionario_campuscar;

-- 1. Tabla de Vehiculos
CREATE TABLE vehiculos (
    id_vehiculo INT AUTO_INCREMENT PRIMARY KEY,
    marca VARCHAR(80) NOT NULL,
    modelo VARCHAR(80) NOT NULL,
    anio INT NOT NULL CHECK (anio >= 1900),
    vin VARCHAR(50) NOT NULL UNIQUE,
    precio DECIMAL(12, 2) NOT NULL CHECK (precio >= 0),
    color VARCHAR(40) NOT NULL,
    tipo_combustible ENUM('gasolina', 'diesel', 'hibrido', 'electrico', 'gas') NOT NULL,
    tipo_transmision ENUM('manual', 'automatico', 'cvt') NOT NULL,
    estado_vehiculo ENUM('nuevo', 'usado') NOT NULL,
    disponibilidad ENUM('disponible', 'no disponible') NOT NULL DEFAULT 'disponible'
);

-- 2. Tabla de Clientes (con atributos compuestos descompuestos: nombre y direccion)
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    primer_nombre VARCHAR(60) NOT NULL,
    segundo_nombre VARCHAR(60) NULL,
    primer_apellido VARCHAR(60) NOT NULL,
    segundo_apellido VARCHAR(60) NULL,
    telefono VARCHAR(30) NOT NULL,
    correo_electronico VARCHAR(120) NOT NULL UNIQUE,
    direccion_calle VARCHAR(120) NOT NULL,
    barrio VARCHAR(80) NOT NULL,
    ciudad VARCHAR(80) NOT NULL,
    codigo_postal VARCHAR(20) NULL
);

-- 3. Tabla de Vendedores (con atributo compuesto descompuesto: nombre)
CREATE TABLE vendedores (
    id_vendedor INT AUTO_INCREMENT PRIMARY KEY,
    primer_nombre VARCHAR(60) NOT NULL,
    segundo_nombre VARCHAR(60) NULL,
    primer_apellido VARCHAR(60) NOT NULL,
    segundo_apellido VARCHAR(60) NULL,
    numero_empleado VARCHAR(40) NOT NULL UNIQUE,
    fecha_contratacion DATE NOT NULL
);

-- 4. Tabla de Ventas
CREATE TABLE ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_vendedor INT NOT NULL,
    fecha_venta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_transaccion DECIMAL(12, 2) NOT NULL CHECK (total_transaccion >= 0),
    metodo_pago ENUM('efectivo', 'tarjeta', 'transferencia', 'financiacion') NOT NULL,
    CONSTRAINT fk_ventas_cliente FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    CONSTRAINT fk_ventas_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedores(id_vendedor)
);

-- 5. Tabla Detalle de Ventas (1 venta -> 1 o mas vehiculos)
CREATE TABLE detalle_ventas (
    id_detalle_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_vehiculo INT NOT NULL UNIQUE,
    precio_venta DECIMAL(12, 2) NOT NULL CHECK (precio_venta >= 0),
    CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta) REFERENCES ventas(id_venta) ON DELETE CASCADE,
    CONSTRAINT fk_detalle_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    CONSTRAINT uq_venta_vehiculo UNIQUE (id_venta, id_vehiculo)
);

-- 6. Tabla de Mantenimientos (vehiculo obligatorio; cliente opcional si aun no se ha vendido)
CREATE TABLE mantenimientos (
    id_mantenimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_vehiculo INT NOT NULL,
    id_cliente INT NULL,
    tipo_servicio ENUM('preventivo', 'correctivo', 'diagnostico', 'otro') NOT NULL,
    costo DECIMAL(10, 2) NOT NULL CHECK (costo >= 0),
    fecha_servicio DATE NOT NULL,
    CONSTRAINT fk_mantenimiento_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    CONSTRAINT fk_mantenimiento_cliente FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

-- Trigger: al registrar la venta de un vehiculo, cambia su disponibilidad a 'no disponible'
DELIMITER //
CREATE TRIGGER trg_vehiculo_vendido
AFTER INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    UPDATE vehiculos
    SET disponibilidad = 'no disponible'
    WHERE id_vehiculo = NEW.id_vehiculo;
END //
DELIMITER ;
    