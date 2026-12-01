import React from "react";
import ReactDOM from "react-dom/client";
import "./index.css";
import { ToolbarApp } from "./windows/toolbar/ToolbarApp";
import { SettingsApp } from "./windows/settings/SettingsApp";

const isSettings = window.location.hash === "#settings";

ReactDOM.createRoot(document.getElementById("root") as HTMLElement).render(
  <React.StrictMode>{isSettings ? <SettingsApp /> : <ToolbarApp />}</React.StrictMode>
);
