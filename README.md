# Entrega-Final-SQL-Heizenreder-Gonzalo
# Análisis exploratorio de ventas de una empresa de productos químicos con PostgreSQL

Proyecto final (Capstone) del curso de SQL con PostgreSQL. Se analiza un conjunto de datos de una empresa ficticia dedicada a la comercialización de productos químicos para limpieza, mantenimiento de piscinas y lavado de ropa.

El objetivo es analizar el comportamiento de las ventas, identificar a los clientes que generan mayor facturación, conocer la evolución mensual de los pedidos y detectar productos con baja rotación, para obtener información que ayude a tomar decisiones comerciales y de stock.

> **Aclaración:** Los datos utilizados son ficticios y fueron creados con fines educativos. Los resultados permiten demostrar técnicas de análisis con PostgreSQL, pero no representan el comportamiento de una empresa real.

## 1. Problema de negocio

La empresa necesita conocer cómo se comportan sus ventas para identificar oportunidades de mejora y orientar sus decisiones comerciales.

El análisis busca responder las siguientes preguntas:

1. ¿Qué clientes generan mayor facturación y cuáles realizan más compras?
2. ¿Cómo evolucionan las ventas mes a mes?
3. ¿Qué productos tienen menor rotación o no registran ventas?
4. ¿Qué productos generan mayor facturación dentro de cada categoría?
5. ¿Qué categorías concentran la mayor parte de los ingresos?

A partir de estas preguntas se busca identificar los productos con mejor rendimiento, detectar oportunidades comerciales y obtener información útil para planificar el stock.

## 2. Dataset

Se creó una base de datos relacional en PostgreSQL compuesta por tres tablas relacionadas: `clientes`, `productos` y `pedidos`.

Cada pedido contiene un único producto. Esta simplificación permite trabajar con las tres tablas propuestas en la consigna del proyecto.

### Estructura de las tablas

- **`clientes`:** contiene la información de los clientes registrados, incluyendo identificador, nombre y correo electrónico.
- **`productos`:** almacena los productos comercializados, su categoría, precio y stock disponible.
- **`pedidos`:** registra las operaciones realizadas, relacionando clientes y productos mediante claves foráneas. Incluye cantidad de unidades, fecha, monto y estado del pedido.

### Categorías de productos

El catálogo está organizado en tres categorías:

- **Limpieza:** lavandina, desengrasante, desinfectante para pisos, detergente limón y lavavajillas.
- **Piscina:** alguicida, pastillas de cloro, reductor de pH, elevador de pH y boya dosificadora.
- **Lavado:** jabón en polvo, jabón líquido, perfume para ropa, suavizante y quitamanchas.

### Volumen de datos

| Tabla | Registros | Contenido |
|---|---|---|
| `clientes` | 25 | Clientes registrados |
| `productos` | 15 | Productos distribuidos en 3 categorías |
| `pedidos` | 30 | Pedidos realizados entre mayo y noviembre de 2026 |

## 3. Estructura del repositorio

El repositorio contiene los siguientes archivos:

| Archivo | Contenido |
|---|---|
| `estructura.sql` | Creación de la base de datos, tablas, restricciones e inserción de datos de prueba |
| `analisis.sql` | Consultas de diagnóstico, limpieza y análisis de negocio |
| `README.md` | Descripción del proyecto, criterios aplicados, hallazgos y conclusiones |

## 4. Cómo ejecutar el proyecto

Requisitos: PostgreSQL y una herramienta de administración de bases de datos, como **pgAdmin** o **DBeaver**.

### Ejecución con pgAdmin

1. Abrir pgAdmin y conectarse al servidor PostgreSQL.
2. Ejecutar por separado la instrucción `CREATE DATABASE capstone_project;` desde una base de datos existente, como `postgres`.
3. Conectarse a la base de datos `capstone_project`.
4. Abrir el archivo `estructura.sql` y ejecutar el script completo para crear las tablas y cargar los datos.
5. Abrir `analisis.sql` y ejecutar las consultas para obtener los resultados del análisis.

> **Importante:** La creación de la base de datos se realiza por separado porque PostgreSQL no permite ejecutar `CREATE DATABASE` dentro de una transacción. El script de estructura elimina las tablas existentes antes de recrearlas, por lo que su ejecución vuelve a generar la estructura y los datos desde cero.

