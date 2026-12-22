"""
Generate an XCircuit-style complete transistor-level schematic of the
Folded-Cascode OTA (Bias Generator + Differential Folded-Cascode Core + CMFB)
using clean analog MOSFET symbols, minimal labels, no voltage sources, and
the exact XCircuit white/grid/red-snap-dot canvas background.

Outputs (saved in OTA_figures/):
  - OTA_Complete_XCircuit.png (600 DPI)
  - OTA_Complete_XCircuit.pdf (vector PDF)
  - OTA_Complete_XCircuit.svg (vector SVG)
  - OTA_Complete_XCircuit.eps (vector EPS)
"""

import os
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Polygon


# ---------------------------------------------------------------------------
# Styling constants (authentic XCircuit look)
# ---------------------------------------------------------------------------
LW_WIRE     = 1.65
LW_SYM      = 1.95
LW_CH       = 2.15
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
    ax.axvline(14.0, color=XC_ORIGIN, linewidth=1.0, zorder=0)
    ax.axhline(5.5, color=XC_ORIGIN, linewidth=1.0, zorder=0)

    gx = np.arange(np.floor(xmin / grid_step) * grid_step, xmax + 1e-6, grid_step)
    gy = np.arange(np.floor(ymin / grid_step) * grid_step, ymax + 1e-6, grid_step)
    for x in gx:
        ax.axvline(x, color=XC_GRID, linewidth=0.7, zorder=0)
    for y in gy:
        ax.axhline(y, color=XC_GRID, linewidth=0.7, zorder=0)

    dx = np.arange(np.floor(xmin / dot_step) * dot_step, xmax + 1e-6, dot_step)
    dy = np.arange(np.floor(ymin / dot_step) * dot_step, ymax + 1e-6, dot_step)
    DX, DY = np.meshgrid(dx, dy)
    ax.scatter(DX.ravel(), DY.ravel(), s=1.1, c=XC_RED_DOT, marker="s",
               linewidths=0, zorder=1)


def draw_wire(ax, pts, lw=LW_WIRE, zorder=3):
    xs, ys = zip(*pts)
    ax.plot(xs, ys, color=COLOR, linewidth=lw, solid_capstyle="round",
            solid_joinstyle="round", zorder=zorder)


def draw_junction(ax, x, y, r=0.068):
    ax.add_patch(Circle((x, y), r, facecolor=COLOR, edgecolor=COLOR, zorder=7))


def draw_pin_circle(ax, x, y, r=0.078):
    ax.add_patch(Circle((x, y), r, facecolor="white", edgecolor=COLOR,
                        linewidth=LW_SYM * 0.9, zorder=7))


def draw_ground(ax, x, y, stem=0.22):
    """Classic XCircuit 3-bar stepped ground symbol."""
    draw_wire(ax, [(x, y), (x, y - stem)])
    for half_w, dy in [(0.28, 0.0), (0.18, -0.11), (0.08, -0.22)]:
        draw_wire(ax, [(x - half_w, y - stem + dy),
                       (x + half_w, y - stem + dy)], lw=LW_SYM)


def draw_vdd_bar(ax, x, y, label=r"$V_{\mathrm{DD}}$", stem=0.24, label_pos="top"):
    """Classic T-bar power supply symbol."""
    draw_wire(ax, [(x, y), (x, y + stem)])
    draw_wire(ax, [(x - 0.26, y + stem), (x + 0.26, y + stem)], lw=LW_SYM)
    if label:
        if label_pos == "top":
            ax.text(x, y + stem + 0.10, label, fontsize=12.5, fontweight="bold",
                    ha="center", va="bottom", color=COLOR, family=FONT_FAMILY, zorder=7)
        else:
            ax.text(x - 0.32, y + stem, label, fontsize=11.5, fontweight="bold",
                    ha="right", va="center", color=COLOR, family=FONT_FAMILY, zorder=7)


