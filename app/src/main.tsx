import React from "react";
import ReactDOM from "react-dom/client";
import App from "./App";
import { pasoDeCarga } from "./pantallaCarga";
import "./index.css";

pasoDeCarga("Preparando el mapa…");

ReactDOM.createRoot(document.getElementById("root")!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