## 5. Diagnóstico y limpieza de datos

Antes de realizar el análisis de negocio se evaluó la calidad de los datos, identificando valores faltantes y verificando la coherencia entre los montos registrados y los precios de los productos.

### Problemas detectados

| Problema | Cantidad | Tratamiento |
|---|---|---|
| `fecha_pedido` nula | 2 pedidos | Se excluyen del análisis mensual y se informan por separado |
| `monto_pedido` nulo | 2 pedidos | Se completa mediante `COALESCE(monto_pedido, unidades_pedidas * precio_producto)` en las consultas |
| Pedidos cancelados | 9 pedidos | Se excluyen de las métricas de ventas efectivas |

Los cuatro registros afectados por valores nulos corresponden a pedidos con estado `entregado`.

### Criterios de limpieza aplicados

- **Ventas efectivas:** solamente se consideran los pedidos con estado `entregado`. Los pedidos cancelados se excluyen de los cálculos de facturación y unidades vendidas.
- **Montos faltantes:** cuando `monto_pedido` es `NULL`, se utiliza la cantidad de unidades multiplicada por el precio del producto.
- **Fechas faltantes:** los pedidos sin fecha se conservan para los totales generales, pero no se incluyen en el desglose mensual porque no es posible asignarlos a un período.
- **Trazabilidad:** los datos originales no se modifican. La limpieza se aplica directamente en las consultas para conservar los valores originales y permitir su revisión.

### Verificación de montos

Se comparó el monto registrado de cada pedido con el resultado de multiplicar las unidades solicitadas por el precio del producto.

No se detectaron diferencias en los montos que tenían un valor informado. Los únicos inconvenientes encontrados fueron los dos importes nulos.

### Resultado de la limpieza

La base contiene 30 pedidos: 21 entregados y 9 cancelados.

Al completar los dos montos faltantes mediante el precio de lista, la facturación total de los pedidos entregados asciende a **$261.150**.

Los dos pedidos entregados sin fecha representan **$26.500** de esa facturación y no pueden distribuirse entre los meses analizados.

## 6. Hallazgos principales

### 6.1 Clientes con mayor facturación

El análisis del gasto por cliente permite identificar quiénes generan mayores ingresos para la empresa.

Los cinco clientes con mayor facturación son:

| Cliente | Pedidos entregados | Gasto total |
|---|---|---|
| Laura Rodríguez | 5 | $79.500 |
| Agustín Durán | 1 | $29.700 |
| Isaias Martinez | 2 | $27.700 |
| Dolores Perez | 1 | $26.000 |
| Camila Sosa | 2 | $16.800 |

Los cinco clientes representan aproximadamente el **68,8%** de la facturación total.

Laura Rodríguez se destaca por encima del resto, tanto por cantidad de pedidos entregados como por gasto acumulado.

Este resultado permite identificar clientes relevantes para acciones de fidelización y seguimiento comercial.

### 6.2 Evolución mensual de las ventas

Se analizaron los pedidos entregados que cuentan con una fecha registrada, agrupando la facturación por mes.

| Mes | Pedidos entregados | Facturación |
|---|---|---|
| Mayo 2026 | 4 | $41.450 |
| Junio 2026 | 2 | $21.900 |
| Julio 2026 | 3 | $49.600 |
| Agosto 2026 | 1 | $3.800 |
| Septiembre 2026 | 3 | $54.100 |
| Octubre 2026 | 2 | $20.500 |
| Noviembre 2026 | 4 | $43.300 |

La facturación mensual con fecha registrada suma **$234.650**.

**Septiembre** fue el mes de mayor facturación, con **$54.100**, mientras que **agosto** registró el menor resultado, con **$3.800**.

Estos cambios permiten identificar períodos con mayor y menor actividad comercial. Sin embargo, al contar con un único período de datos y una cantidad reducida de pedidos, no es posible establecer una tendencia estacional definitiva.

### 6.3 Productos con baja rotación o sin ventas

Se analizaron las unidades vendidas y la facturación por producto, considerando únicamente pedidos entregados.

Los productos que no registraron ventas efectivas fueron:

| Producto | Categoría | Unidades vendidas |
|---|---|---|
| Alguicida | Piscina | 0 |
| Boya dosificadora | Piscina | 0 |
| Perfume para ropa | Lavado | 0 |
| Quitamanchas | Lavado | 0 |

