function [] = StatisticalAnalysis(data)
%StatisticalAnalysis Performs ANOVA and post-hoc testing for the manuscript
%
%   Detailed explanation:
%   This function performs Analysis of Variance (ANOVA) and post-hoc Tukey 
%   tests on Refractive Index, Modulus, and Absorbance.
%
%   Outputs:
%       Prints tables to the MATLAB console and generates CSV files 
%       containing ANOVA tables and multiple comparison statistics 
%       in a newly created 'Stats_Output' directory.

arguments (Input)
    data struct
end

%% --- Initialization ---
statsDir = 'Stats_Output';
if ~exist(statsDir, 'dir')
    mkdir(statsDir);
end

fprintf('\n======================================================\n');
fprintf('           BEGINNING STATISTICAL ANALYSIS             \n');
fprintf('======================================================\n');

%% --- 1. Refractive Index: LME ANOVA ---
fprintf('\nAnalyzing Refractive Index...\n');

ri_data = data.current.ri(~logical(data.current.ri.individual_outlier), :);
ri_data.ratio = categorical(ri_data.ratio);
ri_data.wavelength = categorical(ri_data.wavelength);
ri_data.pour_date = categorical(ri_data.pour_date);
ri_data.test_location = categorical(ri_data.test_location);
ri_data.test_number = categorical(ri_data.test_number);

lme_ri = fitlme(ri_data, 'ri ~ ratio*wavelength + days_between + (1|pour_date) + (1|pour_date:test_location)');

ri_anova = anova(lme_ri);
ri_anova_table = dataset2table(ri_anova);

fprintf('\n--- Refractive Index LME ANOVA ---\n');
disp(ri_anova_table);
writetable(ri_anova_table, fullfile(statsDir, 'RI_ANOVA_Summary.csv'));

%% --- 2. 100% Modulus: N-Way ANOVA & Post-Hoc ---
fprintf('\nAnalyzing 100%% Modulus...\n');

modulus_vals = [];
modulus_ratios = [];
modulus_days = [];

batches = fieldnames(data.current.tensile_cyclic);
for b = 1:numel(batches)
    if strcmp(batches{b}, 'fitted_plots')
        continue;
    end
    
    for S = data.current.tensile_cyclic.(batches{b})
        if ~isnan(S.Stress100)
            id = regexp(S.sample, '[^_]+$', 'match', 'once'); 
            if isempty(id), id = S.sample; end
            
            modulus_vals = [modulus_vals; S.Stress100];
            modulus_ratios = [modulus_ratios; string(id)];
            modulus_days = [modulus_days; S.days_between];
        end
    end
end

% N-Way ANOVA incorporating Plasticizer Ratio (categorical) and Days Between (continuous covariate)
[p_mod, tbl_mod, stats_mod] = anovan(modulus_vals, {modulus_ratios, modulus_days}, ...
    'continuous', 2, 'varnames', {'Plasticizer_Ratio', 'Days_Between'}, 'Display', 'off');

mod_anova_table = cell2table(tbl_mod(2:end,:), 'VariableNames', tbl_mod(1,:));

fprintf('\n--- 100%% Modulus ANOVA (with Cure Time) ---\n');
disp(mod_anova_table);
writetable(mod_anova_table, fullfile(statsDir, 'Modulus_ANOVA_Summary.csv'));

% Post-Hoc Tukey HSD Test 
% (Dimension 1 ensures it compares the ratios, accounting for the days as a covariate)
[c_mod, ~, ~, gnames_mod] = multcompare(stats_mod, 'Dimension', 1, 'Display', 'off');

mod_mc_table = table(gnames_mod(c_mod(:,1)), gnames_mod(c_mod(:,2)), ...
    c_mod(:,4), c_mod(:,3), c_mod(:,5), c_mod(:,6), ...
    'VariableNames', {'Group_1', 'Group_2', 'Mean_Diff', 'Lower_CI', 'Upper_CI', 'P_Value'});

fprintf('\n--- 100%% Modulus Tukey HSD Comparisons ---\n');
disp(mod_mc_table);
writetable(mod_mc_table, fullfile(statsDir, 'Modulus_Tukey_Comparisons.csv'));

%% --- 3. Absorbance: Equivalence/Stability ANOVA ---
fprintf('\nAnalyzing Absorbance Stability...\n');

abs_data = data.current.absorbance(~logical(data.current.absorbance.curve_outlier), :);

% Even spread of target wavelengths covering visible to NIR
target_waves = [403, 500, 633, 800, 972, 1100]; 
abs_stability_results = table('Size', [0, 4], 'VariableTypes', {'double', 'double', 'double', 'double'}, ...
    'VariableNames', {'Wavelength', 'F_Statistic', 'P_Value', 'DF'});

for w = 1:length(target_waves)
    logic_idx = abs_data.wavelength == target_waves(w);
    test_vals = abs_data.dbpermm(logic_idx);
    test_groups = abs_data.ratio(logic_idx);
    
    if isempty(test_vals)
        warning('No absorbance data found for wavelength %d nm.', target_waves(w));
        continue;
    end
    
    [p_abs, tbl_abs, ~] = anova1(test_vals, test_groups, 'off');
    
    f_stat = tbl_abs{2, 5};
    df = tbl_abs{2, 3};
    
    abs_stability_results = [abs_stability_results; {target_waves(w), f_stat, p_abs, df}];
end

fprintf('\n--- Absorbance Stability ANOVA ---\n');
disp(abs_stability_results);
writetable(abs_stability_results, fullfile(statsDir, 'Absorbance_Stability_ANOVA.csv'));

fprintf('\n======================================================\n');
fprintf('Statistical Analysis Complete. Results exported to /%s.\n', statsDir);
fprintf('======================================================\n\n');

end