function violinplot(x, y, varargin)
% VIOLINPLOT  Draw grouped kernel-density violin plots.
%
%   VIOLINPLOT(X, Y) plots a kernel-density violin for each unique group
%   defined by the grouping vector X.  The response values are given by Y.
%   Groups are arranged along the X-axis at integer positions 1, 2, …, K,
%   where K is the number of unique levels in X.
%
%   VIOLINPLOT(X, Y, Name, Value, ...) accepts optional name-value pairs
%   to control the appearance of each violin.  See the Parameters section
%   for supported options.
%
%   The violin shape is constructed from a kernel density estimate (KDE)
%   computed by the internal DENSITY helper (which uses ``ksdensity`` with
%   reflection boundary correction).  Each violin is normalised so that
%   its widest point fills the slot defined by ``JitterWidth``, making
%   within-group relative shapes easy to compare visually.
%
%   Parameters (positional)
%   -----------------------
%   x : vector (categorical, numeric, or string)
%       Grouping vector of the same length as Y.
%   y : numeric vector
%       Response data values.
%
%   Optional Name-Value Parameters
%   ------------------------------
%   Parent           : axes handle  (default: gca)
%       Target axes for rendering.
%   Marker           : char         (default: 'o')
%       Marker symbol (reserved for future scatter overlay).
%   SizeData         : double       (default: 5)
%       Marker size in points² (reserved for future scatter overlay).
%   MarkerFaceColor  : (K×3) double (default: turbo(K))
%       RGB colours for scatter markers, one row per group.
%   MarkerEdgeColor  : (K×3) double (default: turbo(K))
%       RGB colours for scatter marker edges, one row per group.
%   MarkerFaceAlpha  : double       (default: 1)
%       Marker fill opacity.
%   MarkerEdgeAlpha  : double       (default: 1)
%       Marker edge opacity.
%   FaceColor        : (K×3) double (default: turbo(K))
%       RGB fill colours for the violin patches, one row per group.
%   EdgeColor        : (K×3) double (default: turbo(K))
%       RGB edge colours for the violin patches, one row per group.
%   FaceAlpha        : double       (default: 0.2)
%       Violin fill opacity.
%   EdgeAlpha        : double       (default: 1)
%       Violin edge opacity.
%   JitterWidth      : double       (default: 0.9)
%       Maximum half-width of the violin, in data-axis units.
%   XTick            : double vector (default: 1:K)
%       X-axis tick positions for each group.
%   XLabelString     : char         (default: 'x')
%       X-axis label.
%   YLabelString     : char         (default: 'y')
%       Y-axis label.
%
%   Notes
%   -----
%   * Each violin is normalised individually to its own peak density, so
%     the violin widths reflect shape only, not relative group sizes.
%   * The KDE uses reflection boundary correction (``ksdensity`` option
%     ``'BoundaryCorrection', 'reflection'``) and is evaluated on a
%     1000-point grid spanning [min(y_group), max(y_group)].
%
%   Example
%   -------
%   % Compare two groups
%   x = [ones(50,1); 2*ones(50,1)];
%   y = [randn(50,1); randn(50,1) + 1.5];
%   figure
%   violinplot(x, y, 'FaceAlpha', 0.4, 'YLabelString', 'Measurement (nm)')
%
%   See Also
%   --------
%   ksdensity, patch, FiberDisp, findgroups, splitapply
%
% -------------------------------------------------------------------------
%   Author:      Nicolas Liaudet
%   Affiliation: Bioimaging Core Facility – University of Geneva (UNIGE)
%   URL:         https://www.unige.ch/medecine/bioimaging/en/bioimaging-core-facility/
%   Version:     1.0
%
%   Documentation drafted with AI assistance from Claude (Anthropic)
%   and reviewed and edited by the author.
% -------------------------------------------------------------------------

[Gidx, GName] = findgroups(x);

% --- Default parameter values -------------------------------------------
default.Parent           = [];
default.Marker           = 'o';
default.SizeData         = 5;
default.MarkerFaceColor  = turbo(length(GName));
default.MarkerEdgeColor  = turbo(length(GName));
default.MarkerFaceAlpha  = 1;
default.MarkerEdgeAlpha  = 1;
default.FaceColor        = turbo(length(GName));
default.EdgeColor        = turbo(length(GName));
default.FaceAlpha        = 0.2;
default.EdgeAlpha        = 1;
default.JitterWidth      = 0.9;
default.XTick            = 1:length(GName);
default.XLabelString     = 'x';
default.YLabelString     = 'y';

% --- Parse inputs --------------------------------------------------------
p = inputParser;
addParameter(p, 'Parent',          default.Parent);
addParameter(p, 'Marker',          default.Marker);
addParameter(p, 'SizeData',        default.SizeData);
addParameter(p, 'MarkerFaceColor', default.MarkerFaceColor);
addParameter(p, 'MarkerEdgeColor', default.MarkerEdgeColor);
addParameter(p, 'MarkerFaceAlpha', default.MarkerFaceAlpha);
addParameter(p, 'MarkerEdgeAlpha', default.MarkerEdgeAlpha);
addParameter(p, 'FaceColor',       default.FaceColor);
addParameter(p, 'EdgeColor',       default.EdgeColor);
addParameter(p, 'FaceAlpha',       default.FaceAlpha);
addParameter(p, 'EdgeAlpha',       default.EdgeAlpha);
addParameter(p, 'JitterWidth',     default.JitterWidth);
addParameter(p, 'XTick',          default.XTick);
addParameter(p, 'XLabelString',    default.XLabelString);
addParameter(p, 'YLabelString',    default.YLabelString);
parse(p, varargin{:});

if isempty(p.Results.Parent)
    p.Results.Parent = gca;
end

% --- Compute KDE for each group -----------------------------------------
[f, yi] = splitapply(@density, y, Gidx);

% --- Draw violin patches -------------------------------------------------
hold(p.Results.Parent, 'on')
for idx = 1:length(GName)
    % Normalise each violin to its own peak (shape comparison).
    xdata  = p.Results.JitterWidth * 0.5 * f{idx} / max(f{idx});

    pxdata = [xdata + p.Results.XTick(idx); flipud(p.Results.XTick(idx) - xdata)];
    pydata = [yi{idx};                       flipud(yi{idx})];

    patch('XData',      pxdata, ...
          'YData',      pydata, ...
          'FaceColor',  p.Results.FaceColor(idx, :), ...
          'EdgeColor',  p.Results.EdgeColor(idx, :), ...
          'FaceAlpha',  p.Results.FaceAlpha, ...
          'EdgeAlpha',  p.Results.EdgeAlpha, ...
          'Parent',     p.Results.Parent)
end
hold(p.Results.Parent, 'off')

% --- Axis labels and ticks ----------------------------------------------
p.Results.Parent.XLabel.String  = p.Results.XLabelString;
p.Results.Parent.XTick          = p.Results.XTick;
p.Results.Parent.XTickLabel     = string(GName);
p.Results.Parent.YLabel.String  = p.Results.YLabelString;
p.Results.Parent.XLimMode       = 'auto';
p.Results.Parent.YLimMode       = 'auto';

end


% =========================================================================
function [f, yi] = density(y)
% DENSITY  Compute a reflection-corrected kernel density estimate.
%
%   Internal helper called via SPLITAPPLY on each group vector.
%   Returns cell-wrapped outputs for compatibility with SPLITAPPLY.

[f, yi] = ksdensity(y, linspace(min(y), max(y), 1000)', ...
    'BoundaryCorrection', 'reflection');
f  = {f};
yi = {yi};
end
