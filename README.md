# Mechanically tunable optical materials for use as elastomeric waveguide deformation sensors

Data and MATLAB code for the paper:

**J. Garrett Williamson, Caroline Schell, Tanner Tyndall, Scott A. Holmstrom, Peter LoPresti, Michael W. Keller, and Joshua A. Schultz.** "Mechanically Tunable Optical Materials for Use as Elastomeric Waveguide Deformation Sensors." *Advanced Engineering Materials*, 2026, e71301.

- DOI: [10.1002/adem.71301](https://doi.org/10.1002/adem.71301)
- Free full text: [Wiley Online Library](https://onlinelibrary.wiley.com/share/author/RNXHNSFGDABH3RIQJZGX?target=10.1002/adem.71301)

## Summary

Clear Flex 30 is a clear urethane rubber from Smooth-On, Inc., and So-Flex II is a plasticizer that makes it softer. We mixed them in six ratios, from 10:0 to 10:5 parts Clear Flex 30 Part B to So-Flex II, and measured how stiff, hard, and clear each mix is. That matters for soft robots because a waveguide sensor built into a soft finger or actuator has to bend with it. If the sensor is stiffer than the part around it, it resists the motion and changes what it's trying to measure. With this material, you can pick a mix that matches the stiffness you need and still get a clear waveguide, so light passes through with little loss. This repository has the raw tensile, hardness, absorbance, and refractive index data, the MATLAB code that makes the figures and statistics in the paper, and an app that predicts the properties of any mix between 10:0 and 10:5.

## Requirements

- MATLAB R2025a or later (tested in R2026a and R2026b)
- Curve Fitting Toolbox
- Statistics and Machine Learning Toolbox
- Signal Processing Toolbox
- Symbolic Math Toolbox
- shadedErrorBar, a community add-on from the MATLAB File Exchange (install it with the Add-On Explorer)

`Main.m` checks for all of these before it runs. The predictor itself uses the Curve Fitting and the Statistics and Machine Learning toolboxes. The code doesn't run in GNU Octave, which can't read the `arguments` blocks and has no `fitlme`, `table`, or `uifigure`.

## Quick start: predict a mix

The predictor is an app, `Code/MaterialPredictorApp.m`, that you open from `Main.m`.

1. Download or clone the repository and keep the folder structure.
2. Open `Code/Main.m` and click **Run**.
3. In the window that opens, select **Create Prediction Data** and **Launch Predictor UI**, and then click **Run Analysis**. You only need **Create Prediction Data** the first time. It fits the models and saves them in `Code/ProcessedData.mat`.
4. In the predictor, select a property, type a target value inside the tested range shown below the box, and click **Predict Material**.

You can enter one of four properties: the plasticizer ratio, the Shore OO hardness, the 100% modulus, or the refractive index at a wavelength you choose from 400 to 1100 nm. The app finds the mix ratio that gives that value. It then shows the ratio, hardness, and modulus as text, and plots the refractive index (a Cauchy fit) and the attenuation from 400 to 1100 nm.

### Example 1: from a target stiffness to a mix

Select **100% Modulus (MPa)**, enter `0.25`, and click **Predict Material**. The app shows:

```
Target Formulation: Clear Flex 30 Part B to So-Flex II Ratio of 10:2.74
Hardness: 66.4 Shore OO
100% Modulus: 0.250 MPa
```

### Example 2: from a mix to its properties

Select **Plasticizer Ratio (Parts So-Flex II)**, enter `2.5`, and click **Predict Material**. The app shows:

```
Target Formulation: Clear Flex 30 Part B to So-Flex II Ratio of 10:2.50
Hardness: 67.3 Shore OO
100% Modulus: 0.275 MPa
```

### Optical values from the plots

The optical predictions appear only as curves. These are the values on the plotted curves at the three wavelengths we measured:

| Wavelength | Refractive index, Example 1 | Refractive index, Example 2 | Attenuation (dB/mm), Example 1 | Attenuation (dB/mm), Example 2 |
|---|---|---|---|---|
| 403.2 nm | 1.4988 | 1.4983 | 0.416 | 0.414 |
| 632.8 nm | 1.4799 | 1.4795 | 0.0094 | 0.0088 |
| 972.3 nm | 1.4723 | 1.4720 | 0.0116 | 0.0113 |

The attenuation at 403.2 nm is above the top of the app's plot, which shows 0 to 0.1 dB/mm. The optical values assume the same cure time as our samples, about 48 days, and they change as the material ages.

We checked these outputs in MATLAB R2026b by running the code in this repository as committed. Your last digit may differ slightly in other releases.

## Reproducing the paper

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

## Repository contents

| Folder | Contents |
|---|---|
| `Code` | MATLAB scripts. `Main.m` runs the analysis, `BuildPredictorModels.m` fits the predictor models, and `MaterialPredictorApp.m` is the predictor. |
| `Code/Figures` | Empty until you run the code. Figures are saved here. |
| `Code/Stats_Output` | Empty until you run the code. Statistics tables are saved here. |
| `Data/Absorbance` | Spectrophotometer scans from 400 to 1100 nm for six batches and for one batch retested about a year later, plus scans of empty cuvettes and of So-Flex II alone |
| `Data/Hardness` | `Durometer.csv`, with 150 Shore OO readings from five batches |
| `Data/Refractive_Index` | Prism coupler readings at 403.2, 632.8 and 972.3 nm for six batches and for one batch retested about a year later |
| `Data/Tensile` | 32 tensile test workbooks (DIC strain and load) and the Table S1 parameters |

`Data/Pouring Procedure.docx` describes how the samples were mixed and poured. Most data files are named `YYYY-MM-DD_mm-dd_10-R`: the test date, the pour date (all batches were poured in 2025) and the ratio of Clear Flex 30 Part B to So-Flex II. Each data folder has a README with details. Files the code makes (`ProcessedData.mat`, figures, statistics tables, and the outlier and median curve CSVs) are ignored by git.

## Analysis notes

- **Strain.** The tensile strain is the full-field Lagrange strain, E_yy, exported from Vic-3D. "100% strain" means E_yy = 1, which is about 73% engineering strain. The engineering strain is `sqrt(1 + 2*E_yy) - 1`.
- **Stress.** The tensile stresses reported in the paper are `s_yy*(1 + E_yy)`, where s_yy is the engineering stress (load over the initial cross-sectional area).
- **Constitutive models (Table S1).** The parameters were fit in Mathematica to the median true stress, `lambda*s_yy`, against the stretch ratio, `lambda = sqrt(1 + 2*E_yy)`, up to E_yy = 1. The Mathematica notebook isn't included in this repository, but the parameters are in `Data/Tensile/TableS1_HyperelasticParameters.csv`.
- **Cyclic load correction.** The pull and the cycles were recorded by separate LabVIEW programs, so each tensile workbook offsets the cyclic loads to start at about the pull's peak load. See [Data/Tensile/Tensile_README.md](Data/Tensile/Tensile_README.md).
- **Outliers.** Hardness, absorbance, and refractive index data are screened for outliers with the 1.5 x IQR rule (OutlierIdentification.m; see Section 4.1 of the paper). Tensile tests aren't screened, and the four tensile tests excluded before analysis because of DIC correlation failures aren't included. The 1-year aging data aren't screened.
- **Box plots.** Each box spans the 25th to 75th percentiles with a line at the median, and the whiskers extend to the minimum and maximum of the data shown, after any outlier removal (DrawBoxes.m).
- **Trend lines.** The trend lines and R^2 values in Figures 5 and 7a-7c are linear fits through the six medians.

## How to cite

If you use these data, the code, or the predictor, please cite the paper:

```bibtex
@article{Williamson_2026,
  title     = {Mechanically Tunable Optical Materials for Use as Elastomeric Waveguide Deformation Sensors},
  author    = {Williamson, J. Garrett and Schell, Caroline and Tyndall, Tanner and Holmstrom, Scott A. and LoPresti, Peter and Keller, Michael W. and Schultz, Joshua A.},
  journal   = {Advanced Engineering Materials},
  year      = {2026},
  month     = nov,
  pages     = {e71301},
  publisher = {Wiley},
  issn      = {1527-2648},
  doi       = {10.1002/adem.71301},
  url       = {https://doi.org/10.1002/adem.71301}
}
```

GitHub also reads `CITATION.cff` and shows a **Cite this repository** button with the same reference.

## License

- Code (`*.m` files): GNU General Public License v3.0 (GPL-3.0). See `CODE_LICENSE`.
- Data (all other files): CC0 1.0 Universal (CC0-1.0). See `DATA_LICENSE`.

## Funding

This work was supported by the NSF through EFRI grant 1935312.

## Using this material or tool?

We'd like to hear what you're building. Start a [GitHub Discussion](https://github.com/JGarrett7/Clear-Flex_So-Flex_Data/discussions) or email J. Garrett Williamson at garrettwilliamson@letu.edu. To report a bug in the code, open an issue.
