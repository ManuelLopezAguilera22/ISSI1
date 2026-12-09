DROP TABLE IF EXISTS LineasPedido;
DROP TABLE IF EXISTS Productos;
DROP TABLE IF EXISTS TiposProducto;
DROP TABLE IF EXISTS Pedidos;
DROP TABLE IF EXISTS Clientes;
DROP TABLE IF EXISTS Empleados;
DROP TABLE IF EXISTS Usuarios;

CREATE TABLE Usuarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    contraseña VARCHAR(255) NOT NULL CHECK (CHAR_LENGTH(contraseña) >= 8),
    nombre VARCHAR(255) NOT NULL
);

CREATE TABLE Empleados (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    salario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
);

CREATE TABLE Clientes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    direccionEnvio VARCHAR(255) NOT NULL,
    codigoPostal VARCHAR(10) NOT NULL,
    fechaNacimiento DATE NOT NULL,
    FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
);

CREATE TABLE Pedidos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fechaRealizacion DATE NOT NULL,
    fechaEnvio DATE,
    direccionEntrega VARCHAR(255) NOT NULL,
    comentarios TEXT,
    clienteId INT NOT NULL,
    empleadoId INT,
    FOREIGN KEY (clienteId) REFERENCES Clientes(id) 
        ON DELETE RESTRICT 
        ON UPDATE RESTRICT,
    FOREIGN KEY (empleadoId) REFERENCES Empleados(id) 
        ON DELETE SET NULL 
        ON UPDATE SET NULL
);

CREATE TABLE TiposProducto (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(255) NOT NULL
);

CREATE TABLE Productos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(255) NOT NULL,
    descripción TEXT,
    precio DECIMAL(10, 2) NOT NULL CHECK (precio >= 0),
    tipoProductoId INT NOT NULL,
    puedeVenderseAMenores BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (tipoProductoId) REFERENCES TiposProducto(id)
);

CREATE TABLE LineasPedido (
    id INT PRIMARY KEY AUTO_INCREMENT,
    pedidoId INT NOT NULL,
    productoId INT NOT NULL,
    unidades INT NOT NULL CHECK (unidades > 0 AND unidades <= 100),
    precio DECIMAL(10, 2) NOT NULL CHECK (precio >= 0),
    FOREIGN KEY (pedidoId) REFERENCES Pedidos(id),
    FOREIGN KEY (productoId) REFERENCES Productos(id),
    UNIQUE (pedidoId, productoId)
);

DELIMITER //

-- Restricción de edad mínima 14 años en Clientes
CREATE TRIGGER cliente_edad_minima BEFORE INSERT ON Clientes
FOR EACH ROW
BEGIN
    IF TIMESTAMPDIFF(YEAR, NEW.fechaNacimiento, CURDATE()) <= 14 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El cliente debe tener más de 14 años.';
    END IF;
END //

-- Restricción en Pedidos para limitar productos no vendibles a menores
CREATE TRIGGER check_edad_minorista BEFORE INSERT ON LineasPedido
FOR EACH ROW
BEGIN
    DECLARE clienteEdad INT;
    DECLARE ventaPermitida BOOLEAN;

    SELECT TIMESTAMPDIFF(YEAR, fechaNacimiento, CURDATE()) INTO clienteEdad
    FROM Clientes INNER JOIN Pedidos ON Clientes.id = Pedidos.clienteId
    WHERE Pedidos.id = NEW.pedidoId;

    SELECT puedeVenderseAMenores INTO ventaPermitida
    FROM Productos WHERE id = NEW.productoId;

    IF ventaPermitida = FALSE AND clienteEdad < 18 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El cliente debe tener al menos 18 años para comprar este producto.';
    END IF;
END //

DELIMITER ;
SELECT * FROM usuarios

SELECT * FROM clientes

SELECT * FROM empleados

SELECT * FROM tiposproducto

SELECT * FROM productos

SELECT * FROM pedidos

SELECT * FROM lineaspedido

INSERT INTO usuarios(email,contraseña,nombre) VALUES 
("ejemplo1@gmail.com","123456789","Jesús"),
("ejemplo2@gmail.com","87654321","Diego"),
("ejemplo3@gmail.com","987654321","Alejandro"),
("ejemplo4@gmail.com","claudiaTonta","Claudia");

