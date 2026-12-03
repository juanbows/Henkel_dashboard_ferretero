# Temas seguridad web

Revisión del 2026-11-11 sobre el sitio en vivo (https://app-inky-three-44.vercel.app/), su
API y la base de Supabase (`mbfzqhgvsmlgdavhsjvt`).

**Estado:** el acceso sigue abierto a propósito. El usuario es el único con acceso a
Supabase y va a seguir cargando información hasta una fecha. Estas recomendaciones se
aplican cuando la página esté lista.

**Decisión vigente:** el NIT tiene que seguir visible en la página, porque se usa para
extraer información. Cerrar el acceso no implica ocultarlo.

## 1. Qué puede sacar hoy cualquiera con el link

La página y la API (`/api/...`) responden sin usuario ni contraseña. Basta un navegador o
un `curl`. Cifras medidas el 2026-11-11:

| Qué | Cuánto | Por dónde |
|---|---|---|
| Tiendas con nombre, dirección y coordenada exacta | 6.686 tiendas (4.975 con coordenada) | Una sola llamada a `/api/clientes` (2,4 MB) |
| NIT | 5.213; unos 3.000 con forma de cédula (personas naturales) | La misma llamada |
| Compras por tienda: última compra, monto, productos, venta mes a mes | Todas las tiendas | `/api/clientes/{id}/detalle` (ids consecutivos, se recorren) |
| Venta por ruta, regional y distribuidor | Toda la historia desde 2025 | `/api/ventas/panorama` |
| Recorrido diario de cada vendedor: en qué tiendas está cada día y en qué orden | Todas las rutas | `/api/rutas/{ruta}/paradas` y `/recorrido` |

Riesgos:

- **Ley 1581 (habeas data).** Se publican sin control de acceso nombres, cédulas y
  direcciones de personas naturales. Es causal de sanción de la SIC.
- **Seguridad física del equipo en campo.** El rutero dice dónde va a estar cada
  mercaimpulsador cada día.
- **Descarga masiva.** No hay límite de llamadas y la sección "Ventas por ruta" baja las
  6.686 tiendas apenas se abre, para que el buscador funcione sin elegir ruta.

## 2. Una segunda puerta: Supabase directo

Las 24 tablas tienen RLS activo y sin políticas, así que con la llave pública `anon` no se
lee nada de ellas (probado: 0 filas en `clientes` y `ventas`).

Pero las **21 vistas** se ejecutan con los permisos de su dueño (no tienen
`security_invoker`), y el rol `anon` tiene permiso de leerlas. Probado con la llave
`anon`:

- `v_clientes_resumen`: 6.686 filas, con NIT, nombre, dirección y coordenadas.
- `v_puntos_venta`: 4.975 filas.
- `v_ventas_cliente_mes`: 22.537 filas de venta por cliente y mes.

Ninguna vista permite escribir. La llave `anon` no aparece en la página publicada, pero
Supabase la trata como pública por diseño: no puede ser lo único que protege los datos.

## 3. Lo que ya está bien

- La página publicada no trae la llave de Supabase, la de servicio ni la de Google: las
  secretas viven solo en el servidor.
- No hay secretos en el repositorio ni en su historial. Los Excel, CSV y respaldos están
  ignorados por git.
- El sitio fuerza HTTPS (HSTS).
- `/docs`, `/redoc` y `/openapi.json` de FastAPI están apagados (404).
- Las vistas no permiten escritura.

## 4. Qué hacer para cerrarlo, por prioridad

### 4.1 Crítico: inicio de sesión en el sitio y en la API

Solo cuentas `@eficacia.com.co`.

Configuración de Supabase Auth encontrada el 2026-11-11 (hay que corregirla en cualquier
caso):

| Parámetro | Hoy | Debe quedar |
|---|---|---|
| `site_url` | `http://localhost:3000` | El dominio de producción |
| `uri_allow_list` | vacío | Producción y `http://localhost:5173` |
| `disable_signup` | `false` (registro abierto a cualquiera) | `true`, o un hook que rechace otros dominios |
| Servidor de correo (SMTP) | ninguno | Depende del método elegido |
| Límite de correos | 2 por hora | — |

Sin un servidor de correo propio, Supabase solo envía correos a los miembros de la
organización en Supabase. Por eso **el enlace o código al correo no llega a
@eficacia.com.co** hasta que se configure un SMTP. Opciones:

1. **Correo y contraseña**: funciona sin SMTP. El registro se cierra y un administrador
   crea las cuentas @eficacia.com.co con una contraseña temporal, que cada persona cambia
   dentro del sitio. Si alguien la olvida, la restablece un administrador.
2. **Enlace o código al correo**: sin contraseñas. Requiere un SMTP: el de Eficacia
   (Microsoft 365 o Google Workspace) o un servicio como Resend o Brevo.
3. **Entrar con Microsoft o Google**: con la cuenta corporativa. Requiere que un
   administrador de Microsoft 365 o Google Workspace de Eficacia cree la aplicación y
   entregue sus credenciales.

Con cualquier opción:

- **La API valida la sesión en cada llamada**, salvo `/api/health`. Debe exigir un token
  de Supabase válido y que el correo termine en `@eficacia.com.co`, y responder 401 si no.
  Este es el control que de verdad protege los datos: ocultar la página no alcanza,
  porque la API se puede llamar directamente.
- **Defensa extra en Supabase:** un hook `before_user_created` que rechace correos de
  otros dominios.
- **La página:** una pantalla de inicio de sesión, el envío del token en cada llamada a
  la API y un botón de cerrar sesión.

### 4.2 Alto: quitar la segunda puerta de Supabase

La API usa la llave de servicio, así que esto no la afecta. Basta una migración corta. Hay
dos formas:

```sql
-- Opción A: que las vistas respeten el RLS de las tablas
-- (repetir para las 21 vistas de public).
alter view public.v_clientes_resumen set (security_invoker = true);

-- Opción B: quitar el permiso de lectura a los roles públicos.
revoke select on all tables in schema public from anon, authenticated;
alter default privileges in schema public revoke select on tables from anon, authenticated;
```

Para verificarlo: con la llave `anon`, `GET /rest/v1/v_clientes_resumen` tiene que
devolver 0 filas o un error de permisos.

### 4.3 Medio: enviar menos datos de una vez

- Que el buscador de "Detalle por tienda" consulte al servidor solo lo que se escribe y
  devuelva unas pocas coincidencias, en vez de bajar las 6.686 tiendas al abrir la
  sección. Con una ruta elegida se sigue listando su rutero del mes, como hoy.
- El NIT sigue visible y se puede buscar (decisión vigente).

### 4.4 Medio: limitar la frecuencia de llamadas

Un límite por IP o por usuario en la API, para que no se pueda recorrer
`/api/clientes/{id}/detalle` ni descargar todo de forma automática.

### 4.5 Bajo

- **Escapar el HTML en la ventana emergente del mapa.** `MapView.tsx` usa `setHTML` con el
  nombre y la dirección tal como vienen de la base: si un nombre trae HTML, se ejecutaría.
- **Cabeceras de seguridad en `app/vercel.json`.** Ejemplo:

  ```json
  "headers": [{
    "source": "/(.*)",
    "headers": [
      { "key": "X-Frame-Options", "value": "DENY" },
      { "key": "X-Content-Type-Options", "value": "nosniff" },
      { "key": "Referrer-Policy", "value": "strict-origin-when-cross-origin" },
      { "key": "X-Robots-Tag", "value": "noindex, nofollow" }
    ]
  }]
  ```

  Una `Content-Security-Policy` necesita permitir Google Fonts y
  `tiles.openfreemap.org`. Hay que probarla antes de activarla.

### 4.6 Para verificar

No se pudieron revisar desde la red del 2026-11-11:

- Que el repositorio de GitHub `juanbows/Henkel_dashboard_ferretero` sea **privado**.
- La protección de despliegues en Vercel: las URL de vista previa de cada deploy también
  quedan públicas. La API de Vercel respondió 403 con el token del CLI.
- Que la llave de Google Maps tenga restricción de API e IP. Hoy solo se usa en local para
  geocodificar.
- Ley 1581: aviso de privacidad y finalidad del tratamiento para los datos de tiendas
  personas naturales.

## 5. Cómo comprobar que quedó cerrado

1. Sin sesión, `curl https://<dominio>/api/clientes` responde 401, y lo mismo el resto de
   `/api/*` salvo `/api/health`.
2. Con sesión de un correo que no sea @eficacia.com.co, la API responde 401 o 403.
3. Con la llave `anon`, las vistas de Supabase devuelven 0 filas.
4. Crear una cuenta nueva desde fuera está bloqueado.
5. Las cabeceras de seguridad aparecen en `curl -I`.
