function [] = PlotRI(data, FigureWidth)
%PlotRI Plots Refractive Index distributions and Cauchy spectral fits
%
%   Detailed explanation:
%   This function generates two types of plots. First, it iterates through 
%   each tested wavelength and draws box plots showing the Refractive
%   Index distribution across material ratios (with a linear trendline). 
%   Second, it uses the median RI values to solve Cauchy's equation for 
%   each ratio, plotting the continuous spectral curves from 400 to 1100 nm.
%
%   Inputs:
%       data        - Main struct containing formatted current data
%       FigureWidth - Target width for the exported figures in inches

arguments (Input)
    data struct
    FigureWidth double
end

%% --- Initialization ---
% Get unique ratios and wavelengths (natively as vertical columns)
ratios = unique(data.ri.ratio);
wavelengths = unique(data.ri.wavelength);

% Preallocate a table to store medians for the Cauchy fit later
mediandata = table('Size', [0, 3], 'VariableTypes', {'double', 'string', 'double'}, ...
                   'VariableNames', {'wavelength', 'ratio', 'median_ri'});

%% --- 1. Box Plots per Wavelength ---
x_positions = 0:5; % Numeric offsets for the 6 ratios

for w_idx = 1:length(wavelengths)
    
    % Initialize dynamic arrays for the box plots
    x_all = [];
    y_all = [];
    medians = zeros(1, length(ratios));
    
    for r_idx = 1:length(ratios)
        
        % Filter out individual outliers
        logic_idx = strcmp(data.ri.ratio, ratios(r_idx)) & ...
                    data.ri.wavelength == wavelengths(w_idx) & ...
                    ~logical(data.ri.individual_outlier);
        
        vals = data.ri.ri(logic_idx);
        
        % Append valid data and their corresponding X-coordinates
        y_all = [y_all; vals];
        x_all = [x_all; repmat(x_positions(r_idx), length(vals), 1)];
        
        % Calculate median for trendline and save for Cauchy fit
        current_median = median(vals, 'omitmissing');
        medians(r_idx) = current_median;
        
        % Store in the reference table
        row_idx = (w_idx - 1) * length(ratios) + r_idx;
        medians_cell = {wavelengths(w_idx), ratios(r_idx), current_median};
        mediandata(row_idx, :) = medians_cell;
    end
    
    % --- Plotting Box Plots ---
    figName = sprintf('Effects of Urethane Plasticizer on RI at %d nm', wavelengths(w_idx));
    fig = figure('Name', figName);
    axes1 = axes('Parent', fig);
    hold(axes1, 'on');
    
    DrawBoxes(axes1, x_all, y_all); % Whiskers extend to the minimum and maximum
    
    % Fit and plot linear trendline in the second default color (as published)
    [ratio_fit, gof] = fit(transpose(x_positions), transpose(medians), 'poly1');
    h_trend = plot(axes1, x_positions, ratio_fit(x_positions), 'LineWidth', 1.5, 'SeriesIndex', 2);
    
    % Format equation for the legend
    form = sprintf('y = %.3ex+%.3f\n(R^2 = %.3f)', ratio_fit.p1, ratio_fit.p2, gof.rsquare);
    
    % --- Figure Formatting ---
    set(axes1, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
    xlim(axes1, [-0.5, 5.5]);
    xticks(axes1, x_positions);
    xticklabels(axes1, {'10:0', '10:1', '10:2', '10:3', '10:4', '10:5'});
    
    y_limits = ylim(axes1);
    spacing = 0.002;
    min_tick = floor(y_limits(1)/spacing) * spacing;
    max_tick = ceil(y_limits(2)/spacing) * spacing + spacing; % One tick of headroom so the legend doesn't cover a whisker
    ylim(axes1, [min_tick, max_tick]);
    yticks(axes1, min_tick:spacing:max_tick);
    
    lgd = legend(axes1, h_trend, form);
    lgd.Location = 'northwest';
    
    xlabel(axes1, 'Clear Flex 30 Part B to So-Flex II');
    ylabel(axes1, 'Refractive Index');
    
    % Export figure
    savename = strcat('RIWhisker_', erase(string(wavelengths(w_idx)), '.'));
    ExportFigure(fig, savename, FigureWidth);
    
end

%% --- 2. Cauchy's Equation Spectral Fit ---
% https://en.wikipedia.org/wiki/Cauchy%27s_equation

fig = figure('Name', 'Cauchy Fit to Refractive Index Data');
axesCauchy = axes('Parent', fig);
hold(axesCauchy, 'on');

syms aa bb cc

% Preallocate array to store plot handles for the legend
h_lines = gobjects(length(ratios), 1);
legend_labels = {'10:0', '10:1', '10:2', '10:3', '10:4', '10:5'};

fprintf('\n--- Cauchy Coefficients ---\n');

for r_idx = 1:length(ratios)

    % Extract the previously calculated median RI values for this specific ratio
    logic_idx = strcmp(mediandata.ratio, ratios(r_idx));
    
    n = mediandata.median_ri(logic_idx); 

    % Solve for the three Cauchy coefficients
    [A, B, C] = vpasolve(n.^2 == aa + bb*wavelengths.^2 + cc*wavelengths.^-2, [aa, bb, cc]);

    fprintf('Ratio %s -> A: % .6f, B: % .6e, C: % .6e\n', string(ratios(r_idx)), double(A), double(B), double(C));
    
    % Plot the continuous fitted curve
    lambda_fine = linspace(400, 1100, 100);
    n_fit = (double(A) + double(B)*lambda_fine.^2 + double(C)*lambda_fine.^-2).^0.5;

    h_lines(r_idx) = plot(axesCauchy, lambda_fine, n_fit, 'LineWidth', 1.5);

end

fprintf('---------------------------\n');

%% --- Cauchy Figure Formatting ---
set(axesCauchy, 'Box', 'off', 'XGrid', 'off', 'YGrid', 'off');
xlim(axesCauchy, [400, 1100]);

% Safely combine the vertical wavelengths array with 1100 for the ticks
xticks(axesCauchy, [wavelengths; 1100]);

y_limits = ylim(axesCauchy);
spacing = 0.005; 
min_tick = floor(y_limits(1)/spacing) * spacing;
max_tick = ceil(y_limits(2)/spacing) * spacing;
yticks(axesCauchy, min_tick:spacing:max_tick);

lgd = legend(axesCauchy, h_lines, legend_labels);
lgd.Title.String = {'Clear Flex 30 B', 'to So-Flex II'};
lgd.Location = 'northeast';

xlabel(axesCauchy, 'Wavelength (nm)');
ylabel(axesCauchy, 'Refractive Index');

% Export figure
ExportFigure(fig, 'CauchyFittoRefractiveIndexData', FigureWidth);

end