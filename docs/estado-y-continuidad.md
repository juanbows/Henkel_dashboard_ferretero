# Estado del proyecto y cómo seguir desde otra máquina

Última actualización: 2026-10-29. Lo que sigue describe la base de Supabase
(`mbfzqhgvsmlgdavhsjvt`, "Dashboard Ferretero") y el código en `main` a esa fecha.

## 1. Qué hay en la base hoy

5 regionales, 16 rutas, 41.893 visitas de rutero, 6.818 tiendas (4.607 con
coordenada) y 54.326 filas de venta.

| Ruta | Regional | Rutero 2026 | Ventas cargadas | Distribuidor |
|---|---|---|---|---|
| ESF-D-005 | Antioquia | ene–mar, may–oct | ene-25 a ago-26 | Tiendas S.A. |
| ESF-D-006 | Antioquia | ene–mar, may–oct | ene-25 a sep-26 | Corbeta |
| ANT-ORIENTE | Antioquia | oct | — | — |
| ESF-D-007 | Centro | ene–oct | ene-25 a sep-26, faltan ene y feb-26 | Corbeta |
| ESF-D-008 a 011 | Centro | ene–oct | ene-25 a sep-26 | Corbeta |
| ESF-D-014 | Costa | ene–sep | ene-25 a ago-26 | JS Tools |
| ESF-D-016 | Costa | ene–sep | ene-25 a jul-26 | Unifel |
| ESF-D-017 | Costa | ene–sep | ene-25 a ago-26 | Logística Ferretera |
| ESF-D-015 | Oriente | ene–ago | ene-25 a jul-26 | Corbeta Santander |
| ESF-D-012, 099 (Centro), 001, 002 (Pacífico) | — | — | — | **papeleras, a eliminar (ver §3)** |

El detalle de cada carga, con cifras, fuentes y exclusiones, está en la cabecera de
cada archivo de `supabase/etl/cargas_incrementales/`. Las de este ciclo son:

- `20261027_ruteros_sep_oct_2026_todas_regionales.sql`
- `20261027_ventas_consolidados_todas_regionales.sql`
- `20261028_ruteros_ene_ago_2026_historia.sql`
- `20261029_elimina_rutas_papeleras.sql` (pendiente de ejecutar)

Migración aplicada: `supabase/migrations/20261027120000_agrega_regional_y_distribuidor_a_rutas.sql`.

Los scripts Python que generaron esos SQL a partir de los Excel no se guardaron. Las
reglas que aplicaban están escritas en las cabeceras de los SQL.

## 2. Reglas acordadas con el usuario (no cambiar sin preguntar)

- **Venta ya cargada congelada.** Lo que está en `ventas` hasta la fecha no se recarga
  ni se reconcilia contra otras versiones del mismo consolidado. Solo se cargan
  periodos nuevos. Si faltan filas por un error de carga, se pregunta antes. Como
  precedente, el 2026-10-27 se aprobó agregar 430 filas de mayo de 2026 que se habían
  saltado.
- **Ruteros:**
  - Si hay dos versiones del mismo mes, manda el archivo por ruta o región. El
    consolidado nacional solo llena huecos.
  - En la historia solo cuentan las filas cuyo mes coincide con la carpeta del archivo.
- **Códigos ESF reales:** ESF-D-014 Aura López, 016 Erika Chávez, 017 Efraín Ruiz,
  015 Edgar Chacón. ANT-ORIENTE es un código provisional.
- **Ventas de distribuidores sin columna ESF.** El archivo completo va a la ruta de su
  mercaimpulsador, y las tiendas que no se encuentran se crean como clientes
  `SOLO_VENTAS`:

  | Distribuidor | Ruta |
  |---|---|
  | JS Tools | 014 |
  | Unifel | 016 |
  | Logística | 017 |
  | Tiendas S.A. | 005 |
  | Corbeta Santander | 015 |

- **Pedidos gestionados:** no se cargan como venta. Solo sirven de fuente de códigos ESF
  y como puente entre NIT e ID SGI.
- **Fuera de la carga:**
  - Los especialistas de aplicaciones.
  - El supervisor de Costa.
  - Santiago y Gabriel.
  - La hoja "VACANTE" de Pacífico de marzo.
- **Coordenadas de los exports SGI:** solo llenan coordenadas vacías y nunca pisan las
  existentes.
- **Noviembre 2026:** los ruteros están en `Ruteros/complemento/11. NOVIEMBRE/`, pero
  no se cargan hasta que el usuario lo pida.
- **Auto-deploy de Vercel:** está en pausa y no hay que intentar arreglarlo. El deploy
  es manual con `python3 scripts/vercel_deploy.py`, con la cuenta `juanbows`. Antes,
  verificar con `npx vercel whoami`. Ver README.
- **Supabase:**
  - No usar `supabase db push`: hay migraciones locales sin registro remoto.
  - Las migraciones y cargas se aplican con SQL directo (`db query --linked -f archivo.sql`).
