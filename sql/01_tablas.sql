-- Modelo relacional. Al ejecutarlo de nuevo se borran y recrean estas tablas.
DROP TABLE IF EXISTS lineas, facturas, productos, clientes CASCADE;

CREATE TABLE clientes (cliente_id integer PRIMARY KEY);

CREATE TABLE productos (
  producto_id text PRIMARY KEY,
  descripcion text NOT NULL
);

CREATE TABLE facturas (
  factura_id    text PRIMARY KEY,
  cliente_id    integer REFERENCES clientes,   -- NULL: compra sin cliente identificado
  fecha         timestamp NOT NULL,
  pais          text NOT NULL,
  es_devolucion boolean NOT NULL
);

CREATE TABLE lineas (
  linea_id    bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  factura_id  text NOT NULL REFERENCES facturas,
  producto_id text NOT NULL REFERENCES productos,
  cantidad    integer NOT NULL CHECK (cantidad <> 0),
  precio      numeric(10,3) NOT NULL CHECK (precio > 0)
);

CREATE INDEX ON facturas (fecha);
CREATE INDEX ON facturas (cliente_id);
CREATE INDEX ON lineas (factura_id);
CREATE INDEX ON lineas (producto_id);
