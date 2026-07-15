function MaterialPredictorApp(data)
%MaterialPredictorApp Interactive UI for predicting material properties
%
%   Detailed explanation:
%   This application provides a graphical interface to interact with the 
%   pre-calculated predictive models (from BuildPredictorModels). It allows 
%   the user to input a target property (Ratio, Hardness, Modulus, or RI) 
%   and uses algebraic back-solving and root-finding algorithms to determine 
%   the necessary material formulation, generating real-time spectral curves.
%
%   Inputs:
%       data - Main struct containing the pre-calculated '.models' field

arguments
    data struct
end

%% --- 1. Data Validation ---
if ~isfield(data, 'models')
    errordlg('Predictive models not found in data struct. Please run "Create Prediction Data" first.', 'Missing Models');
    return;
end
M = data.models;

%% --- 2. Main UI Figure Initialization ---
fig = uifigure('Name', 'Clear Flex 30 / So-Flex II Material Predictor', ...
               'Position', [100, 100, 950, 650], 'Color', 'w');

% Main Grid Layout
mainGrid = uigridlayout(fig, [2, 2]);
mainGrid.RowHeight = {250, '1x'};
mainGrid.ColumnWidth = {370, '1x'}; 

%% --- 3. Control Panel Setup (Top Left) ---
pnlInput = uipanel(mainGrid, 'Title', '1. Input Target Property', 'BackgroundColor', 'w', ...
                   'FontWeight', 'bold', 'ForegroundColor', 'k');
pnlInput.Layout.Row = 1; 
pnlInput.Layout.Column = 1;

inGrid = uigridlayout(pnlInput, [5, 2]);
inGrid.RowHeight = {30, 30, 20, 30, 40};
inGrid.ColumnWidth = {130, '1x'}; 

% Row 1: Property Dropdown
lblProp = uilabel(inGrid, 'Text', 'Select Property:');
lblProp.Layout.Row = 1; 
lblProp.Layout.Column = 1;

ddProperty = uidropdown(inGrid, 'Items', {'Plasticizer Ratio (Parts So-Flex II)', 'Shore OO Hardness', '100% Modulus (MPa)', 'Refractive Index'}, ...
                        'ValueChangedFcn', @updateUIState);
ddProperty.Layout.Row = 1; 
ddProperty.Layout.Column = 2;

% Row 2: Target Value Input
lblTarget = uilabel(inGrid, 'Text', 'Target Value:');
lblTarget.Layout.Row = 2; 
lblTarget.Layout.Column = 1;

efValue = uieditfield(inGrid, 'numeric', 'Value', 0);
efValue.Layout.Row = 2; 
efValue.Layout.Column = 2;

% Row 3: Dynamic Bounds Label
lblBounds = uilabel(inGrid, 'Text', 'Tested Range: [0.00, 5.00]');
lblBounds.Layout.Row = 3; 
lblBounds.Layout.Column = 2;

% Row 4: Wavelength (Hidden by default, uses a spinner for 1nm steps)
lblWave = uilabel(inGrid, 'Text', 'Wavelength [nm]:');
lblWave.Layout.Row = 4; 
lblWave.Layout.Column = 1;

efWave = uispinner(inGrid, 'Value', 632.8, 'Limits', [400, 1100], 'Step', 1, ...
                   'ValueChangedFcn', @updateUIState);
efWave.Layout.Row = 4; 
efWave.Layout.Column = 2;

lblWave.Visible = 'off'; 
efWave.Visible = 'off'; 

% Row 5: Predict Button
btnCalc = uibutton(inGrid, 'push', 'Text', 'Predict Material', 'FontWeight', 'bold', 'BackgroundColor', [0 0.45 0.74], 'FontColor', 'w', ...
                   'ButtonPushedFcn', @runPrediction);
btnCalc.Layout.Row = 5; 
btnCalc.Layout.Column = [1 2];

%% --- 4. Numerical Outputs Panel Setup (Bottom Left) ---
pnlOutput = uipanel(mainGrid, 'Title', '2. Predicted Formulation & Properties', 'BackgroundColor', 'w', ...
                    'FontWeight', 'bold', 'ForegroundColor', 'k');
pnlOutput.Layout.Row = 2; 
pnlOutput.Layout.Column = 1;

outGrid = uigridlayout(pnlOutput, [5, 1]);
outGrid.RowHeight = {'fit', 25, 25, '1x', 'fit'};

outRatio = uilabel(outGrid, 'Text', 'Ratio: 10:X', 'FontWeight', 'bold', 'FontSize', 14, 'FontColor', [0 0.45 0.74], 'WordWrap', 'on');
outHard = uilabel(outGrid, 'Text', 'Hardness: -- Shore OO', 'FontSize', 13);
outMod = uilabel(outGrid, 'Text', '100% Modulus: -- MPa', 'FontSize', 13);

uilabel(outGrid, 'Text', ''); % Spacer

