function [] = ExportFigure(fig, savename, FigureWidth)
%ExportFigure Standardizes and exports figures to the Figures directory.
%
%   Detailed explanation:
%   This helper function ensures that all generated figures share a consistent
%   font size, physical dimension, and light theme. It automatically creates
%   a 'Figures' subdirectory if one does not exist and saves the plot as
%   a .fig, .eps (vector), and .png (300 DPI) file.
%
%   Inputs:
%       fig         - Handle to the figure being saved
%       savename    - String specifying the base name for the output files
%       FigureWidth - Numeric value specifying the width and height in inches

arguments (Input)
    fig
    savename string
    FigureWidth double
end

% --- Directory Management ---
figDir = 'Figures';
if ~exist(figDir, 'dir')
    mkdir(figDir);
end

% --- Figure Formatting ---
fontsize(fig, 10, 'points');
set(fig, 'units', 'inches', 'position', [5, 5, FigureWidth, FigureWidth]);
fig.Theme = 'light';

% Enforce consistent font size across exports to prevent EPS scaling bugs
set(findall(fig, '-property', 'FontSize'), 'FontSize', 10);

% --- File Exporting ---
basepath = fullfile(figDir, savename);

saveas(fig, strcat(basepath, '.fig'));
exportgraphics(fig, strcat(basepath, '.eps'), 'ContentType', 'vector');
exportgraphics(fig, strcat(basepath, '.png'), 'Resolution', 300);

end