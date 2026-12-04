/* IRIQODE GTK 4 generated stylesheet. */
window, .background { background: @window_bg; color: @text; }
.view, textview text, listview, gridview { background: @view_bg; color: @text; }
headerbar, .titlebar { background: @header_bg; color: @text; border-bottom: 1px solid @border; box-shadow: none; }
.navigation-sidebar, .sidebar, placessidebar { background: @surface_bg; color: @text; }
toolbar, .toolbar { background: @panel_bg; color: @text; }
button { background: @surface_bg; color: @text; border: 1px solid @border; border-radius: 7px; box-shadow: none; padding: 6px 10px; }
button:hover { background: @surface_hover; border-color: @border_strong; }
button:active, button:checked { background: @surface_active; }
button:disabled { background: @panel_bg; color: @text_disabled; border-color: @border_subtle; }
button.suggested-action { background: @accent; color: @accent_text; border-color: @accent; }
button.suggested-action:hover { background: @accent_hover; }
button.destructive-action { background: @danger; color: #FFFFFF; }
entry, spinbutton, dropdown, combobox { background: @surface_bg; color: @text; border: 1px solid @border_strong; border-radius: 6px; caret-color: @accent; box-shadow: none; }
entry:focus, spinbutton:focus, dropdown:focus { border-color: @focus; }
check, radio { background: @surface_bg; color: @text; border: 1px solid @border_strong; }
check:checked, radio:checked { background: @accent; color: @accent_text; border-color: @accent; }
switch { background: @surface_alt; border: 1px solid @border_strong; }
switch:checked { background: @accent; border-color: @accent; }
switch slider { background: @text; }
scale trough, progressbar trough { background: @surface_alt; border-radius: 99px; }
scale highlight, progressbar progress { background: @accent; border-radius: 99px; }
scrollbar { background: transparent; }
scrollbar slider { background: @scrollbar; border-radius: 99px; min-width: 6px; min-height: 6px; }
scrollbar slider:hover { background: @scrollbar_hover; }
popover, popover contents, menu { background: @surface_bg; color: @text; border: 1px solid @border; border-radius: 8px; }
popover modelbutton:hover, menuitem:hover { background: @surface_hover; color: @text; }
tooltip { background: @surface_bg; color: @text; border: 1px solid @border; }
row:selected, listview row:selected, gridview child:selected { background: @selection_bg; color: @text; }
*:focus-visible { outline: 1px solid @focus; outline-offset: 1px; }
*:drop(active) { outline-color: @accent; }
