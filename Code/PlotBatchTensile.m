function [] = PlotBatchTensile(D, batch, FigureWidth)
%PlotBatchTensile Overlay all monotonic tensile pulls within a specific batch
%
%   Detailed explanation:
%   This function iterates through all specimens within a designated testing 
%   batch and overlays their monotonic pull curves (stress vs. strain) on a 
%   single plot. It is useful for visually inspecting the intra-batch 
%   variance before aggregating the data globally.
%
%   Inputs:
%       D           - Struct containing cyclic tensile data batches
%       batch       - String specifying the exact batch name to plot
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    D struct
    batch string
    FigureWidth double
end

%% --- Validation ---
if ~isfield(D, batch)
    error("Batch '%s' not found in the provided data struct.", batch);
end

%% --- Visualization Loop ---
figName = sprintf("Monotonic pulls - %s", batch);
fig = figure('Name', figName); 
axes1 = axes('Parent', fig);
hold(axes1, 'on');

% Iterate through every specimen in the batch
for S = D.(batch)
    plot(axes1, S.strainPull, S.stressPull, 'LineWidth', 1.5, 'DisplayName', S.sample);
end

%% --- Figure Formatting ---
set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
xlabel(axes1, 'Strain'); 
ylabel(axes1, 'Stress (MPa)');

% Move legend inside and turn off interpreter so underscores (_) don't format as subscripts
legend(axes1, 'Location', 'best', 'Interpreter', 'none');

% Export figure using standard helper
savename = strcat('BatchTensile_', string(batch));
ExportFigure(fig, savename, FigureWidth);

end