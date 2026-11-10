Folders:

Contain extracted Digital Image Correlation data captured and analyzed using Vic-3D 10 software suite from Correlated Solutions. The raw data was cleaned and processed via macro-enabled Excel worksheets to remove erroneous and irrelevant data.  File and folder naming convention is as follows: YYYY-MM-DD\_mm-dd\_10-R. In which YYYY is year, MM is month, DD is day, mm is the batch creation month, dd is the batch creation day, and R is the ratio of So-Flex II in the sample tested. 

Workbook columns used by the code (DataFormatting.m):

- Column 9 (I), "eyy [1] - Lagrange": the full-field Lagrange strain, E\_yy. The 100% strain in the paper is E\_yy = 1, which is about 73% engineering strain.
- Column 10 (J), "cDAQ1Mod1-single/ai0": the raw load signal.
- Column 11 (K), "Load [N]": the uncorrected load, -5 times column 10. It drops below 0 at the first cyclic row, which is how the code finds the start of the cycles.
- Column 12 (L): the corrected load, used for every stress (see below).
- Column 23 (W): the engineering strain, dL/L0, from a Vic-3D virtual extensometer. The code reads it, but no figure uses it.

Cyclic load correction:

The pull and the cycles were recorded by separate LabVIEW programs, so column 11 jumps at the first cyclic row. Column 12 copies column 11 during the pull. From the first cyclic row on, it adds a constant offset to column 11 so the cycles start at about the pull's peak load. In most workbooks, L2 holds the peak load (=MAX(...) over the pull, or a value typed close to it) and L3 holds the offset, =L2 minus column 11 at the first cyclic row. The offset changes only the cycles, so the stress at 100% strain, which comes from the pull, is unaffected.

Excluded tests:

Four of the 36 tests were excluded before analysis because of DIC correlation failures and aren't included here: 2025-03-28\_02-07\_10-0, 2025-03-28\_02-07\_10-4, 2025-04-25\_03-07\_10-1, and 2025-04-25\_03-07\_10-5. The tensile tests weren't otherwise screened for outliers.

TableS1_HyperelasticParameters.csv:

Contains the hyperelastic model parameters from Table S1 of the Supporting Information, fit in Mathematica to the median true stress against the stretch ratio, up to E\_yy = 1. Each row is one parameter of one model for one ratio, with the S and AIC values that Table S1 gives for that fit. `lowest_aic` is true for the model with the lowest AIC for each ratio, shown in bold in Table S1. The `unit` column is blank for the dimensionless parameters, `lambda_m` and `J_m`.
