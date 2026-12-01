#!/usr/bin/env python3
"""Capa transparente a pantalla completa (debajo de wofi).
Cualquier clic sobre ella cierra wofi, es decir: clic fuera del menú = cerrar."""
import subprocess
import gi
gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gtk, Gdk, GtkLayerShell

def close(*_):
    subprocess.run(["pkill", "-x", "wofi"])
    Gtk.main_quit()

win = Gtk.Window()
GtkLayerShell.init_for_window(win)
GtkLayerShell.set_layer(win, GtkLayerShell.Layer.TOP)
GtkLayerShell.set_namespace(win, "wofi-backdrop")
for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
             GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
    GtkLayerShell.set_anchor(win, edge, True)
GtkLayerShell.set_exclusive_zone(win, -1)          # cubre también la barra
GtkLayerShell.set_keyboard_mode(win, GtkLayerShell.KeyboardMode.NONE)  # el teclado sigue en wofi

visual = win.get_screen().get_rgba_visual()
if visual:
    win.set_visual(visual)
win.set_app_paintable(True)
css = Gtk.CssProvider()
css.load_from_data(b"window { background-color: rgba(0,0,0,0.25); }")
Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), css,
                                         Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

win.add_events(Gdk.EventMask.BUTTON_PRESS_MASK)
win.connect("button-press-event", close)
win.connect("destroy", Gtk.main_quit)
win.show_all()
Gtk.main()
