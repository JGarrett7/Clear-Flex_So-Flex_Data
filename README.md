# Clear Flex 30 and So-Flex II: data and code

Raw data and MATLAB code for:

> J. G. Williamson, C. Schell, T. Tyndall, S. A. Holmstrom, P. LoPresti, M. W. Keller, and J. A. Schultz, "Mechanically Tunable Optical Materials for Use as Elastomeric Waveguide Deformation Sensors," *Advanced Engineering Materials* (2026): e71301, https://doi.org/10.1002/adem.71301.

The data cover the mechanical and optical properties of combinations of Clear Flex 30 and So-Flex II by Smooth-On, Inc. The scripts reproduce the plotted figures and the statistical tests in the paper from these data, and they include a tool that predicts the properties of intermediate combinations. The Table S1 model parameters were fit separately in Mathematica.

## Requirements

- MATLAB R2025a or later (tested in R2026a)
- Curve Fitting Toolbox
- Statistics and Machine Learning Toolbox
- Signal Processing Toolbox
- Symbolic Math Toolbox
- shadedErrorBar, a community add-on from the MATLAB File Exchange (install it with the Add-On Explorer)

## Quick start

1. Download or clone the repository and keep the folder structure.
2. Open `Code/Main.m` and click **Run**. Main.m switches to the `Code` folder, so it works wherever the repository is saved.
3. In the window that opens, select what to run (see the table below) and click **Run Analysis**. The first run reads the raw data and saves `ProcessedData.mat` in the `Code` folder. Later runs load that file unless you select **Reprocess Raw Data**.
4. Figures are saved to `Code/Figures` as `.fig`, `.eps` and `.png` (300 dpi), and statistics tables are saved to `Code/Stats_Output`. Every run also saves the outlier counts as `Code/OutlierSummary_*.csv`.

**Create Prediction Data** builds the models for the material predictor, and **Launch Predictor UI** opens it. Run **Create Prediction Data** once before you launch the predictor.

## Where each result comes from

| Paper item | Script | Option in Main.m | Output |
|---|---|---|---|
| Figure 3a | `RepTensileMulti.m` | Generate Tensile Figures | `Code/Figures/RepTensileMulti_Comparison` |
| Figure 3b | `PlotFullRegimen.m` | Generate Tensile Figures | `Code/Figures/FullRegimen_x2025_04_08_02_14_10_0` |
| Figure 3c | `BoxUnloadSlope_ByMaterial.m` | Generate Tensile Figures | `Code/Figures/BoxUnloadSlope_Cycle3` |
| Figure 3d | `BoxStress100_ByMaterial.m` | Generate Tensile Figures | `Code/Figures/BoxStress100_ByMaterial` |
| Figure 5 | `PlotHardness.m` | Generate Hardness Figures | `Code/Figures/HardnessBoxplot` |
| Figure 6a | `PlotAbsorbanceMedian.m` | Generate Absorbance Figures | `Code/Figures/ShiftedSpectralLossMedianData` |
| Figures 6b-6d | `PlotAbsorbanceError.m` | Generate Absorbance Figures | `Code/Figures/ErrorRegion_10-2`, `_10-3` and `_10-4` |
| Figures 7a-7c | `PlotRI.m` | Generate Refractive Index Figures | `Code/Figures/RIWhisker_4032`, `_6328` and `_9723` |
| Figure 7d and Table 2 | `PlotRI.m` | Generate Refractive Index Figures | `Code/Figures/CauchyFittoRefractiveIndexData`. The Table 2 coefficients are printed in the Command Window. |
| Table 3 | `OutlierIdentification.m` | Every run | `Code/OutlierSummary_*.csv` |
| Figures S1 and S2 | `PlotAgedAbsorbanceComparison.m` | Generate Absorbance Figures | `Code/Figures/Aged_vs_Unaged_SpectralLoss_10-0` to `_10-5` |
| Figure S3 | `PlotAgedRIComparison.m` | Generate Refractive Index Figures | `Code/Figures/Aged_vs_Unaged_RIWhisker_403.2`, `_632.8` and `_972.3` |
| Table S1 | None (fit in Mathematica) | None | `Data/Tensile/TableS1_HyperelasticParameters.csv` |
| Tables S4 and S5, and the p-values in Section 4 | `StatisticalAnalysis.m` | Run Statistical Analysis | `Code/Stats_Output/Modulus_ANOVA_Summary.csv` and `Modulus_Tukey_Comparisons.csv` |
| Table S6 | `StatisticalAnalysis.m` | Run Statistical Analysis | `Code/Stats_Output/Absorbance_Stability_ANOVA.csv` |
| Table S7 | `StatisticalAnalysis.m` | Run Statistical Analysis | `Code/Stats_Output/RI_ANOVA_Summary.csv` |

