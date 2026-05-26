function DATA = batch_process(DATA, DefaultOptions)
% BATCH_PROCESS  Run the full DiaSEM pipeline on every image in the dataset.
%
%   DATA = BATCH_PROCESS(DATA, DefaultOptions) iterates over every row in
%   the input data table, applies preprocessing and fiber segmentation to
%   the corresponding image, stores the resulting fibers struct in DATA,
%   and exports a summary spreadsheet and a MAT archive to a
%   user-selected output folder.
%
%   The pipeline executed for each image is:
%     1. Read the raw TIF image from disk.
%     2. Crop and denoise the image (see PREPROCESSING).
%     3. Segment fibers and measure widths (see FIBERSEG).
%     4. Render and save a diagnostic figure (see FIBERDISP).
%
%   After processing all images, results are aggregated across all fibers,
%   descriptive statistics are collected, and two output files are written:
%     * ``Results.xlsx`` – per-image summary table (Excel format).
%     * ``Results.mat``  – full DATA struct and DefaultOptions (MAT v7.3).
%
%   Parameters
%   ----------
%   DATA : table
%       Input data table created by SELECTDATA. Must contain at least the
%       columns ``Condition`` (categorical), ``FileName`` (cell of strings),
%       and ``FilePath`` (cell of strings). A column ``Fibers`` is added
%       in-place to store the per-image segmentation output.
%   DefaultOptions : struct
%       Options struct loaded by INITIALIZATION. Must contain at minimum:
%         * LastFolder   – char, seed path for the folder picker dialog.
%         * ResXY        – double, pixel size in nanometres per pixel.
%         * WorkingArea  – 2×2 double, [row_start row_end; col_start col_end]
%                          crop coordinates.
%         * MaximumRadius – double, upper bound (nm) for granulometry sweep.
%       On return the struct is augmented with ``OutputDir``.
%
%   Returns
%   -------
%   DATA : table
%       The input table with an additional ``Fibers`` column containing one
%       struct per row (see FIBERSEG for the struct layout).
%
%   Side Effects
%   ------------
%   * Opens a GUI folder-picker dialog for the user to choose OutputDir.
%   * Updates the MATLAB Desktop status bar via STATUSBAR.
%   * Creates ``Results.xlsx`` and ``Results.mat`` in OutputDir.
%   * Calls FIBERDISP which saves a ``<name>_fiber.png`` diagnostic image
%     per processed file.
%
%   Notes
%   -----
%   Processing progress is displayed in the MATLAB Desktop status bar.
%   If the user cancels the output-folder dialog, the function returns
%   early without modifying DATA.
%
%   Example
%   -------
%   DefaultOptions = Initialization();
%   DATA           = SelectData(DefaultOptions);
%   DATA           = batch_process(DATA, DefaultOptions);
%
%   See Also
%   --------
%   SelectData, Initialization, preprocessing, FiberSeg, FiberDisp,
%   statusbar
%
% -------------------------------------------------------------------------
%   Author:      Nicolas Liaudet
%   Affiliation: Bioimaging Core Facility – University of Geneva (UNIGE)
%   URL:         https://www.unige.ch/medecine/bioimaging/en/bioimaging-core-facility/
%   Version:     1.0  –  04-July-2024 (NL)
%
%   Documentation drafted with AI assistance from Claude (Anthropic)
%   and reviewed and edited by the author.
% -------------------------------------------------------------------------

OutDir = uigetdir(DefaultOptions.LastFolder, 'Where do you want to save your data?');
if isnumeric(OutDir)
    return
end
DefaultOptions.OutputDir = OutDir;


for idxF = 1:height(DATA)
    statusbar(0, 'Processing %d of %d (%.1f%%)...', idxF, height(DATA), 100*idxF/height(DATA));
    im_o   = imread(fullfile(DATA.FilePath{idxF}, DATA.FileName{idxF}));
    im_out = preprocessing(im_o, DefaultOptions);

    fibers           = FiberSeg(im_out, DefaultOptions);
    DATA.Fibers{idxF} = fibers;
    FiberDisp(DATA(idxF, :), DefaultOptions)
end

Fibers        = cat(1, DATA.Fibers{:});
FibObj        = cat(1, Fibers.WidthObject);
FibObjStat    = cat(1, FibObj.stat);
FibObjStat    = struct2table(FibObjStat);
FibGranuloStat = cat(1, Fibers.WidthGranulometry);
FibGranuloStat = cat(1, FibGranuloStat.meanWidth);

DATA_Out = DATA(:, {'Condition', 'FileName'});
DATA_Out.('Mean width granulometry (nm)') = FibGranuloStat;
DATA_Out = [DATA_Out FibObjStat];

writetable(DATA_Out, fullfile(DefaultOptions.OutputDir, 'Results.xlsx'), 'Sheet', 'Summary')
save(fullfile(DefaultOptions.OutputDir, 'Results.mat'), 'DATA', 'DefaultOptions', '-v7.3')

end
