function [data] = BuildPredictorModels(data)
%BuildPredictorModels Generates fits, LMEs, and interpolation boundaries
%
%   Detailed explanation:
%   This function pre-calculates the statistical models and interpolation
%   bounds for the material properties (Hardness, 100% Modulus, Refractive 
%   Index, and Absorbance). It saves these models into the `data.models` 
%   struct so the interactive Material Predictor UI can run instantly 
%   without recalculating statistics on the raw data every time a slider moves.
%
%   Inputs:
%       data - Main struct containing formatted current and aged datasets
%
%   Outputs:
%       data - Main struct with the added '.models' field containing fits

arguments
    data struct
end

%% --- Initialization ---
data.models = struct();
numeric_ratios = [0, 1, 2, 3, 4, 5];
string_ratios = ["10-0", "10-1", "10-2", "10-3", "10-4", "10-5"];

%% --- 1. Hardness (Linear Fit) ---
% Extracts Shore OO hardness and maps it to a continuous linear trendline
ratios_hard = [];
shore_oo_hard = [];

for i = 1:length(string_ratios)
    ratio_str = string_ratios(i);
    
    % Filter out explicit outliers identified in OutlierIdentification
    vals = data.current.hardness(strcmp(data.current.hardness.ratio, ratio_str) & ...
           ~logical(data.current.hardness.individual_outlier), :).shore_oo;
    
    ratios_hard = [ratios_hard; repmat(numeric_ratios(i), length(vals), 1)];
    shore_oo_hard = [shore_oo_hard; vals];
end

% Fit a linear trendline through all non-outlier values. PlotHardness.m fits the
% six medians instead, so the two trendlines differ slightly.
data.models.hardness.fit = fit(ratios_hard, shore_oo_hard, 'poly1');
data.models.hardness.min = min(shore_oo_hard);
data.models.hardness.max = max(shore_oo_hard);

%% --- 2. 100% Modulus (Piecewise Interpolation Medians) ---
% Calculates the median secant modulus for piecewise interpolation
median_modulus = zeros(1, 6);
all_modulus_vals = [];

for i = 1:length(string_ratios)
    ratio_str = string_ratios(i);
    vals = [];
    
    batches = fieldnames(data.current.tensile_cyclic);
    for b = 1:numel(batches)
        % Skip non-data folders
        if strcmp(batches{b}, 'fitted_plots')
            continue; 
        end
        
        for S = data.current.tensile_cyclic.(batches{b})
            if contains(S.sample, ratio_str) && ~isnan(S.Stress100)
                vals(end+1) = S.Stress100;
            end
        end
    end
    
    % Store the median for this ratio for piecewise interpolation in the UI
    median_modulus(i) = median(vals, 'omitnan');
    all_modulus_vals = [all_modulus_vals, vals];
end

data.models.modulus.ratios = numeric_ratios;
data.models.modulus.medians = median_modulus;
data.models.modulus.min = min(all_modulus_vals);
data.models.modulus.max = max(all_modulus_vals);

%% --- 3. Refractive Index (Linear Mixed-Effects) ---
% Filters outliers and fits an LME model to account for random effects 
% (variance across different pours and test locations).
lme_data = data.current.ri(~logical(data.current.ri.individual_outlier), :);

% Categorize variables exactly as required for LME fitting
lme_data.ratio = categorical(lme_data.ratio);
lme_data.wavelength = categorical(lme_data.wavelength);
lme_data.pour_date = categorical(lme_data.pour_date);
lme_data.test_location = categorical(lme_data.test_location);
lme_data.test_number = categorical(lme_data.test_number);

% Model Formula: 
% Fixed effects: ratio*wavelength (interaction) + aging (days_between)
% Random effects: Intercepts for pour_date, and nested locations/tests
lme = fitlme(lme_data, 'ri ~ ratio*wavelength + days_between + (1|pour_date) + (1|pour_date:test_location) + (1|pour_date:test_location:test_number)');

data.models.ri.lme = lme;

% Save average cure time to establish the "fully cured" assumption in the UI
data.models.ri.mean_days = mean(lme_data.days_between);
data.models.ri.min = min(lme_data.ri);
data.models.ri.max = max(lme_data.ri);

% Wavelength bounds
data.models.wavelength.min = 400;
data.models.wavelength.max = 1100;

%% --- 4. Absorbance (Baseline-Shifted Medians for Interpolation) ---
wavelengths = transpose(unique(data.current.absorbance.wavelength));
shifted_medians = zeros(length(wavelengths), length(string_ratios));
shift = data.baseline_shift;

for i = 1:length(string_ratios)
    ratio_str = string_ratios(i);
    for w_idx = 1:length(wavelengths)
        % Filter data specifically for this ratio and wavelength, omitting outliers
        logic_idx = data.current.absorbance.wavelength == wavelengths(w_idx) & ...
                    ~logical(data.current.absorbance.curve_outlier) & ...
                    strcmp(data.current.absorbance.ratio, ratio_str);
                    
        vals = data.current.absorbance.dbpermm(logic_idx);
        
        % Apply the empty glass baseline shift natively to the model data
        shifted_medians(w_idx, i) = median(vals) + shift(w_idx);
    end
end

data.models.absorbance.wavelengths = wavelengths;
data.models.absorbance.ratios = numeric_ratios;
data.models.absorbance.shifted_medians = shifted_medians;

%% --- 5. Global Bounds ---
% Enforce bounds to prevent the UI from extrapolating beyond tested limits
data.models.ratio.min = 0;
data.models.ratio.max = 5;

end