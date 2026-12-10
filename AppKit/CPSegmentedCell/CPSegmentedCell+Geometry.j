/*
 *  CPSegmentedCell+Geometry.j
 *  AppKit
 *
 *  Created by David Richardson on 2026-12-09.
 *  Copyright David Richardson 2026.
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Lesser General Public
 * License as published by the Free Software Foundation; either
 * version 2.1 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
 * Lesser General Public License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public
 * License along with this library; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
 */

@import "CPSegmentedCellCore.j"
@import "CPPlatformString.j"

/*
    2026-12-09: Geometry. Canonical AppKit documents no metrics for the
    segments; the theme of the control view gives them, as it gives them to
    the present CPSegmentedControl:
    - "bezel-inset" insets the row of segments from the cell's frame;
    - "content-inset" insets the content of each segment from its bezel;
    - "divider-thickness" is the width of the border that two neighbouring
      segments share. Each bezel draws its own border, so neighbours
      overlap by that width and their borders fall on one line.
    A segment with a width of 0 fits its content: the label, measured in
    the cell's font, plus one point for a fractional pixel at its right
    edge (4 points if it has no label), the image, the space between them,
    the menu indicator and the content inset. These are the measures of the present
    CPSegmentedControl, with two differences. The present control overlaps
    neighbours by a fixed 2 points and widens the end segments by the
    divider thickness to make up for it; the cell overlaps them by the
    divider thickness, which the theme gives. And the present control puts
    no space between an image and a label.
*/

/*
    The space between the image and the label of a segment that has both.
*/
var CPSegmentedCellImageLabelSpacing = 3.0;

@implementation CPSegmentedCell (Geometry)

/*
    Returns the space between the image and the label of a segment that has
    both. A method, so that the drawing category reads the same value.
*/
- (float)_imageLabelSpacing
{
    return CPSegmentedCellImageLabelSpacing;
}

/*
    Returns the value of a theme attribute of aView, as an inset, in the
    theme state of the cell, or a zero inset.
*/
- (CGInset)_insetForAttribute:(CPString)aName inView:(CPView)aView
{
    return [self _themeValueForAttribute:aName inView:aView] || CGInsetMakeZero();
}

/*
    Returns the width by which neighbouring segments overlap in aView.
*/
- (float)_dividerThicknessInView:(CPView)aView
{
    return [self _themeValueForAttribute:@"divider-thickness" inView:aView] || 0.0;
}

/*
    Returns the size of the label of a segment in the cell's font, or a
    zero size if the segment has no label.
*/
- (CGSize)_labelSizeForSegment:(CPInteger)aSegment
{
    var label = [self labelForSegment:aSegment];

    if (!label)
        return CGSizeMakeZero();

    return [CPPlatformString sizeOfString:label withFont:[self font] forWidth:0] || CGSizeMakeZero();
}

/*
    Returns the width of the menu indicator of a segment in aView, or 0 if
    the segment does not show one.

    2026-12-10: Canonical AppKit widens a segment that shows a menu
    indicator, whether or not the segment has a menu: by 13 points at the
    regular and large sizes and by 12 at the small and mini sizes (macOS
    27.3). The theme's "menu-indicator-width" gives the width, and the
    indicator takes it at the right of the segment's content.
*/
- (float)_menuIndicatorWidthForSegment:(CPInteger)aSegment inView:(CPView)aView
{
    var segment = [self _segmentAtIndex:aSegment];

    if (!segment || !segment._showsMenuIndicator)
        return 0.0;

    return [self _themeValueForAttribute:@"menu-indicator-width" forSegment:aSegment inView:aView] || 0.0;
}

/*
    Returns the width that a segment needs to show its content in aView.
*/
- (float)_fittingWidthForSegment:(CPInteger)aSegment inView:(CPView)aView
{
    var image = [self imageForSegment:aSegment],
        label = [self labelForSegment:aSegment],
        contentInset = [self _insetForAttribute:@"content-inset" inView:aView],
        width = label ? [self _labelSizeForSegment:aSegment].width + 1.0 : 4.0;

    if (image)
        width += [image size].width + (label ? CPSegmentedCellImageLabelSpacing : 0.0);

    width += [self _menuIndicatorWidthForSegment:aSegment inView:aView];

    return Math.ceil(width + contentInset.left + contentInset.right);
}

