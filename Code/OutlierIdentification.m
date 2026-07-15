function [data, outliercount] = OutlierIdentification(data, outlierThreshold)
%OutlierIdentification Identifies and flags statistical outliers across datasets
%
%   Detailed explanation:
%   This function iterates through the absorbance, hardness, refractive index, 
%   and tensile datasets to identify statistical outliers. It uses standard 
%   interquartile ranges (IQR) for optical/hardness data, and median absolute 
%   deviations for tensile data. For absorbance, it also identifies "curve 
%   outliers" where an entire pouring batch is discarded if too many individual 
%   wavelengths are flagged. It outputs a summary struct for CSV export.
%
%   Inputs:
%       data             - Formatted struct containing all property datasets
%       outlierThreshold - Fractional threshold (0 to 1) of wavelengths that 
%                          must fail to flag an entire absorbance curve as bad
%
%   Outputs:
%       data             - Updated struct with appended outlier boolean flags
%       outliercount     - Struct of summary tables detailing removed outliers

arguments (Input)
    data struct
    outlierThreshold double
end

arguments (Output)
    data struct
    outliercount struct
end

%% --- Initialization ---
outliercount = struct();

% Get unique pour dates and formulation ratios natively as vertical columns
ratios = unique(data.absorbance.ratio);
pourings = unique(data.absorbance.pour_date);

%% --- 1. Absorbance Outliers ---
wavelengths = unique(data.absorbance.wavelength);

% Define the threshold for how many individual point outliers constitute a bad curve
outlierNum = round(outlierThreshold * length(wavelengths)); 

% Initialize outlier summary table dynamically (First column is string, rest are uint64)
outliercount.absorbance = table('Size', [length(pourings), 7], ...
    'VariableTypes', [{'string'}, repmat({'uint64'}, 1, 6)], ...
    'VariableNames', {'pour_date', '10-0', '10-1', '10-2', '10-3', '10-4', '10-5'});
outliercount.absorbance.pour_date = string(pourings);
outliercount.absorbance{:, 2:end} = 0; % Set numeric columns to 0

% Initialize curve_outlier column to zeros (false) to prevent indexing errors
data.absorbance.curve_outlier = false(height(data.absorbance), 1);

for w_idx = 1:length(wavelengths)
    for r_idx = 1:length(ratios)
        
        % Isolate the specific ratio and wavelength combination
        logic_idx = strcmp(data.absorbance.ratio, ratios(r_idx)) & ...
                    data.absorbance.wavelength == wavelengths(w_idx);
        
        % Flag point outliers using standard quartiles (1.5 * IQR)
        data.absorbance.individual_outlier(logic_idx) = isoutlier(data.absorbance.dbpermm(logic_idx), 'quartiles');

        % Count how many outliers were found per pour_date
        outlier_data = data.absorbance(logic_idx & data.absorbance.individual_outlier, :);
        if ~isempty(outlier_data)
            groups = groupcounts(outlier_data, 'pour_date');
            
            for g_idx = 1:height(groups)
                pour_logic = strcmp(outliercount.absorbance.pour_date, groups.pour_date(g_idx));
                outliercount.absorbance{pour_logic, r_idx + 1} = ...
                    outliercount.absorbance{pour_logic, r_idx + 1} + groups.GroupCount(g_idx);
            end
        end
    end
end

% Flag entire curves as bad if they exceed the user-defined threshold
for p_idx = 1:length(pourings)
    for r_idx = 1:length(ratios)
        pour_logic = strcmp(outliercount.absorbance.pour_date, pourings(p_idx));
        
        if outliercount.absorbance{pour_logic, r_idx + 1} > outlierNum
            % Mark all data points for this specific pouring and ratio as a curve outlier
            curve_logic = strcmp(data.absorbance.pour_date, pourings(p_idx)) & ...
                          strcmp(data.absorbance.ratio, ratios(r_idx));
            data.absorbance.curve_outlier(curve_logic) = true;
        end
    end
end

