/* IRIQODE GTK 4 theme.
 * Tokens are inlined by the build step. Keep text colors opaque.
 */
* { color: var(--text); font-size: 10pt; }

window, .background {
  background-color: var(--window_bg);
  color: var(--text);
}
label { color: var(--text); }
label.dim-label, .dim-label { color: var(--text_muted); }
link { color: var(--link); }
.view, textview, listview, gridview, columnview {
  background-color: var(--view_bg);
  color: var(--text);
}
headerbar, .titlebar {
  background-color: var(--header_bg);
  color: var(--text);
  border-bottom: 1px solid var(--border);
  box-shadow: none;
}
headerbar label, .titlebar label { color: var(--text); }
.navigation-sidebar, .sidebar, placessidebar {
  background-color: var(--surface_bg);
  color: var(--text);
}
toolbar, .toolbar { background-color: var(--panel_bg); color: var(--text); }

button {
  background-color: var(--surface_bg);
  color: var(--text);
  border: 1px solid var(--border);
  border-radius: 6px;
  box-shadow: none;
  padding: 4px 8px;
}
button:hover {
  background-color: var(--surface_hover);
  border-color: var(--border_strong);
}
button:active, button:checked {
  background-color: var(--surface_active);
  border-color: var(--border_strong);
}
button:disabled {
  background-color: var(--panel_bg);
  color: var(--text_disabled);
  border-color: var(--border_subtle);
}
button.suggested-action {
  background-color: var(--accent);
  color: var(--accent_text);
  border-color: var(--accent);
}
button.suggested-action:hover { background-color: var(--accent_hover); }
button.destructive-action {
  background-color: var(--danger);
  color: #FFFFFF;
  border-color: var(--danger);
}

entry, spinbutton, dropdown, combobox {
  background-color: var(--surface_bg);
  color: var(--text);
  border: 1px solid var(--border_strong);
  border-radius: 6px;
  min-height: 24px;
  padding: 3px 7px;
  caret-color: var(--accent);
  box-shadow: none;
}
entry:focus, spinbutton:focus, dropdown:focus, combobox:focus {
  border-color: var(--focus);
}
entry:disabled, spinbutton:disabled { color: var(--text_disabled); }
textview text selection, entry selection {
  background-color: var(--accent);
  color: var(--accent_text);
}

check, radio {
  background-color: var(--surface_bg);
  color: var(--text);
  border: 1px solid var(--border_strong);
}
check:checked, radio:checked {
  background-color: var(--accent);
  color: var(--accent_text);
  border-color: var(--accent);
}
switch {
  background-color: var(--surface_alt);
  border: 1px solid var(--border_strong);
}
switch:checked { background-color: var(--accent); border-color: var(--accent); }
switch slider { background-color: var(--text); border: 1px solid var(--border); }

scale trough, progressbar trough {
  background-color: var(--surface_alt);
  border: 1px solid var(--border_subtle);
  border-radius: 99px;
}
scale highlight, progressbar progress {
  background-color: var(--accent);
  border-radius: 99px;
}
scale slider { background-color: var(--text); border: 1px solid var(--border); }

scrollbar { background-color: transparent; }
scrollbar slider {
  background-color: var(--scrollbar);
  border-radius: 99px;
  min-width: 7px;
  min-height: 7px;
}
scrollbar slider:hover { background-color: var(--scrollbar_hover); }

popover, popover contents, menu {
  background-color: var(--surface_bg);
  color: var(--text);
  border: 1px solid var(--border);
  border-radius: 7px;
}
popover modelbutton, menuitem { color: var(--text); padding: 4px 8px; }
popover modelbutton:hover, menuitem:hover {
  background-color: var(--surface_hover);
  color: var(--text);
}
tooltip {
  background-color: var(--surface_bg);
  color: var(--text);
  border: 1px solid var(--border);
}
row:selected, listview row:selected, gridview child:selected, columnview row:selected {
  background-color: var(--selection_bg);
  color: var(--text);
}
*:focus { outline: 1px solid var(--focus); outline-offset: 1px; }
*:drop(active) { outline-color: var(--accent); }
