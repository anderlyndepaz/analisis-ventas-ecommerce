-- Solo en Supabase. Cierra las tablas y deja leer desde la web únicamente los resúmenes.
-- Las vistas se ejecutan a propósito con permisos de su propietario; no exponen clientes individuales.
ALTER TABLE clientes ENABLE ROW LEVEL SECURITY;
ALTER TABLE productos ENABLE ROW LEVEL SECURITY;
ALTER TABLE facturas ENABLE ROW LEVEL SECURITY;
ALTER TABLE lineas ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON clientes, productos, facturas, lineas FROM anon, authenticated;
REVOKE ALL ON v_ventas_mes, v_productos_abc, v_paises, v_devoluciones, v_segmentos FROM anon, authenticated;
GRANT SELECT ON v_ventas_mes, v_productos_abc, v_paises, v_devoluciones, v_segmentos TO anon, authenticated;
