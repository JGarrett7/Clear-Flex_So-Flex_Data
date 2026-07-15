function m = UnloadSlope(S, cycleNo)
%UnloadSlope Calculates the modulus (slope) of a specific unloading cycle
%
%   Detailed explanation:
%   This helper function extracts the unloading leg of a specified 
%   tensile cyclic loop (cycleNo) for a given specimen (S). It finds 
%   the peak stress index (where the machine reverses direction) and fits 
%   a linear polynomial to the subsequent unloading data to determine the 
%   unloading modulus.
%
%   Inputs:
%       S       - Struct containing Vic-3D tensile data for one specimen
%       cycleNo - Integer specifying which cyclic loop to analyze
%
%   Outputs:
%       m       - The calculated slope (MPa/strain) of the unloading leg.
%                 Returns NaN if the cycle is missing or too short.

arguments (Input)
    S struct
    cycleNo double
end

%% --- Initialization ---
m = NaN; % Default return if conditions are not met

%% --- Validation & Extraction ---
% Check if the requested cycle actually exists for this specimen
if cycleNo > numel(S.loopsE) || isempty(S.loopsE{cycleNo})
    return; 
end

e = S.loopsE{cycleNo};
s = S.loopsS{cycleNo};

% Find peak stress index (this marks the start of the unloading phase)
[~, idxPeak] = max(s);

% Check if the peak occurs so late that there isn't an unloading tail
if idxPeak >= numel(e) - 2
    return; 
end

% Isolate the unloading leg
eUn = e(idxPeak:end);
sUn = s(idxPeak:end);

%% --- Linear Fit ---
% Ensure at least 5 data points exist to generate a reasonable linear fit
if numel(eUn) < 5
    return; 
end

% Perform a straight-line fit (sigma = m*epsilon + b)
P = polyfit(eUn, sUn, 1);
m = P(1); 

end