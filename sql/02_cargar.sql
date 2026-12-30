-- Ejecutar con psql desde la carpeta del proyecto
\set ON_ERROR_STOP on
\copy clientes FROM 'salida/clientes.csv' CSV HEADER
\copy productos FROM 'salida/productos.csv' CSV HEADER
\copy facturas FROM 'salida/facturas.csv' CSV HEADER
\copy lineas (factura_id, producto_id, cantidad, precio) FROM 'salida/lineas.csv' CSV HEADER