Estos productos no registraron pedidos entregados durante el período analizado.

La consulta utiliza `LEFT JOIN` para conservar todos los productos del catálogo, incluso aquellos que no aparecen en pedidos entregados. De esta manera es posible detectar productos sin ventas, que quedarían fuera del resultado si se utilizara únicamente un `INNER JOIN`.

Esta información puede servir para revisar precios, disponibilidad, estrategias comerciales o futuras decisiones de compra.

### 6.4 Ranking de productos por categoría

Se calculó la facturación acumulada por producto y se aplicó `DENSE_RANK()` para ordenar los productos dentro de cada categoría, de mayor a menor facturación.

Los productos que lideran cada categoría son:

| Categoría | Producto destacado | Facturación |
|---|---|---|
| Limpieza | Lavandina | $89.100 |
| Piscina | Elevador de pH | $13.500 |
| Lavado | Jabón líquido | $39.000 |

**Lavandina** presenta el mayor rendimiento económico del catálogo, seguida por detergente limón, con **$36.000**.

En **Piscina**, el **elevador de pH** encabeza el ranking, mientras que en **Lavado** se destaca el **jabón líquido**.

Este análisis permite comparar el rendimiento de los productos dentro de cada categoría y puede utilizarse como referencia para planificar el stock y orientar acciones comerciales.

## 7. Conclusiones y recomendaciones

A partir de los resultados obtenidos, se destacan las siguientes conclusiones:

1. **Fidelizar a los clientes de mayor facturación.** Los cinco principales clientes concentran aproximadamente el 68,8% de los ingresos. Conviene mantener un seguimiento comercial y evaluar acciones para fortalecer su relación con la empresa.
2. **Revisar los productos sin ventas.** Alguicida, boya dosificadora, perfume para ropa y quitamanchas no registraron ventas entregadas. Se recomienda analizar sus precios, disponibilidad y demanda antes de decidir si corresponde modificar su estrategia comercial.
3. **Prestar atención a la evolución mensual.** Septiembre fue el mes de mayor facturación y agosto el de menor resultado. Sería conveniente investigar qué factores pudieron influir en esas diferencias.
4. **Mantener la disponibilidad de los productos destacados.** Lavandina, jabón líquido y elevador de pH lideran sus respectivas categorías. Su rendimiento puede utilizarse como referencia para planificar compras y stock.
5. **Impulsar las categorías con menor participación.** Piscina representa aproximadamente el 10,7% de la facturación. Podrían evaluarse acciones comerciales para aumentar su participación, especialmente en períodos de mayor demanda.

## 8. Limitaciones del análisis

- Los datos son ficticios y fueron creados con fines educativos, por lo que no representan una operación comercial real.
- El conjunto de datos contiene 25 clientes, 15 productos y 30 pedidos, por lo que las conclusiones deben interpretarse dentro de ese alcance.
- Cada pedido contiene un solo producto. En un sistema comercial real sería habitual contar con una tabla adicional de detalle de pedidos.
- Los montos faltantes se completaron utilizando el precio de lista. Esto supone que no existen descuentos ni recargos aplicados a esos pedidos.
- Los pedidos sin fecha no pueden incluirse en el análisis mensual.
- El stock disponible corresponde al valor registrado en la tabla de productos. No se cuenta con un historial de inventario que permita medir su evolución o calcular una rotación histórica precisa.
- No se dispone de información sobre costos, gastos operativos o devoluciones. Por lo tanto, el análisis se concentra en facturación y no en rentabilidad.

## 9. Herramientas y conceptos utilizados

- **Herramientas:** PostgreSQL · pgAdmin.
- **Conceptos SQL aplicados:**
  - Creación de bases de datos y tablas.
  - Claves primarias y foráneas.
  - Restricciones `CHECK` y `UNIQUE`.
  - `SELECT`, `WHERE` y `ORDER BY`.
  - `INNER JOIN` y `LEFT JOIN`.
  - Funciones de agregación: `COUNT()`, `SUM()`.
  - Agrupación de datos: `GROUP BY`.
  - Tratamiento de valores nulos: `COALESCE`.
  - Funciones de fecha: `DATE_TRUNC`.
  - CTE: `WITH`.
  - Funciones de ventana: `DENSE_RANK() OVER (PARTITION BY ...)`.
