function DefaultOptions = Initialization
% INITIALIZATION  Load the default analysis options from disk.
%
%   DefaultOptions = INITIALIZATION() reads the file ``DefaultOptions.mat``
%   located in the ``mfiles`` subdirectory and returns its contents as a
%   struct.  This struct is passed to all major pipeline functions
%   (SELECTDATA, PREPROCESSING, FIBERSEG, FIBERDISP, BATCH_PROCESS) to
%   centralise parameter management.
%
%   Expected fields of DefaultOptions
%   -----------------------------------
%   LastFolder    : char
%       Path used to seed the file/folder picker dialogs so they open in
%       the most recently visited directory.
%   ResXY         : double
%       Lateral pixel size in nanometres per pixel. Used to convert
%       distance-transform values to physical units.
%   WorkingArea   : 2×2 double
%       Crop coordinates [row_start row_end; col_start col_end] applied by
%       PREPROCESSING before denoising.
%   MaximumRadius : double
%       Upper bound (nm) for the granulometry probe sweep in FIBERSEG.
%       Probes with radius > MaximumRadius / ResXY pixels are not tested.
%   OutputDir     : char  (added at runtime by BATCH_PROCESS)
%       Destination folder for result files; not present in the on-disk
%       MAT file and populated by BATCH_PROCESS after a folder-picker
%       dialog.
%
%   Returns
%   -------
%   DefaultOptions : struct
%       Options struct with the fields listed above.
%
%   Notes
%   -----
%   The MAT file path is hard-coded as ``'mfiles/DefaultOptions.mat'``.
%   The working directory must therefore be the repository root when this
%   function is called.  The DiaSEM Live Script (``DiaSEM.mlx``) sets the
%   current folder accordingly.
%
%   To modify the default options persistently, edit the fields of the
%   returned struct and save it back with:
%       save('mfiles/DefaultOptions.mat', 'DefaultOptions');
%
%   Example
%   -------
%   DefaultOptions = Initialization();
%   DefaultOptions.ResXY = 3.45;   % update pixel size
%   DATA = SelectData(DefaultOptions);
%
%   See Also
%   --------
%   SelectData, preprocessing, FiberSeg, batch_process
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

load('DefaultOptions.mat')

end
