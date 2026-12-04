/* IRIQODE GTK 4 generated stylesheet. */
window, .background { background: var(--window_bg); color: var(--text); }
.view, textview text, listview, gridview { background: var(--view_bg); color: var(--text); }
headerbar, .titlebar { background: var(--header_bg); color: var(--text); border-bottom: 1px solid var(--border); box-shadow: none; }
.navigation-sidebar, .sidebar, placessidebar { background: var(--surface_bg); color: var(--text); }
toolbar, .toolbar { background: var(--panel_bg); color: var(--text); }
button { background: var(--surface_bg); color: var(--text); border: 1px solid var(--border); border-radius: 7px; box-shadow: none; padding: 6px 10px; }
button:hover { background: var(--surface_hover); border-color: var(--border_strong); }
button:active, button:checked { background: var(--surface_active); }
button:disabled { background: var(--panel_bg); color: var(--text_disabled); border-color: var(--border_subtle); }
button.suggested-action { background: var(--accent); color: var(--accent_text); border-color: var(--accent); }
button.suggested-action:hover { background: var(--accent_hover); }
button.destructive-action { background: var(--danger); color: #FFFFFF; }
entry, spinbutton, dropdown, combobox { background: var(--surface_bg); color: var(--text); border: 1px solid var(--border_strong); border-radius: 6px; caret-color: var(--accent); box-shadow: none; }
entry:focus, spinbutton:focus, dropdown:focus { border-color: var(--focus); }
check, radio { background: var(--surface_bg); color: var(--text); border: 1px solid var(--border_strong); }
check:checked, radio:checked { background: var(--accent); color: var(--accent_text); border-color: var(--accent); }
switch { background: var(--surface_alt); border: 1px solid var(--border_strong); }
switch:checked { background: var(--accent); border-color: var(--accent); }
switch slider { background: var(--text); }
scale trough, progressbar trough { background: var(--surface_alt); border-radius: 99px; }
scale highlight, progressbar progress { background: var(--accent); border-radius: 99px; }
scrollbar { background: transparent; }
scrollbar slider { background: var(--scrollbar); border-radius: 99px; min-width: 6px; min-height: 6px; }
scrollbar slider:hover { background: var(--scrollbar_hover); }
popover, popover contents, menu { background: var(--surface_bg); color: var(--text); border: 1px solid var(--border); border-radius: 8px; }
popover modelbutton:hover, menuitem:hover { background: var(--surface_hover); color: var(--text); }
tooltip { background: var(--surface_bg); color: var(--text); border: 1px solid var(--border); }
row:selected, listview row:selected, gridview child:selected { background: var(--selection_bg); color: var(--text); }
*:focus-visible { outline: 1px solid var(--focus); outline-offset: 1px; }
*:drop(active) { outline-color: var(--accent); }