%% --- 2. Hardness Outliers ---
outliercount.hardness = table('Size', [length(pourings), 7], ...
    'VariableTypes', [{'string'}, repmat({'uint64'}, 1, 6)], ...
    'VariableNames', {'pour_date', '10-0', '10-1', '10-2', '10-3', '10-4', '10-5'});
outliercount.hardness.pour_date = string(pourings);
outliercount.hardness{:, 2:end} = 0;

for r_idx = 1:length(ratios)
    logic_idx = strcmp(data.hardness.ratio, ratios(r_idx));
    
    % Flag outliers using standard quartiles
    data.hardness.individual_outlier(logic_idx) = isoutlier(data.hardness.shore_oo(logic_idx), 'quartiles');

    outlier_data = data.hardness(logic_idx & data.hardness.individual_outlier, :);
    if ~isempty(outlier_data)
        groups = groupcounts(outlier_data, 'pour_date');
        
        for g_idx = 1:height(groups)
            pour_logic = strcmp(outliercount.hardness.pour_date, groups.pour_date(g_idx));
            outliercount.hardness{pour_logic, r_idx + 1} = ...
                outliercount.hardness{pour_logic, r_idx + 1} + groups.GroupCount(g_idx);
        end
    end
end

%% --- 3. Refractive Index Outliers ---
wavelengths_ri = unique(data.ri.wavelength);

outliercount.ri = table('Size', [length(pourings), 7], ...
    'VariableTypes', repmat({'string'}, 1, 7), ...
    'VariableNames', {'pour_date', '10-0', '10-1', '10-2', '10-3', '10-4', '10-5'});
outliercount.ri.pour_date = string(pourings);
outliercount.ri{:, 2:end} = "";

for w_idx = 1:length(wavelengths_ri)
    for r_idx = 1:length(ratios)
        
        logic_idx = strcmp(data.ri.ratio, ratios(r_idx)) & ...
                    data.ri.wavelength == wavelengths_ri(w_idx);
                    
        % Flag outliers using standard quartiles
        data.ri.individual_outlier(logic_idx) = isoutlier(data.ri.ri(logic_idx), 'quartiles');

        outlier_data = data.ri(logic_idx & data.ri.individual_outlier, :);
        if ~isempty(outlier_data)
            groups = groupcounts(outlier_data, 'pour_date');
            
            for g_idx = 1:height(groups)
                pour_logic = strcmp(outliercount.ri.pour_date, groups.pour_date(g_idx));
                
                % Append wavelength-specific strings for the RI summary sheet
                current_str = outliercount.ri{pour_logic, r_idx + 1};
                append_str = sprintf('%d nm: %d, ', wavelengths_ri(w_idx), groups.GroupCount(g_idx));
                outliercount.ri{pour_logic, r_idx + 1} = strcat(current_str, append_str);
            end
        end
    end
end

%% --- 4. Tensile Outliers ---
if isfield(data, 'tensile_cyclic')
    batches = fieldnames(data.tensile_cyclic);
    
    % Initialize summary table for tensile outliers
    outliercount.tensile = table('Size', [length(batches), 2], ...
        'VariableTypes', {'string', 'uint16'}, ...
        'VariableNames', {'batch', 'outliers_removed'});
    
    row_idx = 1;
    for b = 1:numel(batches)
        batchName = batches{b};
        
        if ~strcmp(batchName, 'fitted_plots')
            % Find outliers based on the median of Stress100
            outlierFlags = arrayfun(@(s) isoutlier(s.Stress100, 'median'), data.tensile_cyclic.(batchName));
            
            % Record the count for the CSV summary
            outliercount.tensile.batch(row_idx) = string(batchName);
            outliercount.tensile.outliers_removed(row_idx) = sum(outlierFlags);
            
            % Delete the outliers completely from the dataset struct
            data.tensile_cyclic.(batchName) = data.tensile_cyclic.(batchName)(~outlierFlags);
            
            row_idx = row_idx + 1;
        end
    end
    
    % Clean up any empty rows from the summary table
    outliercount.tensile(outliercount.tensile.batch == "", :) = [];
end

end