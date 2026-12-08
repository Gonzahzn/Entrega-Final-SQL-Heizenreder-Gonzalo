--1. Diagnóstico y calidad de datos

--Contabilización de pedidos entregados y cancelados
select estado, count(*) as cantidad_pedidos
from pedidos
group by estado;
--Lectura de negocio: Permite medir que cantidad de pedidos son efectivamente entregados.


--Busqueda de NULLs
select	
	p.id_pedidos,
	p.fecha_pedido,
	p.monto_pedido,
	p.estado,
	pr.nombre_producto,
	p.unidades_pedidas
from pedidos p
inner join productos pr
	on p.id_producto = pr.id_producto
where p.fecha_pedido is null or p.monto_pedido is null;
--Lectura de negocio: Ayuda a encontrar posibles pedidos con datos incompletos (falta de fecha o falta de
--monto registrado), los cuales podrian perjudicar reportes de facturación.


--Detección de posibles errores de carga de montos
select 	
	p.id_pedidos,
	p.unidades_pedidas,
	p.monto_pedido as monto_registrado,
	pr.nombre_producto,
	pr.precio_producto,
	(p.unidades_pedidas * pr.precio_producto) as total_esperado,
	(p.monto_pedido - (p.unidades_pedidas * pr.precio_producto)) as diferencia,
	p.estado
from pedidos p
inner join productos pr
	on p.id_producto = pr.id_producto
order by p.id_pedidos;
--Lectura de negocio: Cruza el monto registrado contra (unidades * precio del producto) para detectar
--diferencias como descuentos, recargos o errores de carga de datos.


--2.Limpieza y tratamiento de inconsistencias
--Criterios aplicados:
--Sólo pedidos con estado = 'entregado' se toman en cuenta cómo ventas efectivas
--monto_pedido null se completa con (unidades_pedidas * precio_producto)
--fecha_pedido null entra en totales generales si estado = 'entregado', pero no entra al 
--desglose mensual por no tener un mes asignado.

--Nota: Los null en fecha_pedido o monto_pedido y las diferencias entre monto_pedido
-- y (unidades_pedidas * precio_producto) se conservan en la base cruda para
--mantener trazabilidad, detectar posibles errores de carga o descuentos/recargos,
--y aplicar la limpieza solo en consulta.


--Vista limpia de pedidos entregados
select
	p.id_pedidos,
	c.nombre_cliente,
	pr.nombre_producto,
	p.fecha_pedido,
	p.monto_pedido as monto_crudo,
	(p.unidades_pedidas * pr.precio_producto) as monto_lista,
	coalesce(p.monto_pedido, p.unidades_pedidas * pr.precio_producto) as monto_limpio
from pedidos p
inner join clientes c
	on p.id_cliente = c.id_cliente
inner join productos pr
	on p.id_producto = pr.id_producto
where p.estado = 'entregado'
order by p.id_pedidos;
--Lectura de negocios: Permite revisar pedido por pedido como queda el monto efectivo de las ventas entregadas
--tras completar montos faltantes con el precio lista, verificando que el cálculo sea correcto antes de sumar
--totales por clientes, mes o productos


--Impacto en facturación: Entregados sin coalesce vs entregados con coalesce
select
	sum(p.monto_pedido) as entregado_sin_coalesce,
	sum(coalesce(p.monto_pedido, p.unidades_pedidas * pr.precio_producto)) AS entregados_limpios_con_coalesce
FROM pedidos p
inner join productos pr
	on p.id_producto = pr.id_producto
where p.estado = 'entregado';
--Lectura de negocio: Muestra cuantos ingresos se podrían perder si se ignoran los pedidos entregados con
--monto_pedido null.


--Cantidad de pedidos entregados sin fecha_pedido
select  
	count(*) as entregados_sin_fecha
from pedidos
where estado = 'entregado' and fecha_pedido is null;
--Lectura de negocio: Cuantifica cuantos pedidos entregados no entran debido a la falta de la fecha, evitando
--malinterpretar el total del mes.


--3. Análisis de negocio: Cliente, tiempo y productos

