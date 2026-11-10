% Main Analysis Script for Clear Flex 30 and So-Flex II Data
%
% Detailed explanation:
% This script serves as the primary entry point for the analysis. It checks 
% for the required data directory structure, verifies installed toolboxes, 
% presents a UI for the user to select which modules to run, processes the 
% raw data, handles outlier identification, and calls the respective plotting 
% and prediction routines.

clearvars;
close all;
clc;

% Work from this script's folder (Code), so the relative paths below work
% wherever Main.m is started from
codeFolder = fileparts(mfilename('fullpath'));
if ~isempty(codeFolder)
    cd(codeFolder);
end

%% --- Validation & Initialization ---
% Robust check for the Data directory regardless of OS (Windows/Mac/Linux)
if endsWith(pwd, 'Code')
    dataPath = fullfile(fileparts(pwd), 'Data');
else
    dataPath = fullfile(pwd, 'Data');
end

if ~exist(dataPath, 'dir')
    error('Error: Folder "Data" not found. Please download all folders and files and keep them in the same structure as in the repository for the code to work.');
end

% --- Dependency Checks ---
missingDeps = {};

if ~license('test', 'Curve_Fitting_Toolbox')
    missingDeps{end+1} = 'Curve Fitting Toolbox';
end
if ~license('test', 'Statistics_Toolbox')
    missingDeps{end+1} = 'Statistics and Machine Learning Toolbox';
end
if ~license('test', 'Signal_Toolbox')
    missingDeps{end+1} = 'Signal Processing Toolbox';
end
if ~license('test', 'Symbolic_Toolbox')
    missingDeps{end+1} = 'Symbolic Math Toolbox';
end
if exist('shadedErrorBar', 'file') ~= 2
    missingDeps{end+1} = 'shadedErrorBar (Community Add-On from File Exchange)';
end

if ~isempty(missingDeps)
    errMsg = strjoin(missingDeps, '\n- ');
    error('Dependencies:Missing', 'Error: The following required dependencies are missing:\n- %s\n\nPlease install them via the MATLAB Add-On Explorer before running this script.', errMsg);
end

% Ensure Figures directory exists for outputs
if ~exist('Figures', 'dir')
    mkdir('Figures');
end

dataFile = 'ProcessedData.mat';
dataExists = exist(dataFile, 'file') == 2;

%% --- User Interface for Analysis Selection ---
% Create UI Figure 
appFig = uifigure('Name', 'Select Analysis Modules', 'Position', [500, 400, 310, 360]);

% Dynamically add Reprocess checkbox if saved data exists
if dataExists
    cbProcess = uicheckbox(appFig, 'Text', 'Reprocess Raw Data', 'Position', [75, 320, 150, 22], 'Value', 0);
end

% Prediction Checkboxes
cbBuildPredictor = uicheckbox(appFig, 'Text', 'Create Prediction Data', 'Position', [75, 290, 200, 22], 'Value', 0);
cbRunPredictor = uicheckbox(appFig, 'Text', 'Launch Predictor UI', 'Position', [75, 260, 200, 22], 'Value', 1);

% Standard Analysis Checkboxes
cbAbs = uicheckbox(appFig, 'Text', 'Generate Absorbance Figures', 'Position', [75, 210, 200, 22], 'Value', 0);
cbHard = uicheckbox(appFig, 'Text', 'Generate Hardness Figures', 'Position', [75, 180, 200, 22], 'Value', 0);
cbRI = uicheckbox(appFig, 'Text', 'Generate Refractive Index Figures', 'Position', [75, 150, 250, 22], 'Value', 0);
cbTensile = uicheckbox(appFig, 'Text', 'Generate Tensile Figures', 'Position', [75, 120, 200, 22], 'Value', 0);
cbStats = uicheckbox(appFig, 'Text', 'Run Statistical Analysis', 'Position', [75, 70, 200, 22], 'Value', 0);

% Create Run Button
btn = uibutton(appFig, 'push', 'Text', 'Run Analysis', 'Position', [100, 30, 100, 30], ...
               'ButtonPushedFcn', @(btn,event) uiresume(appFig));

% Halt script execution until the user clicks 'Run Analysis'
uiwait(appFig);

