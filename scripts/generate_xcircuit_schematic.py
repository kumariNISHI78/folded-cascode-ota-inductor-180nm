"""
Generate an XCircuit-style schematic matching the user's inductor-feedback
differential OTA topology (without balun or voltage sources) on an authentic
XCircuit white canvas with light-gray grid, warm origin crosshairs, and red
snap dots.

Outputs (saved in OTA_figures/):
  - OTA_Schematic_XCircuit.png (600 DPI)
  - OTA_Schematic_XCircuit.pdf (vector PDF)
  - OTA_Schematic_XCircuit.svg (vector SVG)
  - OTA_Schematic_XCircuit.eps (XCircuit-style PostScript/EPS)
"""

import os
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Polygon, Arc


# ---------------------------------------------------------------------------
# Styling constants (authentic XCircuit look)
# ---------------------------------------------------------------------------
LW_WIRE     = 2.0
LW_SYM      = 2.25
LW_THIN     = 1.65
COLOR       = "#000000"
FONT_FAMILY = "STIXGeneral"

# Exact XCircuit canvas colors sampled from user's XCircuit screenshot
XC_BG       = "#FFFFFF"
XC_GRID     = "#F0F0F0"
XC_ORIGIN   = "#FAEBD8"
XC_RED_DOT  = "#FE5555"

plt.rcParams["mathtext.fontset"] = "stix"
plt.rcParams["font.family"] = "STIXGeneral"


def draw_xcircuit_background(ax, xmin, xmax, ymin, ymax, grid_step=0.5, dot_step=0.25):
    """Draw authentic XCircuit canvas: white background, light grid, warm axes, red snap dots."""
    # Warm origin crosshairs
    ax.axvline(6.0, color=XC_ORIGIN, linewidth=1.0, zorder=0)
    ax.axhline(3.0, color=XC_ORIGIN, linewidth=1.0, zorder=0)

    # Light-gray grid lines
    gx = np.arange(np.floor(xmin / grid_step) * grid_step, xmax + 1e-6, grid_step)
    gy = np.arange(np.floor(ymin / grid_step) * grid_step, ymax + 1e-6, grid_step)
    for x in gx:
        ax.axvline(x, color=XC_GRID, linewidth=0.75, zorder=0)
    for y in gy:
        ax.axhline(y, color=XC_GRID, linewidth=0.75, zorder=0)

    # Tiny red XCircuit snap dots
    dx = np.arange(np.floor(xmin / dot_step) * dot_step, xmax + 1e-6, dot_step)
    dy = np.arange(np.floor(ymin / dot_step) * dot_step, ymax + 1e-6, dot_step)
    DX, DY = np.meshgrid(dx, dy)
    ax.scatter(DX.ravel(), DY.ravel(), s=1.4, c=XC_RED_DOT, marker="s",
               linewidths=0, zorder=1)


def draw_wire(ax, pts, lw=LW_WIRE, zorder=3):
    xs, ys = zip(*pts)
    ax.plot(xs, ys, color=COLOR, linewidth=lw, solid_capstyle="round",
            solid_joinstyle="round", zorder=zorder)


def draw_junction(ax, x, y, r=0.075):
    ax.add_patch(Circle((x, y), r, facecolor=COLOR, edgecolor=COLOR, zorder=6))


def draw_pin_circle(ax, x, y, r=0.085):
    ax.add_patch(Circle((x, y), r, facecolor="white", edgecolor=COLOR,
                        linewidth=LW_SYM * 0.9, zorder=6))


def draw_capacitor_h(ax, x_center, y, gap=0.22, plate_h=0.68, label=None):
    """Horizontal parallel-plate capacitor centered at (x_center, y)."""
    xl = x_center - gap / 2.0
    xr = x_center + gap / 2.0
    draw_wire(ax, [(xl, y - plate_h / 2.0), (xl, y + plate_h / 2.0)], lw=LW_SYM * 1.1, zorder=4)
    draw_wire(ax, [(xr, y - plate_h / 2.0), (xr, y + plate_h / 2.0)], lw=LW_SYM * 1.1, zorder=4)
    if label:
        ax.text(x_center, y + plate_h / 2.0 + 0.14, label, fontsize=15,
                ha="center", va="bottom", color=COLOR, family=FONT_FAMILY, zorder=6)
    return xl, xr


