/* IRIQODE libadwaita compatibility layer.
 * Uses libadwaita's documented CSS custom properties.
 * This is an explicit per-user GTK 4 stylesheet, not a supported global
 * libadwaita theme API. Applications may override their own CSS.
 */

:root {
  --accent-bg-color: @@accent@@;
  --accent-fg-color: @@accent_text@@;
  --accent-color: @@accent@@;

  --destructive-bg-color: @@danger@@;
  --destructive-fg-color: #FFFFFF;
  --destructive-color: @@danger@@;

  --success-bg-color: @@success@@;
  --success-fg-color: @@accent_text@@;
  --success-color: @@success@@;

  --warning-bg-color: @@warning@@;
  --warning-fg-color: @@text@@;
  --warning-color: @@warning@@;

  --error-bg-color: @@danger@@;
  --error-fg-color: #FFFFFF;
  --error-color: @@danger@@;

  --window-bg-color: @@window_bg@@;
  --window-fg-color: @@text@@;
  --view-bg-color: @@view_bg@@;
  --view-fg-color: @@text@@;

  --headerbar-bg-color: @@header_bg@@;
  --headerbar-fg-color: @@text@@;
  --headerbar-border-color: @@border@@;
  --headerbar-backdrop-color: @@header_bg@@;
  --headerbar-shade-color: rgba(0, 0, 0, 0.16);
  --headerbar-darker-shade-color: rgba(0, 0, 0, 0.28);

  --sidebar-bg-color: @@surface_bg@@;
  --sidebar-fg-color: @@text@@;
  --sidebar-backdrop-color: @@surface_bg@@;
  --sidebar-border-color: @@border@@;
  --sidebar-shade-color: rgba(0, 0, 0, 0.18);

  --secondary-sidebar-bg-color: @@panel_bg@@;
  --secondary-sidebar-fg-color: @@text@@;
  --secondary-sidebar-backdrop-color: @@panel_bg@@;
  --secondary-sidebar-border-color: @@border_subtle@@;
  --secondary-sidebar-shade-color: rgba(0, 0, 0, 0.18);

  --card-bg-color: @@surface_bg@@;
  --card-fg-color: @@text@@;
  --card-shade-color: rgba(0, 0, 0, 0.18);

  --overview-bg-color: @@panel_bg@@;
  --overview-fg-color: @@text@@;
  --thumbnail-bg-color: @@surface_alt@@;
  --thumbnail-fg-color: @@text@@;

  --active-toggle-bg-color: @@surface_active@@;
  --active-toggle-fg-color: @@text@@;

  --dialog-bg-color: @@surface_bg@@;
  --dialog-fg-color: @@text@@;
  --popover-bg-color: @@surface_bg@@;
  --popover-fg-color: @@text@@;
  --popover-shade-color: rgba(0, 0, 0, 0.22);

  --shade-color: rgba(0, 0, 0, 0.24);
  --scrollbar-outline-color: @@text@@;
}

/* Standard GTK 4 widgets and common libadwaita surfaces. */
window, .background {
  background-color: var(--window-bg-color);
  color: var(--window-fg-color);
}

headerbar, .titlebar, .toolbarview > headerbar {
  background-color: var(--headerbar-bg-color);
  color: var(--headerbar-fg-color);
  border-color: var(--headerbar-border-color);
}

headerbar label, .titlebar label, label {
  color: var(--window-fg-color);
}

label.dim-label, .dim-label {
  color: @@text_muted@@;
}

.view, textview, listview, gridview, columnview {
  background-color: var(--view-bg-color);
  color: var(--view-fg-color);
}

.navigation-sidebar, .sidebar, placessidebar {
  background-color: var(--sidebar-bg-color);
  color: var(--sidebar-fg-color);
}

.navigation-sidebar row, .sidebar row {
  color: var(--sidebar-fg-color);
}

.card, .boxed-list, .boxed-list > row {
  background-color: var(--card-bg-color);
  color: var(--card-fg-color);
}

popover, popover contents, .popover, dialog, messagedialog {
  background-color: var(--popover-bg-color);
  color: var(--popover-fg-color);
}

button, modelbutton {
  color: var(--window-fg-color);
}

button:disabled, entry:disabled {
  color: @@text_disabled@@;
}

button.suggested-action, .suggested-action {
  color: var(--accent-fg-color);
  background-color: var(--accent-bg-color);
}

button.destructive-action, .destructive-action {
  color: var(--error-fg-color);
  background-color: var(--error-bg-color);
}

entry, spinbutton, dropdown, combobox {
  color: var(--view-fg-color);
  background-color: var(--view-bg-color);
  border-color: @@border_strong@@;
  caret-color: @@accent@@;
}

selection {
  color: var(--accent-fg-color);
  background-color: var(--accent-bg-color);
}

*:focus-visible {
  outline-color: @@focus@@;
}
