CREATE DATABASE IF NOT EXISTS concensionario_campuscar
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE concensionario_campuscar;

-- 1. tabla de vehiculos
CREATE TABLE vehiculos (
	id_vehiculo INT AUTO_INCREMENT PRIMARY KEY,
    marca VARCHAR(80) NOT NULL,
    modelo VARCHAR(80) NOT NULL,
    anio INT NOT NULL,
	vin VARCHAR(50) NOT NULL UNIQUE,
    precio DECIMAL(12, 2) NOT NULL CHECK (precio >= 0),
    color VARCHAR(40) NOT NULL,
    tipo_combustible ENUM('gasolina', 'diesel', 'hibrido', 'electrico', 'gas') NOT NULL,
    tipo_transmision ENUM('manual', 'automatico', 'cvt') NOT NULL,
    estado_vehiculo ENUM('nuevo', 'usado') NOT NULL,
    disponibilidad ENUM('disponibilidad', 'no disponible') NOT NULL DEFAULT 'disponibilidad'
);

-- 2. Tabla clientes
CREATE TABLE clientes (
	id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    telefono VARCHAR(30) NOT NULL,
    correo_electronico VARCHAR(120) NOT NULL UNIQUE,
    direccion VARCHAR(200) NOT NULL
);

-- 3. Tabla de Vendedores
CREATE TABLE vendedores (
	id_vendedor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    numero_empleado VARCHAR(40) NOT NULL UNIQUE,
    fecha_contratacion DATE NOT NULL
);

-- 4 Tabla de Ventas
CREATE TABLE ventas (
	id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_vendedor  INT NOT NULL,
    fecha_venta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_transaccion DECIMAL(12, 2) NOT NULL CHECK (total_transaccion >= 0),
    metodo_pago ENUM('efectivo', 'tarjeta', 'transferencia', 'financiacion') NOT NULL,
    CONSTRAINT fk_ventas_cliente FOREIGN KEY (id_cliente) REFERENCES  clientes(id_cliente),
    CONSTRAINT fk_ventas_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedores(id_vendedor)
);

-- 5 Tabla detalle de ventas (1 ventas -> 1 o mas vehiculos)
CREATE TABLE detalle_ventas (
	id_detalle_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_vehiculo INT NOT NULL,
    precio_venta DECIMAL(12, 2) NOT NULL CHECK (precio_venta >= 0),
    CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta) REFERENCES ventas(id_venta) ON DELETE CASCADE,
    CONSTRAINT fk_detalle_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    CONSTRAINT fk_venta_vehiculo UNIQUE (id_venta, id_vehiculo)
);

-- 6 Tabla de matenimientos (vehivulo obligatorio; cliente opcional si aun no se ha vendido)
CREATE TABLE mantenimientos (
	id_mantenimientos INT AUTO_INCREMENT PRIMARY KEY,
    id_vehiculo INT NOT NULL,
    id_cliente INT NOT NULL,
    tipo_servicio ENUM('preventivo', 'correctivo', 'diagnostico', 'otro') NOT NULL,
    costo DECIMAL(10, 2) NOT NULL CHECK (costo >= 0),
    fecha_servicio DATE NOT NULL,
    CONSTRAINT fk_mantenimiento_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    CONSTRAINT fk_mantenimiento_clientes FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
    );

-- trigger: al registrar la venta de un vehiculo, cambia su dispinibilidad a 'no disponible'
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
    
    