function [] = DrawBoxes(ax, x, y, opts)
%DrawBoxes Draws box plots whose whiskers span the full range of the data
%
%   Detailed explanation:
%   This function draws one box per unique x position in the style of
%   boxchart. Each box spans the 25th to 75th percentiles (from quantile)
%   with a line at the median. Unlike boxchart, the whiskers extend to the
%   minimum and maximum of the data, and no outlier markers are drawn.
%   Outliers are removed beforehand by OutlierIdentification.m wherever a
%   dataset is screened.
%
%   Inputs:
%       ax           - Handle to the axes to draw in
%       x            - X position of each value (one box per unique position)
%       y            - Values to summarize, with the same number of elements as x
%       BoxFaceColor - (Optional) Box and median line color (default matches boxchart)
%       BoxWidth     - (Optional) Box width in x-axis units (default 0.5)
%       LineWidth    - (Optional) Line width in points (default 1.5)

arguments (Input)
    ax (1,1) matlab.graphics.axis.Axes
    x double
    y double
    opts.BoxFaceColor = [17 113 190] / 255
    opts.BoxWidth (1,1) double = 0.5
    opts.LineWidth (1,1) double = 1.5
end

% boxchart's box transparency and its light-theme colors (ExportFigure.m
% exports every figure in the light theme)
faceAlpha = 0.2;
whiskerColor = [33 33 33] / 255;

% Ignore missing values, as boxchart does
x = x(:);
y = y(:);
valid = ~isnan(x) & ~isnan(y);
x = x(valid);
y = y(valid);

halfBox = opts.BoxWidth / 2;
halfCap = opts.BoxWidth / 4; % Whisker caps are half as wide as the box

positions = unique(x);
for k = 1:numel(positions)
    xc = positions(k);
    vals = y(x == xc);

    q = quantile(vals, [0.25, 0.75]);
    med = median(vals);
    lo = min(vals);
    hi = max(vals);

    % Whiskers from the box to the minimum and maximum, with caps
    line(ax, [xc, xc], [q(2), hi], 'Color', whiskerColor, 'LineWidth', opts.LineWidth);
    line(ax, [xc, xc], [lo, q(1)], 'Color', whiskerColor, 'LineWidth', opts.LineWidth);
    line(ax, xc + [-halfCap, halfCap], [hi, hi], 'Color', whiskerColor, 'LineWidth', opts.LineWidth);
    line(ax, xc + [-halfCap, halfCap], [lo, lo], 'Color', whiskerColor, 'LineWidth', opts.LineWidth);

    % Box from the 25th to the 75th percentile
    patch(ax, 'XData', xc + halfBox * [-1, 1, 1, -1], 'YData', [q(1), q(1), q(2), q(2)], ...
        'FaceColor', opts.BoxFaceColor, 'FaceAlpha', faceAlpha, ...
        'EdgeColor', opts.BoxFaceColor, 'LineWidth', opts.LineWidth);

    % Median line
    line(ax, xc + [-halfBox, halfBox], [med, med], 'Color', opts.BoxFaceColor, 'LineWidth', opts.LineWidth);
end

end