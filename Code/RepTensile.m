function [] = RepTensile(D, sampleName, sMax, FigureWidth)
%RepTensile Plots median monotonic pull with IQR band across batches
%
%   Detailed explanation:
%   This function interpolates monotonic tensile pulls onto a common full-field
%   strain grid. It then calculates the median stress and the Interquartile 
%   Range (IQR) across all tested batches for a specific material formulation. 
%   The result is a single median curve bounded by a shaded IQR band, and 
%   the median curve data is automatically exported to a CSV file.
%
%   Inputs:
%       D           - Struct containing cyclic tensile data batches
%       sampleName  - String specifying the material ID to plot
%       sMax        - Maximum strain value for the interpolation grid
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    D struct
    sampleName string
    sMax double
    FigureWidth double
end

%% --- Data Interpolation ---
sGrid = linspace(0, sMax, 250);
rowsMat = [];

batches = fieldnames(D);
for b = 1:numel(batches)
    % Skip non-data folders if they exist
    if strcmp(batches{b}, 'fitted_plots')
        continue;
    end
    
    for S = D.(batches{b})
        if contains(S.sample, sampleName)

            % Ensure strictly increasing strain for valid interpolation
            [eU, ia] = unique(S.strainPull, 'stable');
            sU = S.stressPull(ia);

            valid = (sGrid >= min(eU)) & (sGrid <= max(eU));
            
            % Skip if there aren't enough valid overlapping points
            if nnz(valid) < 5
                continue; 
            end

            yRow = nan(1, numel(sGrid));
            yRow(valid) = interp1(eU, sU, sGrid(valid), 'linear');
            rowsMat(end+1, :) = yRow; %#ok<AGROW>
        end
    end
end

nSpec = size(rowsMat, 1);
if nSpec == 0
    warning("No monotonic data found for '%s'.", sampleName); 
    return;
end

%% --- Statistics Calculation ---
% Calculate median and Interquartile Range (25th to 75th percentiles)
med = median(rowsMat, 1, 'omitnan');

q25 = nan(1, numel(sGrid));
q75 = nan(1, numel(sGrid));

for col = 1:numel(sGrid)
    colData = rowsMat(:, col);
    colData = colData(~isnan(colData));
    
    if numel(colData) >= 3
        q25(col) = prctile(colData, 25);
        q75(col) = prctile(colData, 75);
    end
end

upper = q75;  
lower = q25;

finiteIdx = ~isnan(upper) & ~isnan(lower);
xFill = [sGrid(finiteIdx), fliplr(sGrid(finiteIdx))];
yFill = [upper(finiteIdx), fliplr(lower(finiteIdx))];

%% --- Visualization ---
figName = sprintf('%s - Monotonic Pull Median', sampleName);
fig = figure('Name', figName);
axes1 = axes('Parent', fig);
hold(axes1, 'on');

% Plot shaded IQR band
if ~isempty(xFill)
    fill(axes1, xFill, yFill, [0.8 0.85 1], ...
         'EdgeColor', 'none', 'FaceAlpha', 0.35);
end

% Plot median curve
plot(axes1, sGrid, med, 'b', 'LineWidth', 1.5);

%% --- Figure Formatting ---
set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
xlabel(axes1, 'Strain'); 
ylabel(axes1, 'Stress (MPa)');

%% --- Data Export ---
% Auto-save the calculated median curve for external use
csvName = sprintf('MedianCurve_%s.csv', sampleName);
tbl = table(sGrid(:), med(:), 'VariableNames', {'Strain', 'MedianStress'});
writetable(tbl, csvName);
fprintf('Median curve exported to %s\n', csvName);

% Export figure using standard helper
savename = strcat('RepTensile_', sampleName);
ExportFigure(fig, savename, FigureWidth);

end