-- Habilita cargar ventas de fuente GESTIONADO (VENTAS.xlsx) cuando el
-- COD PRODUCTO del archivo viene truncado/generico -- confirmado: un mismo
-- codigo (ej. 7891200000000) aparece bajo 3 descripciones de producto
-- distintas ("Super Bonder Flex 3G", "5G Precision", "3G Original"), no es
-- un codigo real por producto. Intentar resolver por texto de descripcion
-- tampoco funciona de forma confiable (convencion de nombres distinta a la
-- de sell out.xlsx, que es de donde sale nuestro catalogo `productos`).
--
-- producto_id pasa a ser opcional -- mismo criterio que ya existe para
-- cliente_id (nullable desde el esquema inicial, ~21% sin resolver por
-- NIT). Se agrega producto_descripcion_libre para no perder el nombre real
-- del producto cuando no se puede enlazar al catalogo estructurado: la fila
-- sigue teniendo monto, fecha, cliente (cuando resuelva) y ruta reales,
-- solo sin categoria/marca estructuradas.
alter table ventas alter column producto_id drop not null;
alter table ventas add column producto_descripcion_libre text;

comment on column ventas.producto_descripcion_libre is
  'Nombre de producto tal como viene en la fuente, para filas donde producto_id no resolvio contra el catalogo (ver 20260812_ventas_gestionadas_julio.sql). NULL cuando producto_id si resolvio.';
