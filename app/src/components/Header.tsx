import { etiquetaRegional } from "../data/regionales";

export type Vista = "cobertura" | "ventas";

const TABS: { id: Vista; etiqueta: string }[] = [
  { id: "cobertura", etiqueta: "Mapa de cobertura" },
  { id: "ventas", etiqueta: "Ventas por ruta" },
];

export function Header({
  vistaActiva,
  onCambiarVista,
  regional,
}: {
  vistaActiva: Vista;
  onCambiarVista: (v: Vista) => void;
  regional: string;
}) {
  return (
    <header className="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-6 shrink-0 z-20 shadow-sm">
      <div className="flex items-center gap-6">
        <div className="flex items-center gap-3">
          <img src="/henkel-logo.png" alt="Henkel" className="h-6 w-auto" />
          <span className="text-gray-300">|</span>
          <span className="font-semibold text-gray-700">Comercial ferretero · {etiquetaRegional(regional)}</span>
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
            </button>
          ))}
        </nav>
      </div>
      <div className="flex items-center gap-4">
        <div className="flex items-center gap-2 pr-4 border-r border-gray-200">
          <span className="text-[10px] uppercase tracking-wider text-gray-400">Ejecutado por</span>
          <img src="/eficacia-logo.png" alt="Eficacia" className="h-4 w-auto opacity-80" />
        </div>
      </div>
    </header>
  );
}
