function error = ErrorFunction(input, errortype)
%ErrorFunction Calculates error bounds (box, whisker, or min/max) for shaded plots
%
%   Detailed explanation:
%   This function computes the upper and lower error distances from the median
%   for a given matrix of data. It is primarily used to generate the boundaries
%   for shaded error bars (e.g., in PlotAbsorbanceError).
%
%   Inputs:
%       input     - Numeric matrix where columns represent distinct data groups
%       errortype - Integer specifying the desired error boundary calculation:
%                   1: Box boundaries (25th and 75th percentiles)
%                   2: Whisker boundaries (1.5 * IQR)
%                   3: Absolute Min and Max boundaries
%
%   Outputs:
%       error     - A 2xN matrix where the first row is the upper error bound
%                   (bound - median) and the second row is the lower error bound
%                   (median - bound).

arguments (Input)
    input double
    errortype double
end

%% --- Initialization & Median Calculation ---
funmedian = median(input, 'omitmissing');

%% --- Error Type 1: Box Bounds (IQR) ---
% Error is defined by the 25th and 75th percentiles
boxbounds = quantile(input, [0.75, 0.25]);

boxerrorfrommedian = zeros(size(boxbounds));
boxerrorfrommedian(1, :) = boxbounds(1, :) - funmedian;
boxerrorfrommedian(2, :) = funmedian - boxbounds(2, :);

%% --- Error Type 2: Whisker Bounds (1.5 * IQR) ---
funiqr = iqr(input);
whiskerbounds = zeros(size(boxbounds));

for col = 1:size(input, 2)
    currentgroup = input(:, col);
    
    % Isolate points within the standard 1.5 * IQR whisker range
    valid_points = currentgroup(currentgroup < boxbounds(1, col) + 1.5 * funiqr(col) & ...
                                currentgroup > boxbounds(2, col) - 1.5 * funiqr(col));
    
    % Upper Whisker Calculation
    % Sometimes the data is so tight that there is no valid upper/lower whisker.
    % In this instance, set the whisker value to the max/min in the set.
    try
        whiskerbounds(1, col) = max(valid_points);
    catch 
        whiskerbounds(1, col) = max(currentgroup);
    end

    % Lower Whisker Calculation
    try
        whiskerbounds(2, col) = min(valid_points);
    catch 
        whiskerbounds(2, col) = min(currentgroup);
    end
end

whiskererrorfrommedian = zeros(size(boxbounds));
whiskererrorfrommedian(1, :) = whiskerbounds(1, :) - funmedian;
whiskererrorfrommedian(2, :) = funmedian - whiskerbounds(2, :);

%% --- Error Type 3: Min and Max Bounds ---
minmax = [max(input); min(input)];

minmaxerrorfrommedian = zeros(size(minmax));
minmaxerrorfrommedian(1, :) = minmax(1, :) - funmedian;
minmaxerrorfrommedian(2, :) = funmedian - minmax(2, :);

%% --- Output Selection ---
if errortype == 1
    error = boxerrorfrommedian;
elseif errortype == 2
    error = whiskererrorfrommedian;
elseif errortype == 3
    error = minmaxerrorfrommedian;
else
    warning('Invalid errortype. Defaulting to Box Bounds (1).');
    error = boxerrorfrommedian;
end

end