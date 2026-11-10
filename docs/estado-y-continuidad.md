# Estado del proyecto y cómo seguir desde otra máquina

Última actualización: 2026-11-10. Lo que sigue describe la base de Supabase
(`mbfzqhgvsmlgdavhsjvt`, "Dashboard Ferretero") y el código en `main` a esa fecha.

## 1. Qué hay en la base hoy

5 regionales con rutas (Centro, Antioquia, Costa, Pacífico y Oriente), 14 rutas, 37.398
visitas de rutero, 6.686 tiendas (4.941 con coordenada) y 54.326 filas de venta.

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
| ESF-D-001 | Pacífico | feb–may, jul–sep | — | — |
| ESF-D-002 | Pacífico | feb–may, jul–sep | — | — |
| ESF-D-015 | Oriente | ene–ago | ene-25 a jul-26 | Corbeta Santander |

El detalle de cada carga, con cifras, fuentes y exclusiones, está en la cabecera de
cada archivo de `supabase/etl/cargas_incrementales/`. Las de este ciclo son:

- `20261027_ruteros_sep_oct_2026_todas_regionales.sql`
- `20261027_ventas_consolidados_todas_regionales.sql`
- `20261028_ruteros_ene_ago_2026_historia.sql`
- `20261029_elimina_rutas_papeleras.sql` (ejecutado el 2026-11-04)
- `20261110_restaura_rutas_001_002.sql` (ejecutado el 2026-11-10)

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
- **Canal:** ESF-D-012 y 099 son del canal papelero y están fuera de la base. ESF-D-001
  y 002 (Pacífico, Cali) sí son ferreteras: se borraron por error el 2026-11-04 y se
  restauraron el 2026-11-10.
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

1. **Tiendas duplicadas entre rutero y venta fuera de Centro.** La misma tienda suele
   existir dos veces: una del rutero, con ID SGI, y otra `SOLO_VENTAS`, creada desde el
   archivo del distribuidor, que no trae ID SGI. Por ejemplo, en ESF-D-014 en agosto
   hay 173 tiendas en el rutero y 87 que compraron, y solo 7 coinciden. Por eso el
   "Detalle por tienda" muestra "sin atribuir" y alertas de "visitas sin venta" que
   probablemente son falsas.

   Propuesta: cruzar por nombre normalizado y municipio, y que el usuario apruebe los
   pares antes de unirlos. Mientras tanto, se podría ocultar Rango y esa alerta fuera
   de Centro: Rango solo existe para Centro.
2. **Deploy.** El sitio en vivo corre `c46b38b`, publicado el 2026-10-29. Cualquier
   cambio de código posterior se ve solo después de correr
   `python3 scripts/vercel_deploy.py`. Eso queda a decisión del usuario. Entre esos
   cambios está la corrección del 2026-11-04 en `app/api/index.py`: la conexión a
   Supabase pasa a HTTP/1.1, porque con HTTP/2 las peticiones simultáneas fallaban con
   500 ("No se pudo conectar con el backend" en la página). La restauración de
   ESF-D-001 y 002 no necesita deploy: el sitio lee la misma base y `c46b38b` es
   anterior al borrado, así que todavía trae Pacífico en los selectores.
3. **Coordenadas por revisar.** El 2026-11-04 se geocodificaron con Google 68 tiendas
   de rutero sin coordenada (`20261104_geocodificacion_pendientes_regionales.sql`) y se
   validaron contra el rutero (`supabase/etl/rectificar_por_rutero.py`). Criterio: un
   rutero se recorre en el día, así que cada tienda debe quedar a 2,5 km o menos de sus
   vecinas de visita en al menos la mitad de sus días. Con eso se agregaron 9 más
   (`..._rellenos.sql`) y quedan:
   - **11 coordenadas corregidas** (`20261104_rectificacion_por_rutero_correcciones.sql`,
     ejecutado). Eran tiendas lejos de su rutero. Antes de corregir cada una se revisó
     con geocodificación inversa de Google qué dirección corresponde al punto viejo
     (en 7 era otra dirección) y, día por día, la distancia a sus vecinas de visita.
     No se aplicaron 3087 y 3171 porque sus días se contradicen; quedan para campo.
   - **205 tiendas de rutero sin coordenada** que Google no resuelve: sin dirección
     útil, número o cruce que Google no encuentra, o municipio dudoso.
   - **115 tiendas con coordenada separada de su rutero** que no se pudieron corregir:
     67 a 5–10 km de sus vecinas de visita, 46 a 10–30 km y 2 a más de 30 km. La peor es
     la 3445 (ESF-D-017): su dirección es de Lorica, pero se visita en días de
     Barranquilla, a 222 km.
     En la mayoría, Google confirma que la dirección registrada queda ahí, así que el
     problema es la dirección del maestro o el orden del rutero, no la geocodificación.
   - **Pacífico** no entró en ese trabajo porque sus rutas estaban borradas. Se validó
     aparte el 2026-11-10, con el mismo criterio: 596 de 600 tiendas encajan en su
     rutero, ninguna está separada y la mediana a la vecina de visita es de 50 m. Las 2
     sin coordenada (6767 "CORBESHOW" y 6768 "TOMA DE PDV") son actividades anotadas
     en el rutero como tiendas, sin dirección ni ID SGI. Siguen en la base; queda por
     decidir si se quitan.

   La lista para revisar a mano está en `PDV_Revisar_Coordenadas_20261104.xlsx`, en la
   raíz. Tiene nombres y direcciones, está ignorada por git y solo existe en la máquina
   donde se generó. Trae enlaces a Google Maps y columnas para la coordenada corregida. Google Places no está
   habilitado en la llave (REQUEST_DENIED); con él se podría confirmar cada tienda por
   su nombre de negocio.
4. **Otros:**
   - Faltan ruteros de octubre en Costa, Pacífico y Oriente, y de septiembre en Oriente.
   - **Pacífico no tiene venta.** Ningún consolidado de `Ventas/` es de un distribuidor
     de Cali. En Ventas por ruta, sus dos rutas salen sin datos de venta.
   - La tienda 3682 (Cali, ESF-D-002) tiene 8 filas de venta de 2025 atribuidas a
     ESF-D-015, de Corbeta Santander. Puede ser un cruce por NIT equivocado o una
     tienda con sedes en dos ciudades. La venta está congelada y no se tocó.
   - JS Tools cae 72,7 % en agosto, tal como viene en el archivo.
   - El listado de todas las tiendas tarda unos 6 s.

Hecho el 2026-11-04: se eliminaron de la base las rutas papeleras ESF-D-012 y 099,
con sus visitas y sus tiendas exclusivas sin venta. Ver la cabecera de
`20261029_elimina_rutas_papeleras.sql`. Ese día también se borraron 001 y 002, que
resultaron ser ferreteras. El 2026-11-10 se restauraron desde el respaldo, con los
mismos IDs y valores (`20261110_restaura_rutas_001_002.sql`, generado con
`supabase/etl/restaurar_rutas_eliminadas.py`). El respaldo
(`.claude/respaldos/rutas_papeleras_20261104.json`) solo existe en la máquina original
y todavía tiene las filas de 012 y 099, por si hicieran falta.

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
