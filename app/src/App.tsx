import { useState } from "react";
import { Header, type Vista } from "./components/Header";
import { CoverageView } from "./components/CoverageView";
import { SalesView } from "./components/SalesView";
import { AlertsView } from "./components/AlertsView";
import { alertasEjemplo } from "./data/datosEjemplo";

export default function App() {
  const [vistaActiva, setVistaActiva] = useState<Vista>("cobertura");

  return (
    <div className="flex h-screen bg-surface font-base overflow-hidden flex-col">
      <Header vistaActiva={vistaActiva} onCambiarVista={setVistaActiva} cantidadAlertas={alertasEjemplo.length} />

      <main className="flex-1 min-h-0 relative flex">
        {vistaActiva === "cobertura" && <CoverageView />}
        {vistaActiva === "ventas" && <SalesView />}
        {vistaActiva === "alertas" && <AlertsView />}
      </main>
    </div>
  );
}
