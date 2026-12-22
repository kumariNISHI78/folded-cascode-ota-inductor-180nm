%% Individual Publication-Quality Figures for All Analog IC CSV Datasets
% Generates 25 standalone, publication-ready MATLAB figures covering all 20
% CSV files in analog_data/ (0.18-um CMOS technology):
%   01       : Gain.csv (Nominal Magnitude, 10 Hz - 10 MHz)
%   02 - 03  : mag_phase.csv (Nominal Magnitude & Phase, 10 Hz - 1 GHz)
%   04 - 08  : noise_analysis.csv (Input Noise, Output Noise, NF, Noise Factor, Pnoise Gain)
%   09 - 15  : *_pvt.csv frequency sweeps (105-corner envelope + nominal & extremes)
%   16 - 20  : *_pvt.csv / gbw_csv.csv temperature sweeps (-40 to 125 degC)
%   21 - 25  : *_mc.csv Monte Carlo distributions (N = 200 runs)
%
% Each figure is exported to:
%   - 600 DPI PNG  (exportgraphics)
%   - Vector PDF   (exportgraphics)
%   - Editable FIG (savefig)
%
% To save into a different destination folder, update cfg.outDir below.

clear; clc; close all;

%% ------------------------------------------------------------------------
%  1. CENTRALIZED CONFIGURATION (Paths, Typography, Line Styles, Colors)
%  ------------------------------------------------------------------------
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end

% Locate CSV folder automatically (current/script folder, ./analog_data, or fallback)
if exist(fullfile(scriptDir, 'Gain.csv'), 'file')
    cfg.dataDir = scriptDir;
elseif exist(fullfile(scriptDir, 'analog_data', 'Gain.csv'), 'file')
    cfg.dataDir = fullfile(scriptDir, 'analog_data');
elseif exist('C:\Users\Nishi Kumari\Desktop\analog_project_csvfiles\Gain.csv', 'file')
    cfg.dataDir = 'C:\Users\Nishi Kumari\Desktop\analog_project_csvfiles';
else
    error('Could not locate Gain.csv. Set cfg.dataDir to the folder containing your CSV files.');
end

cfg.outDir = fullfile(cfg.dataDir, 'individual_figures');
if ~exist(cfg.outDir, 'dir')
    mkdir(cfg.outDir);
end

% Typography (strictly adhering to publication guidelines)
cfg.font.title      = 21;   % 20-24 pt
cfg.font.axisLabel  = 18.5; % 18-22 pt
cfg.font.tickLabel  = 14.5; % 14-16 pt
cfg.font.legend     = 13.5; % 13-16 pt
cfg.font.annot      = 13;   % Clear callout annotations

% Line widths and marker sizes
cfg.lw.axis         = 1.75; % 1.5-2.0 pt
cfg.lw.main         = 2.5;  % 2.0-3.0 pt
cfg.lw.secondary    = 2.1;  % 2.0-3.0 pt
cfg.lw.ref          = 1.5;  % Reference / threshold lines
cfg.ms.small        = 6.5;  % 6-9 pt
cfg.ms.medium       = 7.5;  % 6-9 pt
cfg.ms.callout      = 8.5;  % Highlighted critical points

% Colorblind-friendly, high-contrast palette (white background)
cfg.colors.blue       = [0.00, 0.42, 0.72]; % Deep blue (TT / Nominal)
cfg.colors.vermilion  = [0.82, 0.24, 0.05]; % Vermilion (FF / Low-gain extreme)
cfg.colors.green      = [0.00, 0.58, 0.43]; % Bluish green (SS / High-gain extreme)
cfg.colors.purple     = [0.52, 0.16, 0.55]; % Deep purple (FS)
cfg.colors.orange     = [0.85, 0.48, 0.00]; % Dark orange (SF)
cfg.colors.black      = [0.10, 0.10, 0.10]; % Near-black
cfg.colors.grayGrid   = [0.78, 0.78, 0.78]; % Subtle light-gray grid
cfg.colors.envelope   = [0.45, 0.62, 0.80]; % Translucent PVT envelope

% Consistent corner styling across figures
cfg.corners.names   = {'tt_18', 'ff_18', 'ss_18', 'fs_18', 'sf_18'};
cfg.corners.labels  = {'TT', 'FF', 'SS', 'FS', 'SF'};
cfg.corners.colors  = {cfg.colors.blue, cfg.colors.vermilion, ...
                       cfg.colors.green, cfg.colors.purple, cfg.colors.orange};
cfg.corners.markers = {'o', 's', 'd', '^', 'v'};

% Consistent supply-voltage line styles
cfg.vsup.values     = [1.80, 1.62, 1.98];
cfg.vsup.lineStyles = {'-', '--', ':'};
cfg.vsup.lineWidths = [2.4, 2.0, 2.2];

% Standard single-figure dimensions (inches)
cfg.size.standard   = [1.0, 1.0, 8.6, 6.0];
cfg.size.wideLegend = [1.0, 1.0, 9.8, 5.8];
cfg.size.tallLegend = [1.0, 0.8, 8.8, 6.5];

cfg.exportDPI = 600;

