/* IRIQODE GNOME Shell — one measured spacing and alignment system.
 * Native GNOME actors keep their layout; styling uses consistent dimensions.
 */
stage {
  font-family: Cantarell, "Noto Sans", sans-serif;
  font-size: 10pt;
  color: var(--text);
}

#panel {
  height: 32px;
  color: var(--text);
  background-color: var(--header_bg);
  border-bottom: 1px solid var(--shell_border);
  box-shadow: none;
}
#panel .panel-button {
  min-height: 28px;
  padding: 0 8px;
  margin: 2px 2px;
  border-radius: 6px;
  color: var(--text_secondary);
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
#panel .popup-menu-icon { color: var(--text_secondary); }

.popup-menu-content {
  min-width: 220px;
  padding: 6px;
  spacing: 2px;
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 9px;
}
.popup-menu-item {
  min-height: 30px;
  padding: 0 9px;
  border-radius: 6px;
  color: var(--text);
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

/* Quick Settings: fixed grid rhythm, equal tile heights and aligned split controls. */
.quick-settings {
  padding: 8px;
  spacing: 8px;
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 11px;
}
.quick-settings-grid {
  spacing-rows: 6px;
  spacing-columns: 6px;
}
.quick-toggle {
  min-width: 136px;
  min-height: 40px;
  padding: 0 10px;
  spacing: 8px;
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 7px;
}
.quick-toggle > StBoxLayout {
  spacing: 8px;
  vertical-align: middle;
}
.quick-toggle .quick-toggle-icon { icon-size: 18px; }
.quick-toggle .quick-toggle-title { font-size: 9.5pt; }
.quick-toggle .quick-toggle-subtitle { font-size: 8pt; color: var(--text_secondary); }
.quick-toggle:hover { background-color: var(--surface_hover); }
.quick-toggle:checked {
  color: var(--shell_accent_text);
  background-color: var(--shell_accent);
  border-color: var(--shell_accent);
}
.quick-toggle:checked .quick-toggle-icon,
.quick-toggle:checked .quick-toggle-title,
.quick-toggle:checked .quick-toggle-subtitle { color: var(--shell_accent_text); }

.quick-toggle-has-menu .quick-toggle-menu-button,
.quick-menu-toggle .quick-toggle-arrow {
  min-width: 30px;
  padding: 0 7px;
  color: var(--text);
  background-color: var(--surface_alt) !important;
  border: 0;
}
.quick-toggle-has-menu .quick-toggle-menu-button:hover,
.quick-menu-toggle .quick-toggle-arrow:hover { background-color: var(--surface_hover) !important; }
.quick-toggle-has-menu .quick-toggle-menu-button:active,
.quick-menu-toggle .quick-toggle-arrow:active,
.quick-toggle-has-menu .quick-toggle-menu-button:checked,
.quick-menu-toggle .quick-toggle-arrow:checked {
  color: var(--shell_accent_text);
  background-color: var(--shell_accent) !important;
}
.quick-toggle-has-menu:ltr .quick-toggle-menu-button,
.quick-menu-toggle:ltr .quick-toggle-arrow { border-radius: 0 7px 7px 0; }
.quick-toggle-has-menu:rtl .quick-toggle-menu-button,
.quick-menu-toggle:rtl .quick-toggle-arrow { border-radius: 7px 0 0 7px; }

.quick-slider { spacing: 8px; }
.quick-slider > StBoxLayout { spacing: 8px; }
.quick-slider .icon-button { min-width: 30px; min-height: 30px; padding: 4px; }
.quick-slider .slider-bin { min-height: 16px; padding: 4px; border-radius: 99px; }
.quick-settings-system-item {
  padding: 8px;
  spacing: 8px;
  color: var(--text);
  background-color: var(--panel_bg);
  border-radius: 7px;
}
.quick-settings-system-item > StBoxLayout { spacing: 8px; }
.quick-settings-system-item .icon-button { min-width: 30px; min-height: 30px; padding: 4px; }

/* Calendar and notifications share the same compact row rhythm. */
.calendar { color: var(--text); background-color: var(--surface_bg); }
.calendar-month-label,
.calendar-day-heading,
.datemenu-today-button { color: var(--text); font-weight: 600; }
.calendar-day { min-width: 30px; min-height: 30px; color: var(--text_secondary); border-radius: 6px; }
.calendar-day:hover { color: var(--text); background-color: var(--surface_hover); }
.calendar-day:selected { color: var(--shell_accent_text); background-color: var(--shell_accent); }
.message-list-placeholder { color: var(--text_muted); }
.notification-banner {
  padding: 10px;
  spacing: 8px;
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 8px;
}
.notification-banner .notification-button {
  min-height: 30px;
  padding: 0 9px;
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 6px;
}
.notification-banner .notification-button:hover { background-color: var(--surface_hover); }

/* Overview: align search, result rows, app grid and dash to a shared width/radius. */
#overview { color: var(--text); background-color: var(--window_bg); }
.search-entry {
  min-width: 340px;
  min-height: 36px;
  padding: 0 12px;
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 8px;
}
.search-entry:focus { border-color: var(--focus); }
.search-section-header { color: var(--text_muted); }
.list-search-result { min-height: 44px; padding: 4px 8px; color: var(--text); border-radius: 7px; }
.list-search-result:hover,
.list-search-result:focus,
.list-search-result:selected { color: var(--text); background-color: var(--surface_hover); }
#dash .dash-background {
  padding: 6px;
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 12px;
}
.app-well-app .overview-icon { color: var(--text); }
.app-well-app:hover .overview-icon,
.app-well-app:focus .overview-icon { background-color: var(--surface_hover); border-radius: 9px; }
.workspace-thumbnail {
  background-color: var(--panel_bg);
  border: 1px solid var(--shell_border);
  border-radius: 9px;
}
.workspace-thumbnail:active,
.workspace-thumbnail:checked { border-color: var(--shell_accent); }

.modal-dialog {
  padding: 16px;
  spacing: 12px;
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 10px;
}
.modal-dialog .modal-dialog-content { color: var(--text); }
.modal-dialog .modal-dialog-button {
  min-height: 32px;
  padding: 0 12px;
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 7px;
}
.modal-dialog .modal-dialog-button:hover { background-color: var(--surface_hover); }
.modal-dialog .modal-dialog-button.default {
  color: var(--shell_accent_text);
  background-color: var(--shell_accent);
  border-color: var(--shell_accent);
}
.osd-window {
  padding: 10px;
  spacing: 8px;
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 9px;
}
.osd-window .level { background-color: var(--surface_alt); }
.osd-window .level-bar { background-color: var(--shell_accent); }
.slider {
  -barlevel-height: 4px;
  -barlevel-background-color: var(--surface_alt);
  -barlevel-active-background-color: var(--shell_accent);
  -barlevel-overdrive-background-color: var(--danger);
}
