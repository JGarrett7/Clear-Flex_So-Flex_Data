function [] = PlotFullRegimen(D, batchNo, specIdx, FigureWidth)
%PlotFullRegimen Plots the completely uncut cyclic tensile data for a single specimen
%
%   Detailed explanation:
%   This function extracts a specific specimen from a designated batch and 
%   plots the raw, unfiltered stress-strain curve. This includes the initial 
%   monotonic pull as well as all cyclic loading and unloading loops.
%
%   Inputs:
%       D           - Struct containing cyclic tensile data batches
%       batchNo     - String specifying the exact batch name
%       specIdx     - Integer index of the specimen within the batch array
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    D struct
    batchNo string
    specIdx double
    FigureWidth double
end

%% --- Validation & Data Extraction ---
if ~isfield(D, batchNo)
    error("Batch '%s' not found in the provided data struct.", batchNo);
end

% Select the specific specimen from the designated batch
S_full = D.(batchNo)(specIdx); 

%% --- Visualization ---
figName = sprintf('Full Regimen - %s', S_full.sample);
fig = figure('Name', figName);
axes1 = axes('Parent', fig);
hold(axes1, 'on');

% Plot the completely uncut Vic-3D strain vs stress, s_yy*(1 + E_yy)
plot(axes1, S_full.eVic, S_full.stressVic, 'b', 'LineWidth', 1.5);

%% --- Figure Formatting ---
set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');

% Turn off interpreter so underscores (_) don't format as subscripts
xlabel(axes1, 'Strain', 'Interpreter', 'none'); 
ylabel(axes1, 'Stress (MPa)', 'Interpreter', 'none');

% Export figure using standard helper
savename = strcat('FullRegimen_', matlab.lang.makeValidName(S_full.sample));
ExportFigure(fig, savename, FigureWidth);

end