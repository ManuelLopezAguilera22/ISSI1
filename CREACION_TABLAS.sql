CREATE TABLE  usuarios(
usuarioId INT  PRIMARY KEY  AUTO_INCREMENT,
email VARCHAR(255) UNIQUE NOT NULL ,
contraseña VARCHAR(255) NOT NULL CHECK(CHAR_LENGTH(contraseña) >= 8),
nombre VARCHAR(255) NOT NULL 
);

CREATE TABLE empleados(
empleadoId INT PRIMARY KEY AUTO_INCREMENT,
salario DECIMAL(10,2) NOT NULL,
usuarioId  INT  NOT NULL, 
FOREIGN KEY (usuarioId) REFERENCES usuarios(usuarioId)
		ON DELETE CASCADE 
		ON UPDATE CASCADE 
);

CREATE TABLE clientes(
clientesId INT PRIMARY KEY AUTO_INCREMENT,
usuarioId INT NOT NULL,
direccionEnvio VARCHAR(255) NOT NULL,
codigoPostal VARCHAR(10) NOT NULL,
fechaNacimiento DATE NOT NULL, 

FOREIGN KEY (usuarioId) REFERENCES usuarios(usuarioId)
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
    FOREIGN KEY (clienteId) REFERENCES clientes(clientesId) 
        ON DELETE RESTRICT 
        ON UPDATE RESTRICT,
    FOREIGN KEY (empleadoId) REFERENCES empleados(empleadoId) 
        ON DELETE SET NULL 
        ON UPDATE SET NULL
);