# Notas para trabajar en este repo

Antes de tocar datos, leer `docs/estado-y-continuidad.md`. Ahí está el estado de la
base, los pendientes y las reglas acordadas.

Desde 2026-12-10 la aplicación corre en local: la API lee el Excel de `datos/` con
DuckDB (`app/api/base_local.py`). Ya no se usan Supabase ni Vercel; `supabase/` queda
como histórico.

Reglas que no se cambian sin preguntar:

- La venta ya cargada no se recarga ni se corrige. Solo se agregan periodos nuevos.
- Ruteros: cada mes nuevo entra de forma incremental, sin repetir tiendas el mismo día
  en una ruta.
- Pedidos gestionados: solo cuentan como venta en ruta-meses sin sell-out (fuente
  `PEDIDO`, decisión del 2026-11-11). Nunca se suman donde ya hay sell-out.
- Ley 1581: los datos de clientes (NIT, nombre, dirección) son de uso interno del
  equipo. No copiar Excel fuente, CSV ni respaldos a otros repositorios o servicios.
- Commit y push solo cuando el usuario lo pida.
