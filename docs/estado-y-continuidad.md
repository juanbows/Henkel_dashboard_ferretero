# Estado del proyecto y cómo seguir desde otra máquina

## 0. Cambio de 2026-12-10: la aplicación pasa a modo local

El proyecto se entregó a otro equipo y se desvinculó de los servicios en la nube:

- La base de Supabase (`mbfzqhgvsmlgdavhsjvt`) se unificó y exportó a Excel el
  2026-12-03. Ese Excel está en `datos/` y es ahora la única fuente de la aplicación.
- La API (`app/api/`) lee el Excel con DuckDB (`app/api/base_local.py`). Las vistas se
  reproducen con la misma lógica que en Supabase. Se validaron contra las hojas de
  resumen del Excel: rutas, tienda-mes, visitas, venta total y última visita coinciden
  sin diferencias. "Última compra" y "Tiendas con venta" difieren en pocas filas porque
  el Excel se calculó contando solo filas de venta positivas, mientras que las vistas
  (igual que en Supabase) toman el neto del día.
- Se retiró el despliegue en Vercel (`app/vercel.json`, `scripts/vercel_deploy.py`).
  La aplicación corre en `localhost` según el README de la raíz.
- `supabase/` queda como histórico. Las secciones siguientes describen el estado de la
  base al 2026-12-02 y las reglas con que se cargó; siguen siendo la referencia para
  entender los datos del Excel.

Última actualización de lo que sigue: 2026-12-02 (base de Supabase
`mbfzqhgvsmlgdavhsjvt`, "Dashboard Ferretero").

## 1. Qué hay en la base hoy

5 regionales con rutas (Centro, Antioquia, Costa, Pacífico y Oriente), 14 rutas, 43.974
visitas de rutero (hasta diciembre de 2026), 6.736 tiendas (5.055 con coordenada) y 57.555 filas de venta: 54.326 de
sell-out y 3.229 de pedidos gestionados que llenan los ruta-meses sin sell-out.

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

- **Pedidos gestionados (cambió el 2026-11-11):** cuentan como venta solo donde una ruta
  no tiene sell-out en el mes, sin exigir que el pedido esté entregado. Entran con
  `fuente = 'PEDIDO'` y las vistas de venta cuentan SELL_OUT + PEDIDO. Donde ya hay
  sell-out no se agregan: repetirían buena parte de la misma venta.
  - Carga: `20261111_pedidos_en_huecos_de_venta.sql`, generada con
    `supabase/etl/pedidos_en_huecos_de_venta.py`. Son 3.229 filas, $1.324 M, en 48
    ruta-meses:
    - Pacífico completo, de ene-2025 a sep-2026.
    - ESF-D-007 en ene y feb de 2026.
    - Agosto y septiembre de 2026 en 005, 014, 015, 016 y 017.
  - Migración: `20261111120000_cuenta_pedidos_en_huecos_como_venta.sql`.
  - El SQL vuelve a revisar en la base que la ruta-mes no tenga venta: correrlo de nuevo
    no duplica.
  - Si después llega el sell-out de un mes que hoy está lleno con pedidos, hay que
    borrar esas filas PEDIDO antes de cargarlo.
  - Unas 780 líneas de Pacífico no se enlazan a ninguna tienda del rutero: cuentan para
    la ruta, no para una tienda.
  - El consolidado también sirve de fuente de códigos ESF y de puente entre NIT e ID SGI.
- **Fuera de la carga:**
  - Los especialistas de aplicaciones.
  - El supervisor de Costa.
  - Santiago y Gabriel.
  - La hoja "VACANTE" de Pacífico de marzo.
- **Coordenadas de los exports SGI:** solo llenan coordenadas vacías y nunca pisan las
  existentes.
