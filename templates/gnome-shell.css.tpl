/* IRIQODE GNOME Shell theme.
 * Deliberately small override surface: GNOME keeps its default widget geometry.
 * All text colors are opaque to preserve legibility across Shell components.
 */
stage {
  font-family: Cantarell, "Noto Sans", sans-serif;
  font-size: 11pt;
  color: var(--text);
}

#panel {
  color: var(--text);
  background-color: var(--header_bg);
  border-bottom: 1px solid var(--shell_border);
  box-shadow: none;
}
#panel .panel-button {
  color: var(--text_secondary);
  border-radius: 7px;
  padding-left: 8px;
  padding-right: 8px;
}
#panel .panel-button:hover,
#panel .panel-button:focus {
  color: var(--text);
  background-color: var(--surface_hover);
}
#panel .panel-button:active,
#panel .panel-button:checked {
  color: var(--text);
  background-color: var(--surface_active);
}
#panel .system-status-icon,
#panel .popup-menu-icon {
  color: var(--text_secondary);
}

.popup-menu-content {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 12px;
  padding: 6px;
}
.popup-menu-item {
  color: var(--text);
  border-radius: 7px;
  padding: 7px 10px;
}
.popup-menu-item:hover,
.popup-menu-item:focus,
.popup-menu-item:active,
.popup-menu-item:selected {
  color: var(--text);
  background-color: var(--surface_hover);
}
.popup-menu-item:insensitive { color: var(--text_disabled); }
.popup-separator-menu-item .popup-separator {
  background-color: var(--shell_border_subtle);
}

.quick-settings {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 13px;
  padding: 10px;
  spacing: 10px;
}
.quick-toggle {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 9px;
  padding: 8px 10px;
}
.quick-toggle:hover {
  color: var(--text);
  background-color: var(--surface_hover);
}
.quick-toggle:checked {
  color: var(--accent_text);
  background-color: var(--accent);
  border-color: var(--accent);
}
.quick-toggle:checked .quick-toggle-icon,
.quick-toggle:checked .quick-toggle-title {
  color: var(--accent_text);
}
.quick-settings-system-item {
  color: var(--text);
  background-color: var(--panel_bg);
  border-radius: 9px;
}

.calendar {
  color: var(--text);
  background-color: var(--surface_bg);
}
.calendar-month-label,
.calendar-day-heading,
.datemenu-today-button {
  color: var(--text);
  font-weight: 600;
}
.calendar-day { color: var(--text_secondary); border-radius: 7px; }
.calendar-day:hover { color: var(--text); background-color: var(--surface_hover); }
.calendar-day:selected {
  color: var(--accent_text);
  background-color: var(--accent);
}

.message-list-placeholder { color: var(--text_muted); }
.notification-banner {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 11px;
}
.notification-banner .notification-button {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 7px;
}
.notification-banner .notification-button:hover {
  background-color: var(--surface_hover);
}

#overview {
  color: var(--text);
  background-color: var(--window_bg);
}
.search-entry {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 10px;
  padding: 8px 12px;
}
.search-entry:focus { border-color: var(--focus); }
.search-section-header { color: var(--text_muted); }
.list-search-result {
  color: var(--text);
  border-radius: 8px;
}
.list-search-result:hover,
.list-search-result:focus,
.list-search-result:selected {
  color: var(--text);
  background-color: var(--surface_hover);
}

#dash .dash-background {
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 18px;
  padding: 6px;
}
.app-well-app .overview-icon { color: var(--text); }
.app-well-app:hover .overview-icon,
.app-well-app:focus .overview-icon {
  background-color: var(--surface_hover);
  border-radius: 11px;
}
.workspace-thumbnail {
  background-color: var(--panel_bg);
  border: 1px solid var(--shell_border);
  border-radius: 10px;
}
.workspace-thumbnail:active,
.workspace-thumbnail:checked {
  border-color: var(--accent);
}

.modal-dialog {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 13px;
}
.modal-dialog .modal-dialog-content { color: var(--text); }
.modal-dialog .modal-dialog-button {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 8px;
}
.modal-dialog .modal-dialog-button:hover { background-color: var(--surface_hover); }
.modal-dialog .modal-dialog-button.default {
  color: var(--accent_text);
  background-color: var(--accent);
  border-color: var(--accent);
}

.osd-window {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 13px;
  padding: 12px;
}
.osd-window .level { background-color: var(--surface_alt); }
.osd-window .level-bar { background-color: var(--accent); }
.slider {
  -barlevel-height: 4px;
  -barlevel-background-color: var(--surface_alt);
  -barlevel-active-background-color: var(--accent);
  -barlevel-overdrive-background-color: var(--danger);
}
