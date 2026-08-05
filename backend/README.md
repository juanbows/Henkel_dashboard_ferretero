# Backend — dashboard de rutas comerciales

API mínima en FastAPI. Es el único lugar del proyecto que usa la key `service_role` de
Supabase — el navegador nunca la ve; el frontend solo le habla a esta API.

## Por qué existe

RLS sigue cerrado a `anon`/`authenticated` a propósito (ver documento de arquitectura:
plan de JWT + roles pendiente). Mientras tanto, esta API expone de forma controlada
solo lo que el dashboard necesita leer, en vez de abrir las tablas directamente.

## Desarrollo

```
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# completar SUPABASE_SERVICE_ROLE_KEY en .env (nunca se comitea, ver .gitignore)
uvicorn main:app --reload --port 8000
```

La key se consigue con `supabase projects api-keys --project-ref mbfzqhgvsmlgdavhsjvt --reveal`
(sesión de CLI ya autenticada) — no pedirla ni pegarla en el chat.

## Endpoints

| Ruta | Qué devuelve |
|---|---|
| `GET /api/health` | chequeo simple |
| `GET /api/rutas` | las 6 rutas reales con su conteo de puntos de venta |
| `GET /api/resumen` | total de puntos de venta y cuántos siguen sin coordenada |
| `GET /api/puntos-venta?ruta=ESF-D-007` | puntos con coordenada, como GeoJSON (ruta opcional) |
| `GET /api/rutas/{codigo_ruta}/recorrido?fecha=YYYY-MM-DD` | secuencia ordenada de un día real de esa ruta (si no se pasa fecha, usa el día con más puntos) |

Todos leen de las vistas en `supabase/migrations/20260805093726_agrega_vistas_api.sql`
(`v_puntos_venta`, `v_rutas_resumen`, `v_ruta_puntos`, `v_mejor_dia_por_ruta`), no de las
tablas directamente — evita repetir el join/casteo de coordenadas PostGIS en Python.

## Qué NO cubre todavía

El detalle día a día / paradas / comparador trimestral del panel de rutas sigue siendo la
data de ejemplo de `app/src/data/datosEjemplo.ts` — es una tarea aparte (cruce ventas-visitas,
con una decisión de negocio pendiente sobre el ~37% de NIT sin cruce, ver
`docs/hallazgos-visitas-sgi.md`).

## Antes de desplegar esto en algún lado

Ahora mismo CORS solo permite `http://localhost:5173` y no hay ninguna capa de
autenticación — cualquiera con red hacia esta API tiene acceso de lectura completo vía
`service_role`. Si esto se despliega, hay que agregar auth (JWT + roles, como ya está
planteado en el documento de arquitectura) antes de exponerlo fuera de un entorno local.