def draw_capacitor_v(ax, x, y_center, gap=0.16, plate_w=0.44, label=None, label_pos="right"):
    """Vertical parallel-plate capacitor centered at (x, y_center)."""
    yt = y_center + gap / 2.0
    yb = y_center - gap / 2.0
    draw_wire(ax, [(x - plate_w / 2.0, yt), (x + plate_w / 2.0, yt)], lw=LW_SYM * 1.1, zorder=4)
    draw_wire(ax, [(x - plate_w / 2.0, yb), (x + plate_w / 2.0, yb)], lw=LW_SYM * 1.1, zorder=4)
    if label:
        if label_pos == "right":
            ax.text(x + plate_w / 2.0 + 0.10, y_center, label, fontsize=12,
                    ha="left", va="center", color=COLOR, family=FONT_FAMILY, zorder=7)
        else:
            ax.text(x - plate_w / 2.0 - 0.10, y_center, label, fontsize=12,
                    ha="right", va="center", color=COLOR, family=FONT_FAMILY, zorder=7)
    return yt, yb


def draw_arrow_h(ax, x_tip, y, pointing_right=True, length=0.14, half_h=0.07):
    """Small crisp solid arrowhead along a horizontal MOSFET source tap."""
    dx = -length if pointing_right else length
    pts = [(x_tip, y), (x_tip + dx, y + half_h), (x_tip + dx, y - half_h)]
    ax.add_patch(Polygon(pts, closed=True, facecolor=COLOR, edgecolor=COLOR,
                         linewidth=0.6, zorder=6))


def draw_mosfet(ax, x_ds, y_center, mtype="nmos", gate_side="left",
                label=None, label_side=None, label_dy=0.0):
    """
    Draw a clean 3-terminal analog MOSFET symbol aligned with drain/source at x_ds.
    y_top = y_center + 0.50, y_bot = y_center - 0.50 (total span 1.00).
    NMOS: source at bottom, outward arrow on source tap.
    PMOS: source at top, gate inversion bubble, inward arrow on source tap.
    Returns (x_gate_pin, y_center, y_top, y_bot).
    """
    s = 1.0 if gate_side == "left" else -1.0
    y_top = y_center + 0.50
    y_bot = y_center - 0.50
    y_ch_t = y_center + 0.28
    y_ch_b = y_center - 0.28

    x_ch = x_ds - s * 0.28
    x_gate_bar = x_ch - s * 0.12
    x_gate_pin = x_gate_bar - s * 0.35

    # Channel bar
    draw_wire(ax, [(x_ch, y_ch_b - 0.04), (x_ch, y_ch_t + 0.04)], lw=LW_CH, zorder=4)
    # Top and bottom L-taps to x_ds
    draw_wire(ax, [(x_ch, y_ch_t), (x_ds, y_ch_t), (x_ds, y_top)], lw=LW_WIRE, zorder=4)
    draw_wire(ax, [(x_ch, y_ch_b), (x_ds, y_ch_b), (x_ds, y_bot)], lw=LW_WIRE, zorder=4)
    # Gate bar
    draw_wire(ax, [(x_gate_bar, y_ch_b + 0.03), (x_gate_bar, y_ch_t - 0.03)], lw=LW_CH, zorder=4)

    if mtype == "pmos":
        r_bub = 0.065
        xb = x_gate_bar - s * r_bub
        ax.add_patch(Circle((xb, y_center), r_bub, facecolor="white", edgecolor=COLOR,
                            linewidth=LW_SYM * 0.85, zorder=5))
        draw_wire(ax, [(xb - s * r_bub, y_center), (x_gate_pin, y_center)], lw=LW_WIRE, zorder=4)
        draw_arrow_h(ax, x_ch + s * 0.04, y_ch_t, pointing_right=(s < 0))
    else:
        draw_wire(ax, [(x_gate_bar, y_center), (x_gate_pin, y_center)], lw=LW_WIRE, zorder=4)
        draw_arrow_h(ax, x_ds - s * 0.03, y_ch_b, pointing_right=(s > 0))

    if label:
        if label_side is None:
            label_side = "right" if gate_side == "left" else "left"
        if label_side == "right":
            ax.text(max(x_ds, x_ch) + 0.12, y_center + label_dy, label, fontsize=11.5,
                    ha="left", va="center", color=COLOR, family=FONT_FAMILY, zorder=7)
        else:
            ax.text(min(x_ds, x_ch) - 0.12, y_center + label_dy, label, fontsize=11.5,
                    ha="right", va="center", color=COLOR, family=FONT_FAMILY, zorder=7)

    return x_gate_pin, y_center, y_top, y_bot


