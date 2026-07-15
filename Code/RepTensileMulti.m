function [] = RepTensileMulti(D, materialIDs, sMax, FigureWidth)
%RepTensileMulti Overlay median and IQR bands for multiple materials
%
%   Detailed explanation:
%   This function visualizes the overall mechanical trend of the material 
%   formulations by overlaying the median monotonic pulls and their 
%   respective IQR shaded bands onto a single plot. It uses an internal 
%   helper function (localRep) to extract the statistics for each ratio.
%
%   Inputs:
%       D           - Struct containing cyclic tensile data batches
%       materialIDs - String array of material formulation IDs to plot
%       sMax        - Maximum strain value for the interpolation grid
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    D struct
    materialIDs string
    sMax double
    FigureWidth double
end

%% --- Initialization ---
cols = lines(numel(materialIDs));
fig = figure('Name', 'Median Monotonic Curves with IQR Band');
axes1 = axes('Parent', fig);
hold(axes1, 'on');

% Arrays to store plot handles for a clean legend
h_lines = gobjects(numel(materialIDs), 1);

%% --- Visualization Loop ---
for m = 1:numel(materialIDs)
    
    % Fetch the median and IQR bounds from the local helper function
    [med, q25, q75, sGrid, nSpec] = localRep(D, materialIDs(m), sMax);
    
    if nSpec == 0
        warning("No data found for %s", materialIDs(m));
        continue;
    end

    finiteIdx = ~isnan(q25) & ~isnan(q75);          
    
    % 1. Plot the shaded IQR band
    if nnz(finiteIdx) > 3                           
        xFill = [sGrid(finiteIdx), fliplr(sGrid(finiteIdx))];
        yFill = [q75(finiteIdx), fliplr(q25(finiteIdx))];
    
        fill(axes1, xFill, yFill, cols(m, :), ...
             'EdgeColor', 'none', 'FaceAlpha', 0.25, 'HandleVisibility', 'off');
    end

    % 2. Plot the solid median curve
    legendLabel = replace(materialIDs(m), '-', ':'); % Format legend strictly as 10:X
    h_lines(m) = plot(axes1, sGrid, med, 'Color', cols(m, :), 'LineWidth', 1.5, ...
                      'DisplayName', legendLabel);
end

%% --- Figure Formatting ---
set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
xlim(axes1, [0, 1]);
ylim(axes1, [0, 0.6])
xlabel(axes1, 'Strain'); 
ylabel(axes1, 'Stress (MPa)');

% Add legend using explicitly saved handles to avoid capturing the shaded regions
lgd = legend(axes1, h_lines(~arrayfun(@(x) isgraphics(x) && ~isvalid(x), h_lines)));
lgd.Title.String = {'Clear Flex 30 B', 'to So-Flex II'};
lgd.Location = 'northwest';

% Export figure using standard helper
savename = 'RepTensileMulti_Comparison';
ExportFigure(fig, savename, FigureWidth);

end

%% =====================================================================
function [med, q25, q75, sGrid, nSpec] = localRep(D, sampleName, sMax)
%localRep Helper function returning median + IQR arrays for a single material.

sGrid = linspace(0, sMax, 250);
rowsMat = [];

batches = fieldnames(D);
for b = 1:numel(batches)
    % Skip non-data folders
    if strcmp(batches{b}, 'fitted_plots')
        continue;
    end
    
    for S = D.(batches{b})
        if contains(S.sample, sampleName)
            
            [eU, ia] = unique(S.strainPull, 'stable');
            sU = S.stressPull(ia);

            valid = (sGrid >= min(eU)) & (sGrid <= max(eU));
            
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
    med = []; q25 = []; q75 = []; 
    return;
end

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

end