/*
    Returns the widths of the segments in a row of anAvailableWidth points,
    by the fixed widths, the fitting widths and the distribution.

    2026-12-09: Canonical AppKit documents the distributions (NSSegmentDistribution):
    Fit sizes the segments without a fixed width to their content and
    leaves the rest of the row empty; Fill shares the extra space equally
    among them; FillEqually gives them one width that fills the row;
    FillProportionally shares the extra space in proportion to their
    fitting widths. Apple does not document a row that is too narrow;
    there, every distribution keeps the fitting widths, and FillEqually
    gives each segment the largest of them, so no content is cut.
*/
- (CPArray)_segmentWidthsForAvailableWidth:(float)anAvailableWidth inView:(CPView)aView
{
    var count = _segments.length,
        overlap = [self _dividerThicknessInView:aView],
        widths = [],
        fittingWidths = [],
        fixedTotal = 0.0,
        fittingTotal = 0.0,
        largestFittingWidth = 0.0,
        autoCount = 0;

    for (var i = 0; i < count; i++)
    {
        var fixedWidth = _segments[i]._width;

        if (fixedWidth > 0.0)
        {
            widths[i] = fixedWidth;
            fixedTotal += fixedWidth;
            continue;
        }

        var fittingWidth = [self _fittingWidthForSegment:i inView:aView];

        widths[i] = nil;
        fittingWidths[i] = fittingWidth;
        fittingTotal += fittingWidth;
        largestFittingWidth = Math.max(largestFittingWidth, fittingWidth);
        autoCount++;
    }

    var overlaps = Math.max(0, count - 1) * overlap,
        spaceForAuto = anAvailableWidth - fixedTotal + overlaps,
        extra = spaceForAuto - fittingTotal;

    for (var i = 0; i < count; i++)
    {
        if (widths[i] !== nil)
            continue;

        var fittingWidth = fittingWidths[i];

        switch (_segmentDistribution)
        {
            case CPSegmentDistributionFill:
                widths[i] = extra > 0.0 ? fittingWidth + extra / autoCount : fittingWidth;
                break;

            case CPSegmentDistributionFillEqually:
                widths[i] = Math.max(largestFittingWidth, spaceForAuto / autoCount);
                break;

            case CPSegmentDistributionFillProportionally:
                if (extra > 0.0)
                    widths[i] = fittingWidth + (fittingTotal > 0.0 ? extra * fittingWidth / fittingTotal : extra / autoCount);
                else
                    widths[i] = fittingWidth;
                break;

            default:
                widths[i] = fittingWidth;
        }
    }

    return widths;
}

/*
    Returns the bezel frames of the segments in aFrame of aView. Neighbours
    overlap by the divider thickness. Each edge is rounded to a whole point
    on its own, so neighbours meet without a gap.
*/
- (CPArray)_segmentFramesInFrame:(CGRect)aFrame inView:(CPView)aView
{
    var bezelInset = [self _insetForAttribute:@"bezel-inset" inView:aView],
        overlap = [self _dividerThicknessInView:aView],
        availableWidth = CGRectGetWidth(aFrame) - bezelInset.left - bezelInset.right,
        widths = [self _segmentWidthsForAvailableWidth:availableWidth inView:aView],
        top = CGRectGetMinY(aFrame) + bezelInset.top,
        height = Math.max(0.0, CGRectGetHeight(aFrame) - bezelInset.top - bezelInset.bottom),
        x = CGRectGetMinX(aFrame) + bezelInset.left,
        frames = [];

    for (var i = 0, count = widths.length; i < count; i++)
    {
        var left = Math.round(x),
            right = Math.round(x + widths[i]);

        frames.push(CGRectMake(left, top, right - left, height));

        x += widths[i] - overlap;
    }

    return frames;
}

/*
    Returns the frame of the content of a segment, inside aBezelFrame: the
    image and the label, without the menu indicator.
*/
- (CGRect)_contentFrameForSegment:(CPInteger)aSegment bezelFrame:(CGRect)aBezelFrame inView:(CPView)aView
{
    var frame = [self _contentAndIndicatorFrameForSegment:aSegment bezelFrame:aBezelFrame inView:aView];

    frame.size.width = Math.max(0.0, CGRectGetWidth(frame) - [self _menuIndicatorWidthForSegment:aSegment inView:aView]);

    return frame;
}

/*
    Returns the frame of the menu indicator of a segment, inside
    aBezelFrame: the right part of its content area, or a zero rectangle if
    the segment does not show one.
*/
- (CGRect)_menuIndicatorFrameForSegment:(CPInteger)aSegment bezelFrame:(CGRect)aBezelFrame inView:(CPView)aView
{
    var width = [self _menuIndicatorWidthForSegment:aSegment inView:aView];

    if (width <= 0.0)
        return CGRectMakeZero();

    var frame = [self _contentAndIndicatorFrameForSegment:aSegment bezelFrame:aBezelFrame inView:aView],
        indicatorWidth = Math.min(width, CGRectGetWidth(frame));

    return CGRectMake(CGRectGetMaxX(frame) - indicatorWidth, CGRectGetMinY(frame), indicatorWidth, CGRectGetHeight(frame));
}

/*
    Returns the area inside aBezelFrame that the content inset leaves for
    the content of a segment and its menu indicator.
*/
- (CGRect)_contentAndIndicatorFrameForSegment:(CPInteger)aSegment bezelFrame:(CGRect)aBezelFrame inView:(CPView)aView
{
    var contentInset = [self _themeValueForAttribute:@"content-inset" forSegment:aSegment inView:aView] || CGInsetMakeZero();

    return CGRectInsetByInset(aBezelFrame, contentInset);
}

/*!
    Returns the size that the cell needs to show every segment: the
    segments side by side at their fixed or fitting widths, and the height
    of the control view's theme.
*/
- (CGSize)cellSize
{
    var view = [self _themeView],
        bezelInset = [self _insetForAttribute:@"bezel-inset" inView:view],
        overlap = [self _dividerThicknessInView:view],
        width = bezelInset.left + bezelInset.right,
        count = _segments.length;

    for (var i = 0; i < count; i++)
    {
        var fixedWidth = _segments[i]._width;

        width += fixedWidth > 0.0 ? fixedWidth : [self _fittingWidthForSegment:i inView:view];
    }

    width -= Math.max(0, count - 1) * overlap;

    var minSize = [self _themeValueForAttribute:@"min-size" inView:view],
        height = minSize ? Math.max(0.0, minSize.height) : 0.0;

    return CGSizeMake(width, height);
}

/*!
    Returns the size that the cell needs to show every segment, as -cellSize
    does; the segments do not wrap within aRect.
*/
- (CGSize)cellSizeForBounds:(CGRect)aRect
{
    return [self cellSize];
}

@end
