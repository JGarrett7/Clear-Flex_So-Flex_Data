function [] = BoxUnloadSlope_ByMaterial(D, cycleNo, FigureWidth)
%BoxUnloadSlope_ByMaterial Box-plot of unloading slopes grouped by material ID
%
%   Detailed explanation:
%   Iterates through all tensile data batches, calculates the unloading slope 
%   (modulus) for a specified cycle number of each specimen, groups the 
%   results by material formulation, and visualizes the distribution using box plots.
%
%   Inputs:
%       D           - Struct containing cyclic tensile data batches
%       cycleNo     - Integer specifying which cycle's unloading slope to analyze
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    D struct
    cycleNo double
    FigureWidth double
end

%% --- Data Aggregation ---
% Initialize a map to group slope values by material ID
matMap = containers.Map('KeyType','char','ValueType','any');

batches = fieldnames(D);
for b = 1:numel(batches)
    % Skip non-data folders/fields if they exist
    if strcmp(batches{b}, 'fitted_plots')
        continue;
    end
    
    for S = D.(batches{b})
        % Extract the base material ID from the end of the sample name 
        id = regexp(S.sample, '[^_]+$', 'match', 'once'); 
        if isempty(id)
            id = S.sample; 
        end

        % Calculate the unloading slope for the requested cycle
        m = UnloadSlope(S, cycleNo);
        
        % Skip specimens where the slope couldn't be calculated (e.g., failed early)
        if isnan(m)
            continue; 
        end

        % Append to existing data or initialize a new array in the map
        if isKey(matMap, id)
            matMap(id) = [matMap(id), m];
        else
            matMap(id) = m;
        end
    end
end

%% --- Data Formatting for Box Plots ---
% Convert the map into parallel arrays for categorical plotting
materials = sort(matMap.keys);
allVals = [];  
cats = categorical();

for i = 1:numel(materials)
    vals = matMap(materials{i});
    allVals = [allVals, vals];    
    
    % Replicate the categorical label for every value in this group                       
    cats = [cats, categorical(repmat(materials(i), 1, numel(vals)))]; 
end

if isempty(allVals)
    warning('No unloading slopes found for cycle %d.', cycleNo);
    return
end

%% --- Visualization ---
fig = figure('Name', sprintf('Cycle no. %d unloading modulus', cycleNo));
axes1 = axes('Parent', fig);

% Draw the box plots at x = 1, 2, ... in category order, with whiskers to the
% minimum and maximum (DrawBoxes.m)
DrawBoxes(axes1, double(cats), allVals);

% Label the x-axis with the material IDs (the margins match published Figure 3c)
xlim(axes1, [0.25, numel(categories(cats)) + 0.75]);
xticks(axes1, 1:numel(categories(cats)));
xticklabels(axes1, categories(cats));

set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
ylabel(axes1, sprintf('Unloading slope (MPa / strain) - cycle %d', cycleNo));
xlabel(axes1, 'Clear Flex 30 Part B to So-Flex II');

% Export figure using standard helper
savename = strcat('BoxUnloadSlope_Cycle', string(cycleNo));
ExportFigure(fig, savename, FigureWidth);

end