# Henkel — Dashboard de rutas comerciales (canal ferretero)

Dashboard de cobertura, ventas y rutero día a día para la fuerza comercial de Henkel en
el canal ferretero, en las regionales Centro, Antioquia, Costa, Pacífico y Oriente (brands
Loctite/Pattex/Sista/Tangit). Ejecutado por Eficacia.

**Para retomar el trabajo** (estado de la base, pendientes y reglas acordadas), leer
`docs/estado-y-continuidad.md`.

**Para mostrar la página en una presentación**, el caso de ejemplo (ruta, día, cifras y
cómo se eligió) está en `docs/caso-ejemplo-presentacion.md`.

**En vivo**: https://app-inky-three-44.vercel.app/

## Estructura del repo

- `app/` — frontend (React + TypeScript + Vite) y backend (`app/api/`, FastAPI
  desplegado como función serverless de Python en el mismo proyecto de Vercel). Ver
  `app/README.md` y `app/api/README.md` para desarrollo local.
- `supabase/` — esquema, migraciones y ETL. La base real vive en Supabase (proyecto
  `mbfzqhgvsmlgdavhsjvt`, "Dashboard Ferretero"), no local.
- `docs/` — hallazgos de datos reales (formatos de Ruteros, calidad de NIT/coordenadas)
  y diseños previos a implementar.
- `Ruteros/`, `Ventas/`, `sgi/`, `coordenadas/` — fuente de datos reales (Excel con NIT,
  nombres, direcciones de clientes). **Nunca se comitean** (Ley 1581) — existen solo
  localmente en la máquina desde donde se corre el ETL.

## Empezar en una máquina nueva

1. `git clone` este repo.
2. Backend: `cd app/api`, seguir `app/api/README.md` (necesita la
   `SUPABASE_SERVICE_ROLE_KEY` — se consigue con `supabase projects api-keys
   --project-ref mbfzqhgvsmlgdavhsjvt --reveal`, sesión de `supabase` CLI autenticada).
3. Frontend: `cd app`, seguir `app/README.md`.
4. Deploy: ver la sección siguiente **antes** de asumir que un `git push` va a quedar
   reflejado solo en producción.

## Despliegue (Vercel) — leer antes de pushear y esperar que se vea solo

Proyecto `juanbows-projects/app` (`prj_HsjDzqQgVAa9gMhx9c0Sh2tAxDOS`), dominio
`app-inky-three-44.vercel.app`. El proyecto se recreó en algún momento (el `PROJECT_ID`
y el dominio de esta sección quedaron desactualizados hasta 2026-09-16 — si un deploy
por API falla con `invalid_project_name` o el dominio en vivo no coincide con lo que
dice acá, correr `npx vercel project ls` para confirmar el ID/dominio actuales antes de
asumir que `scripts/vercel_deploy.py` sigue apuntando bien). La cuenta de Vercel es
**`juanbows`** — ojo, en este entorno también puede haber sesión abierta con otra cuenta
de Vercel (`jujozadi06-6141`) que tiene proyectos de un cliente totalmente distinto
(`primexi`, `app_primexi`), sin ninguna relación con este repo. Verificar con
`npx vercel whoami` antes de asumir la cuenta correcta.

**El auto-deploy por push a `main` está roto.** La integración de GitHub está conectada,
pero cada deploy que dispara el webhook queda atascado en `readyState: "BLOCKED"` y
nunca construye — causa raíz todavía sin diagnosticar (se probó desactivar "Vercel
Authentication" y no lo resolvió). **Después de cada `git push` a `main`, correr:**

```bash
python3 scripts/vercel_deploy.py
```

Dispara un deploy de producción por API (no por CLI local — construye desde el commit
que ya está en GitHub) y espera a que termine. Necesita sesión de Vercel CLI ya
autenticada con la cuenta `juanbows` (`npx vercel login` si hace falta).

El proyecto necesita `Root Directory = app` (ahí vive el `package.json`) — si el deploy
falla en el build con `vite: command not found`, es que el Root Directory quedó en `.`
(pasó el 2026-09-16 tras la recreación del proyecto). Se corrige con:
```bash
python3 -c "
import json, os, urllib.request
token = json.load(open(os.path.expanduser('~/.local/share/com.vercel.cli/auth.json')))['token']
req = urllib.request.Request('https://api.vercel.com/v2/teams', headers={'Authorization': f'Bearer {token}'})
team_id = next(t for t in json.load(urllib.request.urlopen(req))['teams'] if t['slug']=='juanbows-projects')['id']
url = f'https://api.vercel.com/v9/projects/prj_HsjDzqQgVAa9gMhx9c0Sh2tAxDOS?teamId={team_id}'
req = urllib.request.Request(url, data=json.dumps({'rootDirectory':'app'}).encode(), method='PATCH', headers={'Authorization': f'Bearer {token}', 'Content-Type':'application/json'})
print(json.load(urllib.request.urlopen(req))['rootDirectory'])
"
```

## Cargar datos nuevos (Ruteros/Ventas)

**No correr el pipeline completo** (`supabase/etl/preparar_seed_centro.py` +
`cargar_seed_centro.sql`) para un archivo nuevo suelto — trunca y reconstruye TODA la
base desde TODOS los archivos que haya en `Ruteros/CENTRO/` en ese momento, y si no
tenés los ~22 archivos que ya están cargados en producción, se pierden. Ver
`supabase/etl/cargas_incrementales/README.md` para el procedimiento correcto (INSERT
aditivo, acotado a la ruta/mes nueva, verificado antes/después).