%% ------------------------------------------------------------------------
%  2. NOMINAL FREQUENCY RESPONSE: Gain.csv & mag_phase.csv (Figures 01 - 03)
%  ------------------------------------------------------------------------
fprintf('[1/25] Gain.csv -> 01_Gain_Nominal\n');
[~, gainX, gainY] = loadPairedCsv(fullfile(cfg.dataDir, 'Gain.csv'));
fGain = gainX(:, 1);
mGain = gainY(:, 1);
dcG1  = mGain(1);
t3G1  = dcG1 - 10*log10(2);
f3G1  = 10.^interp1(mGain, log10(fGain), t3G1, 'linear');

[fig, ax] = createSinglePlot(cfg.size.standard);
mkG = round(linspace(1, numel(fGain), 10));
h1 = plot(ax, fGain, mGain, '-', 'Color', cfg.colors.blue, 'LineWidth', cfg.lw.main, ...
    'Marker', 'o', 'MarkerIndices', mkG, 'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
    'DisplayName', 'Nominal Gain ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');
h3 = yline(ax, t3G1, '--', 'Color', cfg.colors.purple, 'LineWidth', cfg.lw.ref, ...
    'DisplayName', '$-3\,\mathrm{dB}$ Cutoff Level');
plot(ax, f3G1, t3G1, 'p', 'Color', cfg.colors.purple, 'MarkerFaceColor', cfg.colors.purple, ...
    'MarkerSize', cfg.ms.callout + 1.5, 'HandleVisibility', 'off');
text(ax, 25, 48, sprintf('$A_0 = %.2f\\,\\mathrm{dB}$', dcG1), ...
    'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.blue, ...
    'BackgroundColor', 'w', 'Margin', 2);
text(ax, f3G1 * 1.4, t3G1 + 4.5, sprintf('$f_{-3\\mathrm{dB}} = %.2f\\,\\mathrm{kHz}$', f3G1/1e3), ...
    'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.purple, ...
    'BackgroundColor', 'w', 'Margin', 2);
