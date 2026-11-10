function [data] = DataFormatting()
%DataFormatting Reads and formats raw data into a structured MATLAB struct
%
%   Detailed explanation:
%   This function traverses the 'Data' directory, reading raw CSV and XLSM 
%   files for Absorbance, Refractive Index, Hardness, and Tensile testing.
%   It handles baseline shift calculations for optical data using empty glass 
%   samples, and calculates the tensile stress as s_yy*(1 + E_yy), using the
%   full-field Lagrange strain, E_yy, before extracting the cyclic loops.
%
%   Outputs:
%       data - Master struct containing '.current', '.aged', and '.models' fields

arguments (Output)
    data struct
end

%% --- Initialization ---
data = struct();
data.current = struct();
data.aged = struct();
    
% Robust directory picking to find the Data folder
if endsWith(pwd, 'Code')
    directory = fullfile(fileparts(pwd), 'Data');
else
    directory = fullfile(pwd, 'Data');
end

% Table variable pre-allocation
absorbance_var_names = {'pour_date', 'test_date', 'days_between', 'ratio', 'wavelength', 'absorbance', 'dbpermm', 'individual_outlier', 'curve_outlier'};
absorbance_var_types = {'string', 'string', 'double', 'string', 'double', 'double', 'double', 'logical', 'logical'};

ri_var_names = {'pour_date', 'test_date', 'days_between', 'ratio', 'test_location', 'test_number', 'wavelength', 'ri', 'individual_outlier'};
ri_var_types = {'string', 'string', 'uint64', 'string', 'uint8', 'uint8', 'double', 'double', 'logical'};

hardness_var_names = {'pour_date', 'test_date', 'days_between', 'ratio', 'test_number', 'shore_oo', 'individual_outlier'};
hardness_var_types = {'string', 'string', 'double', 'string', 'uint8', 'double', 'logical'};

%% --- Baseline Shift Calculation ---
% Averages the absorbance of empty glass slides to serve as a baseline shift
glassdirectory = fullfile(directory, 'Absorbance', 'Empty_Glass');
glassfiles = dir(fullfile(glassdirectory, '*.csv'));

test_file = dir(fullfile(directory, 'Absorbance', '2025-*', '*.csv'));
temp_wavelen_table = readmatrix(fullfile(test_file(1).folder, test_file(1).name));
wavelengths = temp_wavelen_table(:, 1);

glassdata = NaN(length(wavelengths), numel(glassfiles));
for filenum = 1:numel(glassfiles)
    fullpath = fullfile(glassfiles(filenum).folder, glassfiles(filenum).name);
    csvdata = readmatrix(fullpath);
    glassdata(:, filenum) = csvdata(:, 2);
end

% Shift is halved assuming light passes through two surfaces of the glass
data.baseline_shift = median(glassdata, 2) ./ 2;

%% --- Helper Function: Read Folder Data ---
    function T = read_folder_data(file_list, var_types, var_names, type)
        % Internal helper to iterate through standard CSV exports and build tables
        if isempty(file_list)
            T = table('Size', [0, length(var_types)], 'VariableTypes', var_types, 'VariableNames', var_names);
            return;
        end
        
        sample_data = readtable(fullfile(file_list(1).folder, file_list(1).name), 'ReadVariableNames', false, 'ExtraColumnsRule', 'ignore');
        file_height = height(sample_data);
        if strcmp(type, 'ri')
            file_height = file_height - 6; 
        end
        
        T = table('Size', [length(file_list) * file_height, length(var_types)], 'VariableTypes', var_types, 'VariableNames', var_names);
        
        row_ptr = 1;
        for i = 1:length(file_list)
            fullpath = fullfile(file_list(i).folder, file_list(i).name);
            [~, name, ~] = fileparts(fullpath);
            parts = split(name, '_');
            
            test_date = parts(1);
            pour_date = strcat("2025-", parts(2));
            ratio = replace(parts(end), '.csv', '');
            
            stop = row_ptr + file_height - 1;
            
            if strcmp(type, 'absorbance')
                T(row_ptr:stop, 5:6) = readtable(fullpath, 'ReadVariableNames', false, 'ExtraColumnsRule', 'ignore');
                T.dbpermm(row_ptr:stop) = T.absorbance(row_ptr:stop);
            elseif strcmp(type, 'ri')
                T(row_ptr:stop, 7:8) = readtable(fullpath, 'ReadVariableNames', false, 'Range', strcat('C1:D', string(file_height + 1)), 'ExtraColumnsRule', 'ignore');
                w_num = length(unique(T.wavelength(row_ptr:stop)));
                T.test_location(row_ptr:stop) = repmat(transpose(reshape(repmat(1:3, 5, 1), 1, [])), w_num, 1);
                T.test_number(row_ptr:stop) = transpose(repmat(1:5, 1, w_num * 3));
            end
            
            T.pour_date(row_ptr:stop) = pour_date;
            T.test_date(row_ptr:stop) = test_date;
            T.ratio(row_ptr:stop) = ratio;
            row_ptr = stop + 1;
        end
        T.days_between = cure_days(T.pour_date, T.test_date);
    end

