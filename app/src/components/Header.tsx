import { BarChart3, Map as IconoMapa } from "lucide-react";
import { etiquetaRegional } from "../data/regionales";

export type Vista = "cobertura" | "ventas";

const TABS: { id: Vista; etiqueta: string; Icono: typeof IconoMapa }[] = [
  { id: "cobertura", etiqueta: "Mapa de cobertura", Icono: IconoMapa },
  { id: "ventas", etiqueta: "Ventas por ruta", Icono: BarChart3 },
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
    <header className="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-6 shrink-0 z-20 shadow-[0_1px_3px_rgba(16,24,40,0.06)]">
      <div className="flex items-center gap-6 h-full">
        <div className="flex items-center gap-3">
          <img src="/henkel-logo.png" alt="Henkel" className="h-6 w-auto" />
          <span className="h-5 w-px bg-gray-200" aria-hidden="true" />
          <span className="font-semibold text-text-body">Comercial ferretero</span>
          <span className="rounded-full bg-gray-100 px-2.5 py-0.5 text-xs font-medium text-gray-600">
            {etiquetaRegional(regional)}
          </span>
        </div>
        {/* Pestaña activa: texto oscuro y barra roja abajo (identidad de marca),
            en vez de una pastilla gris que competía con los filtros. */}
        <nav className="flex h-full ml-2" aria-label="Vistas">
          {TABS.map(({ id, etiqueta, Icono }) => {
            const activa = vistaActiva === id;
            return (
              <button
                key={id}
                onClick={() => onCambiarVista(id)}
                aria-current={activa ? "page" : undefined}
                className={`relative flex items-center gap-2 px-4 h-full text-sm font-medium transition-colors ${
                  activa ? "text-text-body" : "text-gray-500 hover:text-text-body"
                }`}
              >
                <Icono size={16} className={activa ? "text-brand-red" : ""} />
                {etiqueta}
                <span
                  aria-hidden="true"
                  className={`absolute left-3 right-3 bottom-0 h-[3px] rounded-t-full bg-brand-red transition-transform duration-200 origin-center ${
                    activa ? "scale-x-100" : "scale-x-0"
                  }`}
                />
              </button>
            );
          })}
        </nav>
      </div>
      <div className="flex items-center gap-2">
        <span className="text-xs uppercase tracking-wider text-gray-400">Ejecutado por</span>
        <img src="/eficacia-logo.png" alt="Eficacia" className="h-4 w-auto" />
      </div>
    </header>
  );
}
