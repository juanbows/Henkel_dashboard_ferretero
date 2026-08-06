import { useState } from "react";
import { Header, type Vista } from "./components/Header";
import { CoverageView } from "./components/CoverageView";
import { SalesView } from "./components/SalesView";
import { AlertsView } from "./components/AlertsView";
import { alertasEjemplo, MESES_DISPONIBLES } from "./data/datosEjemplo";

export default function App() {
  const [vistaActiva, setVistaActiva] = useState<Vista>("cobertura");
  // Compartido entre Cobertura y Ventas: cambiar el mes en una vista
  // tiene que reflejarse en la otra, no quedar cada una con su propia idea
  // de "mes actual".
  const [mes, setMes] = useState<string>(MESES_DISPONIBLES[0].valor);

  return (
    <div className="flex h-screen bg-surface font-base overflow-hidden flex-col">
      <Header
        vistaActiva={vistaActiva}
        onCambiarVista={setVistaActiva}
        cantidadAlertas={alertasEjemplo.length}
        mesEtiqueta={MESES_DISPONIBLES.find((m) => m.valor === mes)?.etiqueta ?? mes}
      />

      <main className="flex-1 min-h-0 relative flex">
        {vistaActiva === "cobertura" && <CoverageView mes={mes} onCambiarMes={setMes} />}
        {vistaActiva === "ventas" && <SalesView mes={mes} />}
        {vistaActiva === "alertas" && <AlertsView />}
      </main>
    </div>
  );
}