%% --- Absorbance Data ---
absorbance_2025 = dir(fullfile(directory, 'Absorbance', '2025-*', '*.csv'));
absorbance_2026 = dir(fullfile(directory, 'Absorbance', '2026-*_AGED', '*.csv'));

data.current.absorbance = read_folder_data(absorbance_2025, absorbance_var_types, absorbance_var_names, 'absorbance');
data.aged.absorbance = read_folder_data(absorbance_2026, absorbance_var_types, absorbance_var_names, 'absorbance');

%% --- Refractive Index Data ---
ri_2025 = dir(fullfile(directory, 'Refractive_Index', '2025-*', '*.csv'));
ri_2026 = dir(fullfile(directory, 'Refractive_Index', '2026-*_AGED', '*.csv'));

data.current.ri = read_folder_data(ri_2025, ri_var_types, ri_var_names, 'ri');
data.aged.ri = read_folder_data(ri_2026, ri_var_types, ri_var_names, 'ri');

%% --- Hardness Data ---
% Hardness is stored in a single master spreadsheet rather than individual CSVs
data.current.hardness = table('Size', [height(readtable(fullfile(directory, 'Hardness', 'Durometer.csv'))), length(hardness_var_types)], ...
                              'VariableTypes', hardness_var_types, 'VariableNames', hardness_var_names);
raw_hardness = readtable(fullfile(directory, 'Hardness', 'Durometer.csv'), 'ReadVariableNames', false, 'Range', 'A:E', 'DatetimeType', 'text');

% Durometer.csv gives pour dates as mm-dd. Every batch was poured in 2025, so add the
% year to match the other datasets (OutlierIdentification.m looks them up this way).
data.current.hardness.pour_date = strcat("2025-", string(raw_hardness.Var1));
data.current.hardness.test_date = string(raw_hardness.Var2);
data.current.hardness.ratio = string(raw_hardness.Var3);
data.current.hardness.test_number = uint8(raw_hardness.Var4);
data.current.hardness.shore_oo = raw_hardness.Var5;
data.current.hardness.days_between = cure_days(data.current.hardness.pour_date, data.current.hardness.test_date);

%% --- Tensile Data ---
area_mm2 = 24;
rowCutoff = 100;
nCycles = 5;

tensileDir = fullfile(directory, 'Tensile');
allDirs = dir(tensileDir);
allDirs = allDirs([allDirs.isdir] & ~startsWith({allDirs.name}, '.'));
batches = {allDirs.name};

data.current.tensile_cyclic = struct();

