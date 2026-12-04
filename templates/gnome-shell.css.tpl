/* IRIQODE GNOME Shell theme.
 * Deliberately small override surface: GNOME keeps its default widget geometry.
 * All text colors are opaque to preserve legibility across Shell components.
 */
stage {
  font-family: Cantarell, "Noto Sans", sans-serif;
  font-size: 10pt;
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
  border-radius: 6px;
  padding-top: 2px;
  padding-bottom: 2px;
  padding-left: 6px;
  padding-right: 6px;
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
  border-radius: 9px;
  padding: 4px;
}
.popup-menu-item {
  color: var(--text);
  border-radius: 6px;
  padding: 5px 8px;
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

/* Compact Quick Settings. Keep GNOME's native layout and widget geometry. */
.quick-settings {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 11px;
  padding: 6px;
  spacing: 6px;
}
.quick-settings-grid {
  spacing-rows: 6px;
  spacing-columns: 6px;
}
.quick-toggle {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 7px;
  padding: 5px 8px;
  min-height: 38px;
}
.quick-toggle > StBoxLayout { spacing: 6px; }
.quick-toggle .quick-toggle-icon { icon-size: 18px; }
.quick-toggle .quick-toggle-title { font-size: 10pt; }
.quick-toggle .quick-toggle-subtitle { font-size: 8.5pt; }
.quick-toggle:hover {
  color: var(--text);
  background-color: var(--surface_hover);
}
.quick-toggle:checked {
  color: var(--shell_accent_text);
  background-color: var(--shell_accent);
  border-color: var(--shell_accent);
}
.quick-toggle:checked .quick-toggle-icon,
.quick-toggle:checked .quick-toggle-title,
.quick-toggle:checked .quick-toggle-subtitle {
  color: var(--shell_accent_text);
}

/* GNOME 44 and 48+ use different names for the split-toggle arrow control. */
.quick-toggle-has-menu .quick-toggle-menu-button,
.quick-menu-toggle .quick-toggle-arrow {
  color: var(--text);
  background-color: var(--surface_alt) !important;
  border: 0;
  padding: 5px 7px;
}
.quick-toggle-has-menu .quick-toggle-menu-button:hover,
.quick-menu-toggle .quick-toggle-arrow:hover {
  color: var(--text);
  background-color: var(--surface_hover) !important;
}
.quick-toggle-has-menu .quick-toggle-menu-button:active,
.quick-menu-toggle .quick-toggle-arrow:active,
.quick-toggle-has-menu .quick-toggle-menu-button:checked,
.quick-menu-toggle .quick-toggle-arrow:checked {
  color: var(--shell_accent_text);
  background-color: var(--shell_accent) !important;
}
.quick-toggle-has-menu:ltr .quick-toggle-menu-button,
.quick-menu-toggle:ltr .quick-toggle-arrow {
  border-radius: 0 7px 7px 0;
}
.quick-toggle-has-menu:rtl .quick-toggle-menu-button,
.quick-menu-toggle:rtl .quick-toggle-arrow {
  border-radius: 7px 0 0 7px;
}

.quick-slider > StBoxLayout { spacing: 5px; }
.quick-slider .icon-button { padding: 4px; }
.quick-slider .slider-bin {
  min-height: 14px;
  padding: 4px;
  border-radius: 99px;
}

.quick-settings-system-item {
  color: var(--text);
  background-color: var(--panel_bg);
  border-radius: 7px;
  padding: 5px;
}
.quick-settings-system-item > StBoxLayout { spacing: 6px; }
.quick-settings-system-item .icon-button {
  min-height: 30px;
  min-width: 30px;
  padding: 4px;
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
  color: var(--shell_accent_text);
  background-color: var(--shell_accent);
}

.message-list-placeholder { color: var(--text_muted); }
.notification-banner {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 8px;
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
  border-radius: 8px;
  padding: 6px 9px;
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
  border-radius: 14px;
  padding: 4px;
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
  border-color: var(--shell_accent);
}

.modal-dialog {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 9px;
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
  color: var(--shell_accent_text);
  background-color: var(--shell_accent);
  border-color: var(--shell_accent);
}

.osd-window {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 9px;
  padding: 8px;
}
.osd-window .level { background-color: var(--surface_alt); }
.osd-window .level-bar { background-color: var(--shell_accent); }
.slider {
  -barlevel-height: 4px;
  -barlevel-background-color: var(--surface_alt);
  -barlevel-active-background-color: var(--shell_accent);
  -barlevel-overdrive-background-color: var(--danger);
}
