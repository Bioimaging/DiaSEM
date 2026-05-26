# DiaSEM

**Automated fiber diameter measurement in microscopy images — skeleton-based width mapping and granulometry for MATLAB.**

[![MATLAB](https://img.shields.io/badge/MATLAB-R2021b%2B-blue)](https://www.mathworks.com/products/matlab.html)
[![License](https://img.shields.io/badge/License-BSD%202--Clause-orange)](LICENSE)
[![Institution](https://img.shields.io/badge/UNIGE-Bioimaging%20Core%20Facility-red)](https://www.unige.ch/medecine/bioimaging/en/bioimaging-core-facility/)

---

`DiaSEM` is a MATLAB toolbox for the automated measurement of fiber diameters in 2-D grayscale microscopy images (e.g. scanning electron microscopy, super-resolution fluorescence). It implements two independent width-estimation strategies — skeleton-based local width mapping and morphological granulometry — providing cross-validated diameter estimates at both the per-skeleton-pixel and per-image levels.

The toolbox is designed for researchers who need to compare fiber diameters across experimental conditions (genotype, treatment, time-point, etc.) on large image datasets without manual measurement.

---

## Features

- **Automated batch processing** — point to a folder tree of `.tif` images; condition labels are inferred from sub-folder names
- **Two complementary width measurements**:
  - *Skeleton-based* — local diameter at every skeleton pixel via the Euclidean distance transform (nanometre precision)
  - *Granulometry* — mean fiber diameter from the steepest descent of the morphological structure function
- **Non-local means denoising** — edge-preserving preprocessing that improves skeletonisation reliability
- **Diagnostic figures** — per-image three-panel figure (segmentation overlay / width distribution violin+box / granulometry curve), auto-saved as PNG
- **Structured export** — per-image summary statistics written to `Results.xlsx` and a full `Results.mat` archive
- **Live Script interface** — `DiaSEM.mlx` provides a guided, interactive entry point

---

## Requirements

- MATLAB R2021b or later
- Image Processing Toolbox (`imnlmfilt`, `bwskel`, `bwdist`, `imopen`, `labeloverlay`, `exportgraphics`)
- Statistics and Machine Learning Toolbox (`ksdensity`, `iqr`, `boxplot`)

---

## Repository Structure

```
DiaSEM/
├── DiaSEM.mlx               # Main Live Script (interactive entry point)
├── mfiles/
│   ├── batch_process.m      # Top-level batch pipeline driver
│   ├── DefaultOptions.mat   # Default parameter values (binary)
│   ├── FiberDisp.m          # Diagnostic figure generation
│   ├── FiberSeg.m           # Fiber segmentation (two methods)
│   ├── Initialization.m     # Load DefaultOptions from disk
│   ├── preprocessing.m      # Crop + non-local means denoising
│   ├── SelectData.m         # Interactive image folder selector
│   ├── statusbar.m          # MATLAB Desktop status-bar utility (third-party)
│   └── violinplot.m         # Kernel-density violin plot renderer
├── LICENSE
└── README.md
```

---

## Installation

1. Clone or download this repository.
2. Add the repository root **and** the `mfiles` subfolder to your MATLAB path:

```matlab
addpath(genpath('/path/to/DiaSEM'));
```

Or use **Home → Set Path → Add with Subfolders** in the MATLAB Desktop.

3. Open `DiaSEM.mlx` to launch the guided interface.

---

## Quick Start

### Interactive (recommended)

Open and run `DiaSEM.mlx`. The Live Script guides you through:

1. Setting acquisition parameters (pixel size, working area, maximum fiber radius).
2. Selecting an image folder.
3. Running the full batch pipeline.
4. Choosing an output directory for results.

### Programmatic

```matlab
% 1. Load default options
DefaultOptions = Initialization();

% 2. Optionally override parameters
DefaultOptions.ResXY         = 3.45;   % pixel size in nm/px
DefaultOptions.MaximumRadius = 500;    % upper granulometry bound (nm)

% 3. Select images (GUI folder picker)
DATA = SelectData(DefaultOptions);

% 4. Run batch pipeline (GUI output-folder picker)
DATA = batch_process(DATA, DefaultOptions);
```

Results are written to the chosen output folder as `Results.xlsx` and `Results.mat`, and one diagnostic PNG per image.

---

## Output Description

### `Results.xlsx` (sheet: Summary)

| Column | Description |
|---|---|
| `Condition` | Experimental condition (sub-folder name) |
| `FileName` | Image file name |
| `Mean width granulometry (nm)` | Mean fiber diameter from granulometry |
| `n` | Number of skeleton pixels measured |
| `mean` | Mean skeleton width (nm) |
| `std` | Standard deviation of skeleton widths (nm) |
| `min` / `max` | Minimum and maximum skeleton width (nm) |
| `median` | Median skeleton width (nm) |
| `iqr` | Inter-quartile range of skeleton widths (nm) |

### `Results.mat`

Contains the full `DATA` table (including raw fiber structs with width maps, masks, and skeletons) and `DefaultOptions`, compatible with MATLAB v7.3 (HDF5).

### Per-image diagnostic figure (`<name>_fiber.png`)

Three-panel figure showing: fiber segmentation overlay with width colour map (panel 1), width distribution as violin + box plot (panel 2), and granulometry curve with estimated mean diameter (panel 3).

---

## Function Reference

### `Initialization`
Loads `DefaultOptions.mat` and returns the options struct. Call once at the start of a session.

### `SelectData(DefaultOptions)`
Opens a folder-browser dialog; recursively lists `.tif` files; assigns condition labels from parent folder names; returns a `table`.

### `preprocessing(im_in, DefaultOptions)`
Crops to `WorkingArea` and applies non-local means denoising (`SearchWindowSize` 21, `ComparisonWindowSize` 5, `DegreeOfSmoothing` 10).

### `FiberSeg(im_in, DefaultOptions)`
Runs both width-estimation methods and returns a `Fibers` struct with fields `image`, `WidthObject`, and `WidthGranulometry`.

### `FiberDisp(data, DefaultOptions)`
Renders the three-panel diagnostic figure and saves it as PNG.

### `batch_process(DATA, DefaultOptions)`
Top-level driver: iterates over all rows of `DATA`, calls `preprocessing` → `FiberSeg` → `FiberDisp`, aggregates results, and exports `Results.xlsx` / `Results.mat`.

### `jsonread(data)`
Parses a QuPath GeoJSON export into a `uint16` label image. Supports simple and compound (holed) polygons.

### `StatWrapperFunc(x)`
Returns a struct `{n, mean, std, min, max, median, iqr}` for a numeric vector `x`.

### `violinplot(x, y, Name, Value, ...)`
Draws grouped kernel-density violin patches. Fully customisable via name-value pairs.

---

## DefaultOptions Fields

| Field | Type | Description |
|---|---|---|
| `LastFolder` | char | Seed path for GUI dialogs |
| `ResXY` | double | Pixel size (nm px⁻¹) |
| `WorkingArea` | 2×2 double | `[row_start row_end; col_start col_end]` crop |
| `MaximumRadius` | double | Upper granulometry probe bound (nm) |
| `OutputDir` | char | Set at runtime by `batch_process` |

To update defaults persistently:

```matlab
DefaultOptions = Initialization();
DefaultOptions.ResXY = 5.0;
save('mfiles/DefaultOptions.mat', 'DefaultOptions');
```

---

## Third-Party Components

| File | Author | License | Source |
|---|---|---|---|
| `statusbar.m` | Yair M. Altman | Free to use with attribution | [MATLAB File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/14773) |

---


## Acknowledgments

- `statusbar.m` — Yair M. Altman, [Undocumented MATLAB](http://undocumentedmatlab.com)
- Documentation drafted with AI assistance from Claude (Anthropic) and reviewed and edited by the author.

---

## License

BSD 2-Clause. See [LICENSE](LICENSE).

---

## Contact

**Nicolas Liaudet** — Bioimaging Core Facility, University of Geneva (UNIGE)
🌐 [https://www.unige.ch/medecine/bioimaging](https://www.unige.ch/medecine/bioimaging/en/bioimaging-core-facility/)