for b = 1:numel(batches)
    % Skip non-data folders
    if strcmp(batches{b}, 'fitted_plots')
        continue; 
    end 
    
    files = dir(fullfile(tensileDir, batches{b}, '*.xlsm'));
    for k = 1:numel(files)

        % 1. Read Raw Extensometer/Machine Data
        M = readmatrix(fullfile(files(k).folder, files(k).name), 'Sheet', 1, 'NumHeaderLines', 3);
        e = M(:, 9);          % Full-field Lagrange strain E_yy from DIC (Vic-3D)
        L = M(:, 12);         % Corrected load (N); see Data/Tensile/Tensile_README.md
        K = M(:, 11);         % Uncorrected load (N); drops below 0 when the cycles start
        
        e_eng = M(:, 23);     % Engineering strain
        lambda_eng = 1 + e_eng; % Stretch ratio from eng. strain
        lambda_dic = 1 + e;
        crossArea = area_mm2;

        % Stress reported in the paper: s_yy*(1 + E_yy) (Section 4.2). Despite the variable
        % name, this isn't the true stress, which would multiply s_yy by the stretch ratio sqrt(1 + 2*E_yy).
        stressEng = L ./ crossArea;           
        stressTrue = stressEng .* lambda_dic;  

        % 2. Locate Cyclic Block
        % Find the first row after the cutoff where the uncorrected load drops below 0 (unloading begins)
        idxStart = find(K(rowCutoff+1:end) < 0, 1, 'first') + rowCutoff;
        if isempty(idxStart)
            warning('%s: no K<0 found; skipping', files(k).name);
            continue
        end

        % 3. Extract Monotonic Pull (Pre-Cycling)
        eT = e(1:idxStart);                   
        sT = stressTrue(1:idxStart);          
        
        % Tail Trim: Remove stagnant data points at the end of the test where the machine stopped
        thresh = 0.005;
        if numel(eT) > 2
            dE = diff(eT);                         
            keepIdx = find(dE(end:-1:1) >= thresh, 1, 'first');
            if ~isempty(keepIdx)
                cutPoint = numel(eT) - keepIdx + 1;
                eT = eT(1:cutPoint);
                sT = sT(1:cutPoint);
            end
        end

        % 4. Extract Cyclic Segments
        eC = e(idxStart:end);
        sC = stressTrue(idxStart:end);        
        
        % Clean up invalid points
        ok = eC >= 0 & sC >= 0 & isfinite(eC + sC);
        eC = eC(ok);
        sC = sC(ok);                      

        % Use negative strain peaks (valleys) to identify the start/end of each loop
        [~, val] = findpeaks(-eC, 'MinPeakProminence', 0.001, 'MinPeakDistance', 40);
        val = sort(unique([1; val]));              
        
        if numel(val) < nCycles + 1
            val(end+1) = numel(eC);                    
        end
        nFound = min(nCycles, numel(val) - 1);

        loopsE = cell(1, nCycles);  
        loopsS = cell(1, nCycles);
        for c = 1:nFound
            seg = val(c):val(c+1);
            if isempty(seg)
                continue; 
            end
            % Ensure strain uniqueness for interpolation later
            [eU, ia] = unique(eC(seg), 'stable');
            loopsE{c} = eU;
            loopsS{c} = sC(seg(ia));
        end

        % 5. Calculate Secant Modulus (Stress at 100% Strain)
        stress100 = NaN;
        [eUni, ia] = unique(eT, 'stable');          
        sUni = sT(ia);                       
        if max(eUni) >= 1
            stress100 = interp1(eUni, sUni, 1, 'linear');
        end

        % 6. Store Data in Struct
        validBatchName = matlab.lang.makeValidName(batches{b});
        filename_no_ext = erase(files(k).name, '.xlsm');
        
        % Extract cure time from filename
        parts = split(filename_no_ext, '_');
        if length(parts) >= 3
            test_date = parts{1};
            pour_date = strcat("2025-", parts{2});
            days_cured = cure_days(pour_date, test_date);
        else
            days_cured = NaN;
        end

        S.sample = filename_no_ext;
        S.batch = validBatchName;
        S.days_between = days_cured;
        S.e_eng = e_eng;
        S.lambda_eng = lambda_eng;
        S.lambda_dic = lambda_dic;
        S.strainPull = eT;          
        S.stressPull = sT;
        S.Stress100 = stress100;
        S.loopsE = loopsE;
        S.loopsS = loopsS;
        S.eVic = e;
        S.stressVic = stressTrue;
        if isfield(data.current.tensile_cyclic, validBatchName)               
            data.current.tensile_cyclic.(validBatchName)(end+1) = S;          
        else
            data.current.tensile_cyclic.(validBatchName) = S;          
        end
    end
end

end

function d = cure_days(pour_date, test_date)
%cure_days Whole days from pouring to testing, for dates written as yyyy-MM-dd
%   Uses datetime arithmetic, so the Financial Toolbox (daysact) isn't needed.
d = days(datetime(test_date, 'InputFormat', 'yyyy-MM-dd') - datetime(pour_date, 'InputFormat', 'yyyy-MM-dd'));
end