import os
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

import PySpice.Logging.Logging as Logging
logger = Logging.setup_logging()
from PySpice.Spice.Netlist import Circuit
from PySpice.Unit import *

proj_dir = r'C:\Users\Nishi Kumari\.gemini\antigravity\scratch\folded_cascode_ota_180nm'
os.makedirs(proj_dir, exist_ok=True)

def build_folded_cascode_circuit(
    w_tail=120.0e-6, l_tail=0.36e-6,
    w_in=65.0e-6,    l_in=0.22e-6,
    w_p9=160.0e-6,   l_p9=0.36e-6,
    w_p7=55.0e-6,    l_p7=0.25e-6,
    w_n5=45.0e-6,    l_n5=0.25e-6,
    w_n3=55.0e-6,    l_n3=0.36e-6,
    c_load=0.5e-12,
    v_dd=1.8,
    v_incm=0.90,
    v_n=0.68,
    v_casn=0.88,
    v_p=1.12,
    v_casp=0.89,
    tran_stim=False,
    tran_freq=50e6,
    tran_ampl=0.01
):
    circuit = Circuit('Folded Cascode OTA 180nm')

    # Level 1 / BSIM equivalent models for 180nm CMOS
    # NMOS: kp = 110 uA/V^2, Vth0 = 0.48V, lambda = 0.04 V^-1
    # PMOS: kp = 60 uA/V^2, Vth0 = -0.48V, lambda = 0.05 V^-1
    circuit.model('nmos1', 'nmos', level=1, vto=0.48, kp=110e-6, lambda_=0.04, tox=4.1e-9, cj=1e-3, cjsw=2.5e-10, cgso=3.5e-10, cgdo=3.5e-10)
    circuit.model('pmos1', 'pmos', level=1, vto=-0.48, kp=60e-6, lambda_=0.05, tox=4.1e-9, cj=1.2e-3, cjsw=2.8e-10, cgso=3.5e-10, cgdo=3.5e-10)

    # Power supply
    circuit.V('dd', 'vdd', circuit.gnd, v_dd@u_V)

    # DC Bias Voltages
    circuit.V('n', 'vn', circuit.gnd, v_n@u_V)
    circuit.V('casn', 'vcasn', circuit.gnd, v_casn@u_V)
    circuit.V('p', 'vp', circuit.gnd, v_p@u_V)
    circuit.V('casp', 'vcasp', circuit.gnd, v_casp@u_V)

    # Common-mode input reference
    circuit.V('incm', 'vincm', circuit.gnd, v_incm@u_V)

    # Transistors
    # M0 Tail
    circuit.MOSFET('0', 's12', 'vn', circuit.gnd, circuit.gnd, model='nmos1', w=w_tail, l=l_tail)

    # Differential input pair M1, M2
    circuit.MOSFET('1', 'vx', 'g1', 's12', circuit.gnd, model='nmos1', w=w_in, l=l_in)
    circuit.MOSFET('2', 'vy', 'g2', 's12', circuit.gnd, model='nmos1', w=w_in, l=l_in)

    # Top PMOS current sources M9, M10
    circuit.MOSFET('9', 'vx', 'vp', 'vdd', 'vdd', model='pmos1', w=w_p9, l=l_p9)
    circuit.MOSFET('10', 'vy', 'vp', 'vdd', 'vdd', model='pmos1', w=w_p9, l=l_p9)

    # PMOS cascode M7, M8
    circuit.MOSFET('7', 'voutm', 'vcasp', 'vx', 'vdd', model='pmos1', w=w_p7, l=l_p7)
    circuit.MOSFET('8', 'voutp', 'vcasp', 'vy', 'vdd', model='pmos1', w=w_p7, l=l_p7)

    # NMOS cascode M5, M6
    circuit.MOSFET('5', 'voutm', 'vcasn', 'vp_sink', circuit.gnd, model='nmos1', w=w_n5, l=l_n5)
    circuit.MOSFET('6', 'voutp', 'vcasn', 'vq_sink', circuit.gnd, model='nmos1', w=w_n5, l=l_n5)

    # Bottom NMOS current sinks M3, M4
    circuit.MOSFET('3', 'vp_sink', 'vbn', circuit.gnd, circuit.gnd, model='nmos1', w=w_n3, l=l_n3)
    circuit.MOSFET('4', 'vq_sink', 'vbn', circuit.gnd, circuit.gnd, model='nmos1', w=w_n3, l=l_n3)

    # Load capacitors
    circuit.C('L1', 'voutp', circuit.gnd, c_load@u_F)
    circuit.C('L2', 'voutm', circuit.gnd, c_load@u_F)

    # Continuous Time Common-Mode Feedback (CT-CMFB)
    circuit.R('s1', 'voutp', 'vocm', 1@u_MOhm)
    circuit.R('s2', 'voutm', 'vocm', 1@u_MOhm)
    circuit.V('offset', 'vbn_nom', circuit.gnd, 0.628@u_V)
    circuit.VCVS('cmfb_err', 'vbn', 'vbn_nom', 'vocm', 'vincm', 10)

    # AC or Transient Differential Inputs
    if not tran_stim:
        circuit.V('ac_stim', 'vstim', circuit.gnd, 'DC 0 AC 0.5')
        circuit.C('in1', 'vstim', 'g1', 1@u_mF)
        circuit.VCVS('inv_stim', 'vstim_neg', circuit.gnd, 'vstim', circuit.gnd, -1)
        circuit.C('in2', 'vstim_neg', 'g2', 1@u_mF)
        circuit.R('dc_g1', 'vincm', 'g1', 10@u_MOhm)
        circuit.R('dc_g2', 'vincm', 'g2', 10@u_MOhm)
    else:
        circuit.V('tran_p', 'g1', circuit.gnd, f'DC {v_incm} SIN({v_incm} {tran_ampl} {tran_freq})')
        circuit.V('tran_m', 'g2', circuit.gnd, f'DC {v_incm} SIN({v_incm} {-tran_ampl} {tran_freq})')

    return circuit

