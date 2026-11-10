function [] = PlotHardness(data, FigureWidth)
%PlotHardness Plots the distribution and trendline of Shore OO hardness
%
%   Detailed explanation:
%   This function extracts the hardness data for each material formulation
%   ratio, filtering out any previously identified outliers. It visualizes 
%   the distribution using box plots and overlays a linear trendline
%   fitted to the medians of each ratio group.
%
%   Inputs:
%       data        - Main struct containing the formatted current data
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    data struct
    FigureWidth double
end

%% --- Data Aggregation ---
% Get unique formulation ratios
ratios = unique(data.hardness.ratio);

% Initialize dynamic arrays for the box plots
x_all = [];
y_all = [];
medians = zeros(1, length(ratios));
x_positions = 0:5; % Numeric offsets (0 to 5) for the 6 ratios

for r_idx = 1:length(ratios)
    % Filter out individual outliers
    logic_idx = strcmp(data.hardness.ratio, ratios(r_idx)) & ...
                ~logical(data.hardness.individual_outlier);
                
    vals = data.hardness.shore_oo(logic_idx);
    
    % Append valid data and their corresponding X-coordinates
    y_all = [y_all; vals];
    x_all = [x_all; repmat(x_positions(r_idx), length(vals), 1)];
    
    % Calculate median for the trendline fit
    medians(r_idx) = median(vals, 'omitmissing');
end

%% --- Visualization ---
fig = figure('Name', 'Hardness Boxplot');
axes1 = axes('Parent', fig);
hold(axes1, 'on');

% Draw the box plots, with whiskers to the minimum and maximum (DrawBoxes.m)
DrawBoxes(axes1, x_all, y_all);

% Fit data with a linear trendline
[ratio_fit, gof] = fit(transpose(x_positions), transpose(medians), 'poly1');

% Format the equation for the legend (using sprintf to keep decimals clean)
form = sprintf('y = %.3fx+%.3f\n(R^2 = %.3f)', ratio_fit.p1, ratio_fit.p2, gof.rsquare);

% Plot the trendline in the second default color (as published) and save its handle
h_trend = plot(axes1, x_positions, ratio_fit(x_positions), 'LineWidth', 1.5, 'SeriesIndex', 2);

%% --- Figure Formatting ---
set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');

% Ensure correct X-axis tick labels
xlim(axes1, [-0.5, 5.5]);
xticks(axes1, x_positions);
xticklabels(axes1, {'10:0', '10:1', '10:2', '10:3', '10:4', '10:5'});

xlabel(axes1, 'Clear Flex 30 Part B to So-Flex II');
ylabel(axes1, 'Shore OO Hardness');

% Link the legend specifically to the trendline
lgd = legend(axes1, h_trend, form);
lgd.Location = 'northeast';

% Export figure using standard helper
savename = 'HardnessBoxplot';
ExportFigure(fig, savename, FigureWidth);

end