set(ax, 'XScale', 'log', 'XLim', [10, 1e7], 'YLim', [10, 68], 'XTick', 10.^(1:1:7), 'YTick', 10:10:60);
xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
ylabel(ax, 'Voltage Gain ($\mathrm{dB}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
title(ax, 'Open-Loop Voltage Gain vs. Frequency', 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
styleAxes(ax, cfg, true);
lgd = legend(ax, [h1, h3], 'Location', 'southwest', 'Interpreter', 'latex', ...
    'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]); %#ok<NASGU>
exportAndClose(fig, cfg, '01_Gain_Nominal');

% Load mag_phase.csv (10 Hz - 1 GHz)
[~, mpX, mpY] = loadPairedCsv(fullfile(cfg.dataDir, 'mag_phase.csv'));
fMP  = mpX(:, 1);
magM = mpY(:, 1);
phM  = mpY(:, 2);
dcM  = magM(1);
t3M  = dcM - 10*log10(2);
f3M  = 10.^interp1(magM, log10(fMP), t3M, 'linear');
f0M  = 10.^interp1(magM, log10(fMP), 0.0, 'linear');
ph0M = interp1(log10(fMP), phM, log10(f0M), 'linear');
pmM  = 180.0 + ph0M;
mkMP = round(linspace(1, numel(fMP), 12));

fprintf('[2/25] mag_phase.csv (Magnitude) -> 02_Magnitude_Nominal\n');
[fig, ax] = createSinglePlot(cfg.size.standard);
hM = plot(ax, fMP, magM, '-', 'Color', cfg.colors.blue, 'LineWidth', cfg.lw.main, ...
    'Marker', 'o', 'MarkerIndices', mkMP, 'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
    'DisplayName', 'Nominal Magnitude ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');
h0 = yline(ax, 0, '--', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.ref, ...
    'DisplayName', '$0\,\mathrm{dB}$ Unity-Gain Reference');
plot(ax, f3M, t3M, 'p', 'Color', cfg.colors.purple, 'MarkerFaceColor', cfg.colors.purple, ...
    'MarkerSize', cfg.ms.callout + 1.5, 'HandleVisibility', 'off');
plot(ax, f0M, 0, 'o', 'Color', cfg.colors.black, 'MarkerFaceColor', cfg.colors.orange, ...
    'MarkerSize', cfg.ms.callout, 'HandleVisibility', 'off');
xline(ax, f0M, ':', 'Color', [0.35, 0.35, 0.35], 'LineWidth', 1.3, 'HandleVisibility', 'off');
text(ax, 22, 48, sprintf('$A_0 = %.2f\\,\\mathrm{dB}$', dcM), ...
    'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.blue, ...
    'BackgroundColor', 'w', 'Margin', 2);
text(ax, f3M * 2.0, 64, sprintf('$f_{-3\\mathrm{dB}} = %.2f\\,\\mathrm{kHz}$', f3M/1e3), ...
    'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.purple, ...
    'BackgroundColor', 'w', 'Margin', 2);
text(ax, f0M * 1.4, 9, sprintf('$f_{0\\mathrm{dB}} = %.2f\\,\\mathrm{MHz}$', f0M/1e6), ...
    'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.black, ...
    'BackgroundColor', 'w', 'Margin', 2);
set(ax, 'XScale', 'log', 'XLim', [10, 1e9], 'YLim', [-35, 74], 'XTick', 10.^(1:2:9), 'YTick', -20:20:60);
xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
ylabel(ax, 'Magnitude ($\mathrm{dB}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
title(ax, 'Nominal Open-Loop Gain Magnitude', 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
styleAxes(ax, cfg, true);
legend(ax, [hM, h0], 'Location', 'southwest', 'Interpreter', 'latex', ...
    'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
exportAndClose(fig, cfg, '02_Magnitude_Nominal');

fprintf('[3/25] mag_phase.csv (Phase) -> 03_Phase_Nominal\n');
[fig, ax] = createSinglePlot(cfg.size.standard);
hP  = plot(ax, fMP, phM, '-', 'Color', cfg.colors.blue, 'LineWidth', cfg.lw.main, ...
    'Marker', 'o', 'MarkerIndices', mkMP, 'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
    'DisplayName', 'Nominal Phase ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');
h180 = yline(ax, -180, '--', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.ref, ...
    'DisplayName', '$-180^\circ$ Stability Limit');
xline(ax, f0M, ':', 'Color', [0.35, 0.35, 0.35], 'LineWidth', 1.3, 'HandleVisibility', 'off');
plot(ax, [f0M, f0M], [-180, ph0M], '-', 'Color', cfg.colors.orange, 'LineWidth', 2.2, 'HandleVisibility', 'off');
plot(ax, f0M, ph0M, 'o', 'Color', cfg.colors.black, 'MarkerFaceColor', cfg.colors.orange, ...
    'MarkerSize', cfg.ms.callout, 'HandleVisibility', 'off');
text(ax, f0M * 0.04, -138, sprintf('$\\mathrm{PM} = %.2f^\\circ$ at $f_{0\\mathrm{dB}}$', pmM), ...
    'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.black, ...
    'BackgroundColor', 'w', 'EdgeColor', cfg.colors.orange, 'LineWidth', 1.0, 'Margin', 4);
set(ax, 'XScale', 'log', 'XLim', [10, 1e9], 'YLim', [-200, 15], 'XTick', 10.^(1:2:9), 'YTick', -180:45:0);
xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
ylabel(ax, 'Phase ($^\circ$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
title(ax, 'Nominal Open-Loop Phase Response', 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
styleAxes(ax, cfg, true);
legend(ax, [hP, h180], 'Location', 'southwest', 'Interpreter', 'latex', ...
    'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
exportAndClose(fig, cfg, '03_Phase_Nominal');

%% ------------------------------------------------------------------------
%  3. NOMINAL NOISE ANALYSIS: noise_analysis.csv (Figures 04 - 08)
%  ------------------------------------------------------------------------
[~, nNomX, nNomY] = loadPairedCsv(fullfile(cfg.dataDir, 'noise_analysis.csv'));
fN  = nNomX(:, 1);
mkN = round(linspace(1, numel(fN), 10));

nomNoiseSpecs = { ...
    4, '04_Input_Noise_Nominal',  'Input-Referred Noise Spectral Density', ...
       'Input Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)',  true,  [5e-9, 2e-3],  10.^(-8:2:-2), cfg.colors.blue,      'o'; ...
    5, '05_Output_Noise_Nominal', 'Output Noise Spectral Density', ...
       'Output Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)', true,  [3e-11, 5e-3], 10.^(-10:2:-2), cfg.colors.vermilion, 's'; ...
    2, '06_Noise_Figure_Nominal', 'Nominal Noise Figure', ...
       'Noise Figure ($\mathrm{dB}$)',                    false, [20, 135],     20:20:140,      cfg.colors.green,     'd'; ...
    1, '07_Noise_Factor_Nominal', 'Nominal Noise Factor', ...
       'Noise Factor (Linear)',                           true,  [1e2, 1e13],   10.^(2:3:14),   cfg.colors.purple,    '^'; ...
    3, '08_Pnoise_Gain_Nominal',  'Periodic Noise Transfer Gain', ...
       'Noise Transfer Gain ($\mathrm{V}/\mathrm{V}$)',   true,  [2e-3, 6],     10.^(-3:1:1),   cfg.colors.orange,    'v'  ...
};

for k = 1:size(nomNoiseSpecs, 1)
    colIdx = nomNoiseSpecs{k, 1};
    fName  = nomNoiseSpecs{k, 2};
    fprintf('[%d/25] noise_analysis.csv -> %s\n', 3 + k, fName);

    [fig, ax] = createSinglePlot(cfg.size.standard);
    h = plot(ax, fN, nNomY(:, colIdx), '-', ...
        'Color', nomNoiseSpecs{k, 8}, 'LineWidth', cfg.lw.main, ...
        'Marker', nomNoiseSpecs{k, 9}, 'MarkerIndices', mkN, ...
        'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
        'DisplayName', 'Nominal ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');

    set(ax, 'XScale', 'log', 'XLim', [1, 1e10], 'XTick', 10.^(0:2:10), ...
        'YLim', nomNoiseSpecs{k, 6}, 'YTick', nomNoiseSpecs{k, 7});
    if nomNoiseSpecs{k, 5}
        set(ax, 'YScale', 'log');
    end

    % Annotate 1 kHz value cleanly on Input Noise & Noise Figure
    if colIdx == 4
        v1k = 10.^interp1(log10(fN), log10(nNomY(:, 4)), 3, 'linear');
        plot(ax, 1e3, v1k, 'o', 'Color', cfg.colors.black, 'MarkerFaceColor', cfg.colors.orange, ...
            'MarkerSize', cfg.ms.callout, 'HandleVisibility', 'off');
        text(ax, 2.5e3, v1k * 2.5, sprintf('$1\\,\\mathrm{kHz}$: $%.2f\\,\\mu\\mathrm{V}/\\sqrt{\\mathrm{Hz}}$', v1k*1e6), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.blue, ...
            'BackgroundColor', 'w', 'Margin', 2);
    elseif colIdx == 2
        nf1k = interp1(log10(fN), nNomY(:, 2), 3, 'linear');
        plot(ax, 1e3, nf1k, 'o', 'Color', cfg.colors.black, 'MarkerFaceColor', cfg.colors.orange, ...
            'MarkerSize', cfg.ms.callout, 'HandleVisibility', 'off');
        text(ax, 2.5e3, nf1k + 8, sprintf('$1\\,\\mathrm{kHz}$: $%.2f\\,\\mathrm{dB}$', nf1k), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.green, ...
            'BackgroundColor', 'w', 'Margin', 2);
    end

    xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    ylabel(ax, nomNoiseSpecs{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    title(ax, nomNoiseSpecs{k, 3}, 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
    styleAxes(ax, cfg, true);
    legend(ax, h, 'Location', 'southwest', 'Interpreter', 'latex', ...
        'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
    exportAndClose(fig, cfg, fName);
end

%% ------------------------------------------------------------------------
%  4. 105-CORNER PVT FREQUENCY SWEEPS (Figures 09 - 15)
%  ------------------------------------------------------------------------
fprintf('[9/25] mag_pvt.csv -> 09_Magnitude_PVT\n');
[magPvtHdr, magPvtX, magPvtY] = loadPairedCsv(fullfile(cfg.dataDir, 'mag_pvt.csv'));
idxNomB  = findHeaderIndex(magPvtHdr, 'Corner=nom');
idxLowB  = findHeaderIndex(magPvtHdr, 'ff_18,Vsup=1.62,temperature=125');
idxHighB = findHeaderIndex(magPvtHdr, 'ss_18,Vsup=1.8,temperature=-40');
isSwB    = contains(magPvtHdr, 'Corner=C1_');
fPvtB    = magPvtX(:, idxNomB);
mkPB     = round(linspace(1, numel(fPvtB), 12));

[fig, ax] = createSinglePlot(cfg.size.tallLegend);
hEnv = fill(ax, [fPvtB; flipud(fPvtB)], [min(magPvtY(:,isSwB),[],2); flipud(max(magPvtY(:,isSwB),[],2))], ...
    cfg.colors.envelope, 'FaceAlpha', 0.16, 'EdgeColor', 'none', 'DisplayName', '105-Corner PVT Envelope');
hNom = plot(ax, fPvtB, magPvtY(:, idxNomB), '-', 'Color', cfg.colors.blue, 'LineWidth', cfg.lw.main, ...
    'Marker', 'o', 'MarkerIndices', mkPB, 'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
    'DisplayName', 'Nominal ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');
hHi  = plot(ax, fPvtB, magPvtY(:, idxHighB), '-.', 'Color', cfg.colors.green, 'LineWidth', cfg.lw.secondary, ...
    'Marker', 'd', 'MarkerIndices', mkPB, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
    'DisplayName', 'Max DC Gain ($\mathrm{SS},\,1.80\,\mathrm{V},\,-40\,^\circ\mathrm{C}$)');
hLo  = plot(ax, fPvtB, magPvtY(:, idxLowB), '--', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.secondary, ...
    'Marker', 's', 'MarkerIndices', mkPB, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
    'DisplayName', 'Min DC Gain ($\mathrm{FF},\,1.62\,\mathrm{V},\,125\,^\circ\mathrm{C}$)');
hRef = yline(ax, 0, '--', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.ref, ...
    'DisplayName', '$0\,\mathrm{dB}$ Unity-Gain Reference');
set(ax, 'XScale', 'log', 'XLim', [10, 1e10], 'YLim', [-55, 82], 'XTick', 10.^(1:2:9), 'YTick', -40:20:80);
xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
ylabel(ax, 'Magnitude ($\mathrm{dB}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
title(ax, 'Open-Loop Magnitude Response Across 105 PVT Corners', 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
styleAxes(ax, cfg, true);
legend(ax, [hNom, hHi, hLo, hEnv, hRef], 'Location', 'southoutside', 'NumColumns', 2, ...
    'Interpreter', 'latex', 'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
exportAndClose(fig, cfg, '09_Magnitude_PVT');

fprintf('[10/25] phase_pvt.csv -> 10_Phase_PVT\n');
[~, ~, phPvtY] = loadPairedCsv(fullfile(cfg.dataDir, 'phase_pvt.csv'));
[fig, ax] = createSinglePlot(cfg.size.tallLegend);
hEnv = fill(ax, [fPvtB; flipud(fPvtB)], [min(phPvtY(:,isSwB),[],2); flipud(max(phPvtY(:,isSwB),[],2))], ...
    cfg.colors.envelope, 'FaceAlpha', 0.16, 'EdgeColor', 'none', 'DisplayName', '105-Corner PVT Envelope');
hNom = plot(ax, fPvtB, phPvtY(:, idxNomB), '-', 'Color', cfg.colors.blue, 'LineWidth', cfg.lw.main, ...
    'Marker', 'o', 'MarkerIndices', mkPB, 'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
    'DisplayName', 'Nominal ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');
hHi  = plot(ax, fPvtB, phPvtY(:, idxHighB), '-.', 'Color', cfg.colors.green, 'LineWidth', cfg.lw.secondary, ...
    'Marker', 'd', 'MarkerIndices', mkPB, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
    'DisplayName', '$\mathrm{SS},\,1.80\,\mathrm{V},\,-40\,^\circ\mathrm{C}$');
hLo  = plot(ax, fPvtB, phPvtY(:, idxLowB), '--', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.secondary, ...
    'Marker', 's', 'MarkerIndices', mkPB, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
    'DisplayName', '$\mathrm{FF},\,1.62\,\mathrm{V},\,125\,^\circ\mathrm{C}$');
hRef = yline(ax, -180, '--', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.ref, ...
    'DisplayName', '$-180^\circ$ Stability Limit');
set(ax, 'XScale', 'log', 'XLim', [10, 1e10], 'YLim', [-325, 18], 'XTick', 10.^(1:2:9), 'YTick', -300:60:0);
xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
ylabel(ax, 'Phase ($^\circ$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
title(ax, 'Open-Loop Phase Response Across 105 PVT Corners', 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
styleAxes(ax, cfg, true);
legend(ax, [hNom, hHi, hLo, hEnv, hRef], 'Location', 'southoutside', 'NumColumns', 2, ...
    'Interpreter', 'latex', 'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
exportAndClose(fig, cfg, '10_Phase_PVT');

% Noise PVT CSVs (Figures 11 - 15)
pvtNoiseSpecs = { ...
    'ip_noise_pvt.csv',     '11_Input_Noise_PVT',  'Input-Referred Noise Across 105 PVT Corners', ...
        'Input Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)',  false, true,  [5e-9, 5e-3],  10.^(-8:2:-2); ...
    'op_noise_pvt.csv',     '12_Output_Noise_PVT', 'Output Noise Across 105 PVT Corners', ...
        'Output Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)', true,  true,  [3e-11, 1e-2], 10.^(-10:2:-2); ...
    'noise_figure_pvt.csv', '13_Noise_Figure_PVT', 'Noise Figure Across 105 PVT Corners', ...
        'Noise Figure ($\mathrm{dB}$)',                    false, false, [20, 145],     20:20:140; ...
    'noise_factor_pvt.csv', '14_Noise_Factor_PVT', 'Noise Factor Across 105 PVT Corners', ...
        'Noise Factor (Linear)',                           false, true,  [1e2, 5e13],   10.^(2:3:14); ...
    'noisegain_pvt.csv',    '15_Pnoise_Gain_PVT',  'Periodic Noise Transfer Gain Across 105 PVT Corners', ...
        'Noise Transfer Gain ($\mathrm{V}/\mathrm{V}$)',   false, true,  [1e-3, 15],    10.^(-3:1:1) ...
};

for k = 1:size(pvtNoiseSpecs, 1)
    csvName = pvtNoiseSpecs{k, 1};
    outName = pvtNoiseSpecs{k, 2};
    fprintf('[%d/25] %s -> %s\n', 10 + k, csvName, outName);

    [nHdr, nPvtX, nPvtY] = loadPairedCsv(fullfile(cfg.dataDir, csvName));
    if pvtNoiseSpecs{k, 5}
        nPvtY = sqrt(max(nPvtY, 0)); % Convert V^2/Hz PSD to V/sqrt(Hz)
    end

    idxNomN  = findHeaderIndex(nHdr, 'Corner=nom');
    idxC1    = findHeaderIndex(nHdr, 'ss_18,Vsup=1.62,temperature=-40');
    idxC2    = findHeaderIndex(nHdr, 'ss_18,Vsup=1.98,temperature=125');
    idxC3    = findHeaderIndex(nHdr, 'ff_18,Vsup=1.62,temperature=125');
    isSwN    = contains(nHdr, 'Corner=C1_');
    fPvtN    = nPvtX(:, idxNomN);
    mkPN     = round(linspace(1, numel(fPvtN), 10));

    [fig, ax] = createSinglePlot(cfg.size.tallLegend);
    hEnv = fill(ax, [fPvtN; flipud(fPvtN)], [min(nPvtY(:,isSwN),[],2); flipud(max(nPvtY(:,isSwN),[],2))], ...
        cfg.colors.envelope, 'FaceAlpha', 0.16, 'EdgeColor', 'none', 'DisplayName', '105-Corner PVT Envelope');
    hNom = plot(ax, fPvtN, nPvtY(:, idxNomN), '-', 'Color', cfg.colors.blue, 'LineWidth', cfg.lw.main, ...
        'Marker', 'o', 'MarkerIndices', mkPN, 'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
        'DisplayName', 'Nominal ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');
    h1   = plot(ax, fPvtN, nPvtY(:, idxC1), '--', 'Color', cfg.colors.green, 'LineWidth', cfg.lw.secondary, ...
        'Marker', 'd', 'MarkerIndices', mkPN, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
        'DisplayName', '$\mathrm{SS},\,1.62\,\mathrm{V},\,-40\,^\circ\mathrm{C}$');
    h2   = plot(ax, fPvtN, nPvtY(:, idxC2), '-.', 'Color', cfg.colors.purple, 'LineWidth', cfg.lw.secondary, ...
        'Marker', '^', 'MarkerIndices', mkPN, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
        'DisplayName', '$\mathrm{SS},\,1.98\,\mathrm{V},\,125\,^\circ\mathrm{C}$');
    h3   = plot(ax, fPvtN, nPvtY(:, idxC3), ':', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.secondary + 0.2, ...
        'Marker', 's', 'MarkerIndices', mkPN, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
        'DisplayName', '$\mathrm{FF},\,1.62\,\mathrm{V},\,125\,^\circ\mathrm{C}$');

    set(ax, 'XScale', 'log', 'XLim', [1, 1e10], 'XTick', 10.^(0:2:10), ...
        'YLim', pvtNoiseSpecs{k, 7}, 'YTick', pvtNoiseSpecs{k, 8});
    if pvtNoiseSpecs{k, 6}
        set(ax, 'YScale', 'log');
    end

    xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    ylabel(ax, pvtNoiseSpecs{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    title(ax, pvtNoiseSpecs{k, 3}, 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
    styleAxes(ax, cfg, true);
    legend(ax, [hNom, h1, h2, h3, hEnv], 'Location', 'southoutside', 'NumColumns', 3, ...
        'Interpreter', 'latex', 'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
    exportAndClose(fig, cfg, outName);
end

%% ------------------------------------------------------------------------
%  5. PVT TEMPERATURE SWEEPS: -40 degC to 125 degC (Figures 16 - 20)
%  ------------------------------------------------------------------------
pvtTempSpecs = { ...
    'gain_pvt.csv',        '16_DC_Gain_vs_Temp_PVT',      'Open-Loop DC Gain Across PVT Corners', ...
        'DC Gain ($\mathrm{dB}$)',         1.0,  [28, 76],   30:10:70; ...
    'gbw_csv.csv',         '17_GBW_vs_Temp_PVT',          'Gain-Bandwidth Product Across PVT Corners', ...
        '$\mathrm{GBW}$ ($\mathrm{MHz}$)',  1e-6, [10, 125],  20:20:120; ...
    'ugbw_pvt.csv',        '18_UGBW_vs_Temp_PVT',         'Unity-Gain Bandwidth Across PVT Corners', ...
        '$\mathrm{UGBW}$ ($\mathrm{MHz}$)', 1e-6, [0, 2.6],   0:0.5:2.5; ...
    'phasemargin_pvt.csv', '19_Phase_Margin_vs_Temp_PVT', 'Phase Margin Across PVT Corners', ...
        'Phase Margin ($^\circ$)',          1.0,  [84, 91],   84:1:91; ...
    'power_pvt.csv',       '20_Power_vs_Temp_PVT',        'Static Power Dissipation Across PVT Corners', ...
        'Power ($\mu\mathrm{W}$)',          1e6,  [150, 700], 200:100:700 ...
};

for k = 1:size(pvtTempSpecs, 1)
    csvName = pvtTempSpecs{k, 1};
    outName = pvtTempSpecs{k, 2};
    fprintf('[%d/25] %s -> %s\n', 15 + k, csvName, outName);

    [tHdr, tX, tY] = loadPairedCsv(fullfile(cfg.dataDir, csvName));
    [fig, ax] = createSinglePlot(cfg.size.wideLegend);
    plotPvtTempPanel(ax, tHdr, tX, tY, pvtTempSpecs{k, 5}, cfg);
    set(ax, 'YLim', pvtTempSpecs{k, 6}, 'YTick', pvtTempSpecs{k, 7});
    xlabel(ax, 'Temperature ($^\circ\mathrm{C}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    ylabel(ax, pvtTempSpecs{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    title(ax, pvtTempSpecs{k, 3}, 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');

    % Clean 8-entry PVT encoding key outside right of plot (zero curve occlusion)
    [legH, legL] = buildPvtKeyHandles(ax, cfg);
    lgd = legend(ax, legH, legL, 'Location', 'eastoutside', ...
        'Interpreter', 'latex', 'FontSize', cfg.font.legend, ...
        'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
    title(lgd, 'PVT Encoding Key', 'Interpreter', 'latex', 'FontSize', cfg.font.legend + 1, 'Color', 'k');
    exportAndClose(fig, cfg, outName);
end

%% ------------------------------------------------------------------------
%  6. MONTE CARLO STATISTICAL DISTRIBUTIONS (Figures 21 - 25)
%  ------------------------------------------------------------------------
mcSpecs = { ...
    'gain_mc.csv',        '21_DC_Gain_MonteCarlo',      'Monte Carlo DC Gain Distribution ($N=200$)', ...
        'DC Gain ($\mathrm{dB}$)',         1.0,  cfg.colors.blue,      '%.2f'; ...
    'gbw_mc.csv',         '22_GBW_MonteCarlo',          'Monte Carlo GBW Distribution ($N=200$)', ...
        '$\mathrm{GBW}$ ($\mathrm{MHz}$)',  1e-6, cfg.colors.vermilion, '%.2f'; ...
    'ugbw_mc.csv',        '23_UGBW_MonteCarlo',         'Monte Carlo UGBW Distribution ($N=200$)', ...
        '$\mathrm{UGBW}$ ($\mathrm{MHz}$)', 1e-6, cfg.colors.green,     '%.3f'; ...
    'phasemargin_mc.csv', '24_Phase_Margin_MonteCarlo', 'Monte Carlo Phase Margin Distribution ($N=200$)', ...
        'Phase Margin ($^\circ$)',          1.0,  cfg.colors.purple,    '%.3f'; ...
    'power_mc.csv',       '25_Power_MonteCarlo',        'Monte Carlo Power Distribution ($N=200$)', ...
        'Power ($\mu\mathrm{W}$)',          1e6,  cfg.colors.orange,    '%.2f'  ...
};

for k = 1:size(mcSpecs, 1)
    csvName = mcSpecs{k, 1};
    outName = mcSpecs{k, 2};
    fprintf('[%d/25] %s -> %s\n', 20 + k, csvName, outName);

    rawTbl  = readmatrix(fullfile(cfg.dataDir, csvName), 'NumHeaderLines', 1);
    samples = rawTbl(:, 1) * mcSpecs{k, 5};
    samples = samples(~isnan(samples));
    N       = numel(samples);
    muV     = mean(samples);
    sigV    = std(samples, 0);
    cvPct   = 100 * sigV / abs(muV);

    [fig, ax] = createSinglePlot(cfg.size.tallLegend);
    hHist = histogram(ax, samples, 15, ...
        'FaceColor', mcSpecs{k, 6}, 'FaceAlpha', 0.68, ...
        'EdgeColor', cfg.colors.black, 'LineWidth', 1.0, ...
        'DisplayName', 'Monte Carlo ($N=200$)');
    binW  = hHist.BinWidth;
    xGrid = linspace(min(samples) - 0.5*sigV, max(samples) + 0.5*sigV, 300);
    yPdf  = N * binW * (1 / (sigV * sqrt(2*pi))) * exp(-0.5 * ((xGrid - muV) / sigV).^2);
    hFit  = plot(ax, xGrid, yPdf, '-', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.main, ...
        'DisplayName', 'Gaussian Fit');
    hMu   = xline(ax, muV, '--', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.ref + 0.3, ...
        'DisplayName', 'Mean ($\mu$)');
    h3s   = xline(ax, muV - 3*sigV, ':', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.ref + 0.2, ...
        'DisplayName', '$\mu \pm 3\sigma$');
    xline(ax, muV + 3*sigV, ':', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.ref + 0.2, ...
        'HandleVisibility', 'off');

    yTop = max([hHist.Values, yPdf]) * 1.28;
    set(ax, 'YLim', [0, yTop]);
    set(ax, 'XLim', [min(min(samples), muV - 3.2*sigV) - 0.15*sigV, ...
                     max(max(samples), muV + 3.2*sigV) + 0.15*sigV]);

    fmtStr  = mcSpecs{k, 7};
    statTxt = sprintf(['$\\mu = ' fmtStr '$\n$\\sigma = ' fmtStr '$\n$\\sigma/\\mu = %.2f\\%%$'], ...
        muV, sigV, cvPct);
    text(ax, 0.03, 0.94, statTxt, 'Units', 'normalized', ...
        'VerticalAlignment', 'top', 'HorizontalAlignment', 'left', ...
        'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', 'k', ...
        'BackgroundColor', 'w', 'EdgeColor', [0.7, 0.7, 0.7], 'LineWidth', 0.8, 'Margin', 5);

    xlabel(ax, mcSpecs{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    ylabel(ax, 'Sample Count', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    title(ax, mcSpecs{k, 3}, 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
    styleAxes(ax, cfg, false);
    legend(ax, [hHist, hFit, hMu, h3s], 'Location', 'southoutside', 'NumColumns', 4, ...
        'Interpreter', 'latex', 'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
    exportAndClose(fig, cfg, outName);
end

fprintf('All 25 individual figures successfully exported to: %s\n', cfg.outDir);

%% ========================================================================
%  LOCAL HELPER FUNCTIONS
%  ========================================================================

function [fig, ax] = createSinglePlot(posInches)
%CREATESINGLEPLOT Create a white-background light-theme figure and single axes.
    fig = figure('Color', 'w', 'Units', 'inches', 'Position', posInches);
    if isprop(fig, 'Theme')
        fig.Theme = 'light';
    end
    ax = axes(fig);
    hold(ax, 'on');
end

function [xHeaders, X, Y] = loadPairedCsv(filePath)
%LOADPAIREDCSV Read Cadence ViVA paired (X, Y) CSV files safely.
    fid = fopen(filePath, 'r');
    assert(fid ~= -1, 'Unable to open file: %s', filePath);
    headerLine = fgetl(fid);
    fclose(fid);

    rawHeaders = parseCsvHeaderLine(headerLine);
    dataMat    = readmatrix(filePath, 'NumHeaderLines', 1, 'FileType', 'text');

    nCols  = size(dataMat, 2);
    nPairs = floor(nCols / 2);
    X = dataMat(:, 1:2:(2*nPairs));
    Y = dataMat(:, 2:2:(2*nPairs));
    xHeaders = rawHeaders(1:2:(2*nPairs));
end

function headers = parseCsvHeaderLine(lineStr)
%PARSECSVHEADERLINE Parse quoted or unquoted CSV header fields cleanly.
    headers  = {};
    inQuotes = false;
    buf      = '';
    for i = 1:length(lineStr)
        ch = lineStr(i);
        if ch == '"'
            inQuotes = ~inQuotes;
        elseif ch == ',' && ~inQuotes
            headers{end+1} = strtrim(buf); %#ok<AGROW>
            buf = '';
        else
            buf(end+1) = ch; %#ok<AGROW>
        end
    end
    headers{end+1} = strtrim(buf); %#ok<AGROW>
end

function idx = findHeaderIndex(headers, pattern)
%FINDHEADERINDEX Return first column-pair index matching pattern.
    matches = find(contains(headers, pattern));
    assert(~isempty(matches), 'Header pattern not found: %s', pattern);
    idx = matches(1);
end

function styleAxes(ax, cfg, isLogX)
%STYLEAXES Apply consistent publication-quality styling to an axes object.
    set(ax, ...
        'Color', 'w', ...
        'XColor', 'k', ...
        'YColor', 'k', ...
        'FontSize', cfg.font.tickLabel, ...
        'TickLabelInterpreter', 'latex', ...
        'LineWidth', cfg.lw.axis, ...
        'Box', 'on', ...
        'TickDir', 'in', ...
        'TickLength', [0.012, 0.012], ...
        'XGrid', 'on', ...
        'YGrid', 'on', ...
        'GridColor', cfg.colors.grayGrid, ...
        'GridAlpha', 0.45, ...
        'GridLineStyle', '-', ...
        'XMinorTick', 'on', ...
        'YMinorTick', 'on', ...
        'Layer', 'top');

    if isLogX || strcmp(get(ax, 'YScale'), 'log')
        set(ax, ...
            'XMinorGrid', 'on', ...
            'YMinorGrid', 'off', ...
            'MinorGridColor', cfg.colors.grayGrid, ...
            'MinorGridAlpha', 0.22, ...
            'MinorGridLineStyle', ':');
        if strcmp(get(ax, 'YScale'), 'log')
            set(ax, 'YMinorGrid', 'on');
        end
    else
        set(ax, 'XMinorGrid', 'off', 'YMinorGrid', 'off');
    end
end

function plotPvtTempPanel(ax, headers, X, Y, yScale, cfg)
%PLOTPVTTEMPPANEL Plot all process-voltage-temperature curves consistently.
    hold(ax, 'on');
    for c = 1:numel(headers)
        hdr = headers{c};

        pIdx = 1;
        for k = 1:numel(cfg.corners.names)
            if contains(hdr, cfg.corners.names{k})
                pIdx = k;
                break;
            end
        end

        vIdx = 1;
        if contains(hdr, 'Vsup=1.62')
            vIdx = 2;
        elseif contains(hdr, 'Vsup=1.98')
            vIdx = 3;
        end

        xv    = X(:, c);
        yv    = Y(:, c) * yScale;
        valid = ~isnan(xv) & ~isnan(yv);

        plot(ax, xv(valid), yv(valid), ...
            'Color', cfg.corners.colors{pIdx}, ...
            'LineStyle', cfg.vsup.lineStyles{vIdx}, ...
            'LineWidth', cfg.vsup.lineWidths(vIdx), ...
            'Marker', cfg.corners.markers{pIdx}, ...
            'MarkerSize', cfg.ms.small, ...
            'MarkerFaceColor', 'w', ...
            'HandleVisibility', 'off');
    end

    set(ax, 'XLim', [-48, 133], 'XTick', [-40, 0, 27, 50, 75, 100, 125]);
    styleAxes(ax, cfg, false);
end

function [legHandles, legLabels] = buildPvtKeyHandles(ax, cfg)
%BUILDPVTKEYHANDLES Create dummy handles for concise 8-entry PVT legend.
    legHandles = gobjects(0);
    legLabels  = {};
    for k = 1:numel(cfg.corners.names)
        legHandles(end+1) = plot(ax, NaN, NaN, '-', ...
            'Color', cfg.corners.colors{k}, 'LineWidth', cfg.lw.main, ...
            'Marker', cfg.corners.markers{k}, 'MarkerSize', cfg.ms.medium, ...
            'MarkerFaceColor', 'w'); %#ok<SAGROW>
        legLabels{end+1} = sprintf('Corner: $\\mathrm{%s}$', cfg.corners.labels{k}); %#ok<SAGROW>
    end
    vsupNames = {'$V_{\mathrm{DD}} = 1.80\,\mathrm{V}$', ...
                 '$V_{\mathrm{DD}} = 1.62\,\mathrm{V}$', ...
                 '$V_{\mathrm{DD}} = 1.98\,\mathrm{V}$'};
    for v = 1:numel(cfg.vsup.values)
        legHandles(end+1) = plot(ax, NaN, NaN, cfg.vsup.lineStyles{v}, ...
            'Color', cfg.colors.black, 'LineWidth', cfg.vsup.lineWidths(v)); %#ok<SAGROW>
        legLabels{end+1} = vsupNames{v}; %#ok<SAGROW>
    end
end

function exportAndClose(fig, cfg, baseName)
%EXPORTANDCLOSE Export figure to 600-DPI PNG, vector PDF, and .fig, then close.
    pngFile = fullfile(cfg.outDir, [baseName '.png']);
    pdfFile = fullfile(cfg.outDir, [baseName '.pdf']);
    figFile = fullfile(cfg.outDir, [baseName '.fig']);

    exportgraphics(fig, pngFile, 'Resolution', cfg.exportDPI, 'BackgroundColor', 'white');
    exportgraphics(fig, pdfFile, 'ContentType', 'vector', 'BackgroundColor', 'white');
    savefig(fig, figFile);
    close(fig);
end
