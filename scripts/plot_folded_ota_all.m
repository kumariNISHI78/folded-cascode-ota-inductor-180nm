%% Folded OTA: Individual Publication-Quality Plots for All 20 Cadence CSV Files
% Generates standalone, single-axes, publication-ready figures (600 DPI PNG,
% vector PDF, and editable .fig) for every dataset and PVT combination:
%   1) Nominal AC & Noise responses                               ( 8 figures)
%   2) PVT temperature sweeps across 5 corners x 3 Vdd            ( 5 figures)
%   3) PVT frequency sweeps separated by process corner (TT..SF)  (35 figures)
%   4) PVT frequency sweeps separated by Vdd at 27 degC (5 proc)  (21 figures)
%   5) Monte Carlo distributions (N = 200 runs)                   ( 5 figures)
%
% Total: 74 standalone figures saved in OTA_figures/
% Tested on MATLAB R2025a (compatible with R2020b+).

clear; close all; clc;

%% ------------------------------------------------------------------------
%  1. CENTRALIZED CONFIGURATION (Paths, Typography, Line Styles, Colors)
%  ------------------------------------------------------------------------
required = {'Gain.csv', 'gain_mc.csv', 'gain_pvt.csv', 'gbw_csv.csv', ...
    'gbw_mc.csv', 'ip_noise_pvt.csv', 'mag_phase.csv', 'mag_pvt.csv', ...
    'noise_analysis.csv', 'noise_factor_pvt.csv', 'noise_figure_pvt.csv', ...
    'noisegain_pvt.csv', 'op_noise_pvt.csv', 'phase_pvt.csv', ...
    'phasemargin_mc.csv', 'phasemargin_pvt.csv', 'power_mc.csv', ...
    'power_pvt.csv', 'ugbw_mc.csv', 'ugbw_pvt.csv'};

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end

% Auto-detect CSV folder (script folder or current folder), else prompt
if all(cellfun(@(n) isfile(fullfile(scriptDir, n)), required))
    root = scriptDir;
elseif all(cellfun(@(n) isfile(fullfile(pwd, n)), required))
    root = pwd;
else
    root = uigetdir(pwd, 'Select the folder containing all 20 CSV files');
    if isequal(root, 0)
        error('No CSV folder selected.');
    end
end

missing = required(~cellfun(@(n) isfile(fullfile(root, n)), required));
if ~isempty(missing)
    error('Missing CSV files in %s: %s', root, strjoin(missing, ', '));
end

fprintf('Reading CSV files from: %s\n', root);
out = fullfile(root, 'OTA_figures');
if ~exist(out, 'dir')
    mkdir(out);
end

% Typography & geometry configuration
cfg.font.title     = 21;    % 20-24 pt
cfg.font.axisLabel = 18.5;  % 18-22 pt
cfg.font.tickLabel = 14.5;  % 14-16 pt
cfg.font.legend    = 13.5;  % 13-16 pt
cfg.font.annot     = 13;

cfg.lw.axis        = 1.75;  % 1.5-2.0 pt
cfg.lw.main        = 2.4;   % 2.0-3.0 pt
cfg.lw.secondary   = 2.0;   % 2.0-3.0 pt
cfg.lw.ref         = 1.5;
cfg.ms.small       = 6.5;   % 6-9 pt
cfg.ms.medium      = 7.5;   % 6-9 pt
cfg.ms.callout     = 8.5;

% Colorblind-friendly, high-contrast palettes (no pale/light yellow)
cfg.colors.blue      = [0.00, 0.42, 0.72];
cfg.colors.vermilion = [0.82, 0.24, 0.05];
cfg.colors.green     = [0.00, 0.58, 0.43];
cfg.colors.purple    = [0.52, 0.16, 0.55];
cfg.colors.orange    = [0.85, 0.48, 0.00];
cfg.colors.black     = [0.10, 0.10, 0.10];
cfg.colors.grid      = [0.78, 0.78, 0.78];

% 7 high-contrast colors for temperatures (-40 to 125 degC)
cfg.tempColors = [ ...
    0.00, 0.35, 0.70; ... % -40 C : Deep Blue
    0.00, 0.55, 0.72; ... %   0 C : Teal Blue
    0.00, 0.58, 0.43; ... %  27 C : Bluish Green
    0.45, 0.52, 0.10; ... %  50 C : Olive Green
    0.85, 0.48, 0.00; ... %  75 C : Dark Orange
    0.82, 0.24, 0.05; ... % 100 C : Vermilion
    0.52, 0.16, 0.55  ... % 125 C : Deep Purple
];

