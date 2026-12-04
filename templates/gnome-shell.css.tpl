/* IRIQODE GNOME Shell theme. Generated from the GTK semantic tokens. */
stage {
  font-family: Cantarell, "Noto Sans", sans-serif;
  font-size: 11pt;
  color: var(--text);
}

#panel {
  background-color: var(--header_bg);
  color: var(--text);
  border-bottom: 1px solid var(--shell_border);
  box-shadow: none;
  height: 2.1em;
}

#panel:overview,
#panel.unlock-screen,
#panel.login-screen {
  background-color: var(--window_bg);
  border-bottom-color: var(--shell_border_subtle);
}

#panel .panel-button {
  color: var(--text_secondary);
  border-radius: 8px;
  padding-left: 9px;
  padding-right: 9px;
  transition-duration: 120ms;
}

#panel .panel-button:hover,
#panel .panel-button:focus {
  color: var(--text);
  background-color: var(--surface_hover);
}

#panel .panel-button:active,
#panel .panel-button:checked,
#panel .panel-button:overview {
  color: var(--text);
  background-color: var(--surface_active);
}

#panel .panel-button.clock-display {
  color: var(--text);
  font-weight: 600;
}

#panel .system-status-icon,
#panel .popup-menu-icon {
  color: var(--text_secondary);
}

.popup-menu {
  color: var(--text);
}

.popup-menu-content {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 13px;
  padding: 6px;
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.34);
}

.popup-menu-item {
  color: var(--text);
  border-radius: 8px;
  padding: 8px 12px;
  spacing: 10px;
}

.popup-menu-item:hover,
.popup-menu-item:focus,
.popup-menu-item:active,
.popup-menu-item.selected {
  color: var(--text);
  background-color: var(--surface_hover);
}

.popup-menu-item:insensitive {
  color: var(--text_disabled);
}

.popup-separator-menu-item .popup-separator {
  background-color: var(--shell_border_subtle);
  height: 1px;
}

.popup-sub-menu {
  background-color: var(--panel_bg);
  border-radius: 8px;
}

.popup-menu-arrow {
  color: var(--text_muted);
}

.quick-settings {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 15px;
  padding: 12px;
  spacing: 12px;
}

.quick-settings-grid {
  spacing: 8px;
}

.quick-toggle {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 11px;
  padding: 9px 12px;
}

.quick-toggle:hover {
  background-color: var(--surface_hover);
  border-color: var(--shell_border);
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

.quick-toggle .quick-toggle-icon {
  color: var(--text);
}

.quick-settings-system-item {
  color: var(--text);
  background-color: var(--panel_bg);
  border-radius: 11px;
}

.quick-settings .button,
.quick-settings .icon-button,
.quick-settings .message-list-clear-button {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 8px;
}

.quick-settings .button:hover,
.quick-settings .icon-button:hover {
  background-color: var(--surface_hover);
}

.calendar {
  color: var(--text);
  background-color: var(--surface_bg);
  border-radius: 10px;
}

.calendar-month-label,
.calendar-day-heading,
.datemenu-today-button {
  color: var(--text);
  font-weight: 600;
}

.calendar-day {
  color: var(--text_secondary);
  border-radius: 8px;
}

.calendar-day:hover {
  color: var(--text);
  background-color: var(--surface_hover);
}

.calendar-day:active,
.calendar-day:selected,
.calendar-day.calendar-day-heading {
  color: var(--accent_text);
  background-color: var(--accent);
}

.calendar-day:focus {
  border: 1px solid var(--focus);
}

.message-list,
.message-list-section {
  color: var(--text);
  background-color: transparent;
}

.message-list-placeholder {
  color: var(--text_muted);
}

.message-list-clear-button {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 8px;
}

.message-list-clear-button:hover {
  background-color: var(--surface_hover);
}

.notification-banner {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 13px;
  box-shadow: 0 8px 26px rgba(0, 0, 0, 0.34);
}

.notification-banner .notification-button {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 8px;
}

.notification-banner .notification-button:hover {
  background-color: var(--surface_hover);
}

#overview {
  color: var(--text);
  background-color: var(--window_bg);
}

.search-entry,
.search-entry:focus {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 13px;
  caret-color: var(--accent);
  selected-color: var(--accent_text);
  selection-background-color: var(--accent);
  padding: 9px 14px;
  box-shadow: none;
}