- **Noviembre y diciembre 2026 (cargados el 2026-12-02):** vinieron en la carpeta
  `actualizaciondiciembre/`, ignorada por git. Ver `20261202_ruteros_nov_dic_2026.sql` y
  `supabase/etl/cargar_ruteros_nov_dic_2026.py`.
  - Entraron noviembre en Centro (007 a 011), 006, Costa y Pacífico, y diciembre en 006,
    Costa y Pacífico. No llegaron 005, 015 ni ANT-ORIENTE, ni diciembre de Centro.
  - La hoja "KAREN ALVAREZ" se cargó como visitas MANUAL de la ESF-D-009, por decisión
    del usuario.
  - La hoja de Leidy Daniela Chaparro es papelera y quedó fuera.
  - "RUTERO NOVIEMBRE 006" de esa carpeta traía fechas de diciembre y se descartó; el
    noviembre de la 006 salió de `Ruteros/complemento/11. NOVIEMBRE/`.
  - Octubre de la 006: la parte SGI se reemplazó por la versión nueva (321 visitas). Las
    122 manuales se conservan.
  - Tiendas: 50 nuevas. Otras 240 se enlazaron por nombre a tiendas existentes, porque
    los exports SGI no traen NIT y SGI reasigna los ID.
  - Los consolidados de venta de esa carpeta (Corbeta Centro, Corbeta Medellín, JS Tools
    y pedidos gestionados) son idénticos a los ya cargados: no hubo venta nueva.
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

   **Rediseño visual (2026-11-10).** Está en la rama `rediseno-ui`, aprobado por el
   usuario. Para publicarlo hay que pasarlo a `main` y desplegar. Incluye:
   - Las vistas no se recargan al cambiar de pestaña.
   - Contraste AA, fuente Inter y colores de estado separados del rojo de marca.
   - El recorrido del día se anima, y la parada bajo el cursor se resalta en el mapa.
   - Esqueletos de carga y errores con botón "Reintentar".

   La etiqueta local `visual-original` marca el diseño anterior, por si hay que volver.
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
   - **Tiendas de rutero sin coordenada.** El 2026-11-04 quedaron 205. El 2026-11-10 una
     segunda pasada (`supabase/etl/geocodificar_por_cruce_y_rutero.py`,
     `20261110_geocodificacion_por_cruce_y_rutero.sql`, ejecutado) llenó 34 más con
     candidatos nuevos que también tienen que encajar en el rutero:

     | Tipo | Cantidad | Qué es |
     |---|---|---|
     | Cruce | 20 | La esquina de la vía con su cruce ("Carrera 10 & Calle 21") |
     | Dirección en la zona de sus vecinas | 8 | La misma dirección, con Google buscando primero donde están sus vecinas de visita |
     | Misma cuadra | 3 | Google acierta la vía y el cruce, y solo cambia la puerta |
     | Dirección exacta | 3 | Rescatadas por mejoras de lectura, como "CR 7 N 55 52" |

     Quedan 171, más las 2 "tiendas" de Pacífico que son eventos:
     - 47: Google no reconoce el cruce.
     - 34: sin dirección legible (manzana y lote, solo el barrio).
     - 31: de Costa, con coordenada en el rutero de noviembre, pero apilada sobre otras
       tiendas.
     - 30: número, vía, letra o Sur que no coinciden.
     - 25: Google devuelve otro municipio o el centro del pueblo.
     - El resto no encaja en su rutero o no tiene días evaluables.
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
5. **Seguridad web.** Hoy el link y la API exponen sin login las tiendas con NIT, las
   direcciones, las ventas y los recorridos. Se deja abierto a propósito mientras el
   usuario termina de cargar información. Las recomendaciones para cerrarlo están en
   `docs/temas-seguridad-web.md`. El NIT debe seguir visible.
6. **Decisiones pendientes de la auditoría del 2026-11-10.** Ver la sección 5. No se
   tocó nada; cada punto espera la respuesta del usuario.

Hecho el 2026-11-04: se eliminaron de la base las rutas papeleras ESF-D-012 y 099,
con sus visitas y sus tiendas exclusivas sin venta. Ver la cabecera de
`20261029_elimina_rutas_papeleras.sql`. Ese día también se borraron 001 y 002, que
resultaron ser ferreteras. El 2026-11-10 se restauraron desde el respaldo, con los
mismos IDs y valores (`20261110_restaura_rutas_001_002.sql`, generado con
`supabase/etl/restaurar_rutas_eliminadas.py`). El respaldo
(`.claude/respaldos/rutas_papeleras_20261104.json`) solo existe en la máquina original
y todavía tiene las filas de 012 y 099, por si hicieran falta.

## 5. Auditoría ruta por ruta y mes por mes (2026-11-10)

Se revisó el rutero, la venta y el maestro de tiendas de las 14 rutas, y se comparó
la venta de la base, mes a mes, contra los 7 consolidados de `Ventas/`. Fue solo
lectura: no se cambió nada.

### Preguntas para el usuario (pendientes)

1. **Julio 2026 de Centro incompleto.** Faltan 176 filas ($17,3 M) de las hojas
   "Corbeta Cundinamarca" (ESF-D-007: 112 filas, $11,5 M) y "Corbeta Boyacá"
   (ESF-D-009: 64 filas, $5,8 M) del Consolidado Corbeta Centro. La carga del
   2026-10-27 dio esas hojas por ya cargadas, pero julio no lo estaba. El faltante
   está repartido en todos los días del mes, no es un corte de fecha. ¿Se cargan, con
   el mismo criterio con que se aprobaron las 430 filas de mayo?