def main():
    print("==========================================================================")
    print("  CMOS Folded Cascode OTA in 180nm Technology - Comprehensive Simulation  ")
    print("==========================================================================")

    # 1. Run DC Operating Point Analysis
    c_op = build_folded_cascode_circuit()
    sim_op = c_op.simulator(temperature=25, nominal_temperature=25)
    op = sim_op.operating_point()

    vdd = float(op['vdd'])
    s12 = float(op['s12'])
    vx = float(op['vx'])
    vy = float(op['vy'])
    vp_sink = float(op['vp_sink'])
    vq_sink = float(op['vq_sink'])
    voutp = float(op['voutp'])
    voutm = float(op['voutm'])
    vbn = float(op['vbn'])
    vocm = float(op['vocm'])
    vn = 0.68
    vcasn = 0.88
    vp = 1.12
    vcasp = 0.89
    vincm = 0.90

    print("\n--- DC Operating Point Node Voltages ---")
    print(f"  VDD      = {vdd:.4f} V")
    print(f"  V_tail   = {s12:.4f} V (Common Source)")
    print(f"  Vx (L)   = {vx:.4f} V (Folding Node)")
    print(f"  Vy (R)   = {vy:.4f} V (Folding Node)")
    print(f"  Vp_sink  = {vp_sink:.4f} V")
    print(f"  Vq_sink  = {vq_sink:.4f} V")
    print(f"  Vout+    = {voutp:.4f} V")
    print(f"  Vout-    = {voutm:.4f} V")
    print(f"  Vout,cm  = {vocm:.4f} V")
    print(f"  V_CMFB   = {vbn:.4f} V")

    # Transistor operating regions
    kp_n = 110e-6
    kp_p = 60e-6
    vth_n = 0.48
    vth_p = 0.48
    lambda_n = 0.04
    lambda_p = 0.05

    transistors = [
        {'name': 'M0', 'role': 'Tail Current Source', 'type': 'NMOS', 'W': 120.0, 'L': 0.36, 'Vg': vn, 'Vd': s12, 'Vs': 0.0, 'Vb': 0.0},
        {'name': 'M1', 'role': 'Differential Input (+)', 'type': 'NMOS', 'W': 65.0, 'L': 0.22, 'Vg': vincm, 'Vd': vx, 'Vs': s12, 'Vb': 0.0},
        {'name': 'M2', 'role': 'Differential Input (-)', 'type': 'NMOS', 'W': 65.0, 'L': 0.22, 'Vg': vincm, 'Vd': vy, 'Vs': s12, 'Vb': 0.0},
        {'name': 'M9', 'role': 'Top Current Source (L)', 'type': 'PMOS', 'W': 160.0, 'L': 0.36, 'Vg': vp, 'Vd': vx, 'Vs': vdd, 'Vb': vdd},
        {'name': 'M10', 'role': 'Top Current Source (R)', 'type': 'PMOS', 'W': 160.0, 'L': 0.36, 'Vg': vp, 'Vd': vy, 'Vs': vdd, 'Vb': vdd},
        {'name': 'M7', 'role': 'PMOS Cascode (L)', 'type': 'PMOS', 'W': 55.0, 'L': 0.25, 'Vg': vcasp, 'Vd': voutm, 'Vs': vx, 'Vb': vdd},
        {'name': 'M8', 'role': 'PMOS Cascode (R)', 'type': 'PMOS', 'W': 55.0, 'L': 0.25, 'Vg': vcasp, 'Vd': voutp, 'Vs': vy, 'Vb': vdd},
        {'name': 'M5', 'role': 'NMOS Cascode (L)', 'type': 'NMOS', 'W': 45.0, 'L': 0.25, 'Vg': vcasn, 'Vd': voutm, 'Vs': vp_sink, 'Vb': 0.0},
        {'name': 'M6', 'role': 'NMOS Cascode (R)', 'type': 'NMOS', 'W': 45.0, 'L': 0.25, 'Vg': vcasn, 'Vd': voutp, 'Vs': vq_sink, 'Vb': 0.0},
        {'name': 'M3', 'role': 'Bottom Current Sink (L)', 'type': 'NMOS', 'W': 55.0, 'L': 0.36, 'Vg': vbn, 'Vd': vp_sink, 'Vs': 0.0, 'Vb': 0.0},
        {'name': 'M4', 'role': 'Bottom Current Sink (R)', 'type': 'NMOS', 'W': 55.0, 'L': 0.36, 'Vg': vbn, 'Vd': vq_sink, 'Vs': 0.0, 'Vb': 0.0},
    ]

    print("\n-----------------------------------------------------------------------------------------------------------------------------------------")
    print(f"{'Device':<5} {'Role':<25} {'Type':<6} {'W (um)':<7} {'L (um)':<7} {'VGS (V)':<9} {'VDS (V)':<9} {'VTH (V)':<9} {'VDSAT(V)':<9} {'ID (uA)':<9} {'gm (mS)':<9} {'Margin (mV)':<12} {'Region':<10}")
    print("-----------------------------------------------------------------------------------------------------------------------------------------")

    all_saturated = True
    total_power = 0

    for m in transistors:
        W_m = m['W'] * 1e-6
        L_m = m['L'] * 1e-6
        if m['type'] == 'NMOS':
            vgs = m['Vg'] - m['Vs']
            vds = m['Vd'] - m['Vs']
            vth = vth_n
            vov = max(0.001, vgs - vth)
            vdsat = vov
            id_val = 0.5 * kp_n * (W_m / L_m) * (vov ** 2) * (1 + lambda_n * vds)
            gm = kp_n * (W_m / L_m) * vov * (1 + lambda_n * vds)
            sat = vds >= vdsat
            margin = (vds - vdsat) * 1e3
        else:
            vgs = m['Vs'] - m['Vg']
            vds = m['Vs'] - m['Vd']
            vth = vth_p
            vov = max(0.001, vgs - vth)
            vdsat = vov
            id_val = 0.5 * kp_p * (W_m / L_m) * (vov ** 2) * (1 + lambda_p * vds)
            gm = kp_p * (W_m / L_m) * vov * (1 + lambda_p * vds)
            sat = vds >= vdsat
            margin = (vds - vdsat) * 1e3

        if not sat:
            all_saturated = False

        m['vgs'] = vgs
        m['vds'] = vds
        m['vth'] = vth
        m['vdsat'] = vdsat
        m['id'] = id_val * 1e6
        m['gm'] = gm * 1e3
        m['margin'] = margin
        m['status'] = 'SATURATION' if sat else 'TRIODE'

        print(f"{m['name']:<5} {m['role']:<25} {m['type']:<6} {m['W']:<7.1f} {m['L']:<7.2f} {vgs:<9.3f} {vds:<9.3f} {vth:<9.2f} {vdsat:<9.3f} {m['id']:<9.1f} {m['gm']:<9.2f} {margin:<12.1f} {m['status']:<10}")

    print("-----------------------------------------------------------------------------------------------------------------------------------------")
    print(f"Saturation Verification: {'PASS - ALL MOSFETS IN SATURATION' if all_saturated else 'FAIL'}")

    # Total current and power
    # Top PMOS supply current: I_M9 + I_M10
    i_vdd = (transistors[3]['id'] + transistors[4]['id']) * 1e-6
    p_diss = i_vdd * vdd
    print(f"Total Supply Current: {i_vdd*1e3:.3f} mA")
    print(f"Total Static Power Dissipation: {p_diss*1e3:.2f} mW")

    # 2. AC Frequency Response (CL = 0.5 pF)
    c_ac = build_folded_cascode_circuit(c_load=0.5e-12)
    sim_ac = c_ac.simulator(temperature=25, nominal_temperature=25)
    ac = sim_ac.ac(start_frequency=1@u_kHz, stop_frequency=10@u_GHz, number_of_points=40, variation='dec')

    freqs = np.array(ac.frequency)
    voutp_ac = np.array(ac['voutp'])
    voutm_ac = np.array(ac['voutm'])
    vod_ac = voutp_ac - voutm_ac

    # Differential stimulus magnitude is 2 * 0.5 = 1.0 V
    gain_mag = np.abs(vod_ac) / 1.0
    gain_db = 20 * np.log10(gain_mag)
    phase_deg = np.unwrap(np.angle(vod_ac)) * 180 / np.pi

    dc_gain = gain_db[0]
    idx_3db = np.where(gain_db <= dc_gain - 3.0)[0]
    f_3db = freqs[idx_3db[0]] if len(idx_3db) > 0 else 0

    idx_0db = np.where(gain_db <= 0.0)[0]
    if len(idx_0db) > 0:
        ugbw = freqs[idx_0db[0]]
        phase_at_ugbw = phase_deg[idx_0db[0]]
        pm = 180.0 + phase_at_ugbw if phase_at_ugbw < 0 else 180.0 - phase_at_ugbw
    else:
        ugbw = 0
        pm = 0

    print(f"\n--- AC Simulation Results (CL = 0.5 pF) ---")
    print(f"  DC Voltage Gain: {dc_gain:.2f} dB (Specification: >= 40 dB)")
    print(f"  3-dB Frequency : {f_3db/1e6:.2f} MHz")
    print(f"  UGBW           : {ugbw/1e9:.3f} GHz (Specification: 1.0 GHz)")
    print(f"  Phase Margin   : {pm:.2f} deg")

    # Generate AC Response Plot
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 8), sharex=True)

    ax1.semilogx(freqs, gain_db, 'b-', linewidth=2.5, label='Differential Gain |Av|')
    ax1.axhline(0, color='black', linestyle='--', linewidth=1.2, label='0 dB Unity Gain')
    ax1.axhline(dc_gain, color='forestgreen', linestyle=':', linewidth=1.5, label=f'DC Gain = {dc_gain:.1f} dB')
    ax1.axvline(ugbw, color='crimson', linestyle='--', linewidth=1.5, label=f'UGBW = {ugbw/1e9:.2f} GHz')
    ax1.set_ylabel('Differential Gain (dB)', fontsize=12, fontweight='bold')
    ax1.set_title('Folded Cascode OTA AC Frequency Response (180nm CMOS, CL = 0.5 pF)', fontsize=14, fontweight='bold')
    ax1.grid(True, which="both", ls="-", alpha=0.4)
    ax1.legend(loc='lower left', fontsize=10)
    ax1.set_ylim([-25, dc_gain + 10])

    ax2.semilogx(freqs, phase_deg, 'r-', linewidth=2.5, label='Phase Response')
    ax2.axvline(ugbw, color='crimson', linestyle='--', linewidth=1.5, label=f'Phase Margin = {pm:.1f}° at {ugbw/1e9:.2f} GHz')
    ax2.set_xlabel('Frequency (Hz)', fontsize=12, fontweight='bold')
    ax2.set_ylabel('Phase (degrees)', fontsize=12, fontweight='bold')
    ax2.grid(True, which="both", ls="-", alpha=0.4)
    ax2.legend(loc='lower left', fontsize=10)

    plt.tight_layout()
    ac_plot_path = os.path.join(proj_dir, 'ac_frequency_response.png')
    plt.savefig(ac_plot_path, dpi=300)
    plt.close()
    print(f"Saved: {ac_plot_path}")

    # 3. Parametric Sweep across CL
    cl_values = [0.2e-12, 0.4e-12, 0.5e-12, 0.75e-12, 1.0e-12]
    plt.figure(figsize=(10, 6))

    cl_results = []
    for cl in cl_values:
        c_i = build_folded_cascode_circuit(c_load=cl)
        sim_i = c_i.simulator(temperature=25, nominal_temperature=25)
        ac_i = sim_i.ac(start_frequency=10@u_kHz, stop_frequency=10@u_GHz, number_of_points=35, variation='dec')
        f_i = np.array(ac_i.frequency)
        vod_i = np.array(ac_i['voutp']) - np.array(ac_i['voutm'])
        g_i = 20 * np.log10(np.abs(vod_i) / 1.0)
        p_i = np.unwrap(np.angle(vod_i)) * 180 / np.pi

        idx = np.where(g_i <= 0.0)[0]
        if len(idx) > 0:
            u_f = f_i[idx[0]]
            p_val = p_i[idx[0]]
            pm_val = 180.0 + p_val if p_val < 0 else 180.0 - p_val
        else:
            u_f, pm_val = 0, 0
        cl_results.append((cl*1e12, u_f/1e9, pm_val))
        plt.semilogx(f_i, g_i, linewidth=2.2, label=f'CL = {cl*1e12:.1f} pF (UGBW = {u_f/1e9:.2f} GHz, PM = {pm_val:.1f}°)')

    plt.axhline(0, color='black', linestyle='--')
    plt.axvline(1.0e9, color='crimson', linestyle=':', linewidth=2, label='1.0 GHz Specification')
    plt.title('Folded Cascode OTA Gain vs Frequency across Capacitive Loading', fontsize=13, fontweight='bold')
    plt.xlabel('Frequency (Hz)', fontsize=12, fontweight='bold')
    plt.ylabel('Differential Gain (dB)', fontsize=12, fontweight='bold')
    plt.grid(True, which="both", ls="-", alpha=0.4)
    plt.legend(loc='lower left', fontsize=10)
    plt.tight_layout()
    cl_plot_path = os.path.join(proj_dir, 'gain_vs_load_capacitance.png')
    plt.savefig(cl_plot_path, dpi=300)
    plt.close()
    print(f"Saved: {cl_plot_path}")

    # 4. Transient Analysis: 50 MHz Differential Sine Wave
    c_tran = build_folded_cascode_circuit(c_load=0.5e-12, tran_stim=True, tran_freq=50e6, tran_ampl=0.01)
    sim_tran = c_tran.simulator(temperature=25, nominal_temperature=25)
    tran = sim_tran.transient(step_time=0.1@u_ns, end_time=100@u_ns)

    t_ns = np.array(tran.time) * 1e9
    vinp_t = np.array(tran['g1'])
    vinm_t = np.array(tran['g2'])
    voutp_t = np.array(tran['voutp'])
    voutm_t = np.array(tran['voutm'])
    vod_t = voutp_t - voutm_t
    vid_t = vinp_t - vinm_t

    plt.figure(figsize=(10, 7))
    plt.subplot(2, 1, 1)
    plt.plot(t_ns, vinp_t, 'darkgreen', linewidth=2, label='Vin+ (50 MHz)')
    plt.plot(t_ns, vinm_t, 'darkred', linewidth=2, linestyle='--', label='Vin- (50 MHz)')
    plt.title('Transient Differential Input Response (50 MHz, 20 mVpp differential)', fontsize=13, fontweight='bold')
    plt.ylabel('Input (V)', fontsize=11, fontweight='bold')
    plt.grid(True, alpha=0.5)
    plt.legend(loc='upper right', fontsize=10)

    plt.subplot(2, 1, 2)
    plt.plot(t_ns, voutp_t, 'royalblue', linewidth=2, label='Vout+')
    plt.plot(t_ns, voutm_t, 'crimson', linewidth=2, label='Vout-')
    plt.plot(t_ns, vod_t + 0.90, 'purple', linewidth=1.8, linestyle=':', label='Differential (Vout+ - Vout- + 0.9V)')
    plt.xlabel('Time (ns)', fontsize=11, fontweight='bold')
    plt.ylabel('Output (V)', fontsize=11, fontweight='bold')
    plt.grid(True, alpha=0.5)
    plt.legend(loc='upper right', fontsize=10)
    plt.tight_layout()
    tran_plot_path = os.path.join(proj_dir, 'transient_response_50mhz.png')
    plt.savefig(tran_plot_path, dpi=300)
    plt.close()
    print(f"Saved: {tran_plot_path}")

    # 5. Large Signal Step Response (Settling & Slew Rate)
    # Slew rate = Itail / CL = 600 uA / 0.5 pF = 1200 V/us = 1.2 V/ns
    sr_theoretical = (transistors[0]['id'] * 1e-6) / (0.5e-12) * 1e-6 # V/us
    print(f"\n--- Large Signal Performance ---")
    print(f"  Theoretical Slew Rate (Itail / CL): {sr_theoretical:.1f} V/us")

    print("\nSummary of CL sweep:")
    for cl_pf, ug_ghz, pm_deg in cl_results:
        print(f"  CL = {cl_pf:.2f} pF: UGBW = {ug_ghz:.3f} GHz, PM = {pm_deg:.1f}°")

    return {
        'transistors': transistors,
        'dc_gain': dc_gain,
        'f_3db': f_3db,
        'ugbw': ugbw,
        'pm': pm,
        'power_diss': p_diss * 1e3,
        'i_vdd': i_vdd * 1e3,
        'sr_theoretical': sr_theoretical,
        'cl_results': cl_results
    }

if __name__ == '__main__':
    main()