The values for this material in Table 1 summarize Figures 3d, 5, 6a and 7a-7c. Figures 1, 2 and 8 are photographs, Figure 4 is a Vic-3D image, and Tables S2 and S3 compare values from the literature, so no code makes them. The tensile option also saves figures that aren't in the paper (`BatchTensile`, `SampleAcrossBatches` and `RepTensile`), and `RepTensile.m` saves the 10:0 median curve as `Code/MedianCurve_10-0.csv`.

### Differences from the published figures

Legend positions and text wrapping can differ slightly between MATLAB releases, so regenerated figures may not match the published ones exactly.

## Folder contents

| Folder | Contents |
|---|---|
| `Code` | MATLAB scripts. `Main.m` runs the analysis. |
| `Data/Absorbance` | Spectrophotometer scans from 400 to 1100 nm for six batches and for one batch retested about a year later, plus scans of empty cuvettes and of So-Flex II alone |
| `Data/Hardness` | `Durometer.csv`, with 150 Shore OO readings from five batches |
| `Data/Refractive_Index` | Prism coupler readings at 403.2, 632.8 and 972.3 nm for six batches and for one batch retested about a year later |
| `Data/Tensile` | 32 tensile test workbooks (DIC strain and load) and the Table S1 parameters |

`Data/Pouring Procedure.docx` describes how the samples were mixed and poured. Most data files are named `YYYY-MM-DD_mm-dd_10-R`: the test date, the pour date (all batches were poured in 2025) and the ratio of Clear Flex 30 Part B to So-Flex II. Each data folder has a README with details.

## Analysis notes

- **Strain.** The tensile strain is the full-field Lagrange strain, E_yy, exported from Vic-3D. "100% strain" means E_yy = 1, which is about 73% engineering strain. The engineering strain is `sqrt(1 + 2*E_yy) - 1`.
- **Stress.** The tensile stresses reported in the paper are `s_yy*(1 + E_yy)`, where s_yy is the engineering stress (load over the initial cross-sectional area).
- **Constitutive models (Table S1).** The parameters were fit in Mathematica to the median true stress, `lambda*s_yy`, against the stretch ratio, `lambda = sqrt(1 + 2*E_yy)`, up to E_yy = 1. The Mathematica notebook isn't included in this repository, but the parameters are in `Data/Tensile/TableS1_HyperelasticParameters.csv`.
- **Cyclic load correction.** The pull and the cycles were recorded by separate LabVIEW programs, so each tensile workbook offsets the cyclic loads to start at about the pull's peak load. See [Data/Tensile/Tensile_README.md](Data/Tensile/Tensile_README.md).
- **Outliers.** Hardness, absorbance, and refractive index data are screened for outliers with the 1.5 x IQR rule (OutlierIdentification.m; see Section 4.1 of the paper). Tensile tests aren't screened, and the four tensile tests excluded before analysis because of DIC correlation failures aren't included. The 1-year aging data aren't screened.
- **Box plots.** Each box spans the 25th to 75th percentiles with a line at the median, and the whiskers extend to the minimum and maximum of the data shown, after any outlier removal (DrawBoxes.m).
- **Trend lines.** The trend lines and R^2 values in Figures 5 and 7a-7c are linear fits through the six medians.

## License

- Code (`*.m` files): GNU General Public License v3.0. See `CODE_LICENSE`.
- Data (all other files): CC0 1.0 Universal. See `DATA_LICENSE`.

## How to cite

Please cite the paper above.

## Funding

This work was supported by the NSF through EFRI grant 1935312.

## Contact

Questions about the data or code: open an issue on this repository.
