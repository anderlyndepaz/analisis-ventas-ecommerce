# Análisis de ventas de un ecommerce

Pregunta: ¿qué productos y clientes sostienen las ventas de una tienda online, y qué conviene hacer?

## Datos

[Online Retail, UCI](https://archive.ics.uci.edu/dataset/352/online-retail): 541.909 líneas de venta de una tienda online británica, entre el 01/12/2010 y el 09/12/2011. Diciembre de 2011 está incompleto. Muchos clientes son mayoristas.

Cita: Chen, D. (2015). Online Retail [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33

## Cómo ejecutarlo

Descarga `Online Retail.xlsx` en esta carpeta. Necesitas Python y `psql`.

    pip install -r requirements.txt
    python limpiar.py "Online Retail.xlsx"
    psql "$DATABASE_URL" -f sql/01_tablas.sql -f sql/02_cargar.sql -f sql/03_analisis.sql

En Supabase, ejecuta después `sql/04_supabase.sql`. `DATABASE_URL` contiene tu contraseña: no la subas a GitHub.

`01_tablas.sql` borra y recrea las tablas `clientes`, `productos`, `facturas` y `lineas`. Usa un proyecto nuevo de Supabase, no el de otra aplicación.

## Decisiones de limpieza

- Se quitan duplicados exactos, precios no positivos y códigos que no son productos, como portes y ajustes.
- Las cancelaciones se conservan como devoluciones y restan de las ventas netas.
- Las compras sin cliente cuentan en las ventas, pero no en la segmentación.
- El recuento de cada descarte queda en `salida/calidad.txt`.

## Qué responde

| Vista | Pregunta |
|---|---|
| `v_ventas_mes` | ¿Cómo evolucionan las ventas? |
| `v_productos_abc` | ¿Qué productos concentran el 80 %? |
| `v_paises` | ¿Dónde se compra y con qué ticket medio? |
| `v_devoluciones` | ¿Qué se devuelve más? |
| `v_segmentos` | ¿A qué clientes cuidar o recuperar? |

## Conclusiones

Importes en libras, restando devoluciones. Los resultados completos están en `resultados/`.

1. **Las ventas se triplican antes de Navidad.** Noviembre de 2011 suma 1.427.121 £, frente a 482.039 £ en abril. De septiembre a noviembre se concentra el 37,5 % de las ventas de 12 meses. Recomendación: comprar existencias antes de agosto.
2. **Pocos productos sostienen el negocio.** 831 productos (22 %) generan el 80 % de las ventas; otros 1.987 (52,5 %) suman el 5 %. Recomendación: asegurar existencias de los primeros y revisar los últimos.
3. **Un tercio de los clientes identificados aporta el 77 % de su gasto.** Otros 717 gastaron 1,23 millones y no compran desde antes del 20 de octubre de 2011. Recomendación: empezar por ellos la campaña de recuperación.
4. **Dos errores explican el 52 % de lo devuelto.** Son dos pedidos de más de 74.000 unidades, anulados en 16 y 12 minutos. Recomendación: pedir confirmación en pedidos fuera de lo normal.

## Límites

- Hay poco más de un año de datos: no se puede confirmar que el pico de otoño se repita cada año.
- El 15,4 % de las ventas no tiene cliente identificado.
- La factura 556444 (60 cestas de pícnic por 38.970 £) parece un error de precio, pero no se anuló. Se conserva y puede inflar junio y el producto 22502.
- Los segmentos dividen a los clientes por la mitad en fecha y en gasto. Son relativos a esta tienda.
- No hay costes, así que se analizan ventas, no beneficio.

Datos con licencia CC BY 4.0.