cfg.corners.names   = {'tt', 'ff', 'ss', 'fs', 'sf'};
cfg.corners.labels  = {'TT', 'FF', 'SS', 'FS', 'SF'};
cfg.corners.colors  = {cfg.colors.blue, cfg.colors.vermilion, ...
                       cfg.colors.green, cfg.colors.purple, cfg.colors.orange};
cfg.corners.markers = {'o', 's', 'd', '^', 'v'};

cfg.vsup.values     = [1.80, 1.62, 1.98];
cfg.vsup.tags       = {'1p80V', '1p62V', '1p98V'};
cfg.vsup.styles     = {'-', '--', ':'};
cfg.vsup.widths     = [2.3, 2.0, 2.2];

cfg.exportDPI       = 600;
totalFigs           = 74;
figCounter          = 0;

%% ------------------------------------------------------------------------
%  2. NOMINAL FREQUENCY & NOISE RESPONSES (8 Individual Figures)
%  ------------------------------------------------------------------------
nom = { ...
    'Gain.csv',           'Nominal_AC_Gain',     'Nominal Open-Loop AC Gain',               'Voltage Gain ($\mathrm{dB}$)',                  1, 1, false, true,  false; ...
    'mag_phase.csv',      'Nominal_Magnitude',   'Nominal Open-Loop Gain Magnitude',        'Magnitude ($\mathrm{dB}$)',                     1, 1, false, true,  false; ...
    'mag_phase.csv',      'Nominal_Phase',       'Nominal Open-Loop Phase Response',        'Phase ($^\circ$)',                              2, 1, false, false, true;  ...
    'noise_analysis.csv', 'Nominal_Noise_Factor','Nominal Noise Factor',                    'Noise Factor (Linear)',                         1, 1, true,  false, false; ...
    'noise_analysis.csv', 'Nominal_Noise_Figure','Nominal Noise Figure',                    'Noise Figure ($\mathrm{dB}$)',                  2, 1, false, false, false; ...
    'noise_analysis.csv', 'Nominal_Noise_Gain',  'Nominal Periodic Noise Transfer Gain',    'Noise Transfer Gain ($\mathrm{V}/\mathrm{V}$)', 3, 1, true,  false, false; ...
    'noise_analysis.csv', 'Nominal_Input_Noise', 'Nominal Input-Referred Noise Density',    'Input Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)', 4, 1, true,  false, false; ...
    'noise_analysis.csv', 'Nominal_Output_Noise','Nominal Output Noise Density',            'Output Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)',5, 1, true,  false, false  ...
};

