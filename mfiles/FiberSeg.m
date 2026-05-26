function Fibers = FiberSeg(im_in, DefaultOptions)
% FIBERSEG  Segment fibers in a preprocessed 2-D grayscale image and
%           estimate their widths using two independent methods.
%
%   Fibers = FIBERSEG(IM_IN, DefaultOptions) applies two complementary
%   width-estimation strategies to the input image IM_IN and returns a
%   struct that bundles the raw image, skeleton-based width measurements,
%   and granulometry-based mean width.
%
%   Method 1 – Skeleton-based object width (WidthByObjects)
%   --------------------------------------------------------
%   1. Background removal via morphological reconstruction with a disk
%      structuring element (radius 20 px).
%   2. Median filtering (6×6 kernel) to reduce noise.
%   3. Extended-maxima detection to locate fiber blobs.
%   4. Morphological opening and small-area removal to clean the mask.
%   5. Skeletonisation (``bwskel``) with a minimum branch length of 100 px.
%   6. Fiber reconstruction from the skeleton.
%   7. Width at each skeleton pixel computed as 2 × Euclidean distance
%      transform of the fiber mask, converted to nanometres using ResXY.
%
%   Method 2 – Granulometry-based mean width (WidthByGranulometry)
%   ---------------------------------------------------------------
%   A series of morphological openings with disk structuring elements of
%   increasing radius is applied to the binary mask. The normalised
%   integral of the remaining signal (structure function) is differentiated
%   with respect to probe diameter. The probe size at the minimum of the
%   derivative is taken as the mean fiber width.
%
%   Parameters
%   ----------
%   im_in : 2-D numeric array
%       Preprocessed grayscale image (output of PREPROCESSING). Pixel
%       intensities are assumed to represent fiber brightness against a
%       darker background.
%   DefaultOptions : struct
%       Options struct. Relevant fields:
%         * ResXY         – double, pixel size in nanometres per pixel
%                           (used for width conversion).
%         * MaximumRadius – double, upper bound (nm) for the granulometry
%                           probe-radius sweep.
%
%   Returns
%   -------
%   Fibers : struct with fields
%     image           – the preprocessed input image (reference copy).
%     WidthObject     – struct returned by WidthByObjects (see below).
%     WidthGranulometry – struct returned by WidthByGranulometry (see below).
%
%   WidthObject fields
%   ------------------
%     WidthMap  – (M×N) double, local diameter in nm at every pixel.
%     Mask      – (M×N) logical, fiber foreground mask.
%     Skeleton  – (M×N) logical, skeletonised fiber centrelines.
%     Width     – column vector of width values (nm) sampled on the skeleton.
%     stat      – struct: n, mean, std, min, max, median, iqr of Width.
%
%   WidthGranulometry fields
%   ------------------------
%     granulometry     – vector of normalised structure-function values.
%     diffgranulometry – first derivative of granulometry w.r.t. diameter.
%     width            – probe-diameter values (nm) corresponding to granulometry.
%     diffwidth        – probe-diameter values for the derivative.
%     meanWidth        – scalar (nm), estimated mean fiber diameter.
%
%   Example
%   -------
%   DefaultOptions = Initialization();
%   im_pre = preprocessing(imread('fiber.tif'), DefaultOptions);
%   Fibers = FiberSeg(im_pre, DefaultOptions);
%   fprintf('Mean width (skeleton): %.1f nm\n', Fibers.WidthObject.stat.mean);
%   fprintf('Mean width (granulometry): %.1f nm\n', Fibers.WidthGranulometry.meanWidth);
%
%   See Also
%   --------
%   preprocessing, FiberDisp, StatWrapperFunc, bwskel, bwdist, imopen
%
% -------------------------------------------------------------------------
%   Author:      Nicolas Liaudet
%   Affiliation: Bioimaging Core Facility – University of Geneva (UNIGE)
%   URL:         https://www.unige.ch/medecine/bioimaging/en/bioimaging-core-facility/
%   Version:     1.0  –  08-August-2024 (NL)
%
%   Documentation drafted with AI assistance from Claude (Anthropic)
%   and reviewed and edited by the author.
% -------------------------------------------------------------------------

Fibers.image            = im_in;
Fibers.WidthObject      = WidthByObjects(im_in, DefaultOptions);
Fibers.WidthGranulometry = WidthByGranulometry(im_in, DefaultOptions);

end


% =========================================================================
function WidthObject = WidthByObjects(im_in, DefaultOptions)
% WIDTHBYOBJECTS  Skeleton-based fiber-width measurement.
%
%   Internal helper called by FIBERSEG. Detects fiber objects in IM_IN,
%   extracts the skeleton, and computes local width at every skeleton pixel
%   from the Euclidean distance transform of the binary fiber mask.

se  = strel('disk', 20, 0);
im1 = imreconstruct(imerode(im_in, se), im_in);

im2 = medfilt2(im1, [6 6]);
bw  = imextendedmax(im2, 100);

bw1       = imopen(bw, strel('disk', 10));
bw1       = bwareaopen(bw1, 1000);
SK_Fiber  = bwskel(bw1, 'MinBranchLength', 100);
BW_Fiber  = imreconstruct(SK_Fiber, bw1);

Fiber_Width = bwdist(~BW_Fiber);
Fiber_Width = 2 * Fiber_Width * DefaultOptions.ResXY;

WidthObject.WidthMap  = Fiber_Width;
WidthObject.Mask      = BW_Fiber;
WidthObject.Skeleton  = SK_Fiber;
WidthObject.Width     = Fiber_Width(SK_Fiber);

WidthObject.stat.n      = numel(WidthObject.Width);
WidthObject.stat.mean   = mean(WidthObject.Width);
WidthObject.stat.std    = std(WidthObject.Width);
WidthObject.stat.min    = min(WidthObject.Width);
WidthObject.stat.max    = max(WidthObject.Width);
WidthObject.stat.median = median(WidthObject.Width);
WidthObject.stat.iqr    = iqr(WidthObject.Width);

end


% =========================================================================
function WidthGranulometry = WidthByGranulometry(im_in, DefaultOptions)
% WIDTHBYGRANULOMETRY  Granulometry-based mean fiber-width estimation.
%
%   Internal helper called by FIBERSEG. Sweeps disk structuring elements
%   of increasing radius over IM_IN, records the normalised signal
%   remaining after each opening (the granulometry curve), then locates
%   the steepest descent to estimate the dominant fiber diameter.

rDisk       = 1 : round(DefaultOptions.MaximumRadius / DefaultOptions.ResXY);
granulometry = zeros(length(rDisk), 1);

for idxD = 1:length(rDisk)
    imf              = imopen(im_in, strel('disk', rDisk(idxD), 0));
    granulometry(idxD) = sum(imf(:)) / sum(im_in(:));
end

Gwidth = 2 * rDisk * DefaultOptions.ResXY;

WidthGranulometry.granulometry     = granulometry;
WidthGranulometry.diffgranulometry = diff(granulometry) ./ diff(Gwidth)';
WidthGranulometry.width            = Gwidth;
WidthGranulometry.diffwidth        = Gwidth(1:end-1);

[~, idx]                  = min(WidthGranulometry.diffgranulometry);
WidthGranulometry.meanWidth = WidthGranulometry.diffwidth(idx);

end