--Gasto total por cliente
select
	c.id_cliente,
	c.nombre_cliente,
	count(p.id_pedidos) as pedidos_entregados,
	coalesce(sum(coalesce(p.monto_pedido, p.unidades_pedidas * pr.precio_producto)), 0) as gasto_total
from clientes c
left join pedidos p
	on c.id_cliente = p.id_cliente and p.estado = 'entregado'
left join productos pr
	on p.id_producto = pr.id_producto
group by
	c.id_cliente,
	c.nombre_cliente
order by gasto_total desc;
--Lectura de negocio: Permite ver que clientes generan mayor facturación y quienes tienen mayor 
--frecuencia de compra. Es útil para planes de fidelización o seguimiento comercial.


--Top 5 de clientes
select
	c.id_cliente,
	c.nombre_cliente,
	count(p.id_pedidos) as pedidos_entregados,
	coalesce(sum(coalesce(p.monto_pedido, p.unidades_pedidas * pr.precio_producto)), 0) as gasto_total
from clientes c
left join pedidos p
	on c.id_cliente = p.id_cliente and p.estado = 'entregado'
left join productos pr
	on p.id_producto = pr.id_producto
group by
	c.id_cliente,
	c.nombre_cliente
order by gasto_total desc
limit 5;
--Lectura de negocio: Destaca a los principales compradores para así saber a quienes priorizar una atención 
--más personalizada o disponibilidad de stock.


--Ventas por mes
select
	date_trunc('month', p.fecha_pedido) as mes,
	count(p.id_pedidos) as cantidad_pedidos,
	sum(coalesce(p.monto_pedido,p.unidades_pedidas * pr.precio_producto)) AS facturacion_mensual
from pedidos p
inner join productos pr
	on p.id_producto = pr.id_producto
where p.estado = 'entregado' and p.fecha_pedido is not null
group by date_trunc('month', p.fecha_pedido)
order by mes;
--Lectura de negocio: Muestra la evolución mensual de pedidos y facturación, lo que ayuda a planificar compras
--de insumos, fraccionamiento y estacionalidad, por ejemplo la mayor venta de productos de piscina en
-- meses cálidos, o la mayor demanda de productos de limpieza y lavado.


--Productos con baja rotación o sin ventas
select 
	pr.id_producto,
	pr.nombre_producto,
	pr.categoria_producto,
	pr.stock_producto,
	count(p.id_pedidos) as pedidos_entregados,
	coalesce(sum(p.unidades_pedidas), 0) as unidades_vendidas,
	coalesce(sum(coalesce(p.monto_pedido, p.unidades_pedidas * pr.precio_producto)), 0) as facturacion
from productos pr
left join pedidos p
	on pr.id_producto = p.id_producto and p.estado = 'entregado'
group by 
	pr.id_producto,
	pr.nombre_producto,
	pr.categoria_producto,
	pr.stock_producto
order by unidades_vendidas asc, facturacion asc;
--Lectura de negocio: Detecta aquellos productos que tienen baja rotación, o que directamente no están 
--generando ventas. Sirve para ver dónde convendría por ejemplo revisar precios, armar promociones o 
--ajustar compras futuras. 


--Ranking por categorías
with ventas_por_producto as(
	select
		pr.id_producto,
		pr.nombre_producto,
		pr.categoria_producto,
		coalesce(sum(p.unidades_pedidas), 0) as unidades_vendidas,
		coalesce(sum(coalesce(p.monto_pedido, p.unidades_pedidas * pr.precio_producto)), 0) as facturacion
from productos pr
left join pedidos p
	on pr.id_producto = p.id_producto and p.estado = 'entregado'
group by
	pr.id_producto,
	pr.nombre_producto, 
	pr.categoria_producto 
)
select
	id_producto,
	nombre_producto,
	categoria_producto,
	unidades_vendidas,
	facturacion,
	dense_rank() over(
		partition by categoria_producto
		order by facturacion desc) as ranking_categoria
from ventas_por_producto 
order by categoria_producto, ranking_categoria;
--Lectura de negocio: Ordena cada producto dentro de las categorías Limpieza, Lavado o Piscina según su 
--facturación, para detectar los artículos más "fuertes" de cada categoría, y así saber por ejemplo dónde tener
--más stock.

	