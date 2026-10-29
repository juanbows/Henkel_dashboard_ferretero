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
| `GET /api/rutas` | rutas reales (sin las ocultas) con conteo de puntos de venta en rutero, regional y distribuidores con venta |
| `GET /api/resumen?regional=COSTA` | puntos de venta EN RUTERO y cuántos siguen sin coordenada (regional opcional) |
| `GET /api/puntos-venta?ruta=ESF-D-007` | puntos con coordenada, como GeoJSON (ruta opcional; sin ruta acepta `regional`; pagina internamente para saltar el límite de 1000 filas de PostgREST) |
| `GET /api/rutas/{codigo_ruta}/recorrido?fecha=YYYY-MM-DD` | secuencia ordenada de un día real de esa ruta (sin `fecha` ni `mes`, usa el día con más puntos de toda la historia) |
| `GET /api/rutas/{codigo_ruta}/recorrido?mes=YYYY-MM` | igual, pero "el mejor día" se busca solo dentro de ese mes (404 honesto si la ruta no tiene datos ese mes) |
| `GET /api/ventas/por-ruta?mes=YYYY-MM` | venta real agregada por ruta ese mes |
| `GET /api/ventas/resumen?mes=YYYY-MM` | total del mes, tendencia vs. mes anterior, serie diaria (todas las rutas sumadas) |
| `GET /api/ventas/panorama?mes=YYYY-MM&regional=COSTA` | resumen de Ventas: total, variación (solo rutas con datos en ambos meses), tiendas con venta, ticket, serie de 12 meses y desglose por ruta con `conDatos` (un mes posterior al último archivo del distribuidor es "sin datos", no venta cero) |
| `GET /api/rutas/{codigo_ruta}/rutero` | día a día de la ruta, toda la historia cargada: `puntosProgramados` (real, `rutas_puntos`) + `ventaTotal`/`clientesConVenta` (real, tabla `ventas` por ruta+fecha_pedido) |
| `GET /api/rutas/{codigo_ruta}/paradas?fecha=YYYY-MM-DD` | paradas de un día: orden, cliente, y fecha de su visita anterior en esa misma ruta (real, `rutas_puntos`). 404 si esa ruta no tuvo rutero programado ese día exacto — no es una falla de conexión, ver `app/src/api.ts` (`SinDatosError`) |

Todos leen de vistas SQL (`supabase/migrations/*_agrega_vistas_*.sql`), no de las tablas
directamente — evita repetir joins/casteos en Python.

**Sobre `rutero`/`paradas`**: hasta el 2026-08-06 estos devolvían venta real por punto
(`rutas_puntos.sell_out_referencia`, la columna "SELL OUT" del propio Excel del rutero).
Se descartó por completo: se confirmó en vivo, en 4 rutas distintas, que esa columna
NUNCA es la venta real de una visita puntual en ningún mes — es una cifra fija por
cliente que se repite durante semanas/meses (un promedio de referencia que se actualiza
cada tanto). La venta real vive en la tabla `ventas` (`ruta_id` 100% poblado, auditada
fila por fila contra el Excel fuente real) — por eso `rutero` la cruza por fecha, y
`paradas` ya no expone venta por punto individual (ninguna fuente da eso de forma
confiable: ni `sell_out_referencia`, ni `ventas.cliente_id`, que solo resuelve ~79% por
NIT).

## Qué NO cubre todavía

`AlertsView` sigue siendo la única parte del frontend con datos de ejemplo. No hay
concepto de "alerta" real en el esquema — la tabla `alertas` existe pero nada la llena
todavía.

## Seguridad

No hay ninguna capa de autenticación — cualquiera con la URL pública tiene acceso de
lectura completo vía `service_role` a estos endpoints. Antes de que este dashboard
maneje algo más sensible que lecturas agregadas, hay que agregar auth (JWT + roles,
como ya está planteado en el documento de arquitectura).
