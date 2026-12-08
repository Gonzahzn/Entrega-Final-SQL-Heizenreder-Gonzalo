create database capstone_project;

drop table if exists pedidos;
drop table if exists productos;
drop table if exists clientes;

create table clientes(
	id_cliente serial primary key,
	nombre_cliente varchar(50) not null,
	email_cliente varchar(50) not null unique
);

create table productos(
	id_producto serial primary key,
	nombre_producto varchar(50) not null,
	categoria_producto varchar(50) not null,
	precio_producto decimal(10,2) not null,
	constraint chk_precio_positivo check(precio_producto > 0),
	stock_producto int not null,
	constraint chk_stock_positivo check(stock_producto >= 0)
);

create table pedidos(
	id_pedidos serial primary key,
	id_cliente int not null references clientes(id_cliente),
	id_producto int not null references productos(id_producto),
	unidades_pedidas int not null,
	constraint chk_unidad_positiva check(unidades_pedidas > 0),
	fecha_pedido date, --nullable a propósito para la etapa de diagnóstico y limpieza
	monto_pedido numeric(10,2), -- nullable a propósito para la etapa de diagnóstico y limpieza
	estado varchar(50) not null
);


begin;

insert into clientes(nombre_cliente, email_cliente) values
	('Gonzalo Frutos', 'gonzalofrutos@emailfalso.com'),
	('Isaias Martinez', 'isaiasmartinez@emailfalso.com'),
	('Micaela Medina', 'micaelamedina@emailfalso.com'),
	('Silvia Romero', 'silviaromero@emailfalso.com'),
	('Lautaro López', 'lautarolopez@emailfalso.com'),
	('Laura Rodríguez', 'laurarodriguez@emailfalso.com'),
	('Valentina Gómez', 'valentinagomez@emailfalso.com'),
	('Lucas Pereyra', 'lucaspereyra@emailfalso.com'),
	('Thiago Benitez', 'thiagobenitez@emailfalso.com'),
	('Camila Sosa', 'camilasosa@emailfalso.com'),
	('María Arteaga', 'mariaarteaga@emailfalso.com'),
	('Natalia Caldera', 'nataliacaldera@emailfalso.com'),
	('Guillermo Montaner', 'guillermomontaner@emailfalso.com'),
	('Ricardo Salas', 'ricardosalas@emailfalso.com'),
	('Samuel Ochoa', 'samuelochoa@emailfalso.com'),
	('Enrique Tejada', 'enriquetejada@emailfalso.com'),
	('Dolores Perez', 'doloresperez@emailfalso.com'),
	('Rosario Medina', 'rosariomedina@emailfalso.com'),
	('Felipe Fernandez', 'felipefernandez@emailfalso.com'),
	('Agustín Durán', 'agustinduran@emailfalso.com'),
	('Cristina Villegas', 'cristinavillegas@emailfalso.com'),
	('Amalia Ibarra', 'amaliaibarra@emailfalso.com'),
	('Arturo López', 'arturolopez@emailfalso.com'),
	('Miqueas Rodríguez', 'miqueasrodriguez@emailfalso.com'),
	('Isabel Paz', 'isabelpaz@emailfalso.com');

insert into  productos(nombre_producto, categoria_producto, precio_producto, stock_producto) values 
	('Lavandina', 'Limpieza', 9900, 15),
	('Desengrasante', 'Limpieza', 9850, 20),
	('Desinfectante para pisos', 'Limpieza', 3800, 10),
	('Detergente limón', 'Limpieza', 3500, 40),
	('Lavavajillas', 'Limpieza', 5500, 30),

	('Alguicida', 'Piscina', 15000, 20),
	('Pastillas de cloro', 'Piscina', 6500, 45),
	('Reductor pH', 'Piscina', 7900, 10),
	('Elevador de pH', 'Piscina', 13500, 12),
	('Boya dosificadora', 'Piscina', 6500, 25),
	
	('Jabón en polvo', 'Lavado', 4000, 50),
	('Jabón líquido', 'Lavado', 6500, 55),
	('Perfume para ropa', 'Lavado', 18500, 40),
	('Suavizante', 'Lavado', 5700, 50),
	('Quitamanchas', 'Lavado', 13300, 35);
	
insert into pedidos(id_cliente, id_producto, unidades_pedidas, fecha_pedido, monto_pedido, estado) values
	(1, 3, 1, '2026-05-01', 3800, 'entregado'),
	(2, 1, 2, '2026-05-03', 19800, 'entregado'),
	(3, 11, 2, '2026-05-08', 8000, 'entregado'),
	(4, 6, 1,  '2026-05-15', 15000, 'cancelado'),
	(5, 2, 1, '2026-05-26', 9850, 'entregado'),
	(6, 14, 2, '2026-06-02', 11400, 'entregado'),
	(7, 8, 1, '2026-06-16', 7900, 'cancelado'),
	(8, 4, 3, '2026-06-16', 10500, 'entregado'),
	(9, 1, 3, '2026-06-28', 29700, 'cancelado'),
	(10, 12, 2, NULL, 13000, 'entregado'),
	
	(2, 15, 1, '2026-07-12', 13300, 'cancelado'),
	(6, 1, 2, '2026-07-16', 19800, 'entregado'),
	(12, 3, 1, '2026-07-16', NULL, 'entregado'),
	(17, 12, 4, '2026-07-25', 26000, 'entregado'),
	(10, 3, 1, '2026-08-05', 3800, 'entregado'),
	(3, 10, 1, '2026-08-08', 6500, 'cancelado'),
	(19, 9, 1, NULL, 13500, 'entregado'),
	(20, 1, 3, '2026-09-01', 29700, 'entregado'),
	(2, 8, 1, '2026-09-01', 7900, 'entregado'),
	(8, 13, 2, '2026-09-18', 37000, 'cancelado'),
	
	(6, 5, 3, '2026-09-25', 16500, 'entregado'),
	(21, 4, 4, '2026-10-09', 14000, 'entregado'),
	(23, 1, 1, '2026-10-13', 9900, 'cancelado'),
	(24, 7, 1, '2026-10-22', 6500, 'entregado'),
	(25, 12, 3, '2026-11-04', 19500, 'cancelado'),
	(6, 11, 3, '2026-11-06', 12000, 'entregado'),
	(9, 4, 1, '2026-11-11', NULL, 'entregado'),
	(13, 5, 2, '2026-11-15', 11000, 'cancelado'),
	(12, 4, 2, '2026-11-20', 8000, 'entregado'),
	(6, 1, 2, '2026-11-23', 19800, 'entregado');
	
commit;


--Verificación de carga
SELECT COUNT(*) AS total_clientes FROM clientes;
SELECT COUNT(*) AS total_productos FROM productos;
SELECT COUNT(*) AS total_pedidos FROM pedidos;

SELECT * FROM clientes LIMIT 10;
SELECT * FROM productos;
SELECT * FROM pedidos LIMIT 10;
