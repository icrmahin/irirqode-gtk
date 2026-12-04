@import url("colors.css");

/* IRIQODE GTK 3 theme.
 * Keep foregrounds opaque; GTK 3's color parser differs from browser CSS.
 */
* {
  color: @text;
  font-size: 10pt;
  background-clip: padding-box;
  -GtkWidget-focus-line-width: 2;
  -GtkWidget-focus-padding: 2;
}

window, dialog, messagedialog, .background {
  background-color: @window_bg;
  color: @text;
}

label, .label { color: @text; }
label.dim-label, .dim-label { color: @text_muted; }
link, *:link { color: @link; }
link:visited, *:visited { color: @info; }

.view, textview text, treeview.view, iconview.view, flowbox {
  background-color: @view_bg;
  color: @text;
}

headerbar, .titlebar, .toolbar, menubar, .primary-toolbar {
  background-color: @header_bg;
  color: @text;
  border-color: @border;
  box-shadow: none;
}

headerbar label, .titlebar label { color: @text; }
.sidebar, .sidebar.view, placessidebar {
  background-color: @surface_bg;
  color: @text;
}

notebook > header {
  background-color: @panel_bg;
  border-color: @border;
}
notebook > header tab {
  background-color: @panel_bg;
  color: @text_secondary;
  border: 1px solid transparent;
  padding: 5px 8px;
}
notebook > header tab:checked {
  background-color: @window_bg;
  color: @text;
  border-color: @border @border @window_bg;
}
notebook > stack { background-color: @window_bg; }

button, .button {
  background-image: none;
  background-color: @surface_bg;
  color: @text;
  border: 1px solid @border;
  border-radius: 6px;
  box-shadow: none;
  text-shadow: none;
  padding: 4px 8px;
}
button:hover, .button:hover {
  background-color: @surface_hover;
  border-color: @border_strong;
}
button:active, button:checked, .button:active, .button:checked {
  background-color: @surface_active;
  border-color: @border_strong;
}
button:disabled, .button:disabled {
  color: @text_disabled;
  background-color: @panel_bg;
  border-color: @border_subtle;
}
button.suggested-action, .suggested-action {
  background-color: @accent;
  color: @accent_text;
  border-color: @accent;
}
button.suggested-action:hover, .suggested-action:hover {
  background-color: @accent_hover;
}
button.destructive-action, .destructive-action {
  background-color: @danger;
  color: #FFFFFF;
  border-color: @danger;
}

entry, spinbutton, combobox, .linked entry, .linked spinbutton {
  background-color: @surface_bg;
  color: @text;
  border: 1px solid @border_strong;
  border-radius: 6px;
  min-height: 24px;
  padding: 3px 7px;
  caret-color: @accent;
  box-shadow: none;
}
entry:focus, spinbutton:focus, combobox:focus {
  border-color: @focus;
}
entry:disabled, spinbutton:disabled {
  color: @text_disabled;
  background-color: @panel_bg;
}
entry selection, textview text selection {
  background-color: @accent;
  color: @accent_text;
}

check, radio {
  color: @text;
  background-color: @surface_bg;
  border: 1px solid @border_strong;
}
check:checked, radio:checked {
  color: @accent_text;
  background-color: @accent;
  border-color: @accent;
}

switch {
  color: @text;
  background-color: @surface_alt;
  border: 1px solid @border_strong;
}
switch:checked {
  background-color: @accent;
  border-color: @accent;
}
switch slider {
  background-color: @text;
  border: 1px solid @border;
}

scale trough, progressbar trough {
  background-color: @surface_alt;
  border: 1px solid @border_subtle;
  border-radius: 99px;
}
scale highlight, progressbar progress {
  background-color: @accent;
  border-radius: 99px;
}
scale slider {
  background-color: @text;
  border: 1px solid @border;
}

scrollbar trough { background-color: transparent; }
scrollbar slider {
  background-color: @scrollbar;
  border-radius: 99px;
  min-width: 7px;
  min-height: 7px;
}
scrollbar slider:hover { background-color: @scrollbar_hover; }

menu, .menu, .context-menu, popover, .popover {
  background-color: @surface_bg;
  color: @text;
  border: 1px solid @border;
  border-radius: 7px;
}
menuitem, .menuitem { color: @text; padding: 4px 8px; }
menuitem:hover, .menuitem:hover {
  background-color: @surface_hover;
  color: @text;
}

tooltip {
  background-color: @surface_bg;
  color: @text;
  border: 1px solid @border;
  border-radius: 5px;
}
treeview.view:selected, row:selected, .view:selected {
  background-color: @selection_bg;
  color: @text;
}
*:drop(active) { border-color: @accent; }
