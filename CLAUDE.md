# Notas para trabajar en este repo

Antes de tocar datos o hacer un deploy, leer `docs/estado-y-continuidad.md`. Ahí está
el estado de la base, los pendientes y las reglas acordadas con el usuario.

Reglas que no se cambian sin preguntar:

- La venta ya cargada en `ventas` no se recarga ni se corrige. Solo se cargan periodos
  nuevos.
- Ruteros: noviembre y diciembre de 2026 ya se cargaron (2026-12-02). Cada mes nuevo entra
  de forma incremental, sin repetir tiendas el mismo día en una ruta.
- Pedidos gestionados: solo cuentan como venta en ruta-meses sin sell-out (fuente
  `PEDIDO`, decisión del 2026-11-11). Nunca se suman donde ya hay sell-out.
- No usar `supabase db push`. Las migraciones y cargas se aplican con
  `supabase db query --linked -f archivo.sql`.
- Cargas nuevas, siempre de forma incremental, siguiendo
  `supabase/etl/cargas_incrementales/README.md`. No correr el pipeline completo del
  seed.
- Ley 1581: no comitear Excel fuente, CSV del seed, respaldos ni `INSERT` con NIT,
  nombre o dirección de clientes.
- El auto-deploy de Vercel está en pausa y no hay que intentar arreglarlo. El deploy es
  manual con `python3 scripts/vercel_deploy.py`, con la cuenta `juanbows` (verificar
  con `npx vercel whoami`).
- Commit y push solo cuando el usuario lo pida.
