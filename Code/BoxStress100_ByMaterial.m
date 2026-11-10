function [] = BoxStress100_ByMaterial(D, FigureWidth)
%BoxStress100_ByMaterial Box-plot of stress at 100% strain grouped by material ID
%
%   Detailed explanation:
%   Iterates through all tensile data batches, extracts the secant 
%   modulus (stress at 100% strain) for each specimen, groups them 
%   by material formulation, and visualizes the distribution using box plots.
%
%   Inputs:
%       D           - Struct containing cyclic tensile data batches
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    D struct
    FigureWidth double
end

%% --- Data Aggregation ---
% Initialize a map to group stress values by material ID
matMap = containers.Map('KeyType','char','ValueType','any');

batches = fieldnames(D);
for b = 1:numel(batches)
    % Skip non-data folders/fields if they exist
    if strcmp(batches{b}, 'fitted_plots')
        continue;
    end
    
    for S = D.(batches{b})
        % Extract the base material ID from the end of the sample name 
        % (e.g., extracts '10-0' from '2025-04-08_10-0')
        id = regexp(S.sample, '[^_]+$', 'match', 'once'); 
        if isempty(id)
            id = S.sample; 
        end
        
        % Skip specimens that failed/slipped before reaching 100% strain
        if isnan(S.Stress100)
            continue; 
        end

        % Append to existing data or initialize a new array in the map
        if isKey(matMap, id)
            matMap(id) = [matMap(id), S.Stress100];
        else
            matMap(id) = S.Stress100;
        end
    end
end

%% --- Data Formatting for Box Plots ---
% Convert the map into parallel arrays for categorical plotting
materials = sort(matMap.keys);             
allVals = []; 
cats = categorical();

for m = 1:numel(materials)
    id = materials{m};
    vals = matMap(id);
    
    allVals = [allVals, vals];
    % Replicate the categorical label for every value in this group
    cats = [cats, categorical(repmat({id}, 1, numel(vals)))];
end

%% --- Visualization ---
fig = figure('Name', 'Secant Modulus by Material');
axes1 = axes('Parent', fig);

% Draw the box plots at x = 1, 2, ... in category order, with whiskers to the
% minimum and maximum (DrawBoxes.m)
DrawBoxes(axes1, double(cats), allVals);

% Label the x-axis with the material IDs (the margins match published Figure 3d)
xlim(axes1, [0.25, numel(categories(cats)) + 0.75]);
xticks(axes1, 1:numel(categories(cats)));
xticklabels(axes1, categories(cats));

set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
ylabel(axes1, 'Stress at 100 % strain (MPa)');
xlabel(axes1, 'Clear Flex 30 Part B to So-Flex II');

% Export figure using standard helper
savename = 'BoxStress100_ByMaterial';
ExportFigure(fig, savename, FigureWidth);

end