def draw_inductor_h(ax, x1, x2, y, lobes=4, lobe_r=0.20, up=True, label=None):
    """Horizontal XCircuit-style semicircular-loop inductor."""
    total_w = 2.0 * lobes * lobe_r
    xm = 0.5 * (x1 + x2)
    bx1 = xm - total_w / 2.0
    bx2 = xm + total_w / 2.0
    draw_wire(ax, [(x1, y), (bx1, y)], zorder=3)
    draw_wire(ax, [(bx2, y), (x2, y)], zorder=3)
    theta1, theta2 = (0, 180) if up else (180, 360)
    for i in range(lobes):
        cx = bx1 + (2 * i + 1) * lobe_r
        arc = Arc((cx, y), width=2 * lobe_r, height=2 * lobe_r * 1.15,
                  angle=0, theta1=theta1, theta2=theta2,
                  color=COLOR, linewidth=LW_SYM, zorder=4)
        ax.add_patch(arc)
    if label:
        if up:
            ax.text(xm, y + lobe_r * 1.15 + 0.14, label, fontsize=15,
                    ha="center", va="bottom", color=COLOR, family=FONT_FAMILY, zorder=6)
        else:
            ax.text(xm, y - lobe_r * 1.15 - 0.16, label, fontsize=15,
                    ha="center", va="top", color=COLOR, family=FONT_FAMILY, zorder=6)


