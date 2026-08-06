# API — dashboard de rutas comerciales

API mínima en FastAPI. Es el único lugar del proyecto que usa la key `service_role` de
Supabase — el navegador nunca la ve; el frontend solo le habla a esta API.

## Por qué existe

RLS sigue cerrado a `anon`/`authenticated` a propósito (ver documento de arquitectura:
plan de JWT + roles pendiente). Mientras tanto, esta API expone de forma controlada
solo lo que el dashboard necesita leer, en vez de abrir las tablas directamente.

## Dónde vive y cómo se despliega

Vive en `app/api/index.py` (no en una carpeta `backend/` aparte) porque así lo espera
Vercel: cualquier archivo `.py` bajo `api/` con una variable `app` (ASGI) se despliega
como función serverless de Python, en el **mismo proyecto y dominio** que el frontend
(`app/vercel.json` reescribe `/api/*` hacia esta función). Eso significa que en
producción el frontend le habla al backend por el mismo origen — no hace falta CORS ni
una URL externa. `app/src/api.ts` refleja esto: `API_BASE` es `""` salvo que
`VITE_API_BASE` diga lo contrario (ver `app/.env.local`, no comiteado).

## Desarrollo local

```
cd app/api
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# completar SUPABASE_SERVICE_ROLE_KEY en .env (nunca se comitea, ver .gitignore)
uvicorn index:app --reload --port 8000
```

La key se consigue con `supabase projects api-keys --project-ref mbfzqhgvsmlgdavhsjvt --reveal`
(sesión de CLI ya autenticada) — no pedirla ni pegarla en el chat.

En producción esas mismas variables (`SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`) se
configuran como Environment Variables del proyecto en el dashboard de Vercel, no en un
archivo — Vercel las inyecta a la función serverless en build/runtime.

## Endpoints

| Ruta | Qué devuelve |
|---|---|
| `GET /api/health` | chequeo simple |
| `GET /api/rutas` | las 6 rutas reales con su conteo de puntos de venta |
| `GET /api/resumen` | total de puntos de venta y cuántos siguen sin coordenada |
| `GET /api/puntos-venta?ruta=ESF-D-007` | puntos con coordenada, como GeoJSON (ruta opcional; pagina internamente para saltar el límite de 1000 filas de PostgREST) |
| `GET /api/rutas/{codigo_ruta}/recorrido?fecha=YYYY-MM-DD` | secuencia ordenada de un día real de esa ruta (si no se pasa fecha, usa el día con más puntos) |
| `GET /api/ventas/por-ruta?mes=YYYY-MM` | venta real agregada por ruta ese mes |
| `GET /api/ventas/resumen?mes=YYYY-MM` | total del mes, tendencia vs. mes anterior, serie diaria |
| `GET /api/rutas/{codigo_ruta}/rutero` | día a día real de la ruta (toda la historia cargada) |
| `GET /api/rutas/{codigo_ruta}/paradas?fecha=YYYY-MM-DD` | paradas de un día con última visita/venta real por punto |

Todos leen de vistas SQL (`supabase/migrations/*_agrega_vistas_*.sql`), no de las tablas
directamente — evita repetir joins/casteos en Python. `rutero`/`paradas` marcan
`ventaEsPromedio` cuando el valor viene del formato "ampliado" del rutero (feb-may 2026,
un promedio de referencia, no la venta puntual de esa visita) — ver comentarios en
`index.py` (`_venta_es_promedio`).

## Qué NO cubre todavía

`AlertsView` sigue siendo la única parte del frontend con datos de ejemplo. No hay
concepto de "alerta" real en el esquema — la tabla `alertas` existe pero nada la llena
todavía.

## Seguridad

No hay ninguna capa de autenticación — cualquiera con la URL pública tiene acceso de
lectura completo vía `service_role` a estos endpoints. Antes de que este dashboard
maneje algo más sensible que lecturas agregadas, hay que agregar auth (JWT + roles,
como ya está planteado en el documento de arquitectura).