INSERT INTO clientes (usuarioId,direccionEnvio,codigoPostal,fechaNacimiento) VALUES
(1,"Calle Jesusito Navas","41701","2007-12-22"),
(2,"Calle Jesusito ","41701","2010-12-22"),
(3,"Calle  Navas","41701","2009-12-22");

INSERT INTO empleados(usuarioId,salario) VALUES 
(2,1450.78);

INSERT INTO tiposproducto(nombre) VALUES 
("Electrónica"),
("Alimentos"),
("Droguería");


INSERT INTO productos(nombre,descripción,precio,tipoProductoId,puedeVenderseAMenores) VALUES
("Auriculares","Producto de tipo Electrónica",25.00,1,TRUE),
("Vino Tinto","Producto de tipo Alimentos",15.00,2,FALSE),
("Chocolate","Producto de tipo Alimentos",3.50,2,TRUE),
("Cargador USB","Producto de tipo Electrónica",10.00,1,TRUE),
("Whisky","Producto de tipo Alimentos",45.00,1,FALSE);

INSERT INTO pedidos(fechaRealizacion,fechaEnvio,direccionEntrega,comentarios,clienteId,empleadoId) VALUES 
(NOW(),NULL,"Calle Ejemplo 45","Envío Urgente",1,1);


INSERT INTO lineaspedido(pedidoId,productoId,unidades,precio) VALUES (3,1,3,10.00),(3,2,5,15.00); 
INSERT INTO lineaspedido(pedidoId,productoId,unidades,precio) VALUES (3,1,2000,200); # Esto tiene que fallar 100%
INSERT INTO lineaspedido(pedidoId,productoId,unidades,precio) VALUES (3,1,50,-30); # Esto tiene que fallar 100%


INSERT INTO pedidos(fechaRealizacion,fechaEnvio,direccionEntrega,comentarios,clienteId,empleadoId) VALUES 
(NOW(),NULL,"Calle Betis","Mu bonito",2,1)

INSERT INTO lineaspedido(pedidoId,productoId,unidades,precio) VALUES (7,5,1,45.00); # El trigger salta perfectamente
INSERT INTO lineaspedido(pedidoId,productoId,unidades,precio) VALUES (3,1,3,10.00); #El unique salta perfectamente
INSERT INTO usuarios(email,contraseña,nombre) VALUES ("ejemplo4@gmail.com","1234567","Manal"); # El check salta perfectamente
INSERT INTO clientes(usuarioId,direccionEnvio,codigoPostal,fechaNacimiento) VALUES (4,"Casa Alberto" , 41708, "2012-12-23"); #Salta la Advertencia de que tienes que tener mas de 14 años
INSERT INTO productos(nombre,descripción,precio,tipoProductoId,puedeVenderseAMenores) VALUES ("Casa Alberto","Una Casa Bonita",-200,3,TRUE); # Salta el check de precio Negativo 

# Empezamos con updates:
UPDATE usuarios SET usuarios.nombre= "Manuel" WHERE usuarios.id=4; #Funciona Bien
UPDATE empleados SET empleados.salario= 3000.00 WHERE empleados.id=1; #Funciona Bien
UPDATE productos SET productos.precio= 7.0 WHERE productos.id=3; #Funciona Bien
UPDATE pedidos SET pedidos.fechaEnvio = CURDATE() WHERE pedidos.id= 3; #Funciona Bien
UPDATE pedidos SET pedidos.empleadoId = 1  WHERE pedidos.id= 5; #Funciona Perfe

#Updates que deben fallar:
UPDATE usuarios SET  usuarios.contraseña = "1234567" WHERE usuarios.id= 1;
UPDATE productos SET productos.precio= -45.00 WHERE productos.id=1;
UPDATE lineaspedido SET lineaspedido.unidades=150 WHERE lineaspedido.id=1;

#Ejercicio 3. Borrado de datos en tablas
DELETE FROM  tiposproducto WHERE tiposproducto.id=3; # funciona okay
DELETE FROM usuarios WHERE usuarios.id =3;
DELETE FROM usuarios WHERE usuarios.id =1;
DELETE FROM empleados WHERE empleados.id=1;