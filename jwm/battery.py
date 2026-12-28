#!/usr/bin/python3
"""Plain-text battery and used/total memory, swallowed by the JWM tray."""
import os
import subprocess
import tkinter as tk

import psutil
from tkinter import font as tkfont

SCRIPT = os.path.expanduser("~/bin/get_battery_percent.py")
INTERVAL_MS = 5000

# className must match the <Swallow name="..."> in .jwmrc
root = tk.Tk(className="jwmbattery")
# Tk cannot parse the Xft-style *font from Xresources
root.option_add("*font", "TkDefaultFont", "interactive")
font = tkfont.Font(family="Terminess Nerd Font", size=12)
label = tk.Label(root, bg="#383c4a", fg="#FFFFFF",
                 font=font)
label.pack(expand=True, fill="both")


def update():
    try:
        out = subprocess.run([SCRIPT], capture_output=True, text=True,
                             timeout=10).stdout.strip()
        text = f"Bat: {round(float(out))}%"
    except (OSError, ValueError, subprocess.TimeoutExpired):
        text = "Bat: N/A"
    mem = psutil.virtual_memory()
    used = (mem.total - mem.available) / 1024**3
    total = mem.total / 1024**3
    label.config(text=f"{text}  Mem: {used:.1f}/{total:.1f}G")
    root.after(INTERVAL_MS, update)


update()
root.mainloop()