2. **Unifel, mayo 2025.** 31 filas ($6,0 M) traen Periodo 202505 y Fecha 2024-05, y
   se descartaron como si fueran de 2024. Parece un error de año en la fecha. ¿Se
   cargan en mayo de 2025?
3. **ESF-D-007, enero a junio 2026, casi en $0** (0,1–1,7 M y 1 o 2 clientes por mes),
   aunque tiene rutero completo. En el consolidado actual esa venta viene con RV HENKEL
   "0", es decir, sin ESF. En agosto, otro archivo ("sell out.xlsx") le daba $29,1 M en
   marzo, $38,5 M en abril y $30,7 M en mayo (cabeceras de
   `20260810_fecha_entrega_ventas.sql` y `20260807_ventas_007_mayo_sin_producto.sql`).
   Esas filas ya no están en la base, se perdieron en alguna recarga, y ese archivo no
   está en `Ventas/`. ¿El usuario tiene "sell out.xlsx"? Sin él no se recupera.
4. **36 coordenadas falsas** que ponen tiendas en un punto donde no están:
   - 25 tiendas SOLO_VENTAS de Bogotá (cliente_id 2287–2870), con direcciones
     distintas, todas en (4.28347, -74.17536), cerca de Sibaté. No sale de ningún SQL
     del repo.
   - 11 tiendas en (4.58093, -74.07780), donde Google devolvió el mismo punto para
     direcciones distintas (`geocodificacion_completa.sql`): 590, 935, 1319, 1338,
     1375, 1376, 1377, 2291, 2432, 2501 y 2581.

   ¿Se dejan en null para que pasen a "pendientes de geocodificar"?
5. **Tiendas duplicadas.**
   - 35 grupos con el mismo nombre y la misma dirección. En 16 de ellos las dos copias
     están en la misma ruta, así que la ruta cuenta la misma tienda dos veces.
   - 4 NIT repetidos con la misma dirección. Los otros 37 NIT repetidos son sedes con
     direcciones distintas, y eso es normal.

   ¿Se arma la lista para que el usuario apruebe cuáles se unen? Va junto con el
   pendiente 1 de la sección 3.
6. **Rarezas del rutero que vienen así de la fuente.** ¿Se corrigen, o se quitan las
   filas?
   - 8 domingos con visitas: 2026-01-18 y 01-25 (014, 016, 011), 03-29 (005, 011),
     04-05 (010, Domingo de Resurrección) y 04-26 (009).
   - La tienda 741 (Soacha) aparece en el rutero de ESF-D-015 (Santander) el 2026-07-23
     y el 08-13. Seguramente es un cruce de ID equivocado.
   - Las "tiendas" 6767 y 6768 de Pacífico, que son eventos (ver la sección 3, punto 3).

### Lo que está bien o ya estaba explicado

- **Rutero:** de lunes a sábado, con entre 7 y 25 visitas por día. Ninguna tienda se
  repite el mismo día en la misma ruta. Los meses "copiados" son el plan semanal
  repetido: febrero y marzo de 2026 empiezan los dos en domingo.
  - Junio de Centro (008 a 011) solo trae del 18 al 30.
  - Los días de 1 a 3 visitas a fin de octubre son el corte del archivo.
- **Venta contra archivos:** Corbeta Medellín, Corbeta Santander, JS Tools, Logística,
  Tiendas S.A. y Unifel cuadran mes a mes. Las diferencias pequeñas son filas idénticas
  del archivo que se descartaron a propósito. Logística trae marzo de 2026 repetido
  entero (131 filas dobles) y la base guarda una sola copia.
  - Las diferencias de 2025 en Centro son los 109 duplicados exactos que borró
    `20260902110000_borra_ventas_duplicadas_del_archivo_fuente.sql`.
  - Las de mayo de 2026 son de fecha, no de monto.
- **Negativos y ceros:**
  - Los 3.381 valores negativos son devoluciones (cantidad negativa). 3.022 de ellos
    anulan una venta del mismo valor.
  - Los 582 valores en cero tienen cantidad positiva, así que parecen bonificaciones.
- **Filas sin cliente:** las 270 son "consumidor final" de JS Tools, a propósito.
- **Rutero contra venta:** en Centro, entre el 40 % y el 90 % de la venta del mes es
  de tiendas del rutero. En Costa y Oriente baja al 2–20 %, por los duplicados SGI /
  SOLO_VENTAS del pendiente 1 de la sección 3.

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
