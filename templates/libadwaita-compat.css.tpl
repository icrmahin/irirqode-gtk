/* IRIQODE user-level GTK 4 / libadwaita compatibility layer.
 * This stylesheet is an opt-in GTK user override; it is not a libadwaita API.
 * Keep surfaces and text explicit. Do not alter widget geometry globally.
 */

@define-color accent_bg_color @@accent@@;
@define-color accent_fg_color @@accent_text@@;
@define-color accent_color @@accent@@;
@define-color destructive_bg_color @@danger@@;
@define-color destructive_fg_color #FFFFFF;
@define-color destructive_color @@danger@@;
@define-color success_bg_color @@success@@;
@define-color success_fg_color @@text@@;
@define-color success_color @@success@@;
@define-color warning_bg_color @@warning@@;
@define-color warning_fg_color @@text@@;
@define-color warning_color @@warning@@;
@define-color error_bg_color @@danger@@;
@define-color error_fg_color #FFFFFF;
@define-color error_color @@danger@@;

@define-color window_bg_color @@window_bg@@;
@define-color window_fg_color @@text@@;
@define-color view_bg_color @@view_bg@@;
@define-color view_fg_color @@text@@;
@define-color headerbar_bg_color @@header_bg@@;
@define-color headerbar_fg_color @@text@@;
@define-color headerbar_border_color @@border@@;
@define-color headerbar_backdrop_color @@header_bg@@;
@define-color headerbar_shade_color @@border_subtle@@;
@define-color sidebar_bg_color @@surface_bg@@;
@define-color sidebar_fg_color @@text@@;
@define-color secondary_sidebar_bg_color @@panel_bg@@;
@define-color secondary_sidebar_fg_color @@text@@;
@define-color card_bg_color @@surface_bg@@;
@define-color card_fg_color @@text@@;
@define-color popover_bg_color @@surface_bg@@;
@define-color popover_fg_color @@text@@;
@define-color dialog_bg_color @@surface_bg@@;
@define-color dialog_fg_color @@text@@;
@define-color thumbnail_bg_color @@surface_alt@@;
@define-color shade_color rgba(0, 0, 0, 0.24);
@define-color scrollbar_outline_color @@border_subtle@@;

/* The named colors above feed libadwaita's own component styles.
 * These targeted rules cover standard GTK 4 applications as well.
 */
window, .background {
  background-color: @@window_bg@@;
  color: @@text@@;
}

headerbar, .titlebar {
  background-color: @@header_bg@@;
  color: @@text@@;
  border-color: @@border@@;
}

headerbar label, .titlebar label, label {
  color: @@text@@;
}

label.dim-label, .dim-label {
  color: @@text_muted@@;
}

.view, textview, listview, gridview, columnview {
  background-color: @@view_bg@@;
  color: @@text@@;
}

.navigation-sidebar, .sidebar, placessidebar {
  background-color: @@surface_bg@@;
  color: @@text@@;
}

.card, .boxed-list, .boxed-list > row {
  background-color: @@surface_bg@@;
  color: @@text@@;
}

popover, popover contents, .popover, dialog, messagedialog {
  background-color: @@surface_bg@@;
  color: @@text@@;
}

button, modelbutton {
  color: @@text@@;
}

button:disabled, entry:disabled {
  color: @@text_disabled@@;
}

button.suggested-action {
  color: @@accent_text@@;
  background-color: @@accent@@;
}

button.destructive-action {
  color: #FFFFFF;
  background-color: @@danger@@;
}

entry, spinbutton, dropdown, combobox {
  color: @@text@@;
  background-color: @@surface_bg@@;
  border-color: @@border_strong@@;
  caret-color: @@accent@@;
}

selection {
  color: @@accent_text@@;
  background-color: @@accent@@;
}

*:focus-visible {
  outline-color: @@focus@@;
}
