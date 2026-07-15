function [] = PlotAgedAbsorbanceComparison(data, FigureWidth)
%PlotAgedAbsorbanceComparison Plots median attenuation comparing aged vs unaged data
%
%   Detailed explanation:
%   This function generates one plot per material formulation ratio, overlaying 
%   the median spectral loss curves for both current (unaged) and aged data. 
%   Outlier filtering is strictly applied to the current data, while the aged 
%   data is processed without outlier filtering to preserve the natural 
%   degradation variance of the material.
%
%   Inputs:
%       data        - Main struct containing current and aged data sub-structs
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    data struct
    FigureWidth double
end

%% --- Initialization ---
% Access the current and aged data sub-structs
currentAbs = data.current.absorbance;
agedAbs = data.aged.absorbance;

% Get unique ratios and wavelengths (natively as vertical columns)
ratios = unique(currentAbs.ratio);
wavelengths = unique(currentAbs.wavelength);

% Retrieve the pre-calculated baseline shift from DataFormatting
shift = data.baseline_shift;

%% --- Visualization Loop ---
for ratioidx = 1:length(ratios)

    % Skip the baseline calibration data
    if strcmp(ratios(ratioidx), 'Baseline')
        continue; 
    end

    figName = sprintf('Aged vs Unaged Spectral Loss - %s', replace(ratios(ratioidx), '-', ':'));
    fig = figure('Name', figName);
    axes1 = axes('Parent', fig);
    hold(axes1, 'on');

    % Preallocate arrays for speed
    current_median = zeros(length(wavelengths), 1);
    aged_median = zeros(length(wavelengths), 1);

    for w_idx = 1:length(wavelengths)
        
        % Filter for unaged (current) data WITH outlier filtering
        logic_current = currentAbs.wavelength == wavelengths(w_idx) & ...
                        ~logical(currentAbs.curve_outlier) & ...
                        strcmp(currentAbs.ratio, ratios(ratioidx));
        
        % Filter for aged data WITHOUT outlier filtering
        logic_aged = agedAbs.wavelength == wavelengths(w_idx) & ...
                     strcmp(agedAbs.ratio, ratios(ratioidx));
        
        % Calculate and store the medians
        current_median(w_idx) = median(currentAbs.dbpermm(logic_current), 'omitmissing');
        aged_median(w_idx) = median(agedAbs.dbpermm(logic_aged), 'omitmissing');
        
    end

    % Plot both medians with the baseline shift applied
    plot(axes1, wavelengths, current_median + shift, 'DisplayName', 'Unaged', 'LineWidth', 1.5, 'Color', 'b');
    plot(axes1, wavelengths, aged_median + shift, 'DisplayName', 'Aged', 'LineWidth', 1.5, 'LineStyle', '--', 'Color', 'r');

    %% --- Figure Formatting ---
    set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
    xlim(axes1, [400, 1100]);
    ylim(axes1, [0.005, 0.05]);
    yticks(axes1, 0:0.01:0.1);
    
    lgd = legend(axes1);
    lgd.Location = 'northwest';
    lgd.Position = lgd.Position + [0.2, -0.1, 0, 0];
    
    xlabel(axes1, 'Wavelength [nm]');
    ylabel(axes1, 'Attenuation Coefficient [dB/mm]');
    
    % Export figure using standard helper
    savename = strcat('Aged_vs_Unaged_SpectralLoss_', string(ratios(ratioidx)));
    ExportFigure(fig, savename, FigureWidth);

end

end