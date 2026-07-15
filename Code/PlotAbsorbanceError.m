function [] = PlotAbsorbanceError(data, errorType, FigureWidth)
%PlotAbsorbanceError Plots shaded error bars for spectral loss data
%
%   Detailed explanation:
%   This function iterates through the absorbance data grouped by material 
%   formulation ratio. It aggregates all valid testing pours (excluding 
%   flagged curve outliers), applies the baseline shift, and generates 
%   spectral loss curves with shaded error regions. The error bounds are 
%   calculated dynamically using the provided errorType function handle.
%
%   Inputs:
%       data        - Main struct containing formatted current data
%       errorType   - Function handle defining the error calculation method
%                     (e.g., IQR box, whiskers, or min/max bounds)
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    data struct
    errorType function_handle
    FigureWidth double
end

%% --- Initialization ---
% Access the current (2025) data sub-struct
absData = data.current.absorbance;

% Get unique ratios, wavelengths, and pourings from current data
ratios = unique(absData.ratio);
wavelengths = unique(absData.wavelength);
pourings = unique(absData.pour_date);

% Retrieve the pre-calculated baseline shift from DataFormatting
shift = data.baseline_shift;

%% --- Visualization Loop ---
for ratioidx = 1:length(ratios)

    % Filter data for the specific formulation ratio
    ratiodata = absData(strcmp(absData.ratio, ratios(ratioidx)), :);
    
    % Preallocate matrix for speed; columns represent different pours
    shadedData = zeros(length(wavelengths), length(pourings));
    validPouringCount = 0;

    for pouringidx = 1:length(pourings)        
        pouringdata = ratiodata(strcmp(ratiodata.pour_date, pourings(pouringidx)), :);

        % Only include this pouring if it wasn't flagged as a full-curve outlier
        if ~isempty(pouringdata) && ~logical(pouringdata.curve_outlier(1))
            validPouringCount = validPouringCount + 1;
            shadedData(:, validPouringCount) = pouringdata.dbpermm;
        end
    end
    
    % Trim shadedData to remove unused columns from excluded outliers or missing dates
    shadedData = shadedData(:, 1:validPouringCount);

    if ~isempty(shadedData)
        % Create the figure
        figName = sprintf('Error Region for Spectral Loss - %s', replace(ratios(ratioidx), '-', ':'));
        fig = figure('Name', figName);
        axes1 = axes('Parent', fig);

        % Apply the baseline shift to the data before plotting.
        % Note: shadedErrorBar uses the current axes context.
        shadedErrorBar(wavelengths, transpose(shadedData + shift), {@median, errorType}, 'lineprops', '-b');
        
        % Figure Formatting
        set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
        xlim(axes1, [400, 1100]);
        ylim(axes1, [0.005, 0.05]);
        yticks(axes1, 0:0.01:0.1);
        xlabel(axes1, 'Wavelength [nm]');
        ylabel(axes1, 'Attenuation Coefficient [dB/mm]');
        
        % Export figure using standard helper
        savename = strcat("ErrorRegion_", string(ratios(ratioidx)));
        ExportFigure(fig, savename, FigureWidth);
    end
end

end