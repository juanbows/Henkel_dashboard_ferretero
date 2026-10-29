import { useState } from "react";
import { Header, type Vista } from "./components/Header";
import { CoverageView } from "./components/CoverageView";
import { SalesView } from "./components/SalesView";
import { MESES_DISPONIBLES } from "./data/datosEjemplo";

export default function App() {
  const [vistaActiva, setVistaActiva] = useState<Vista>("cobertura");
  // Compartido entre Cobertura y Ventas: cambiar el mes en una vista
  // tiene que reflejarse en la otra, no quedar cada una con su propia idea
  // de "mes actual".
  const [mes, setMes] = useState<string>(MESES_DISPONIBLES[0].valor);
  // Mismo criterio para la regional ("" = todas). Arranca en CENTRO, que es
  // donde el dashboard tiene historia completa de rutero y venta.
  const [regional, setRegional] = useState<string>("CENTRO");

  return (
    <div className="flex h-screen bg-surface font-base overflow-hidden flex-col">
      <Header vistaActiva={vistaActiva} onCambiarVista={setVistaActiva} regional={regional} />

      <main className="flex-1 min-h-0 relative flex">
        {vistaActiva === "cobertura" && (
          <CoverageView mes={mes} onCambiarMes={setMes} regional={regional} onCambiarRegional={setRegional} />
        )}
        {vistaActiva === "ventas" && (
          <SalesView mes={mes} onCambiarMes={setMes} regional={regional} onCambiarRegional={setRegional} />
        )}
      </main>
    </div>
  );
}