for k = 1:size(nom, 1)
    figCounter = figCounter + 1;
    fprintf('[%2d/%d] %s -> %s\n', figCounter, totalFigs, nom{k, 1}, nom{k, 2});
    [A, ~] = loadcsv(root, nom{k, 1});
    j = 2 * nom{k, 5} - 1;
    x = A(:, j);
    y = A(:, j + 1) * nom{k, 6};

    [f, ax] = createLightFigure([1.0, 1.0, 8.8, 6.0], cfg);
    mkIdx   = round(linspace(1, numel(x), 11));
    hCurve  = plot(ax, x, y, '-', 'Color', cfg.colors.blue, 'LineWidth', cfg.lw.main, ...
        'Marker', 'o', 'MarkerIndices', mkIdx, 'MarkerSize', cfg.ms.medium, ...
        'MarkerFaceColor', 'w', ...
        'DisplayName', 'Nominal ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)');

    set(ax, 'XScale', 'log', 'XLim', [min(x), max(x)]);
    if nom{k, 7}
        set(ax, 'YScale', 'log');
    end
    styleAxes(ax, cfg, true);

    legHandles = hCurve;
    if nom{k, 8}
        dcGain = y(1);
        t3dB   = dcGain - 10 * log10(2);
        f3dB   = 10.^interp1(y, log10(x), t3dB, 'linear');
        h3Ref  = yline(ax, t3dB, '--', 'Color', cfg.colors.purple, 'LineWidth', cfg.lw.ref, ...
            'DisplayName', '$-3\,\mathrm{dB}$ Cutoff');
        plot(ax, f3dB, t3dB, 'p', 'Color', cfg.colors.purple, ...
            'MarkerFaceColor', cfg.colors.purple, 'MarkerSize', cfg.ms.callout + 1.5, ...
            'HandleVisibility', 'off');
        text(ax, x(1) * 2.2, dcGain - 12, sprintf('$A_0 = %.2f\\,\\mathrm{dB}$', dcGain), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.blue, ...
            'BackgroundColor', 'w', 'Margin', 2);
        text(ax, f3dB * 1.6, t3dB + 4.5, sprintf('$f_{-3\\mathrm{dB}} = %.2f\\,\\mathrm{kHz}$', f3dB / 1e3), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.purple, ...
            'BackgroundColor', 'w', 'Margin', 2);
        legHandles(end+1) = h3Ref; %#ok<SAGROW>

        if min(y) <= 0 && max(y) >= 0
            f0dB  = 10.^interp1(y, log10(x), 0.0, 'linear');
            h0Ref = yline(ax, 0, ':', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.ref + 0.2, ...
                'DisplayName', '$0\,\mathrm{dB}$ Unity-Gain');
            xline(ax, f0dB, ':', 'Color', [0.35, 0.35, 0.35], 'LineWidth', 1.2, 'HandleVisibility', 'off');
            plot(ax, f0dB, 0, 'o', 'Color', cfg.colors.black, 'MarkerFaceColor', cfg.colors.orange, ...
                'MarkerSize', cfg.ms.callout, 'HandleVisibility', 'off');
            text(ax, f0dB * 0.78, -9.5, sprintf('$f_{0\\mathrm{dB}} = %.2f\\,\\mathrm{MHz}$', f0dB / 1e6), ...
                'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.black, ...
                'HorizontalAlignment', 'right', 'BackgroundColor', 'w', 'Margin', 2);
            set(ax, 'YLim', [floor(min(y)/10)*10 - 5, ceil(max(y)/10)*10 + 6]);
            legHandles(end+1) = h0Ref; %#ok<SAGROW>
        else
            set(ax, 'YLim', [10, 68]);
        end
    elseif nom{k, 9}
        magCol = A(:, 2);
        f0dB   = 10.^interp1(magCol, log10(x), 0.0, 'linear');
        ph0dB  = interp1(log10(x), y, log10(f0dB), 'linear');
        pmDeg  = 180.0 + ph0dB;
        h180   = yline(ax, -180, '--', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.ref, ...
            'DisplayName', '$-180^\circ$ Stability Limit');
        xline(ax, f0dB, ':', 'Color', [0.35, 0.35, 0.35], 'LineWidth', 1.2, 'HandleVisibility', 'off');
        plot(ax, [f0dB, f0dB], [-180, ph0dB], '-', 'Color', cfg.colors.orange, 'LineWidth', 2.2, 'HandleVisibility', 'off');
        plot(ax, f0dB, ph0dB, 'o', 'Color', cfg.colors.black, 'MarkerFaceColor', cfg.colors.orange, ...
            'MarkerSize', cfg.ms.callout, 'HandleVisibility', 'off');
        text(ax, f0dB * 0.04, -138, sprintf('$\\mathrm{PM} = %.2f^\\circ$ at $f_{0\\mathrm{dB}}$', pmDeg), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.annot, 'Color', cfg.colors.black, ...
            'BackgroundColor', 'w', 'EdgeColor', cfg.colors.orange, 'LineWidth', 1.0, 'Margin', 4);
        set(ax, 'YLim', [-200, 15], 'YTick', -180:45:0);
        legHandles(end+1) = h180; %#ok<SAGROW>
    else
        setTightYLimits(ax, y, nom{k, 7});
    end

    setLogXTicks(ax, x);
    xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    ylabel(ax, nom{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    title(ax, nom{k, 3}, 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
    lgd = legend(ax, legHandles, 'Location', 'southwest', 'Interpreter', 'latex', ...
        'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]); %#ok<NASGU>
    saveplot(f, out, nom{k, 2}, cfg.exportDPI);
end

%% ------------------------------------------------------------------------
%  3. PVT TEMPERATURE SWEEPS (5 Individual Figures)
%  ------------------------------------------------------------------------
pvt = { ...
    'gain_pvt.csv',        'PVT_Gain',         'Open-Loop DC Gain Across PVT Corners',         'DC Gain ($\mathrm{dB}$)',         1,    [28, 76],   30:10:70; ...
    'gbw_csv.csv',         'PVT_GBW',          'Gain-Bandwidth Product Across PVT Corners',    '$\mathrm{GBW}$ ($\mathrm{MHz}$)',  1e-6, [10, 125],  20:20:120; ...
    'ugbw_pvt.csv',        'PVT_UGBW',         'Unity-Gain Bandwidth Across PVT Corners',      '$\mathrm{UGBW}$ ($\mathrm{MHz}$)', 1e-6, [0, 2.6],   0:0.5:2.5; ...
    'phasemargin_pvt.csv', 'PVT_Phase_Margin', 'Phase Margin Across PVT Corners',              'Phase Margin ($^\circ$)',         1,    [84, 91],   84:1:91; ...
    'power_pvt.csv',       'PVT_Power',        'Static Power Dissipation Across PVT Corners',  'Power ($\mu\mathrm{W}$)',         1e6,  [150, 700], 200:100:700 ...
};

for k = 1:size(pvt, 1)
    figCounter = figCounter + 1;
    fprintf('[%2d/%d] %s -> %s\n', figCounter, totalFigs, pvt{k, 1}, pvt{k, 2});
    [A, H]  = loadcsv(root, pvt{k, 1});
    [f, ax] = createLightFigure([1.0, 1.0, 9.8, 5.8], cfg);

    for j = 1:2:size(A, 2)
        [c, s, mk] = cornerstyle(H{j}, cfg);
        x  = A(:, j);
        y  = A(:, j + 1) * pvt{k, 5};
        ok = isfinite(x) & isfinite(y);
        if ~any(ok), continue; end
        plot(ax, x(ok), y(ok), 'Color', c, 'LineStyle', s, 'LineWidth', cfg.lw.secondary, ...
            'Marker', mk, 'MarkerSize', cfg.ms.small, 'MarkerFaceColor', 'w', ...
            'HandleVisibility', 'off');
    end

    set(ax, 'XLim', [-48, 133], 'XTick', [-40, 0, 27, 50, 75, 100, 125], ...
        'YLim', pvt{k, 6}, 'YTick', pvt{k, 7});
    styleAxes(ax, cfg, false);
    xlabel(ax, 'Temperature ($^\circ\mathrm{C}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    ylabel(ax, pvt{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    title(ax, pvt{k, 3}, 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');

    [legH, legL] = buildTempPvtLegend(ax, cfg);
    lgd = legend(ax, legH, legL, 'Location', 'eastoutside', 'Interpreter', 'latex', ...
        'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
    title(lgd, 'PVT Encoding Key', 'Interpreter', 'latex', 'FontSize', cfg.font.legend + 1, 'Color', 'k');
    saveplot(f, out, pvt{k, 2}, cfg.exportDPI);
end

%% ------------------------------------------------------------------------
%  4. PVT FREQUENCY SWEEPS: SEPARATE FIGURES BY PROCESS CORNER (35 Figures)
%     AND BY SUPPLY VOLTAGE AT 27 degC (21 Figures)
%  ------------------------------------------------------------------------
% Note: op_noise_pvt.csv stores PSD in V^2/Hz; apply sqrt() (col 6 = true) so
% output noise is plotted accurately in V/sqrt(Hz) matching noise_analysis.csv.
freq = { ...
    'mag_pvt.csv',          'PVT_Freq_Magnitude',    'Open-Loop Magnitude',         'Magnitude ($\mathrm{dB}$)',                   false, false; ...
    'phase_pvt.csv',        'PVT_Freq_Phase',        'Open-Loop Phase',             'Phase ($^\circ$)',                              false, false; ...
    'ip_noise_pvt.csv',     'PVT_Freq_Input_Noise',  'Input-Referred Noise',        'Input Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)', true,  false; ...
    'op_noise_pvt.csv',     'PVT_Freq_Output_Noise', 'Output Noise',                'Output Noise ($\mathrm{V}/\sqrt{\mathrm{Hz}}$)',true,  true;  ...
    'noise_factor_pvt.csv', 'PVT_Freq_Noise_Factor', 'Noise Factor',                'Noise Factor (Linear)',                         true,  false; ...
    'noise_figure_pvt.csv', 'PVT_Freq_Noise_Figure', 'Noise Figure',                'Noise Figure ($\mathrm{dB}$)',                  false, false; ...
    'noisegain_pvt.csv',    'PVT_Freq_Noise_Gain',   'Periodic Noise Transfer Gain','Noise Transfer Gain ($\mathrm{V}/\mathrm{V}$)', true,  false  ...
};

temps = [-40, 0, 27, 50, 75, 100, 125];

for k = 1:size(freq, 1)
    [A, H] = loadcsv(root, freq{k, 1});
    if freq{k, 6}
        A(:, 2:2:end) = sqrt(max(A(:, 2:2:end), 0)); % V^2/Hz -> V/sqrt(Hz)
    end

    % Compute shared X and Y limits across all 106 curves for consistent comparison
    xAll   = A(:, 1:2:end);
    yAll   = A(:, 2:2:end);
    xLim   = [min(xAll(:)), max(xAll(:))];
    isLogY = freq{k, 5};
    if isLogY
        posY = yAll(yAll > 0);
        yLim = [10^(floor(log10(min(posY)) * 2) / 2), 10^(ceil(log10(max(posY)) * 2) / 2)];
    else
        ySpan = max(yAll(:)) - min(yAll(:));
        yLim  = [min(yAll(:)) - 0.05 * ySpan, max(yAll(:)) + 0.05 * ySpan];
    end
    jNom = find(contains(H, 'Corner=nom'), 1);

    % --- 4A: One standalone figure per Process Corner (TT, FF, SS, FS, SF) ---
    for p = 1:numel(cfg.corners.names)
        figCounter = figCounter + 1;
        outName = sprintf('%s_%s', freq{k, 2}, cfg.corners.labels{p});
        fprintf('[%2d/%d] %s -> %s\n', figCounter, totalFigs, freq{k, 1}, outName);

        [f, ax] = createLightFigure([1.0, 1.0, 10.2, 6.0], cfg);
        for j = 1:2:size(A, 2)
            h = H{j};
            if ~contains(h, [':' cfg.corners.names{p} '_18']) || contains(h, 'Corner=nom')
                continue;
            end
            tok = regexp(h, 'temperature=([-\d.]+)', 'tokens', 'once');
            if isempty(tok), continue; end
            [~, tIdx] = min(abs(temps - str2double(tok{1})));
            [~, lStyle, ~] = cornerstyle(h, cfg);
            plot(ax, A(:, j), A(:, j + 1), 'Color', cfg.tempColors(tIdx, :), ...
                'LineStyle', lStyle, 'LineWidth', 1.8, 'HandleVisibility', 'off');
        end

        if ~isempty(jNom)
            plot(ax, A(:, jNom), A(:, jNom + 1), 'k-', 'LineWidth', 2.5, 'HandleVisibility', 'off');
        end

        set(ax, 'XScale', 'log', 'XLim', xLim, 'YLim', yLim);
        if isLogY
            set(ax, 'YScale', 'log');
        end
        setLogXTicks(ax, xAll(:, 1));
        styleAxes(ax, cfg, true);
        xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
        ylabel(ax, freq{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
        title(ax, sprintf('%s --- Process Corner %s (0.18-$\\mu\\mathrm{m}$ CMOS)', ...
            freq{k, 3}, cfg.corners.labels{p}), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');

        [legH, legL] = buildFreqCornerLegend(ax, temps, cfg);
        lgd = legend(ax, legH, legL, 'Location', 'eastoutside', ...
            'Interpreter', 'latex', 'FontSize', cfg.font.legend, ...
            'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
        title(lgd, sprintf('%s Sweep Key', cfg.corners.labels{p}), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.legend + 1, 'Color', 'k');
        saveplot(f, out, outName, cfg.exportDPI);
    end

    % --- 4B: One standalone figure per Supply Voltage (1.80 V, 1.62 V, 1.98 V) at T = 27 degC ---
    for v = 1:numel(cfg.vsup.values)
        figCounter = figCounter + 1;
        vVal    = cfg.vsup.values(v);
        outName = sprintf('%s_Vdd_%s', freq{k, 2}, cfg.vsup.tags{v});
        fprintf('[%2d/%d] %s -> %s\n', figCounter, totalFigs, freq{k, 1}, outName);

        [f, ax] = createLightFigure([1.0, 1.0, 9.6, 6.0], cfg);
        legH = gobjects(0);
        legL = {};
        for p = 1:numel(cfg.corners.names)
            pat1 = sprintf(':%s_18,Vsup=%g,temperature=27', cfg.corners.names{p}, vVal);
            jMatch = find(contains(H, pat1) & ~contains(H, 'Corner=nom'), 1);
            if isempty(jMatch), continue; end
            mkIdx = round(linspace(1, size(A, 1), 10));
            hLine = plot(ax, A(:, jMatch), A(:, jMatch + 1), '-', ...
                'Color', cfg.corners.colors{p}, 'LineWidth', cfg.lw.main, ...
                'Marker', cfg.corners.markers{p}, 'MarkerIndices', mkIdx, ...
                'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w', ...
                'DisplayName', sprintf('Corner: $\\mathrm{%s}$', cfg.corners.labels{p}));
            legH(end+1) = hLine; %#ok<SAGROW>
            legL{end+1} = sprintf('Corner: $\\mathrm{%s}$', cfg.corners.labels{p}); %#ok<SAGROW>
        end

        set(ax, 'XScale', 'log', 'XLim', xLim, 'YLim', yLim);
        if isLogY
            set(ax, 'YScale', 'log');
        end
        setLogXTicks(ax, xAll(:, 1));
        styleAxes(ax, cfg, true);
        xlabel(ax, 'Frequency ($\mathrm{Hz}$)', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
        ylabel(ax, freq{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
        title(ax, sprintf('%s at $V_{\\mathrm{DD}} = %.2f\\,\\mathrm{V}$, $T = 27\\,^\\circ\\mathrm{C}$', ...
            freq{k, 3}, vVal), ...
            'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');

        lgd = legend(ax, legH, legL, 'Location', 'eastoutside', ...
            'Interpreter', 'latex', 'FontSize', cfg.font.legend, ...
            'Box', 'on', 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]);
        title(lgd, 'Process Corners', 'Interpreter', 'latex', 'FontSize', cfg.font.legend + 1, 'Color', 'k');
        saveplot(f, out, outName, cfg.exportDPI);
    end
end

%% ------------------------------------------------------------------------
%  5. MONTE CARLO DISTRIBUTIONS (5 Individual Figures, N = 200 Runs)
%  ------------------------------------------------------------------------
mc = { ...
    'gain_mc.csv',        'MC_Gain',         'Monte Carlo DC Gain Distribution ($N=200$)',         'DC Gain ($\mathrm{dB}$)',         1,    cfg.colors.blue,      '%.2f'; ...
    'gbw_mc.csv',         'MC_GBW',          'Monte Carlo GBW Distribution ($N=200$)',             '$\mathrm{GBW}$ ($\mathrm{MHz}$)',  1e-6, cfg.colors.vermilion, '%.2f'; ...
    'ugbw_mc.csv',        'MC_UGBW',         'Monte Carlo UGBW Distribution ($N=200$)',            '$\mathrm{UGBW}$ ($\mathrm{MHz}$)', 1e-6, cfg.colors.green,     '%.3f'; ...
    'phasemargin_mc.csv', 'MC_Phase_Margin', 'Monte Carlo Phase Margin Distribution ($N=200$)',    'Phase Margin ($^\circ$)',         1,    cfg.colors.purple,    '%.3f'; ...
    'power_mc.csv',       'MC_Power',        'Monte Carlo Static Power Distribution ($N=200$)',    'Power ($\mu\mathrm{W}$)',         1e6,  cfg.colors.orange,    '%.2f'  ...
};

for k = 1:size(mc, 1)
    figCounter = figCounter + 1;
    fprintf('[%2d/%d] %s -> %s\n', figCounter, totalFigs, mc{k, 1}, mc{k, 2});
    [A, ~]  = loadcsv(root, mc{k, 1});
    samples = A(:, 1) * mc{k, 5};
    samples = samples(isfinite(samples));
    N       = numel(samples);
    mu      = mean(samples);
    sd      = std(samples, 0);
    cvPct   = 100 * sd / abs(mu);

    [f, ax] = createLightFigure([1.0, 1.0, 8.8, 6.4], cfg);
    hHist   = histogram(ax, samples, 15, 'FaceColor', mc{k, 6}, 'FaceAlpha', 0.68, ...
        'EdgeColor', cfg.colors.black, 'LineWidth', 1.0, 'DisplayName', 'Monte Carlo ($N=200$)');
    binW    = hHist.BinWidth;
    xGrid   = linspace(min(samples) - 0.5 * sd, max(samples) + 0.5 * sd, 300);
    yPdf    = N * binW * (1 / (sd * sqrt(2 * pi))) * exp(-0.5 * ((xGrid - mu) / sd).^2);
    hFit    = plot(ax, xGrid, yPdf, '-', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.main, ...
        'DisplayName', 'Gaussian Fit');
    hMu     = xline(ax, mu, '--', 'Color', cfg.colors.black, 'LineWidth', cfg.lw.ref + 0.3, ...
        'DisplayName', 'Mean ($\mu$)');
    h3s     = xline(ax, mu - 3 * sd, ':', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.ref + 0.2, ...
        'DisplayName', '$\mu \pm 3\sigma$');
    xline(ax, mu + 3 * sd, ':', 'Color', cfg.colors.vermilion, 'LineWidth', cfg.lw.ref + 0.2, ...
        'HandleVisibility', 'off');

    set(ax, 'YLim', [0, max([hHist.Values, yPdf]) * 1.28], ...
        'XLim', [min(min(samples), mu - 3.2 * sd) - 0.15 * sd, max(max(samples), mu + 3.2 * sd) + 0.15 * sd]);
    styleAxes(ax, cfg, false);

    fmt     = mc{k, 7};
    statTxt = sprintf(['$\\mu = ' fmt '$\n$\\sigma = ' fmt '$\n$\\sigma/\\mu = %.2f\\%%$'], mu, sd, cvPct);
    text(ax, 0.03, 0.94, statTxt, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
        'HorizontalAlignment', 'left', 'Interpreter', 'latex', 'FontSize', cfg.font.annot, ...
        'Color', 'k', 'BackgroundColor', 'w', 'EdgeColor', [0.7, 0.7, 0.7], 'LineWidth', 0.8, 'Margin', 5);

    xlabel(ax, mc{k, 4}, 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    ylabel(ax, 'Sample Count', 'Interpreter', 'latex', 'FontSize', cfg.font.axisLabel, 'Color', 'k');
    title(ax, mc{k, 3}, 'Interpreter', 'latex', 'FontSize', cfg.font.title, 'Color', 'k');
    lgd = legend(ax, [hHist, hFit, hMu, h3s], 'Location', 'southoutside', 'NumColumns', 4, ...
        'Interpreter', 'latex', 'FontSize', cfg.font.legend, 'Box', 'on', 'Color', 'w', ...
        'TextColor', 'k', 'EdgeColor', [0.65, 0.65, 0.65]); %#ok<NASGU>
    saveplot(f, out, mc{k, 2}, cfg.exportDPI);
end

fprintf('All %d standalone figures saved in %s\n', figCounter, out);

%% ========================================================================
%  HELPER FUNCTIONS
%  ========================================================================

function [A, H] = loadcsv(root, name)
    p   = fullfile(root, name);
    fid = fopen(p, 'r');
    assert(fid >= 0, 'Cannot open %s', p);
    line = fgetl(fid);
    fclose(fid);

    H = regexp(line, ',(?=(?:[^"]*"[^"]*")*[^"]*$)', 'split');
    H = cellfun(@(s) strtrim(strrep(s, '"', '')), H, 'UniformOutput', false);
    A = readmatrix(p, 'NumHeaderLines', 1, 'FileType', 'text');
    assert(size(A, 2) == numel(H), 'Header mismatch in %s', name);
end

function [f, ax] = createLightFigure(posInches, cfg)
    f = figure('Color', 'w', 'Units', 'inches', 'Position', posInches);
    if isprop(f, 'Theme')
        f.Theme = 'light';
    end
    ax = axes(f);
    hold(ax, 'on');
    set(ax, 'FontSize', cfg.font.tickLabel);
end

function styleAxes(ax, cfg, isLogX)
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
        'GridColor', cfg.colors.grid, ...
        'GridAlpha', 0.45, ...
        'GridLineStyle', '-', ...
        'XMinorTick', 'on', ...
        'YMinorTick', 'on', ...
        'Layer', 'top');

    if isLogX || strcmp(get(ax, 'YScale'), 'log')
        set(ax, 'XMinorGrid', 'on', 'MinorGridColor', cfg.colors.grid, ...
            'MinorGridAlpha', 0.22, 'MinorGridLineStyle', ':');
        if strcmp(get(ax, 'YScale'), 'log')
            set(ax, 'YMinorGrid', 'on');
        else
            set(ax, 'YMinorGrid', 'off');
        end
    else
        set(ax, 'XMinorGrid', 'off', 'YMinorGrid', 'off');
    end
end

function setLogXTicks(ax, xVec)
    lo = ceil(log10(min(xVec(xVec > 0))));
    hi = floor(log10(max(xVec)));
    step = max(1, ceil((hi - lo) / 5));
    set(ax, 'XTick', 10.^(lo:step:hi));
end

function setTightYLimits(ax, y, isLogY)
    if isLogY
        pos = y(y > 0);
        set(ax, 'YLim', [10^(floor(log10(min(pos)) * 2) / 2), 10^(ceil(log10(max(pos)) * 2) / 2)]);
    else
        sp = max(y) - min(y);
        set(ax, 'YLim', [min(y) - 0.08 * sp, max(y) + 0.08 * sp]);
    end
end

function [c, s, mk] = cornerstyle(h, cfg)
    idx = 1;
    tok = regexp(h, ':([a-z]+)_18', 'tokens', 'once');
    if ~isempty(tok)
        q = find(strcmp(cfg.corners.names, tok{1}), 1);
        if ~isempty(q), idx = q; end
    end
    v = regexp(h, 'Vsup=([\d.]+)', 'tokens', 'once');
    voltage = 1.80;
    if ~isempty(v), voltage = str2double(v{1}); end
    [~, vIdx] = min(abs(cfg.vsup.values - voltage));
    c  = cfg.corners.colors{idx};
    s  = cfg.vsup.styles{vIdx};
    mk = cfg.corners.markers{idx};
end

function [legH, legL] = buildTempPvtLegend(ax, cfg)
    legH = gobjects(0);
    legL = {};
    for k = 1:numel(cfg.corners.names)
        legH(end+1) = plot(ax, NaN, NaN, '-', 'Color', cfg.corners.colors{k}, ...
            'LineWidth', cfg.lw.main, 'Marker', cfg.corners.markers{k}, ...
            'MarkerSize', cfg.ms.medium, 'MarkerFaceColor', 'w'); %#ok<SAGROW>
        legL{end+1} = sprintf('Corner: $\\mathrm{%s}$', cfg.corners.labels{k}); %#ok<SAGROW>
    end
    for v = 1:numel(cfg.vsup.values)
        legH(end+1) = plot(ax, NaN, NaN, cfg.vsup.styles{v}, ...
            'Color', cfg.colors.black, 'LineWidth', cfg.vsup.widths(v)); %#ok<SAGROW>
        legL{end+1} = sprintf('$V_{\\mathrm{DD}} = %.2f\\,\\mathrm{V}$', cfg.vsup.values(v)); %#ok<SAGROW>
    end
end

function [legH, legL] = buildFreqCornerLegend(ax, temps, cfg)
    legH = gobjects(0);
    legL = {};
    for i = 1:numel(temps)
        legH(end+1) = plot(ax, NaN, NaN, '-', 'Color', cfg.tempColors(i, :), 'LineWidth', 2.2); %#ok<SAGROW>
        legL{end+1} = sprintf('$T = %g\\,^\\circ\\mathrm{C}$', temps(i)); %#ok<SAGROW>
    end
    for v = 1:numel(cfg.vsup.values)
        legH(end+1) = plot(ax, NaN, NaN, cfg.vsup.styles{v}, ...
            'Color', cfg.colors.black, 'LineWidth', cfg.vsup.widths(v)); %#ok<SAGROW>
        legL{end+1} = sprintf('$V_{\\mathrm{DD}} = %.2f\\,\\mathrm{V}$', cfg.vsup.values(v)); %#ok<SAGROW>
    end
    legH(end+1) = plot(ax, NaN, NaN, 'k-', 'LineWidth', 2.6);
    legL{end+1} = 'Nominal ($\mathrm{TT},\,1.80\,\mathrm{V},\,27\,^\circ\mathrm{C}$)';
end

function saveplot(f, out, name, dpi)
    p = fullfile(out, strrep(name, ' ', '_'));
    exportgraphics(f, [p '.png'], 'Resolution', dpi, 'BackgroundColor', 'white');
    exportgraphics(f, [p '.pdf'], 'ContentType', 'vector', 'BackgroundColor', 'white');
    savefig(f, [p '.fig']);
    close(f);
end
