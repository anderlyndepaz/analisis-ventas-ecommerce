-- Cada vista responde a una pregunta de negocio. Importes en libras.

-- ¿Cómo evolucionan las ventas netas y cuánto cambian respecto al mes anterior?
CREATE OR REPLACE VIEW v_ventas_mes AS
WITH mes AS (
  SELECT date_trunc('month', f.fecha)::date AS mes,
         SUM(l.cantidad * l.precio) AS ventas_netas,
         COUNT(DISTINCT f.factura_id) FILTER (WHERE NOT f.es_devolucion) AS pedidos
  FROM lineas l JOIN facturas f USING (factura_id)
  GROUP BY 1
)
SELECT mes, ROUND(ventas_netas, 2) AS ventas_netas, pedidos,
       ROUND(100 * (ventas_netas / NULLIF(LAG(ventas_netas) OVER (ORDER BY mes), 0) - 1), 1) AS variacion_pct
FROM mes;

-- ¿Qué productos sostienen el negocio? (análisis ABC: A = primer 80 % de las ventas)
CREATE OR REPLACE VIEW v_productos_abc AS
WITH p AS (
  SELECT producto_id, SUM(cantidad * precio) AS ventas FROM lineas GROUP BY 1 HAVING SUM(cantidad * precio) > 0
), a AS (
  SELECT *, SUM(ventas) OVER (ORDER BY ventas DESC, producto_id) - ventas AS previo, SUM(ventas) OVER () AS total FROM p
)
SELECT a.producto_id, pr.descripcion, ROUND(ventas, 2) AS ventas,
       CASE WHEN previo < .80 * total THEN 'A' WHEN previo < .95 * total THEN 'B' ELSE 'C' END AS clase
FROM a JOIN productos pr USING (producto_id);

-- ¿Qué países compran y con qué pedido medio? En neto: un pedido anulado no debe inflar su país
CREATE OR REPLACE VIEW v_paises AS
SELECT f.pais, COUNT(DISTINCT f.factura_id) FILTER (WHERE NOT f.es_devolucion) AS pedidos,
       ROUND(SUM(l.cantidad * l.precio), 2) AS ventas_netas,
       ROUND(SUM(l.cantidad * l.precio) / NULLIF(COUNT(DISTINCT f.factura_id) FILTER (WHERE NOT f.es_devolucion), 0), 2) AS ticket_medio
FROM lineas l JOIN facturas f USING (factura_id) GROUP BY 1;

-- ¿Qué productos se devuelven más, según su valor?
CREATE OR REPLACE VIEW v_devoluciones AS
SELECT l.producto_id, pr.descripcion,
       ROUND(-SUM(l.cantidad * l.precio) FILTER (WHERE f.es_devolucion), 2) AS devuelto,
       ROUND(-100 * SUM(l.cantidad * l.precio) FILTER (WHERE f.es_devolucion)
             / NULLIF(SUM(l.cantidad * l.precio) FILTER (WHERE NOT f.es_devolucion), 0), 1) AS devuelto_pct
FROM lineas l JOIN facturas f USING (factura_id) JOIN productos pr USING (producto_id)
GROUP BY 1, 2 HAVING bool_or(f.es_devolucion);

-- ¿Qué clientes hay que cuidar y cuáles recuperar? (RFM: recencia, frecuencia, valor)
-- El valor resta las devoluciones. Reciente = mitad que compró más tarde; valioso = mitad que más gastó.
CREATE OR REPLACE VIEW v_segmentos AS
WITH c AS (
  SELECT f.cliente_id, MAX(f.fecha) FILTER (WHERE NOT f.es_devolucion) AS ultima,
         COUNT(DISTINCT f.factura_id) FILTER (WHERE NOT f.es_devolucion) AS frecuencia,
         SUM(l.cantidad * l.precio) AS valor
  FROM lineas l JOIN facturas f USING (factura_id)
  WHERE f.cliente_id IS NOT NULL GROUP BY 1
  HAVING BOOL_OR(NOT f.es_devolucion) AND SUM(l.cantidad * l.precio) > 0
), r AS (
  SELECT *, NTILE(2) OVER (ORDER BY ultima, cliente_id) AS rec, NTILE(2) OVER (ORDER BY valor, cliente_id) AS val FROM c
)
SELECT CASE WHEN rec = 2 AND val = 2 THEN 'Cuidar' WHEN val = 2 THEN 'Recuperar'
            WHEN rec = 2 THEN 'Hacer crecer' ELSE 'Baja prioridad' END AS segmento,
       COUNT(*) AS clientes, ROUND(SUM(valor), 2) AS valor, ROUND(AVG(frecuencia), 1) AS pedidos_medios
FROM r GROUP BY 1;