% Disclaimers and References
noteText = sprintf('If you use this predictor, please cite our work: Mechanically Tunable Optical Materials for Use as Elastomeric Waveguide Deformation Sensors\n\nNote: Optical properties assume the same amount of time has elapsed as for our testing data, which was approximately %.0f days. This value will change as the material ages as noted in the paper.\n\nFor conversion to Shore A, see: P. H. Gilbert and A. J. Giacomin, "Exact Analytical Durometer Hardness Scale Interconversion," Journal of Testing and Evaluation, vol. 46, no. 5, pp. 1995–2032, Sep. 2018, doi: 10.1520/JTE20170130.', M.ri.mean_days);
lblNote = uilabel(outGrid, 'Text', noteText);
lblNote.WordWrap = 'on'; 

%% --- 5. Spectral Curves Plotting Area (Right Side) ---
pnlPlots = uipanel(mainGrid, 'Title', '3. Spectral Curves', 'BackgroundColor', 'w', ...
                   'FontWeight', 'bold', 'ForegroundColor', 'k');
pnlPlots.Layout.Row = [1 2]; 
pnlPlots.Layout.Column = 2;

plotGrid = uigridlayout(pnlPlots, [2, 1]);

axRI = uiaxes(plotGrid);
title(axRI, 'Cauchy Fit (Refractive Index vs Wavelength)');
xlabel(axRI, 'Wavelength (nm)'); 
ylabel(axRI, 'Refractive Index');
grid(axRI, 'on'); 
axRI.XLim = [400 1100];

axAbs = uiaxes(plotGrid);
title(axAbs, 'Absorbance (Attenuation vs Wavelength)');
xlabel(axAbs, 'Wavelength (nm)'); 
ylabel(axAbs, 'Attenuation [dB/mm]');
grid(axAbs, 'on'); 
axAbs.XLim = [400 1100]; 
axAbs.YLim = [0 0.1];

%% --- 6. State Initialization ---
wave_cats_str = string(categories(M.ri.lme.Variables.wavelength));
wave_cats_num = str2double(wave_cats_str);

updateUIState(); % Set initial bounds dynamically

