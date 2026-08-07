# Henkel — Dashboard de rutas comerciales (canal ferretero)

Dashboard de cobertura, ventas y rutero día a día para la fuerza comercial de Henkel en
el canal ferretero de Bogotá (rutas ESF-D-007 a 012, brands Loctite/Pattex/Sista/Tangit).
Ejecutado por Eficacia.

**En vivo**: https://app-two-pearl-59.vercel.app/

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

Proyecto `juanbows-projects/app`, dominio `app-two-pearl-59.vercel.app`. La cuenta de
Vercel es **`juanbows`** — ojo, en este entorno también puede haber sesión abierta con
otra cuenta de Vercel (`jujozadi06-6141`) que tiene proyectos de un cliente totalmente
distinto (`primexi`, `app_primexi`), sin ninguna relación con este repo. Verificar con
`npx vercel whoami` antes de asumir la cuenta correcta.

**El auto-deploy por push a `main` está roto.** La integración de GitHub está conectada
(Root Directory configurado en `app/`, que es donde vive el `package.json`), pero cada
deploy que dispara el webhook queda atascado en `readyState: "BLOCKED"` y nunca
construye — causa raíz todavía sin diagnosticar (se probó desactivar "Vercel
Authentication" y no lo resolvió). **Después de cada `git push` a `main`, correr:**

```bash
python3 scripts/vercel_deploy.py
```

Dispara un deploy de producción por API (no por CLI local — construye desde el commit
que ya está en GitHub) y espera a que termine. Necesita sesión de Vercel CLI ya
autenticada con la cuenta `juanbows` (`npx vercel login` si hace falta).

## Cargar datos nuevos (Ruteros/Ventas)

**No correr el pipeline completo** (`supabase/etl/preparar_seed_centro.py` +
`cargar_seed_centro.sql`) para un archivo nuevo suelto — trunca y reconstruye TODA la
base desde TODOS los archivos que haya en `Ruteros/CENTRO/` en ese momento, y si no
tenés los ~22 archivos que ya están cargados en producción, se pierden. Ver
`supabase/etl/cargas_incrementales/README.md` para el procedimiento correcto (INSERT
aditivo, acotado a la ruta/mes nueva, verificado antes/después).
