import { Calendar, Info } from "lucide-react";

export type Vista = "cobertura" | "ventas" | "alertas";

const TABS: { id: Vista; etiqueta: string }[] = [
  { id: "cobertura", etiqueta: "Mapa de cobertura" },
  { id: "ventas", etiqueta: "Ventas por ruta" },
  { id: "alertas", etiqueta: "Alertas" },
];

export function Header({
  vistaActiva,
  onCambiarVista,
  cantidadAlertas,
}: {
  vistaActiva: Vista;
  onCambiarVista: (v: Vista) => void;
  cantidadAlertas: number;
}) {
  return (
    <>
      <header className="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-6 shrink-0 z-20 shadow-sm">
        <div className="flex items-center gap-6">
          <div className="flex items-center gap-3">
            <img src="/henkel-logo.png" alt="Henkel" className="h-6 w-auto" />
            <span className="text-gray-300">|</span>
            <span className="font-semibold text-gray-700">Comercial CENTRO</span>
          </div>
          <nav className="flex gap-1 ml-4">
            {TABS.map((tab) => (
              <button
                key={tab.id}
                onClick={() => onCambiarVista(tab.id)}
                className={`px-4 py-2 rounded-md text-sm font-medium transition-colors ${
                  vistaActiva === tab.id ? "bg-gray-100 text-brand-red" : "text-gray-600 hover:bg-gray-50"
                }`}
              >
                {tab.etiqueta}
                {tab.id === "alertas" && cantidadAlertas > 0 && (
                  <span className="ml-2 bg-brand-red text-white text-xs px-1.5 py-0.5 rounded-full font-bold">
                    {cantidadAlertas}
                  </span>
                )}
              </button>
            ))}
          </nav>
        </div>
        <div className="flex items-center gap-4">
          <div className="flex items-center gap-2 pr-4 border-r border-gray-200">
            <span className="text-[10px] uppercase tracking-wider text-gray-400">Ejecutado por</span>
            <img src="/eficacia-logo.png" alt="Eficacia" className="h-4 w-auto opacity-80" />
          </div>
          <div className="flex items-center gap-2 border border-gray-200 rounded-md px-3 py-1.5 bg-gray-50 text-sm">
            <Calendar size={16} className="text-gray-500" />
            <span>Jul 2026</span>
          </div>
          <div className="h-8 w-8 bg-brand-warm-grey rounded-full flex items-center justify-center font-bold text-gray-700">
            A
          </div>
        </div>
      </header>
      <div className="bg-brand-aqua/10 border-b border-brand-aqua/20 px-6 py-1.5 flex items-center gap-2 text-xs text-gray-600 shrink-0">
        <Info size={13} className="text-brand-aqua shrink-0" />
        <span>
          Vista de maqueta — las cifras de cobertura, cumplimiento, ventas y alertas son de ejemplo. Los conteos de
          rutas y puntos de venta sí son reales. Se conecta a datos en vivo de Supabase en la siguiente fase.
        </span>
      </div>
    </>
  );
}