if ~isvalid(appFig)
    disp('Analysis cancelled by user.'); 
    return; 
end

% Retrieve checkbox values
if dataExists
    runProcess = cbProcess.Value; 
else
    runProcess = 1; 
end

runBuildPredictor = cbBuildPredictor.Value;
runPredictorUI = cbRunPredictor.Value;
runAbs = cbAbs.Value; 
runHard = cbHard.Value; 
runRI = cbRI.Value; 
runTensile = cbTensile.Value;
runStats = cbStats.Value;

delete(appFig);

%% --- Global Formatting & Outliers ---
FigureWidth = 3.4;

% Either process fresh data or load the saved workspace variable
if runProcess
    disp('Formatting Raw Data (This may take a moment)...');
    data = DataFormatting();
    disp('Saving processed data for future runs...');
    save(dataFile, 'data', '-v7.3'); % -v7.3 flag ensures large structs save safely
else
    disp('Loading previously saved data...');
    load(dataFile, 'data');
end

% Run outlier identification every time since it relies on the threshold variable here
outlierThreshold = 0.3;
[data.current, outliercount] = OutlierIdentification(data.current, outlierThreshold);

disp('Exporting outlier summaries to CSV...');
writetable(outliercount.absorbance, 'OutlierSummary_Absorbance.csv');
writetable(outliercount.hardness, 'OutlierSummary_Hardness.csv');
writetable(outliercount.ri, 'OutlierSummary_RefractiveIndex.csv');
writetable(outliercount.tensile, 'OutlierSummary_Tensile.csv');

%% --- Absorbance Analysis ---
if runAbs
    disp('Running Absorbance Analysis...');
    PlotAbsorbanceMedian(data, FigureWidth);

    errorType = @(x) ErrorFunction(x, 1);
    PlotAbsorbanceError(data, errorType, FigureWidth);

    PlotAgedAbsorbanceComparison(data, FigureWidth);
end

%% --- Hardness Analysis ---
if runHard
    disp('Running Hardness Analysis...');
    PlotHardness(data.current, FigureWidth);
end

%% --- Refractive Index Analysis ---
if runRI
    disp('Running Refractive Index Analysis...');
    PlotRI(data.current, FigureWidth);

    PlotAgedRIComparison(data, FigureWidth);
end

%% --- Tensile Analysis ---
if runTensile
    disp('Running Tensile Analysis...'); 

    materialRatio = '10-0';
    batchNo = matlab.lang.makeValidName('2025-04-08_02-14');

    PlotBatchTensile(data.current.tensile_cyclic, batchNo, FigureWidth);
    PlotSampleAcrossBatches(data.current.tensile_cyclic, materialRatio, "tensile", FigureWidth);
    PlotSampleAcrossBatches(data.current.tensile_cyclic, materialRatio, 3, FigureWidth);
    RepTensile(data.current.tensile_cyclic, materialRatio, 1.2, FigureWidth);

    BoxStress100_ByMaterial(data.current.tensile_cyclic, FigureWidth);
    BoxUnloadSlope_ByMaterial(data.current.tensile_cyclic, 3, FigureWidth);

    RepTensileMulti(data.current.tensile_cyclic, ["10-0", "10-1", "10-2", "10-3", "10-4", "10-5"], 1.2, FigureWidth);
    
    % Generate the full test regimen figure for Specimen 1 of the selected batch
    PlotFullRegimen(data.current.tensile_cyclic, batchNo, 1, FigureWidth);
end

disp('Analysis Complete!');

%% --- Predictive Modeling ---
if runBuildPredictor
    disp('Building Predictive Models (Running LME and extracting bounds)...');
    data = BuildPredictorModels(data);
    disp('Saving processed data with models...');
    save(dataFile, 'data', '-v7.3');
end

if runPredictorUI
    if ~isfield(data, 'models')
        warning('Prediction models not found in data struct. Please run "Create Prediction Data" first.');
    else
        disp('Launching Material Predictor UI...');
        MaterialPredictorApp(data); 
    end
end

%% --- Statistical Analysis ---
if runStats
    disp('Running Statistical Analysis...');
    StatisticalAnalysis(data);
end