def build_schematic(out_dir):
    xmin, xmax = 0.0, 11.5
    ymin, ymax = 0.0, 6.0

    fig, ax = plt.subplots(figsize=(10.5, 5.5), dpi=150)
    fig.patch.set_facecolor(XC_BG)
    ax.set_facecolor(XC_BG)

    # XCircuit grid + snap dots background
    draw_xcircuit_background(ax, xmin, xmax, ymin, ymax, grid_step=0.5, dot_step=0.25)

    # -----------------------------------------------------------------------
    # Core Circuit Coordinates (aligned to 0.25 snap grid)
    # -----------------------------------------------------------------------
    x_in_pin  = 1.25
    x_cap     = 2.75
    x_fb_in   = 4.25
    x_ota_l   = 5.25
    x_ota_r   = 8.00
    x_fb_out  = 9.00
    x_out_pin = 10.25

    y_mid     = 3.00
    y_in_p    = 3.75
    y_in_n    = 2.25
    y_out_p   = 3.50
    y_out_n   = 2.50
    y_fb_top  = 5.00
    y_fb_bot  = 1.00

    # 1) Input pins + AC-coupling capacitors C0, C1
    c0_l, c0_r = draw_capacitor_h(ax, x_cap, y_in_p, gap=0.20, plate_h=0.64, label=r"$C_0$")
    c1_l, c1_r = draw_capacitor_h(ax, x_cap, y_in_n, gap=0.20, plate_h=0.64, label=r"$C_1$")

    draw_wire(ax, [(x_in_pin, y_in_p), (c0_l, y_in_p)])
    draw_wire(ax, [(x_in_pin, y_in_n), (c1_l, y_in_n)])
    draw_wire(ax, [(c0_r, y_in_p), (x_ota_l, y_in_p)])
    draw_wire(ax, [(c1_r, y_in_n), (x_ota_l, y_in_n)])

    draw_pin_circle(ax, x_in_pin, y_in_p)
    draw_pin_circle(ax, x_in_pin, y_in_n)
    ax.text(x_in_pin - 0.18, y_in_p, r"$V_{\mathrm{in}+}$", fontsize=15,
            ha="right", va="center", color=COLOR, family=FONT_FAMILY, zorder=6)
    ax.text(x_in_pin - 0.18, y_in_n, r"$V_{\mathrm{in}-}$", fontsize=15,
            ha="right", va="center", color=COLOR, family=FONT_FAMILY, zorder=6)

    # 2) Differential OTA / Op-Amp Triangle
    y_ota_top = 4.50
    y_ota_bot = 1.50
    tri = Polygon([(x_ota_l, y_ota_bot), (x_ota_l, y_ota_top), (x_ota_r, y_mid)],
                  closed=True, facecolor="white", edgecolor=COLOR,
                  linewidth=LW_SYM * 1.05, zorder=4)
    ax.add_patch(tri)

    # Input polarity signs (+ top, - bottom) inside triangle
    s_in = 0.10
    x_pol_in = x_ota_l + 0.28
    draw_wire(ax, [(x_pol_in - s_in, y_in_p), (x_pol_in + s_in, y_in_p)], lw=LW_THIN, zorder=6)
    draw_wire(ax, [(x_pol_in, y_in_p - s_in), (x_pol_in, y_in_p + s_in)], lw=LW_THIN, zorder=6)
    draw_wire(ax, [(x_pol_in - s_in, y_in_n), (x_pol_in + s_in, y_in_n)], lw=LW_THIN, zorder=6)

    ax.text(x_ota_l + 1.10, y_mid, "OTA", fontsize=15, fontweight="bold",
            ha="center", va="center", color=COLOR, family=FONT_FAMILY, zorder=6)

    # 3) Differential Output Lines exiting slanted triangle edges
    x_exit = x_ota_l + (y_ota_top - y_out_p) * ((x_ota_r - x_ota_l) / (y_ota_top - y_mid))
    s_out = 0.085
    x_pol_out = x_exit - 0.42
    draw_wire(ax, [(x_pol_out - s_out, y_out_p), (x_pol_out + s_out, y_out_p)], lw=LW_THIN, zorder=6)
    draw_wire(ax, [(x_pol_out, y_out_p - s_out), (x_pol_out, y_out_p + s_out)], lw=LW_THIN, zorder=6)
    draw_wire(ax, [(x_pol_out - s_out, y_out_n), (x_pol_out + s_out, y_out_n)], lw=LW_THIN, zorder=6)

    draw_wire(ax, [(x_exit, y_out_p), (x_out_pin, y_out_p)])
    draw_wire(ax, [(x_exit, y_out_n), (x_out_pin, y_out_n)])
    draw_pin_circle(ax, x_out_pin, y_out_p)
    draw_pin_circle(ax, x_out_pin, y_out_n)
    ax.text(x_out_pin + 0.18, y_out_p, r"$V_{\mathrm{out}+}$", fontsize=15,
            ha="left", va="center", color=COLOR, family=FONT_FAMILY, zorder=6)
    ax.text(x_out_pin + 0.18, y_out_n, r"$V_{\mathrm{out}-}$", fontsize=15,
            ha="left", va="center", color=COLOR, family=FONT_FAMILY, zorder=6)

    # 4) Inductor Feedback Loops L0 (top) and L1 (bottom)
    draw_junction(ax, x_fb_in, y_in_p)
    draw_junction(ax, x_fb_out, y_out_p)
    draw_wire(ax, [(x_fb_in, y_in_p), (x_fb_in, y_fb_top), (5.75, y_fb_top)])
    draw_inductor_h(ax, 5.75, 7.50, y_fb_top, lobes=4, lobe_r=0.20, up=True, label=r"$L_0$")
    draw_wire(ax, [(7.50, y_fb_top), (x_fb_out, y_fb_top), (x_fb_out, y_out_p)])

    draw_junction(ax, x_fb_in, y_in_n)
    draw_junction(ax, x_fb_out, y_out_n)
    draw_wire(ax, [(x_fb_in, y_in_n), (x_fb_in, y_fb_bot), (5.75, y_fb_bot)])
    draw_inductor_h(ax, 5.75, 7.50, y_fb_bot, lobes=4, lobe_r=0.20, up=False, label=r"$L_1$")
    draw_wire(ax, [(7.50, y_fb_bot), (x_fb_out, y_fb_bot), (x_fb_out, y_out_n)])

    ax.set_xlim(xmin, xmax)
    ax.set_ylim(ymin, ymax)
    ax.set_aspect("equal")
    ax.axis("off")
    plt.tight_layout(pad=0.05)

    os.makedirs(out_dir, exist_ok=True)
    base = os.path.join(out_dir, "OTA_Schematic_XCircuit")
    fig.savefig(base + ".png", dpi=600, bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    fig.savefig(base + ".pdf", bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    fig.savefig(base + ".svg", bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    fig.savefig(base + ".eps", bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    plt.close(fig)
    print("Saved XCircuit-style schematic to:", base + ".{png,pdf,svg,eps}")


if __name__ == "__main__":
    target_dir = r"C:\Users\Nishi Kumari\Desktop\analog_project_csvfiles\OTA_figures"
    build_schematic(target_dir)
