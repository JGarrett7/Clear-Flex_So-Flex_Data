function [] = PlotSampleAcrossBatches(D, sampleName, mode, FigureWidth)
%PlotSampleAcrossBatches Overlays monotonic pulls or cyclic loops across batches
%
%   Detailed explanation:
%   This utility function plots the tensile response of a specific material
%   formulation (sampleName) across multiple testing batches. It can display
%   either the initial monotonic pull ("tensile") or a specific cyclic 
%   loading/unloading loop (1-5) to verify cross-batch repeatability.
%
%   Inputs:
%       D           - Struct containing cyclic tensile data batches
%       sampleName  - String specifying the material ID to plot
%       mode        - String "tensile" for pulls, or numeric cycle number (1-5)
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    D struct
    sampleName string
    mode
    FigureWidth double
end

%% --- Initialization & Setup ---
% Generate distinct colors for the different batches
cols = lines(6);

figName = sprintf('%s - %s', sampleName, string(mode));
fig = figure('Name', figName);
axes1 = axes('Parent', fig);
hold(axes1, 'on');

%% --- Visualization Loop ---
batches = fieldnames(D);
for b = 1:numel(batches)
    
    % Skip non-data folders if they exist
    if strcmp(batches{b}, 'fitted_plots')
        continue;
    end
    
    Sbatch = D.(batches{b});
    
    % Find the index of the requested sample within this specific batch
    idx = find(contains({Sbatch.sample}, sampleName), 1);
    if isempty(idx)
        continue; 
    end

    S = Sbatch(idx);          

    %% --- Plotting Logic ---
    if ischar(mode) || (isstring(mode) && mode == "tensile")
        % Mode: Overlay initial monotonic pulls
        plot(axes1, S.strainPull, S.stressPull, ...
             'Color', cols(b,:), 'LineWidth', 1.5, 'DisplayName', batches{b});

    elseif isnumeric(mode)
        % Mode: Overlay a specific cyclic loop
        cycleNo = mode;
        if cycleNo <= numel(S.loopsE) && ~isempty(S.loopsE{cycleNo})
            plot(axes1, S.loopsE{cycleNo}, S.loopsS{cycleNo}, ...
                 'Color', cols(b,:), 'LineWidth', 1.5, 'DisplayName', batches{b});
        end
    else
        error('Mode must be "tensile" or a numeric cycle number (1–5).');
    end
end

%% --- Figure Formatting ---
set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
xlabel(axes1, 'Strain'); 
ylabel(axes1, 'Stress (MPa)');

% Prevent legend squishing by moving it inside, and turn off interpreter 
% so underscores (_) are literal and don't create subscripts
legend(axes1, 'Location', 'best', 'Interpreter', 'none');

% Export figure using standard helper
savename = strcat('SampleAcrossBatches_', sampleName, '_', string(mode));
ExportFigure(fig, savename, FigureWidth);

end