import { useState } from "react";
import { Header, type Vista } from "./components/Header";
import { CoverageView } from "./components/CoverageView";
import { SalesView } from "./components/SalesView";
import { MESES_DISPONIBLES } from "./data/datosEjemplo";

export default function App() {
  const [vistaActiva, setVistaActiva] = useState<Vista>("cobertura");
  // Ventas se monta la primera vez que se abre (para no competir con el mapa
  // en la carga inicial) y desde ahí las dos vistas quedan montadas: cambiar
  // de pestaña ya no vuelve a crear el mapa ni a pedir todo a la API, que
  // dejaba la pantalla vacía 5-7 s y los selectores en "Todas (0)".
  const [ventasMontada, setVentasMontada] = useState(false);
  // Compartido entre Cobertura y Ventas: cambiar el mes en una vista
  // tiene que reflejarse en la otra, no quedar cada una con su propia idea
  // de "mes actual".
  const [mes, setMes] = useState<string>(MESES_DISPONIBLES[0].valor);
  // Mismo criterio para la regional ("" = todas). Arranca en CENTRO, que es
  // donde el dashboard tiene historia completa de rutero y venta.
  const [regional, setRegional] = useState<string>("CENTRO");

  const cambiarVista = (vista: Vista) => {
    if (vista === "ventas") setVentasMontada(true);
    setVistaActiva(vista);
  };

  // display:none -> visible reinicia la animación de entrada en cada cambio.
  const claseVista = (vista: Vista) =>
    vistaActiva === vista ? "flex-1 min-h-0 min-w-0 flex animar-aparecer" : "hidden";

  return (
    <div className="flex h-screen bg-surface font-base overflow-hidden flex-col">
      <Header vistaActiva={vistaActiva} onCambiarVista={cambiarVista} regional={regional} />

      <main className="flex-1 min-h-0 relative flex">
        <div className={claseVista("cobertura")}>
          <CoverageView mes={mes} onCambiarMes={setMes} regional={regional} onCambiarRegional={setRegional} />
        </div>
        {ventasMontada && (
          <div className={claseVista("ventas")}>
            <SalesView mes={mes} onCambiarMes={setMes} regional={regional} onCambiarRegional={setRegional} />
          </div>
        )}
      </main>
    </div>
  );
}
