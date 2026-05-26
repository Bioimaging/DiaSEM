function FiberDisp(data, DefaultOptions)
% FIBERDISP  Render and save a diagnostic figure for a single segmented image.
%
%   FIBERDISP(DATA, DefaultOptions) generates a three-panel figure summarising
%   the fiber segmentation result for one image:
%
%     Panel 1 (left, spanning 2 columns): segmentation overlay.
%       The raw image is shown with the fiber mask overlaid in red (80 %
%       transparency). The local fiber width is colour-mapped along the
%       skeleton using the Parula colormap and displayed as an overlay.
%       A colour bar labelled in nanometres is added below the image.
%
%     Panel 2 (centre): fiber-width distribution.
%       A violin plot combined with a Tukey box plot showing the width
%       measured at every skeleton pixel (in nanometres).
%
%     Panel 3 (right): width-by-granulometry curve.
%       The normalised structure loss plotted against probe diameter, with
%       a marker and dashed crosshairs indicating the mean fiber width
%       estimated by granulometry.
%
%   The figure is saved as a PNG file named ``<basename>_fiber.png`` in
%   ``DefaultOptions.OutputDir``.
%
%   Parameters
%   ----------
%   data : table (1 row)
%       A single-row slice of the DATA table returned by BATCH_PROCESS.
%       Must contain:
%         * ``FileName``  – cell string, name of the original image file.
%         * ``Fibers``    – cell containing the struct returned by FIBERSEG.
%   DefaultOptions : struct
%       Options struct. Only ``OutputDir`` (char, output directory path)
%       is accessed by this function.
%
%   Notes
%   -----
%   * All open figures are closed at the start of the function (``close all``).
%   * The ``stats:boxplot:BadObjectType`` warning is suppressed during
%     rendering and restored afterwards.
%   * The function calls VIOLINPLOT for the kernel-density envelope.
%
%   Example
%   -------
%   % Called internally by BATCH_PROCESS after each image is processed.
%   FiberDisp(DATA(3,:), DefaultOptions);
%
%   See Also
%   --------
%   FiberSeg, violinplot, labeloverlay, exportgraphics
%
% -------------------------------------------------------------------------
%   Author:      Nicolas Liaudet
%   Affiliation: Bioimaging Core Facility – University of Geneva (UNIGE)
%   URL:         https://www.unige.ch/medecine/bioimaging/en/bioimaging-core-facility/
%   Version:     1.0  –  12-August-2024 (NL)
%
%   Documentation drafted with AI assistance from Claude (Anthropic)
%   and reviewed and edited by the author.
% -------------------------------------------------------------------------

warning('off', 'stats:boxplot:BadObjectType')

fibers       = data.Fibers{:}.WidthObject;
fiber_wth_im = fibers.WidthMap;
SK_im        = imdilate(fibers.Skeleton, strel('disk', 3, 0));
fiber_wth_im(~SK_im) = nan;

rbg = labeloverlay(data.Fibers{:}.image, fibers.Mask, ...
    "Transparency", 0.8, "Colormap", [1 0 0]);

close all

hfig1 = figure('Position', [1170 362 2011 752]);
htl   = tiledlayout(1, 4, 'Parent', hfig1, 'Padding', 'tight');
ax(1) = nexttile(htl, 1, [1 2]);
ax(2) = nexttile(htl, 3, [1 1]);
ax(3) = nexttile(htl, 4, [1 1]);

% --- Panel 1: segmentation overlay ---
imshow(rbg, 'Parent', ax(1))
hold(ax(1), 'on')
him = imshow(fiber_wth_im, [], 'Parent', ax(1));
hold(ax(1), 'off')
him.AlphaData     = single(SK_im);
ax(1).Colormap    = [0 0 0; parula(512)];
hcb               = colorbar(ax(1), "southoutside");
hcb.Label.String  = 'Fiber width (nm)';
ax(1).Title.String = 'Fiber segmentation';
htl.Title.String   = data.FileName{:};
htl.Title.Interpreter = 'none';

% --- Panel 2: width distribution ---
violinplot(ones(size(fibers.Width)), fibers.Width, 'Parent', ax(2))
hold(ax(2), 'on')
boxplot(ax(2), fibers.Width, 'whisker', inf);
hold(ax(2), 'off')
ax(2).YLabel.String  = 'Fiber width (nm)';
ax(2).XLabel.String  = '';
ax(2).XTick          = '';
ax(2).Title.String   = 'Width along the skeletons';

% --- Panel 3: granulometry curve ---
line(data.Fibers{:}.WidthGranulometry.width, ...
     data.Fibers{:}.WidthGranulometry.granulometry, ...
     'Parent', ax(3))
mW  = data.Fibers{:}.WidthGranulometry.meanWidth;
idx = find(data.Fibers{:}.WidthGranulometry.width == mW);
htmp = line(mW, data.Fibers{:}.WidthGranulometry.granulometry(idx), ...
    'LineStyle', 'none', ...
    'Marker',    'o', ...
    'DisplayName', 'Average fiber width', ...
    'Parent', ax(3));
line([0 mW], ones(1, 2) * data.Fibers{:}.WidthGranulometry.granulometry(idx), ...
    'LineStyle', ':', 'Color', [0.8500 0.3250 0.0980], 'Parent', ax(3))
line([mW mW], [ax(3).YLim(1) data.Fibers{:}.WidthGranulometry.granulometry(idx)], ...
    'LineStyle', ':', 'Color', [0.8500 0.3250 0.0980], 'Parent', ax(3))
legend(htmp, 'Location', 'northeast')

ax(3).YLabel.String = 'Normalized structure loss';
ax(3).XLabel.String = 'Fiber width (nm)';
ax(3).Title.String  = 'Granulometry';
ax(3).Box           = 'on';

fn = data.FileName{:};
[~, fn] = fileparts(fn);
exportgraphics(hfig1, fullfile(DefaultOptions.OutputDir, [fn '_fiber.png']))

warning('on', 'stats:boxplot:BadObjectType')

end