def build_complete_ota(out_dir):
    xmin, xmax = 0.0, 28.5
    ymin, ymax = 0.0, 11.25

    fig, ax = plt.subplots(figsize=(17.5, 6.9), dpi=150)
    fig.patch.set_facecolor(XC_BG)
    ax.set_facecolor(XC_BG)

    draw_xcircuit_background(ax, xmin, xmax, ymin, ymax, grid_step=0.5, dot_step=0.25)

    # =======================================================================
    # BLOCK 1 (LEFT): BIAS GENERATOR (M1 - M6)
    # =======================================================================
    x_b1, x_b2, x_b3 = 1.75, 4.00, 6.50
    y_b_top = 8.25
    y_b_bot = 2.75
    y_b_p   = 6.75
    y_b_n   = 4.25

    draw_wire(ax, [(x_b1, y_b_top), (x_b3, y_b_top)])
    draw_wire(ax, [(x_b1, y_b_bot), (x_b3, y_b_bot)])
    draw_vdd_bar(ax, x_b2, y_b_top, r"$V_{\mathrm{DD}}$")
    draw_ground(ax, x_b2, y_b_bot)
    draw_junction(ax, x_b2, y_b_top)
    draw_junction(ax, x_b2, y_b_bot)

    # Branch 1: M1 (PMOS diode) + M2 (NMOS diode) -> Vn
    g1, _, yt1, yb1 = draw_mosfet(ax, x_b1, y_b_p, "pmos", "left", label=r"$M_1$")
    g2, _, yt2, yb2 = draw_mosfet(ax, x_b1, y_b_n, "nmos", "left", label=r"$M_2$")
    draw_wire(ax, [(x_b1, y_b_top), (x_b1, yt1)])
    draw_wire(ax, [(x_b1, yb1), (x_b1, yt2)])
    draw_wire(ax, [(x_b1, yb2), (x_b1, y_b_bot)])
    y_vn_b = 5.50
    draw_wire(ax, [(g1, y_b_p), (g1, y_vn_b), (x_b1, y_vn_b)])
    draw_wire(ax, [(g2, y_b_n), (g2, y_vn_b)])
    draw_junction(ax, x_b1, y_vn_b)
    draw_junction(ax, g1, y_vn_b)
    ax.text(g1 - 0.12, y_vn_b, r"$V_n$", fontsize=12, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Branch 2: M3 (PMOS diode -> pbias1) + M4 (NMOS, gate=Vn)
    g3, _, yt3, yb3 = draw_mosfet(ax, x_b2, y_b_p, "pmos", "left", label=r"$M_3$", label_dy=0.18)
    g4, _, yt4, yb4 = draw_mosfet(ax, x_b2, y_b_n, "nmos", "left", label=r"$M_4$")
    draw_wire(ax, [(x_b2, y_b_top), (x_b2, yt3)])
    draw_wire(ax, [(x_b2, yb3), (x_b2, yt4)])
    draw_wire(ax, [(x_b2, yb4), (x_b2, y_b_bot)])
    y_pb_b = 5.50
    draw_wire(ax, [(g3, y_b_p), (g3, y_pb_b), (x_b2, y_pb_b)])
    draw_junction(ax, x_b2, y_pb_b)
    ax.text(x_b2 + 0.12, 5.38, r"$p_{\mathrm{bias1}}$", fontsize=11.5, ha="left", va="top",
            color=COLOR, family=FONT_FAMILY, zorder=7)
    draw_wire(ax, [(g4, y_b_n), (g4 - 0.35, y_b_n)])
    ax.text(g4 - 0.42, y_b_n, r"$V_n$", fontsize=12, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Branch 3: M5 (PMOS, gate=pbias1) + M6 (NMOS diode -> nbias1)
    g5, _, yt5, yb5 = draw_mosfet(ax, x_b3, y_b_p, "pmos", "left", label=r"$M_5$")
    g6, _, yt6, yb6 = draw_mosfet(ax, x_b3, y_b_n, "nmos", "left", label=r"$M_6$")
    draw_wire(ax, [(x_b3, y_b_top), (x_b3, yt5)])
    draw_wire(ax, [(x_b3, yb5), (x_b3, yt6)])
    draw_wire(ax, [(x_b3, yb6), (x_b3, y_b_bot)])
    draw_wire(ax, [(g5, y_b_p), (g5 - 0.35, y_b_p)])
    ax.text(g5 - 0.42, y_b_p, r"$p_{\mathrm{bias1}}$", fontsize=11.5, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)
    y_nb1_b = 5.50
    draw_wire(ax, [(g6, y_b_n), (g6, y_nb1_b), (x_b3, y_nb1_b)])
    draw_junction(ax, x_b3, y_nb1_b)
    ax.text(x_b3 + 0.12, y_nb1_b, r"$n_{\mathrm{bias1}}$", fontsize=11.5, ha="left", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # =======================================================================
    # BLOCK 2 (CENTER): FOLDED-CASCODE OTA CORE (M7 - M19, C1, C2)
    # =======================================================================
    x_dp_l   = 8.75
    x_dp_r   = 10.25
    x_tail   = 9.50
    x_fc_l   = 13.75
    x_fc_r   = 18.25
    x_mid_fc = 0.5 * (x_fc_l + x_fc_r)   # 16.00

    y_ota_vdd = 9.50
    y_ota_gnd = 1.25
    y_out     = 5.00

    # Rails for Folded-Cascode Core
    draw_wire(ax, [(x_fc_l, y_ota_vdd), (x_fc_r, y_ota_vdd)])
    draw_wire(ax, [(x_fc_l, y_ota_gnd), (x_fc_r, y_ota_gnd)])
    draw_vdd_bar(ax, x_mid_fc, y_ota_vdd, r"$V_{\mathrm{DD}}$")
    draw_ground(ax, x_mid_fc, y_ota_gnd)
    draw_junction(ax, x_mid_fc, y_ota_vdd)
    draw_junction(ax, x_mid_fc, y_ota_gnd)

    # Differential input pair M7, M8 + tail M9
    y_dp = 4.50
    g7, _, yt7, yb7 = draw_mosfet(ax, x_dp_l, y_dp, "nmos", "left", label=r"$M_7$", label_side="right")
    g8, _, yt8, yb8 = draw_mosfet(ax, x_dp_r, y_dp, "nmos", "right", label=r"$M_8$", label_side="left")
    draw_wire(ax, [(x_dp_l, yb7), (x_dp_l, 3.50), (x_dp_r, 3.50), (x_dp_r, yb8)])
    draw_junction(ax, x_tail, 3.50)

    g9, _, yt9, yb9 = draw_mosfet(ax, x_tail, 2.50, "nmos", "left", label=r"$M_9$")
    draw_wire(ax, [(x_tail, 3.50), (x_tail, yt9)])
    draw_wire(ax, [(x_tail, yb9), (x_tail, 1.75)])
    draw_ground(ax, x_tail, 1.75)
    draw_wire(ax, [(g9, 2.50), (g9 - 0.45, 2.50)])
    ax.text(g9 - 0.52, 2.50, r"$V_n$", fontsize=12, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Input pins Vin+, Vin- (plenty of clear space before M18 / M14)
    draw_wire(ax, [(g7, y_dp), (g7 - 0.50, y_dp)])
    draw_pin_circle(ax, g7 - 0.50, y_dp)
    ax.text(g7 - 0.64, y_dp, r"$V_{\mathrm{in}+}$", fontsize=12.5, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    draw_wire(ax, [(g8, y_dp), (g8 + 0.35, y_dp)])
    draw_pin_circle(ax, g8 + 0.35, y_dp)
    ax.text(g8 + 0.46, y_dp, r"$V_{\mathrm{in}-}$", fontsize=12.5, ha="left", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Folding drains from M7, M8 up to folding nodes on M10/M12 and M11/M13
    draw_wire(ax, [(x_dp_l, yt7), (x_dp_l, 8.00), (x_fc_l, 8.00)])
    draw_junction(ax, x_fc_l, 8.00)
    draw_wire(ax, [(x_dp_r, yt8), (x_dp_r, 7.50), (x_fc_r, 7.50)])
    draw_junction(ax, x_fc_r, 7.50)

    # Top PMOS current sources M10, M11 (pbias1)
    y_pm_top = 8.75
    g10, _, yt10, yb10 = draw_mosfet(ax, x_fc_l, y_pm_top, "pmos", "right", label=r"$M_{10}$", label_side="left")
    g11, _, yt11, yb11 = draw_mosfet(ax, x_fc_r, y_pm_top, "pmos", "left", label=r"$M_{11}$", label_side="right")
    draw_wire(ax, [(x_fc_l, y_ota_vdd), (x_fc_l, yt10)])
    draw_wire(ax, [(x_fc_r, y_ota_vdd), (x_fc_r, yt11)])
    draw_wire(ax, [(g10, y_pm_top), (g11, y_pm_top)])
    ax.text(x_mid_fc, y_pm_top + 0.14, r"$p_{\mathrm{bias1}}$", fontsize=12, ha="center", va="bottom",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # PMOS cascode M12, M13 (Vn) at y = 6.75 (clearly separated from C1/C2 GND!)
    y_pm_cas = 6.75
    g12, _, yt12, yb12 = draw_mosfet(ax, x_fc_l, y_pm_cas, "pmos", "right", label=r"$M_{12}$", label_side="left")
    g13, _, yt13, yb13 = draw_mosfet(ax, x_fc_r, y_pm_cas, "pmos", "left", label=r"$M_{13}$", label_side="right")
    draw_wire(ax, [(x_fc_l, yb10), (x_fc_l, yt12)])
    draw_wire(ax, [(x_fc_r, yb11), (x_fc_r, yt13)])
    draw_wire(ax, [(g12, y_pm_cas), (g13, y_pm_cas)])
    ax.text(x_mid_fc, y_pm_cas + 0.14, r"$V_n$", fontsize=12, ha="center", va="bottom",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # NMOS cascode M14, M15 (nbias1)
    y_nm_cas = 3.75
    g14, _, yt14, yb14 = draw_mosfet(ax, x_fc_l, y_nm_cas, "nmos", "right", label=r"$M_{14}$", label_side="left")
    g15, _, yt15, yb15 = draw_mosfet(ax, x_fc_r, y_nm_cas, "nmos", "left", label=r"$M_{15}$", label_side="right")
    draw_wire(ax, [(x_fc_l, yb12), (x_fc_l, yt14)])
    draw_wire(ax, [(x_fc_r, yb13), (x_fc_r, yt15)])
    draw_wire(ax, [(g14, y_nm_cas), (g15, y_nm_cas)])
    ax.text(x_mid_fc, y_nm_cas + 0.14, r"$n_{\mathrm{bias1}}$", fontsize=12, ha="center", va="bottom",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # NMOS current sinks M16, M17 (nbias2)
    y_nm_bot = 2.25
    g16, _, yt16, yb16 = draw_mosfet(ax, x_fc_l, y_nm_bot, "nmos", "right", label=r"$M_{16}$", label_side="left")
    g17, _, yt17, yb17 = draw_mosfet(ax, x_fc_r, y_nm_bot, "nmos", "left", label=r"$M_{17}$", label_side="right")
    draw_wire(ax, [(x_fc_l, yb14), (x_fc_l, yt16)])
    draw_wire(ax, [(x_fc_r, yb15), (x_fc_r, yt17)])
    draw_wire(ax, [(x_fc_l, yb16), (x_fc_l, y_ota_gnd)])
    draw_wire(ax, [(x_fc_r, yb17), (x_fc_r, y_ota_gnd)])
    draw_wire(ax, [(g16, y_nm_bot), (g17, y_nm_bot)])
    ax.text(x_mid_fc, y_nm_bot + 0.14, r"$n_{\mathrm{bias2}}$", fontsize=12, ha="center", va="bottom",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Output pins Vout+, Vout- (cleanly spaced in middle)
    draw_junction(ax, x_fc_l, y_out)
    draw_junction(ax, x_fc_r, y_out)
    draw_wire(ax, [(x_fc_l, y_out), (x_fc_l + 1.30, y_out)])
    draw_wire(ax, [(x_fc_r, y_out), (x_fc_r - 1.30, y_out)])
    draw_pin_circle(ax, x_fc_l + 1.30, y_out)
    draw_pin_circle(ax, x_fc_r - 1.30, y_out)
    ax.text(x_fc_l + 1.42, y_out, r"$V_{\mathrm{out}+}$", fontsize=12, ha="left", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)
    ax.text(x_fc_r - 1.42, y_out, r"$V_{\mathrm{out}-}$", fontsize=12, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Load capacitors C1, C2 to dedicated GND at y = 6.00 (below Vn at y = 6.75!)
    x_c1 = x_fc_l + 0.75
    x_c2 = x_fc_r - 0.75
    yt_c1, yb_c1 = draw_capacitor_v(ax, x_c1, 5.50, label=r"$C_1$", label_pos="left")
    yt_c2, yb_c2 = draw_capacitor_v(ax, x_c2, 5.50, label=r"$C_2$", label_pos="right")
    draw_junction(ax, x_c1, y_out)
    draw_junction(ax, x_c2, y_out)
    draw_wire(ax, [(x_c1, y_out), (x_c1, yb_c1)])
    draw_wire(ax, [(x_c2, y_out), (x_c2, yb_c2)])
    draw_wire(ax, [(x_c1, yt_c1), (x_c1, 6.00), (x_c2, 6.00), (x_c2, yt_c2)])
    draw_junction(ax, x_mid_fc, 6.00)
    draw_ground(ax, x_mid_fc, 6.00, stem=0.18)

    # Auxiliary output devices M18 (Vout+) and M19 (Vout-)
    x_aux_l = x_fc_l - 1.25   # 12.50
    x_aux_r = x_fc_r + 1.25   # 19.50
    g18, _, yt18, yb18 = draw_mosfet(ax, x_aux_l, 2.75, "nmos", "left", label=r"$M_{18}$")
    draw_wire(ax, [(x_fc_l, y_out), (x_aux_l, y_out), (x_aux_l, yt18)])
    draw_wire(ax, [(x_aux_l, yb18), (x_aux_l, y_ota_gnd), (x_fc_l, y_ota_gnd)])
    draw_junction(ax, x_fc_l, y_ota_gnd)
    draw_wire(ax, [(g18, 2.75), (g18 - 0.25, 2.75)])
    draw_vdd_bar(ax, g18 - 0.25, 2.75, r"$V_{\mathrm{DD}}$", stem=0.22, label_pos="left")

    g19, _, yt19, yb19 = draw_mosfet(ax, x_aux_r, 2.75, "nmos", "left", label=r"$M_{19}$")
    draw_wire(ax, [(x_fc_r, y_out), (x_aux_r, y_out), (x_aux_r, yt19)])
    draw_wire(ax, [(x_aux_r, yb19), (x_aux_r, y_ota_gnd), (x_fc_r, y_ota_gnd)])
    draw_junction(ax, x_fc_r, y_ota_gnd)
    draw_wire(ax, [(g19, 2.75), (g19 - 0.25, 2.75)])
    draw_vdd_bar(ax, g19 - 0.25, 2.75, r"$V_{\mathrm{DD}}$", stem=0.22, label_pos="left")

    # =======================================================================
    # BLOCK 3 (RIGHT): COMMON-MODE FEEDBACK (CMFB) CIRCUIT (M20 - M24)
    # =======================================================================
    x_cm_l   = 22.50
    x_cm_r   = 24.50
    x_cm_mid = 23.50
    x_cm_out = 26.75

    y_cm_vdd = 8.75
    y_cm_gnd = 1.75

    draw_wire(ax, [(x_cm_mid, y_cm_vdd), (x_cm_out, y_cm_vdd)])
    draw_wire(ax, [(x_cm_l, y_cm_gnd), (x_cm_out, y_cm_gnd)])
    draw_vdd_bar(ax, 25.25, y_cm_vdd, r"$V_{\mathrm{DD}}$")
    draw_ground(ax, 24.50, y_cm_gnd)
    draw_junction(ax, 25.25, y_cm_vdd)
    draw_junction(ax, 24.50, y_cm_gnd)

    # Sense NMOS pair M20 (Vout+, gate left), M21 (Vout-, gate right!) -> zero overlap!
    y_sense = 3.25
    g20, _, yt20, yb20 = draw_mosfet(ax, x_cm_l, y_sense, "nmos", "left", label=r"$M_{20}$", label_side="right")
    g21, _, yt21, yb21 = draw_mosfet(ax, x_cm_r, y_sense, "nmos", "right", label=r"$M_{21}$", label_side="left")
    draw_wire(ax, [(x_cm_l, yb20), (x_cm_l, y_cm_gnd)])
    draw_wire(ax, [(x_cm_r, yb21), (x_cm_r, y_cm_gnd)])

    draw_wire(ax, [(g20, y_sense), (g20 - 0.35, y_sense)])
    ax.text(g20 - 0.42, y_sense, r"$V_{\mathrm{out}+}$", fontsize=12, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)
    draw_wire(ax, [(g21, y_sense), (g21 + 0.35, y_sense)])
    ax.text(g21 + 0.42, y_sense, r"$V_{\mathrm{out}-}$", fontsize=12, ha="left", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Common drain node of M20, M21 -> M22 (PMOS diode)
    draw_wire(ax, [(x_cm_l, yt20), (x_cm_l, 4.75), (x_cm_r, 4.75), (x_cm_r, yt21)])
    draw_junction(ax, x_cm_mid, 4.75)

    y_cm_pm = 7.50
    g22, _, yt22, yb22 = draw_mosfet(ax, x_cm_mid, y_cm_pm, "pmos", "left", label=r"$M_{22}$")
    draw_wire(ax, [(x_cm_mid, y_cm_vdd), (x_cm_mid, yt22)])
    draw_wire(ax, [(x_cm_mid, yb22), (x_cm_mid, 4.75)])
    y_net1 = 6.25
    draw_wire(ax, [(g22, y_cm_pm), (g22, y_net1), (x_cm_mid, y_net1)])
    draw_junction(ax, x_cm_mid, y_net1)

    # Mirror PMOS M23 + diode-connected NMOS M24 -> nbias2
    g23, _, yt23, yb23 = draw_mosfet(ax, x_cm_out, y_cm_pm, "pmos", "left", label=r"$M_{23}$")
    draw_wire(ax, [(x_cm_out, y_cm_vdd), (x_cm_out, yt23)])
    draw_wire(ax, [(x_cm_mid, y_net1), (g23, y_net1), (g23, y_cm_pm)])

    y_cm_nm = 4.25
    g24, _, yt24, yb24 = draw_mosfet(ax, x_cm_out, y_cm_nm, "nmos", "left", label=r"$M_{24}$")
    draw_wire(ax, [(x_cm_out, yb23), (x_cm_out, yt24)])
    draw_wire(ax, [(x_cm_out, yb24), (x_cm_out, y_cm_gnd)])
    y_nb2 = 5.25
    draw_wire(ax, [(g24, y_cm_nm), (g24, y_nb2), (x_cm_out, y_nb2)])
    draw_junction(ax, x_cm_out, y_nb2)
    ax.text(g24 - 0.12, y_nb2, r"$n_{\mathrm{bias2}}$", fontsize=12, ha="right", va="center",
            color=COLOR, family=FONT_FAMILY, zorder=7)

    # Clean minimal section headings
    ax.text(4.00, 10.50, "Bias Circuit", fontsize=13.5, fontweight="bold",
            ha="center", va="center", color=COLOR, family=FONT_FAMILY)
    ax.text(14.50, 10.50, "Folded-Cascode OTA Core", fontsize=13.5, fontweight="bold",
            ha="center", va="center", color=COLOR, family=FONT_FAMILY)
    ax.text(24.50, 10.50, "CMFB", fontsize=13.5, fontweight="bold",
            ha="center", va="center", color=COLOR, family=FONT_FAMILY)

    ax.set_xlim(xmin, xmax)
    ax.set_ylim(ymin, ymax)
    ax.set_aspect("equal")
    ax.axis("off")
    plt.tight_layout(pad=0.05)

    os.makedirs(out_dir, exist_ok=True)
    base = os.path.join(out_dir, "OTA_Complete_XCircuit")
    fig.savefig(base + ".png", dpi=600, bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    fig.savefig(base + ".pdf", bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    fig.savefig(base + ".svg", bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    fig.savefig(base + ".eps", bbox_inches="tight", pad_inches=0.02, facecolor=XC_BG)
    plt.close(fig)
    print("Saved complete OTA XCircuit schematic to:", base + ".{png,pdf,svg,eps}")


if __name__ == "__main__":
    target_dir = r"C:\Users\Nishi Kumari\Desktop\analog_project_csvfiles\OTA_figures"
    build_complete_ota(target_dir)
