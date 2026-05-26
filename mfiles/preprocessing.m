function im_out = preprocessing(im_in, DefaultOptions)
% PREPROCESSING  Crop and denoise a raw microscopy image.
%
%   IM_OUT = PREPROCESSING(IM_IN, DefaultOptions) applies two sequential
%   operations to prepare a raw image for fiber segmentation:
%
%     1. Spatial cropping – the image is trimmed to the rectangular region
%        defined by ``DefaultOptions.WorkingArea``, discarding border
%        regions that may contain scale bars, artefacts, or detector edges.
%
%     2. Non-local means denoising – the cropped image is filtered with
%        ``imnlmfilt`` using a 21×21 search window, a 5×5 comparison
%        window, and a smoothing degree of 10.  This filter preserves
%        structural edges while reducing high-frequency noise, which is
%        critical for reliable skeletonisation in FIBERSEG.
%
%   Parameters
%   ----------
%   im_in : 2-D numeric array
%       Raw grayscale image read from disk (e.g. via ``imread``).
%       Any numeric class supported by ``imnlmfilt`` is accepted.
%   DefaultOptions : struct
%       Options struct loaded by INITIALIZATION. The following field is
%       used:
%         * WorkingArea – 2×2 double, [row_start row_end;
%                                      col_start col_end].
%                         Row indices select the vertical crop range;
%                         column indices select the horizontal crop range.
%
%   Returns
%   -------
%   im_out : 2-D numeric array (same class as IM_IN)
%       Cropped and denoised image ready for segmentation.
%
%   Notes
%   -----
%   The non-local means filter parameters (search window 21, comparison
%   window 5, smoothing 10) were tuned empirically for SEM images of
%   biological fibers at moderate magnification.  Adjust
%   ``DegreeOfSmoothing`` for images with markedly different noise levels.
%
%   Example
%   -------
%   DefaultOptions = Initialization();
%   im_raw = imread('sample_fiber.tif');
%   im_pre = preprocessing(im_raw, DefaultOptions);
%   imshowpair(im_raw, im_pre, 'montage');
%
%   See Also
%   --------
%   Initialization, FiberSeg, imnlmfilt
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

im_1 = im_in(DefaultOptions.WorkingArea(1,1) : DefaultOptions.WorkingArea(1,2), ...
             DefaultOptions.WorkingArea(2,1) : DefaultOptions.WorkingArea(2,2));

im_out = imnlmfilt(im_1, ...
    'SearchWindowSize',    21, ...
    'ComparisonWindowSize', 5, ...
    'DegreeOfSmoothing',   10);

end
