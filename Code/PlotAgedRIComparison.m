function [] = PlotAgedRIComparison(data, FigureWidth)
%PlotAgedRIComparison Overlays unaged and aged Refractive Index distributions
%
%   Detailed explanation:
%   This function generates one plot per tested wavelength, comparing the 
%   current (unaged) and aged Refractive Index data across all material 
%   formulation ratios. It uses shifted boxcharts to display the distributions 
%   side-by-side and fits linear trendlines to the medians of both datasets.
%   Outlier filtering is applied to unaged data, but omitted for aged data.
%
%   Inputs:
%       data        - Main struct containing current and aged data sub-structs
%       FigureWidth - Target width for the exported figure in inches

arguments (Input)
    data struct
    FigureWidth double
end

%% --- Initialization ---
% Access the current and aged data sub-structs
currentRI = data.current.ri;
agedRI = data.aged.ri;

% Get unique ratios and wavelengths (natively as vertical columns)
ratios = unique(currentRI.ratio);
wavelengths = unique(currentRI.wavelength);

%% --- Visualization Loop ---
for w_idx = 1:length(wavelengths)
    
    % Initialize dynamic parallel arrays for plotting
    x_curr_all = []; y_curr_all = [];
    x_aged_all = []; y_aged_all = [];
    
    % Arrays to store medians for trendline fitting
    median_curr = zeros(1, length(ratios));
    median_aged = zeros(1, length(ratios));
    
    % Offset positions so the boxes sit side-by-side instead of directly overlapping
    pos_curr = (0:5) - 0.15;
    pos_aged = (0:5) + 0.15;
    
    for r_idx = 1:length(ratios)
        
        %% 1. Process Unaged (Current) Data
        % Filter WITH outlier filtering
        logic_curr = strcmp(currentRI.ratio, ratios(r_idx)) & ...
                     currentRI.wavelength == wavelengths(w_idx) & ...
                     ~logical(currentRI.individual_outlier);
        
        vals_curr = currentRI.ri(logic_curr);
        
        % Append valid data and their corresponding shifted X-coordinates
        y_curr_all = [y_curr_all; vals_curr]; 
        x_curr_all = [x_curr_all; repmat(pos_curr(r_idx), length(vals_curr), 1)];
        
        median_curr(r_idx) = median(vals_curr, 'omitmissing');
        
        %% 2. Process Aged Data
        % Filter WITHOUT outlier filtering
        logic_aged = strcmp(agedRI.ratio, ratios(r_idx)) & ...
                     agedRI.wavelength == wavelengths(w_idx);
                     
        vals_aged = agedRI.ri(logic_aged);
        
        % Append valid data and their corresponding shifted X-coordinates
        y_aged_all = [y_aged_all; vals_aged]; 
        x_aged_all = [x_aged_all; repmat(pos_aged(r_idx), length(vals_aged), 1)];
        
        median_aged(r_idx) = median(vals_aged, 'omitmissing');
    end
    
    %% --- Plotting ---
    figName = sprintf('Aged vs Unaged RI at %d nm', wavelengths(w_idx));
    fig = figure('Name', figName);
    axes1 = axes('Parent', fig);
    hold(axes1, 'on');
    
    % Plot Unaged Boxcharts (Blue)
    b_curr = boxchart(axes1, x_curr_all, y_curr_all, ...
        'BoxFaceColor', 'b', 'MarkerColor', 'b', 'MarkerStyle', '+', 'BoxWidth', 0.2);
    b_curr.LineWidth = 1.5;
    
    % Plot Aged Boxcharts (Red)
    b_aged = boxchart(axes1, x_aged_all, y_aged_all, ...
        'BoxFaceColor', 'r', 'MarkerColor', 'r', 'MarkerStyle', 'o', 'BoxWidth', 0.2);
    b_aged.LineWidth = 1.5;
    
    % Fit linear trendlines to the calculated medians
    [fit_curr, gof_curr] = fit(transpose(0:5), transpose(median_curr), 'poly1');
    [fit_aged, gof_aged] = fit(transpose(0:5), transpose(median_aged), 'poly1');
    
    % Plot trendlines over their respective offset positions
    plot(axes1, pos_curr, fit_curr(pos_curr), 'b-', 'LineWidth', 1.5);
    plot(axes1, pos_aged, fit_aged(pos_aged), 'r--', 'LineWidth', 1.5);
    
    %% --- Figure Formatting ---
    % Restore clean x-axis ticks and labels
    set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
    xlim(axes1, [-0.5, 5.5]);
    xticks(axes1, 0:5);
    xticklabels(axes1, {'10:0', '10:1', '10:2', '10:3', '10:4', '10:5'});
    
    % Format y-axis ticks and add top padding for the legend
    y_limits = ylim(axes1);
    spacing = 0.002; 
    
    min_tick = floor(y_limits(1)/spacing) * spacing;
    max_tick = ceil(y_limits(2)/spacing) * spacing + (spacing * 3); 
    
    ylim(axes1, [min_tick, max_tick]);
    yticks(axes1, min_tick:spacing:max_tick);
    
    % Create custom legend to neatly show the equations and distinguish groups
    form_curr = sprintf('Unaged: y = %.3ex+%.3f\n(R^2 = %.3f)', fit_curr.p1, fit_curr.p2, gof_curr.rsquare);
    form_aged = sprintf('Aged: y = %.3ex+%.3f\n(R^2 = %.3f)',  fit_aged.p1, fit_aged.p2, gof_aged.rsquare);
    
    h_curr_dummy = plot(axes1, NaN, NaN, 'b-', 'LineWidth', 2);
    h_aged_dummy = plot(axes1, NaN, NaN, 'r--', 'LineWidth', 2);
    
    lgd = legend(axes1, [h_curr_dummy, h_aged_dummy], {form_curr, form_aged});
    lgd.Location = 'northwest';
    
    xlabel(axes1, 'Clear Flex 30 Part B to So-Flex II');
    ylabel(axes1, 'Refractive Index');
    
    % Export figure using standard helper
    savename = strcat('Aged_vs_Unaged_RIWhisker_', string(wavelengths(w_idx)));
    ExportFigure(fig, savename, FigureWidth);
    
end

end