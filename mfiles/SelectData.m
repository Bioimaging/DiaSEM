function DATA = SelectData(DefaultOptions)
% SELECTDATA  Interactively select a folder of TIF images and build the data table.
%
%   DATA = SELECTDATA(DefaultOptions) opens a folder-browser dialog
%   seeded at ``DefaultOptions.LastFolder``.  The function recursively
%   lists all ``.tif`` files found in the selected directory tree,
%   extracts the immediate parent folder name as the experimental
%   condition label for each file, and returns a MATLAB table with one
%   row per image.
%
%   The selected path is saved back to ``DefaultOptions.LastFolder`` in
%   ``mfiles/DefaultOptions.mat`` so that subsequent sessions open at the
%   same location.
%
%   Parameters
%   ----------
%   DefaultOptions : struct
%       Options struct loaded by INITIALIZATION. The following field is
%       used (and updated):
%         * LastFolder – char, path used to seed the folder picker dialog.
%                        Updated on return to the user-selected path.
%
%   Returns
%   -------
%   DATA : table  –  with columns:
%     Condition : categorical
%         Experimental condition label derived from the immediate parent
%         folder name of each TIF file.
%     FileName  : cell of char
%         File name (with extension) of each TIF image.
%     FilePath  : cell of char
%         Absolute path to the folder containing each TIF image.
%
%   Returns [] if the user cancels the folder dialog.
%
%   Notes
%   -----
%   * Only ``.tif`` files are collected; other image formats are ignored.
%   * The search is recursive (``**`` glob), so nested sub-folders are
%     included and their parent folder names are used as condition labels.
%   * ``DefaultOptions.LastFolder`` is updated on disk even when the
%     returned DATA table would be empty (no TIF files found).
%
%   Example
%   -------
%   DefaultOptions = Initialization();
%   DATA = SelectData(DefaultOptions);
%   disp(DATA)
%
%   % Expected output (example):
%   %     Condition    FileName              FilePath
%   %     _________    __________________    __________________________
%   %     WT           img_001.tif           /data/WT
%   %     WT           img_002.tif           /data/WT
%   %     KO           img_001.tif           /data/KO
%
%   See Also
%   --------
%   Initialization, batch_process, dir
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

SelectedPath = uigetdir(DefaultOptions.LastFolder, 'Select a folder containing images');
if isnumeric(SelectedPath)
    DATA = [];
    return
end

fname     = dir(fullfile(SelectedPath, '**', '*.tif'));
FilePath  = {fname.folder}';
FileName  = {fname.name}';

[~, Condition] = fileparts(FilePath);
Condition      = categorical(Condition);
DATA           = table(Condition, FileName, FilePath);

DefaultOptions.LastFolder = SelectedPath;
save(['mfiles' filesep 'DefaultOptions.mat'], 'DefaultOptions')

end