%% --- 7. Callback Functions ---
    function updateUIState(~, ~)
        % Adjusts input constraints based on the selected property
        prop = ddProperty.Value;
        
        if strcmp(prop, 'Refractive Index')
            lblWave.Visible = 'on'; 
            efWave.Visible = 'on';
            
            wT = efWave.Value;
            ri_0 = getRI_ForwardPath(0, wT, wave_cats_str, wave_cats_num);
            ri_5 = getRI_ForwardPath(5, wT, wave_cats_str, wave_cats_num);
            
            minVal = min(ri_0, ri_5); 
            maxVal = max(ri_0, ri_5);
            
            formatStr = 'Tested Range: [%.4f, %.4f]';
        else
            lblWave.Visible = 'off'; 
            efWave.Visible = 'off';
            formatStr = 'Tested Range: [%.2f, %.2f]';
            
            if strcmp(prop, 'Plasticizer Ratio (Parts So-Flex II)')
                minVal = M.ratio.min; 
                maxVal = M.ratio.max;
            elseif strcmp(prop, 'Shore OO Hardness')
                h0 = M.hardness.fit.p1 * 0 + M.hardness.fit.p2;
                h5 = M.hardness.fit.p1 * 5 + M.hardness.fit.p2;
                minVal = min(h0, h5); 
                maxVal = max(h0, h5);
            elseif strcmp(prop, '100% Modulus (MPa)')
                minVal = min(M.modulus.medians); 
                maxVal = max(M.modulus.medians);
            end
        end
        
        % Enforce bounds rigidly
        efValue.Limits = [minVal, maxVal];
        
        % Snap current value if out of bounds
        if efValue.Value < minVal, efValue.Value = minVal; end
        if efValue.Value > maxVal, efValue.Value = maxVal; end
        
        % Update text UI
        lblBounds.Text = sprintf(formatStr, minVal, maxVal);
    end

    function runPrediction(~, ~)
        val = efValue.Value;
        
        try
            % Determine the target material formulation ratio (X) based on input
            switch ddProperty.Value
                case 'Plasticizer Ratio (Parts So-Flex II)'
                    targetX = val;
                    
                case 'Shore OO Hardness'
                    % Algebraically reverse the linear fit: y = mx + b -> x = (y - b) / m
                    targetX = (val - M.hardness.fit.p2) / M.hardness.fit.p1;
                    
                case '100% Modulus (MPa)'
                    % Linearly interpolate the ratio given the modulus value
                    targetX = interp1(M.modulus.medians, M.modulus.ratios, val, 'linear', 'extrap');
                    
                case 'Refractive Index'
                    wTarget = efWave.Value;
                    
                    % Define an objective function that evaluates to 0 when the target RI is hit
                    obj_fun = @(X) getRI_ForwardPath(X, wTarget, wave_cats_str, wave_cats_num) - val;
                    
                    ri_0 = getRI_ForwardPath(0, wTarget, wave_cats_str, wave_cats_num);
                    ri_5 = getRI_ForwardPath(5, wTarget, wave_cats_str, wave_cats_num);
                    guessX = interp1([ri_0, ri_5], [0, 5], val, 'linear', 'extrap');
                    
                    % Use fzero (root-finding) to find the exact ratio. Fallback to fminbnd if needed.
                    try
                        targetX = fzero(obj_fun, guessX);
                    catch
                        targetX = fminbnd(@(X) abs(obj_fun(X)), 0, 5);
                    end
            end

            % Constrain the final ratio to the physically tested limits
            if targetX < 0, targetX = 0; end
            if targetX > 5, targetX = 5; end

            % Calculate dependent properties using the derived target ratio
            predHard = M.hardness.fit.p1 * targetX + M.hardness.fit.p2;
            predMod  = interp1(M.modulus.ratios, M.modulus.medians, targetX, 'linear');
            
            % Update UI Labels
            outRatio.Text = sprintf('Target Formulation: Clear Flex 30 Part B to So-Flex II Ratio of 10:%.2f', targetX);
            outHard.Text  = sprintf('Hardness: %.1f Shore OO', predHard);
            outMod.Text   = sprintf('100%% Modulus: %.3f MPa', predMod);

            % --- Update Spectral Plots ---
            cla(axRI); 
            hold(axRI, 'on');
            
            wave_fine = 400:1:1100;
            ri_trained_targetX = queryLMEArray(targetX, wave_cats_str);
            cT = fitCauchy(wave_cats_num, ri_trained_targetX);
            n_fit = cT(1) + cT(2).*((wave_fine./1000).^-2) + cT(3).*((wave_fine./1000).^-4);
            
            plot(axRI, wave_fine, n_fit, 'b-', 'LineWidth', 2);
            
            % Add an intersecting marker point if predicting from RI
            if strcmp(ddProperty.Value, 'Refractive Index')
                plot(axRI, efWave.Value, val, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r');
            end
            
            axRI.XLim = [400 1100];
            y_margin = max(0.005, (max(n_fit) - min(n_fit)) * 0.2);
            axRI.YLim = [min(n_fit)-y_margin, max(n_fit)+y_margin];
            hold(axRI, 'off');
            
            cla(axAbs); 
            hold(axAbs, 'on');
            
            abs_curve = interp1(M.absorbance.ratios, M.absorbance.shifted_medians', targetX, 'linear')';
            plot(axAbs, M.absorbance.wavelengths, abs_curve, 'r-', 'LineWidth', 2);
            
            axAbs.XLim = [400 1100];
            axAbs.YLim = [0 0.1];
            hold(axAbs, 'off');
            
        catch ME
            uialert(fig, ['Error calculating properties: ', ME.message], 'Calculation Error');
        end
    end

%% --- 8. Helper Mathematical Functions ---
    
    function ri = getRI_ForwardPath(X, wT, wave_cats_str, wave_cats_num)
        % Predicts RI at a specific ratio and wavelength using the LME and Cauchy fit
        X = max(0, min(5, X));
        ri_trained = queryLMEArray(X, wave_cats_str);
        cT = fitCauchy(wave_cats_num, ri_trained);
        ri = cT(1) + cT(2)*((wT/1000)^-2) + cT(3)*((wT/1000)^-4);
    end

    function coeffs = fitCauchy(waves_nm, ri_vals)
        % Fits the three-term Cauchy equation to the refractive index data
        L_um = waves_nm(:) / 1000;
        X_mat = [ones(length(L_um),1), L_um.^-2, L_um.^-4];
        coeffs = X_mat \ ri_vals(:); 
    end

    function ri_out = queryLMEArray(r_target, wave_cats_str)
        % Interpolates between discrete LME predictions to handle fractional ratios
        N = length(wave_cats_str);
        ri_out = zeros(1, N);
        
        r_low = floor(r_target);
        r_high = ceil(r_target);
        
        if r_low < 0, r_low = 0; end
        if r_high > 5, r_high = 5; end
        
        % If exact integer ratio, directly query the model
        if r_low == r_high
            for i = 1:N
                tbl = createPredTable(sprintf('10-%d', r_low), wave_cats_str(i));
                ri_out(i) = predict(M.ri.lme, tbl);
            end
            return;
        end
        
        % Linearly interpolate between the two nearest integer ratios
        for i = 1:N
            cat_str = wave_cats_str(i);
            tbl_low = createPredTable(sprintf('10-%d', r_low), cat_str);
            ri_low = predict(M.ri.lme, tbl_low);
            
            tbl_high = createPredTable(sprintf('10-%d', r_high), cat_str);
            ri_high = predict(M.ri.lme, tbl_high);
            
            ri_out(i) = ri_low + (ri_high - ri_low) * ((r_target - r_low) / (r_high - r_low));
        end
    end

    function tbl = createPredTable(ratio_str, wave_cat_str)
        % Utility to structure variables exactly as the LME expects them
        tbl = M.ri.lme.Variables(1, :);
        tbl.ratio = categorical({char(ratio_str)}, categories(tbl.ratio));
        tbl.wavelength = categorical({char(wave_cat_str)}, categories(tbl.wavelength));
        tbl.days_between = M.ri.mean_days;
    end

    % Run initial prediction on startup to populate plots
    runPrediction();

end