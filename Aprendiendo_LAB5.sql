delimiter //
CREATE FUNCTION calcular_precio_con_iva(precio DECIMAL(10,2)) 
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
		DECLARE precio_con_iva DECIMAL(10,2);
		
		SET precio_con_iva=precio*1.21;
		
		RETURN precio_con_iva;
	END//
delimiter ;

SELECT calcular_precio_con_iva(10);


delimiter //
CREATE FUNCTION calcular_descuento_cliente(importe DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN 
			DECLARE importe_final DECIMAL(10,2);
			
			if importe>=500 then 
				SET   importe_final =  importe * 0.8;
			ELSEIF importe >=200 then
				set  importe_final= importe *0.9;
			ELSE
				set importe_final=importe;
			END if;
		RETURN importe_final;
	END //
delimiter ;

delimiter //
CREATE FUNCTION obtener_precio_producto(id INT)
RETURNS DECIMAL(10,2)
NOT  DETERMINISTIC
BEGIN
		
			DECLARE importe DECIMAL(10,2);
			SELECT (productos.precio) INTO importe FROM productos WHERE productos.id= id;
			RETURN importe;
	END//
delimiter ;

SELECT obtener_precio_producto(4);


delimiter //
CREATE FUNCTION obtener_salario_empleado ( id INT) 
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
BEGIN
			DECLARE salario DECIMAL(10,2);
			SELECT(empleados.salario) INTO salario FROM empleados WHERE empleados.id = id;
			RETURN salario;
	END//
delimiter ;

delimiter //
CREATE FUNCTION obtener_numero_pedidos(cliente_id INT)
RETURNS INT
NOT DETERMINISTIC
BEGIN 
				DECLARE numero_pedidos INT;
				SELECT COUNT(*) INTO numero_pedidos FROM pedidos JOIN clientes ON pedidos.clienteId=clientes.id WHERE clientes.id=cliente_id;
				RETURN numero_pedidos;
		END //
	delimiter ;
	
delimiter //
CREATE FUNCTION obtener_importe_total_cliente ( id_cliente INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
BEGIN 
				DECLARE importe_total DECIMAL(10,2);
				SELECT SUM(lineaspedido.precio* lineaspedido.unidades) INTO importe_total FROM lineaspedido JOIN pedidos ON lineaspedido.pedidoId=pedidos.id JOIN  clientes ON pedidos.clienteId= clientes.id WHERE clientes.id=id_cliente;
				RETURN importe_total;
		END //
	delimiter ; 


delimiter //
CREATE PROCEDURE modificar_precio_producto(IN id_producto INT , IN nuevo_precio DECIMAL (10,2))
BEGIN 
UPDATE productos
SET productos.precio=nuevo_precio
WHERE productos.id=id_producto;
END //
delimiter ;

delimiter //
CREATE PROCEDURE aumentar_salario_empleado(IN id_empleado INT , IN porcentaje_subida INT)
BEGIN
UPDATE empleados
SET salario = salario *(1 + (porcentaje_subida/100))
WHERE empleados.id=id_empleado;
END //
delimiter ;

START TRANSACTION;

SELECT * FROM empleados;

CALL aumentar_salario_empleado(1, 10);

SELECT * FROM empleados;

ROLLBACK;


delimiter //
CREATE PROCEDURE obtener_precio_producto(IN id_producto INT  , OUT precio DECIMAL (10,2))
BEGIN 
SELECT (productos.precio) INTO precio FROM productos WHERE productos.id=id_producto;
END //
delimiter ;

CALL obtener_precio_producto(2,@resultado);
SELECT @resultado;



DROP PROCEDURE  	aplicar_descuento;
delimiter //
CREATE PROCEDURE aplicar_descuento(INOUT precio DECIMAL(10,2) , IN porcentaje INT )
BEGIN

		SET precio= precio * (1- porcentaje/100);
	END //
delimiter ;

SET @resultado=10.00;
CALL aplicar_descuento (@resultado,90);
SELECT @resultado;

delimiter //
CREATE PROCEDURE comprobar_cliente_premium( IN id_cliente INT, OUT premium BOOLEAN)
BEGIN 
		DECLARE numero_pedidos INT;
		SELECT COUNT(*) into numero_pedidos FROM pedidos JOIN clientes ON pedidos.clienteId=clientes.id   where clientes.id=id_cliente GROUP BY (clientes.id);
		
		if numero_pedidos >=8 then
			SET premium=TRUE;
		else
			SET premium = FALSE;
		END if;
		
END //
delimiter ;


CALL comprobar_cliente_premium(2,@resultado);
SELECT @resultado;

delimiter //
CREATE PROCEDURE aplicar_descuento_cliente(IN id_cliente INT , IN porcentaje INT  , OUT aplicado BOOLEAN )
BEGIN
		
		DECLARE numero_pedidos INT;
		SELECT COUNT(*) INTO numero_pedidos FROM pedidos JOIN clientes ON pedidos.clienteId = clientes.id WHERE clientes.id=id_cliente;
		
		if numero_pedidos >=8 then
			UPDATE lineaspedido JOIN pedidos ON lineaspedido.pedidoId = pedidos.id SET precio = precio*(1-porcentaje/100) WHERE pedidos.clienteId=id_cliente;
			SET aplicado = TRUE;
		ELSE
			SET aplicado=FALSE;
		END if;
	END //
delimiter ;

START TRANSACTION;
CALL aplicar_descuento_cliente(1,20,@resultado);
SELECT @resultado;
SELECT * FROM lineaspedido;
ROLLBACK;

CREATE VIEW productos_caros AS
SELECT productos.id, productos.nombre, productos.precio
FROM productos
WHERE productos.precio > 100;

SELECT *  FROM productos_caros;

CREATE  or REPLACE  VIEW empleados_salario_alto AS 
SELECT empleados.id,usuarios.nombre,empleados.salario FROM empleados JOIN usuarios ON empleados.usuarioId=usuarios.id WHERE empleados.salario>=38000;

SELECT *  FROM empleados_salario_alto;


CREATE OR REPLACE  VIEW resumen_pedidos_clientes AS
SELECT clientes.id,usuarios.nombre,COUNT(pedidos.id) AS total_pedidos FROM clientes LEFT JOIN usuarios ON clientes.usuarioId=usuarios.id LEFT JOIN pedidos ON pedidos.clienteId=clientes.id GROUP BY (clientes.id);

SELECT * FROM resumen_pedidos_clientes;

CREATE OR REPLACE VIEW clientes_gasto_elevado AS
SELECT clientes.id,usuarios.nombre,SUM(lineaspedido.precio* lineaspedido.unidades) AS total_gastado FROM clientes JOIN usuarios ON clientes.usuarioId=usuarios.id JOIN pedidos ON pedidos.clienteId=clientes.id JOIN lineaspedido ON lineaspedido.pedidoId=pedidos.id GROUP BY(clientes.id) HAVING (total_gastado>=500);

SELECT * FROM  clientes_gasto_elevado;

