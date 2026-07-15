function [] = PlotAbsorbanceMedian(data, FigureWidth)
%PlotAbsorbanceMedian Plots the median attenuation coefficient for current data
%
%   Detailed explanation:
%   This function calculates and plots the median spectral loss (attenuation)
%   across all tested wavelengths for each material formulation ratio. It 
%   filters out specimens previously flagged as curve outliers and applies
%   the baseline shift calculated from empty glass slides.
%
%   Inputs:
%       data        - Main struct containing formatted current data
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    data struct
    FigureWidth double
end

%% --- Initialization ---
% Access the current (2025) data sub-struct
absData = data.current.absorbance;

% Get ratios and wavelengths from the current data (natively as columns)
ratios = unique(absData.ratio);
wavelengths = unique(absData.wavelength);

% Retrieve the pre-calculated baseline shift from the data struct
shift = data.baseline_shift;

%% --- Visualization Loop ---
fig = figure('Name', 'Shifted Spectral Loss Median Data');
axes1 = axes('Parent', fig);
hold(axes1, 'on');

% Preallocate a table to store the median data for the current ratio
mediandata = array2table([wavelengths, NaN(length(wavelengths), 1)], ...
                         'VariableNames', {'wavelength', 'dbpermm'});

for ratioidx = 1:length(ratios)
    
    if ~strcmp(ratios(ratioidx), 'Baseline')
        
        for w_idx = 1:length(wavelengths)
            
            % Isolate valid data for this specific wavelength and ratio
            logic_idx = absData.wavelength == wavelengths(w_idx) & ...
                        ~logical(absData.curve_outlier) & ...
                        strcmp(absData.ratio, ratios(ratioidx));
            
            % Extract the attenuation values and calculate the median
            vals = absData.dbpermm(logic_idx);
            mediandata.dbpermm(w_idx) = median(vals, 'omitmissing');
            
        end
        
        % Plot the median curve with the baseline shift applied
        legendName = replace(ratios(ratioidx), '-', ':');
        plot(axes1, mediandata.wavelength, mediandata.dbpermm + shift, ...
             'DisplayName', legendName);
             
    end
end

%% --- Figure Formatting ---
set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
xlim(axes1, [400, 1100]);
ylim(axes1, [0.005, 0.05]);
yticks(axes1, 0:0.01:0.1);

lgd = legend(axes1);
lgd.Title.String = {'Clear Flex 30 B', 'to So-Flex II'};
legend('Location', 'northwest')
lgd.Position = lgd.Position + [0.3, -0.2, 0, 0];
xlabel(axes1, 'Wavelength [nm]');
ylabel(axes1, 'Attenuation Coefficient [dB/mm]');

% Export figure using standard helper
savename = 'ShiftedSpectralLossMedianData';
ExportFigure(fig, savename, FigureWidth);

end