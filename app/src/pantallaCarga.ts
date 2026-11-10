// Control de la pantalla de carga inicial. La pantalla vive en index.html,
// fuera de #root, para que se vea apenas llega el HTML. Desde aca solo se
// cambia el texto del paso y se retira cuando el mapa ya muestra sus primeros
// puntos (MapView). Retirarla es idempotente: React en modo estricto monta
// dos veces y cualquiera de los dos llamados puede llegar primero.

const LIMITE_MS = 30_000;
const AVISO_MS = 8_000;
const FUNDIDO_MS = 450;

let retirada = false;

export function pasoDeCarga(texto: string) {
  if (retirada) return;
  const paso = document.getElementById("pantalla-carga-paso");
  if (paso) paso.textContent = texto;
}

export function ocultarPantallaCarga() {
  if (retirada) return;
  retirada = true;
  const pantalla = document.getElementById("pantalla-carga");
  if (!pantalla) return;
  pantalla.classList.add("pc-oculta");
  window.setTimeout(() => pantalla.remove(), FUNDIDO_MS + 150);
}

// Si tarda, se explica por qué: la primera visita despierta la función de la
// API en Vercel y el listado completo de puntos pesa más de 1 MB.
window.setTimeout(() => {
  if (!retirada) document.getElementById("pantalla-carga-aviso")?.removeAttribute("hidden");
}, AVISO_MS);

// Red de seguridad: si algo se cuelga (el estilo del mapa no responde o la API
// no contesta), no se deja a la persona mirando la animación para siempre.
// Sin la pantalla se ve el mensaje de error que muestra la propia página.
window.setTimeout(ocultarPantallaCarga, LIMITE_MS);
