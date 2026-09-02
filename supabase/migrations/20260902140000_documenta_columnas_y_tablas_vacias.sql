-- Hallazgos de la auditoria 2026-09-02 que no se pueden "arreglar" porque
-- el dato no existe: se documentan en el esquema para que nadie construya
-- encima creyendo que estan poblados.

-- fecha_entrega viene NULL en el 100% de las 27.689 filas del Consolidado
-- Corbeta Centro. Todo el codigo hace coalesce(fecha_entrega, fecha_pedido)
-- -- correcto y a prueba de futuro, pero hoy ese coalesce siempre cae al
-- fecha_pedido. No interpretar "fecha de entrega real" en ningun analisis
-- mientras esto siga vacio.
comment on column ventas.fecha_entrega is
  'HOY SIEMPRE NULL (100% de las filas del Consolidado Corbeta Centro). El codigo usa coalesce(fecha_entrega, fecha_pedido), asi que en la practica toda fecha mostrada es la de pedido. Verificar antes de asumir que hay fecha de entrega real.';

-- La tabla visitas quedo vacia: la visita real se registra en
-- rutas_puntos.fecha_ejecucion, y de ahi salen "ultima visita" y
-- "visitas sin venta" del dashboard.
comment on table visitas is
  'VACIA (0 filas). La visita real vive en rutas_puntos.fecha_ejecucion, que es de donde el dashboard saca ultima_visita y visitas_sin_venta. No consultar esta tabla esperando datos.';

-- metas_mensuales tambien esta vacia: por eso el panel calcula una "meta de
-- referencia" a partir del promedio historico de las mismas paradas en vez
-- de leer una meta real.
comment on table metas_mensuales is
  'VACIA (0 filas). No hay metas comerciales cargadas -- el panel de ruta calcula una "meta de referencia" con el promedio de los 5 meses anteriores de las mismas paradas. Si algun dia se cargan metas reales, esa referencia deberia reemplazarse.';

comment on table tramos_distancia is
  'VACIA (0 filas). Cache pensada para distancia/duracion entre paradas; no hay proveedor de ruteo conectado todavia, por eso el panel de paradas no muestra distancias.';