- **Commit y push** solo cuando el usuario lo pida.
- **Ley 1581:** nunca se comitea esto:
  - Los Excel fuente.
  - Los CSV del seed.
  - Los respaldos.
  - Los `INSERT` de clientes o vendedores con NIT, nombre o dirección. Se ejecutan solo
    en local.

## 3. Pendientes

1. **Eliminar las rutas papeleras** ESF-D-012, 099, 001 y 002. El usuario lo pidió el
   2026-10-29. El SQL ya está escrito y no se ha ejecutado. Borra:
   - 4 rutas.
   - 9.731 visitas.
   - 3 asignaciones.
   - 731 tiendas que solo están en esas rutas y no tienen venta.

   Pasos para hacerlo:
   - Sacar antes un respaldo local que no se comitea. Ver la consulta abajo.
   - Ejecutar el archivo y verificar que queden 12 rutas.
   - Vaciar `RUTAS_OCULTAS` en `app/api/index.py`, que hoy solo esconde la 012.
   - Quitar las menciones a Pacífico de `app/src/data/regionales.ts` y de
     `app/src/data/datosEjemplo.ts`.
2. **Tiendas duplicadas entre rutero y venta fuera de Centro.** La misma tienda suele
   existir dos veces: una del rutero, con ID SGI, y otra `SOLO_VENTAS`, creada desde el
   archivo del distribuidor, que no trae ID SGI. Por ejemplo, en ESF-D-014 en agosto
   hay 173 tiendas en el rutero y 87 que compraron, y solo 7 coinciden. Por eso el
   "Detalle por tienda" muestra "sin atribuir" y alertas de "visitas sin venta" que
   probablemente son falsas.

   Propuesta: cruzar por nombre normalizado y municipio, y que el usuario apruebe los
   pares antes de unirlos. Mientras tanto, se podría ocultar Rango y esa alerta fuera
   de Centro: Rango solo existe para Centro.
3. **Deploy:** el sitio en vivo tiene los datos nuevos pero la UI vieja hasta que se
   corra `python3 scripts/vercel_deploy.py`. Eso queda a decisión del usuario.
4. **Geocodificar** las tiendas sin coordenada. Donde más faltan es en ESF-D-006 (256)
   y ESF-D-007 (121).
5. **Otros:**
   - Falta venta de Pacífico.
   - Faltan ruteros de octubre en Costa y Oriente, y de septiembre en Oriente.
   - JS Tools cae 72,7 % en agosto, tal como viene en el archivo.
   - El listado de todas las tiendas tarda unos 6 s.

Consulta para respaldar antes de ejecutar el borrado. Guardar la salida fuera del repo.

```sql
with obj as (select ruta_id from rutas where codigo_ruta in ('ESF-D-012','ESF-D-001','ESF-D-002','ESF-D-099')),
cli as (select distinct cliente_id from rutas_puntos where ruta_id in (select ruta_id from obj)),
excl as (select cliente_id from cli
  where cliente_id not in (select cliente_id from rutas_puntos where ruta_id not in (select ruta_id from obj))
    and cliente_id not in (select cliente_id from ventas where cliente_id is not null))
select
 (select json_agg(r) from rutas r where ruta_id in (select ruta_id from obj)) rutas,
 (select json_agg(a) from asignaciones_ruta a where ruta_id in (select ruta_id from obj)) asignaciones,
 (select json_agg(p) from rutas_puntos p where ruta_id in (select ruta_id from obj)) rutas_puntos,
 (select json_agg(c) from clientes c where cliente_id in (select cliente_id from excl)) clientes;
```

## 4. Preparar otra máquina

1. Clonar el repo y seguir "Empezar en una máquina nueva" del `README.md`.
2. **Datos fuente.** Copiar a mano las carpetas `Ruteros/`, `Ventas/`, `sgi/` y
   `coordenadas/`. Están ignoradas por git (Ley 1581), así que no vienen con el clone.
   Solo hacen falta para cargar datos nuevos.
3. **Supabase CLI con la cuenta Henkel.** En la máquina original, el login global del
   CLI está en otra cuenta. Para este repo se usa un envoltorio local
   (`.claude/supabase.sh`, ignorado por git) que lee el token de la cuenta Henkel desde
   `~/.supabase/access-token.cuenta-anterior` y ejecuta `supabase` con
   `SUPABASE_ACCESS_TOKEN`. En una máquina nueva:
   - Hacer `supabase login` con la cuenta dueña del proyecto.
   - O recrear ese envoltorio con un token propio.

   Después, `supabase link --project-ref mbfzqhgvsmlgdavhsjvt`.
4. **Credenciales de la API.** `app/api/.env` (ver `.env.example`) necesita la
   `SUPABASE_SERVICE_ROLE_KEY`. Se obtiene con:

   ```bash
   supabase projects api-keys --project-ref mbfzqhgvsmlgdavhsjvt --reveal
   ```

   No se pega en chats ni se comitea.
5. **Correr en local:**

   ```bash
   # API
   cd app/api
   venv/bin/uvicorn index:app --host 127.0.0.1 --port 8001 --reload

   # Página
   cd app
   VITE_API_BASE=http://localhost:8001 npm run dev
   ```

   La página queda en http://localhost:5173.