.search-entry:hover {
  border-color: var(--shell_border_strong);
}

.search-entry:focus {
  border-color: var(--focus);
}

#searchResults,
.search-section-content {
  color: var(--text);
}

.search-section-header {
  color: var(--text_muted);
  font-weight: 600;
}

.list-search-result,
.search-provider-icon {
  color: var(--text);
  border-radius: 10px;
}

.list-search-result:hover,
.list-search-result:focus,
.list-search-result:selected {
  background-color: var(--surface_hover);
}

#dash .dash-background,
.dash-background {
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 21px;
  padding: 7px;
}

#dash .dash-item-container .app-well-app,
.dash-item-container .app-well-app {
  border-radius: 12px;
}

#dash .dash-item-container .app-well-app:hover .overview-icon,
#dash .dash-item-container .app-well-app:focus .overview-icon,
.app-well-app:hover .overview-icon,
.app-well-app:focus .overview-icon {
  background-color: var(--surface_hover);
  border-radius: 13px;
}

.overview-icon {
  color: var(--text);
  border-radius: 13px;
}

.app-well-app .overview-icon {
  color: var(--text);
}

.app-well-app .overview-icon.overview-icon-with-label {
  color: var(--text);
}

.workspace-thumbnail {
  background-color: var(--panel_bg);
  border: 1px solid var(--shell_border);
  border-radius: 12px;
}

.workspace-thumbnail:active,
.workspace-thumbnail:checked {
  border-color: var(--accent);
  box-shadow: 0 0 0 2px var(--accent);
}

.workspace-switcher,
.workspace-switcher-container {
  color: var(--text);
}

.window-picker,
.window-clone-border {
  border: 2px solid var(--accent);
  border-radius: 11px;
}

.window-close {
  color: var(--text);
  background-color: var(--danger);
  border-radius: 99px;
}

.modal-dialog {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 15px;
  box-shadow: 0 12px 36px rgba(0, 0, 0, 0.38);
}

.modal-dialog .modal-dialog-content {
  color: var(--text);
}

.modal-dialog .modal-dialog-button {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 9px;
  padding: 8px 15px;
}

.modal-dialog .modal-dialog-button:hover {
  background-color: var(--surface_hover);
}

.modal-dialog .modal-dialog-button:default {
  color: var(--accent_text);
  background-color: var(--accent);
  border-color: var(--accent);
}

.modal-dialog .modal-dialog-button:destructive {
  color: #FFFFFF;
  background-color: var(--danger);
  border-color: var(--danger);
}

.osd-window {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 15px;
  padding: 13px;
}

.osd-window .level {
  background-color: var(--surface_alt);
  border-radius: 99px;
}

.osd-window .level-bar {
  background-color: var(--accent);
  border-radius: 99px;
}

.slider {
  -barlevel-height: 4px;
  -barlevel-background-color: var(--surface_alt);
  -barlevel-active-background-color: var(--accent);
  -barlevel-overdrive-background-color: var(--danger);
  -barlevel-overdrive-separator-width: 2px;
}

StEntry {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border);
  border-radius: 8px;
  caret-color: var(--accent);
  selected-color: var(--accent_text);
  selection-background-color: var(--accent);
}

StEntry:focus {
  border-color: var(--focus);
}

StButton {
  color: var(--text);
  background-color: var(--surface_alt);
  border: 1px solid var(--shell_border_subtle);
  border-radius: 8px;
}

StButton:hover,
StButton:focus {
  background-color: var(--surface_hover);
}

StButton:active,
StButton:checked {
  color: var(--accent_text);
  background-color: var(--accent);
  border-color: var(--accent);
}

StScrollView StScrollBar StButton {
  background-color: var(--scrollbar);
  border: none;
  border-radius: 99px;
}

.unlock-dialog,
.login-dialog {
  color: var(--text);
}

.unlock-dialog .modal-dialog,
.login-dialog .modal-dialog {
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 16px;
}

#LookingGlass {
  color: var(--text);
  background-color: var(--surface_bg);
  border: 1px solid var(--shell_border);
  border-radius: 12px;
}

#LookingGlass StEntry {
  background-color: var(--window_bg);
}
