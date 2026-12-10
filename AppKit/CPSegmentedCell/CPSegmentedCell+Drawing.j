/*
 *  CPSegmentedCell+Drawing.j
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

@import <Foundation/CPNotificationCenter.j>

@import "CPSegmentedCellCore.j"
@import "CPImage.j"
@import "CPPlatformString.j"

/*
    2026-12-09: Drawing follows CPCell's model (CPCell+Drawing.j): the
    elements belong to the control view and are kept and updated in place.
    Each segment has its own named elements: "segment-bezel-N" for its
    bezel, "segment-label-N" for its label, "segment-image-N" (with
    "segment-image-N-css" for a CSS-based image) for its image and
    "segment-menu-indicator-N" (and "-css") for its menu indicator. Elements of
    segments that no longer exist are hidden.

    The bezels come from the control view's theme, in each segment's own
    theme state: "left-segment-bezel-color" for the first segment,
    "right-segment-bezel-color" for the last and
    "center-segment-bezel-color" for the others; a single segment takes the
    left one, as in the present CPSegmentedControl. A selected bezel is
    drawn above its neighbours, so its border shows where they overlap.

    The theme has no values for the segment styles, so every style draws
    the same look.
*/

/*
    For each view, the number of segments that each cell last drew in it:
    view -> { key -> count }. A WeakMap does not keep a view alive.
*/
var CPSegmentedCellDrawnCounts = new WeakMap();

@implementation CPSegmentedCell (Drawing)

/*
    Draws the bezels of the segments in aFrame of aView. CPCell's
    -drawWithFrame:inView: calls it before -drawInteriorWithFrame:inView:.
*/
- (void)_drawBorderWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    var frames = [self _segmentFramesInFrame:aFrame inView:aView],
        count = frames.length;

    for (var i = 0; i < count; i++)
    {
        var attribute = (i === 0) ? @"left-segment-bezel-color" : ((i === count - 1) ? @"right-segment-bezel-color" : @"center-segment-bezel-color"),
            color = [self _themeValueForAttribute:attribute forSegment:i inView:aView],
            name = @"segment-bezel-" + i;

        if (!color)
        {
            _CPCellHideElement([aView _cellDrawingElement:name forCell:self]);
            continue;
        }

        var element = [aView _cellDrawingElement:name forCell:self tagName:@"div"];

        _CPCellRestoreCSSColor(element);
        _CPCellSetElementFrame(element, frames[i]);

        if ([color isCSSBased])
        {
            element.style.background = "";
            element.style.border = "";
            _CPCellApplyCSSColor(element, color, aView);
        }
        else
            _CPCellApplyPlainColor(element, color, YES);

        element.style.zIndex = _segments[i]._isSelected ? "1" : "0";
    }

    [self _hideElementsNamed:[@"segment-bezel-"] beyondCount:count key:@"bezel" inView:aView];
}

/*!
    Draws the content of every segment in aView: its image and its label.
    @param aFrame the frame of the cell in the coordinates of aView
    @param aView the view in which to draw
*/
- (void)drawInteriorWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    if (!aView)
        return;

    var cell = self,
        previousDrawingValues = _CPViewBeginDrawing(aView);

    try
    {
        [self _performWithActiveView:aView function:function()
        {
            var frames = [cell _segmentFramesInFrame:aFrame inView:aView],
                count = frames.length;

            for (var i = 0; i < count; i++)
            {
                [cell drawSegment:i inFrame:[cell _contentFrameForSegment:i bezelFrame:frames[i] inView:aView] withView:aView];
                [cell _drawMenuIndicatorOfSegment:i inFrame:[cell _menuIndicatorFrameForSegment:i bezelFrame:frames[i] inView:aView] view:aView];
            }

            [cell _hideElementsNamed:[@"segment-label-", @"segment-image-", @"segment-menu-indicator-"] beyondCount:count key:@"content" inView:aView];
        }];
    }
    finally
    {
        _CPViewEndDrawing(previousDrawingValues);
    }
}

/*
    Hides the elements named by each prefix in somePrefixes and an index,
    and their CSS-based image elements, for the segments from aCount up to
    the number that the cell last drew in aView under aKey. The bezels and
    the contents keep separate counts, because a control can draw the
    contents without the bezels.
*/
- (void)_hideElementsNamed:(CPArray)somePrefixes beyondCount:(CPInteger)aCount key:(CPString)aKey inView:(CPView)aView
{
    var counts = CPSegmentedCellDrawnCounts.get(aView);

    if (!counts)
    {
        counts = {};
        CPSegmentedCellDrawnCounts.set(aView, counts);
    }

    var countKey = [self UID] + aKey,
        previousCount = counts[countKey] || 0;

    for (var i = aCount; i < previousCount; i++)
    {
        for (var j = 0; j < somePrefixes.length; j++)
        {
            _CPCellHideElement([aView _cellDrawingElement:somePrefixes[j] + i forCell:self]);
            _CPCellHideElement([aView _cellDrawingElement:somePrefixes[j] + i + @"-css" forCell:self]);
        }
    }

    counts[countKey] = aCount;
}

/*!
    Draws the content of a segment: its image and its label. The bezel of
    the segment is not drawn here. A subclass overrides this method to draw
    a segment's content itself.
    @param aSegment the index of the segment
    @param aFrame the content area of the segment, in the coordinates of
    aView
    @param aView the view in which to draw
*/
/*
    2026-12-09: Canonical AppKit draws a segment's image and label as one
    cluster, placed by the segment's alignment: its header calls the
    default "the standard centered cluster of content". The image goes
    beside, above or below the label by the theme's "image-position"; a
    segment with only an image centres it. A label too long for the segment
    is cut by the cell's line break mode. The text colour and shadow come
    from the theme in the segment's state, so a selected or disabled
    segment takes its own colour.
*/
- (void)drawSegment:(CPInteger)aSegment inFrame:(CGRect)aFrame withView:(CPView)aView
{
    var segment = [self _segmentAtIndex:aSegment];

    if (!segment || !aView)
        return;

    var cell = self,
        previousDrawingValues = _CPViewBeginDrawing(aView);

    try
    {
        [self _performWithActiveView:aView function:function()
        {
            [cell _drawContentOfSegment:aSegment inFrame:aFrame view:aView];
        }];
    }
    finally
    {
        _CPViewEndDrawing(previousDrawingValues);
    }
}

/*
    Lays out and draws the image and label of a segment in aFrame.
*/
- (void)_drawContentOfSegment:(CPInteger)aSegment inFrame:(CGRect)aFrame view:(CPView)aView
{
    var segment = _segments[aSegment],
        image = segment._image,
        label = segment._label,
        labelName = @"segment-label-" + aSegment,
        imageName = @"segment-image-" + aSegment,
        position = image ? (label ? ([self _themeValueForAttribute:@"image-position" forSegment:aSegment inView:aView] || CPImageLeft) : CPImageOnly) : CPNoImage,
        font = [self font],
        lineHeight = (font && [font defaultLineHeightForFont]) || CGRectGetHeight(aFrame),
        labelSize = label ? [self _labelSizeForSegment:aSegment] : CGSizeMakeZero(),
        isVertical = position === CPImageAbove || position === CPImageBelow,
        imageBox = CGSizeMake(CGRectGetWidth(aFrame), isVertical ? Math.max(0.0, CGRectGetHeight(aFrame) - lineHeight) : CGRectGetHeight(aFrame)),
        imageSize = image ? [self _scaledImageSize:image scaling:segment._imageScaling inBox:imageBox] : CGSizeMakeZero();

    if (image && [image loadStatus] !== CPImageLoadStatusCompleted)
        [[CPNotificationCenter defaultCenter] addObserver:aView selector:@selector(_cellImageDidLoad:) name:CPImageDidLoadNotification object:image];

    var isBeside = position === CPImageLeft || position === CPImageRight,
        spacing = isBeside ? [self _imageLabelSpacing] : 0.0,
        labelWidth = label ? Math.min(labelSize.width + 1.0, Math.max(0.0, CGRectGetWidth(aFrame) - (isBeside ? imageSize.width + spacing : 0.0))) : 0.0,
        clusterWidth = isBeside ? imageSize.width + spacing + labelWidth : Math.max(imageSize.width, labelWidth),
        clusterLeft = [self _leftOfWidth:clusterWidth inFrame:aFrame alignment:segment._alignment],
        clusterHeight = isVertical ? imageSize.height + lineHeight : Math.max(imageSize.height, label ? lineHeight : 0.0),
        clusterTop = [self _topOfHeight:clusterHeight inFrame:aFrame segment:aSegment view:aView],
        imageFrame = nil,
        labelFrame = nil;

    switch (position)
    {
        case CPImageLeft:
            imageFrame = CGRectMake(clusterLeft, clusterTop + (clusterHeight - imageSize.height) / 2.0, imageSize.width, imageSize.height);
            labelFrame = CGRectMake(clusterLeft + imageSize.width + spacing, clusterTop + (clusterHeight - lineHeight) / 2.0, labelWidth, lineHeight);
            break;

        case CPImageRight:
            labelFrame = CGRectMake(clusterLeft, clusterTop + (clusterHeight - lineHeight) / 2.0, labelWidth, lineHeight);
            imageFrame = CGRectMake(clusterLeft + labelWidth + spacing, clusterTop + (clusterHeight - imageSize.height) / 2.0, imageSize.width, imageSize.height);
            break;

        case CPImageAbove:
            imageFrame = CGRectMake(clusterLeft + (clusterWidth - imageSize.width) / 2.0, clusterTop, imageSize.width, imageSize.height);
            labelFrame = CGRectMake(clusterLeft + (clusterWidth - labelWidth) / 2.0, clusterTop + imageSize.height, labelWidth, lineHeight);
            break;

        case CPImageBelow:
            labelFrame = CGRectMake(clusterLeft + (clusterWidth - labelWidth) / 2.0, clusterTop, labelWidth, lineHeight);
            imageFrame = CGRectMake(clusterLeft + (clusterWidth - imageSize.width) / 2.0, clusterTop + lineHeight, imageSize.width, imageSize.height);
            break;

        case CPImageOverlaps:
            imageFrame = CGRectMake(clusterLeft + (clusterWidth - imageSize.width) / 2.0, clusterTop + (clusterHeight - imageSize.height) / 2.0, imageSize.width, imageSize.height);
            labelFrame = CGRectMake(clusterLeft + (clusterWidth - labelWidth) / 2.0, clusterTop + (clusterHeight - lineHeight) / 2.0, labelWidth, lineHeight);
            break;

        case CPImageOnly:
            imageFrame = CGRectMake(clusterLeft, clusterTop, imageSize.width, imageSize.height);
            break;

        default:
            labelFrame = CGRectMake(clusterLeft, clusterTop, labelWidth, lineHeight);
    }

    if (imageFrame)
    {
        _CPCellDrawImage(aView, self, imageName, image, imageFrame);

        /*
            The content goes above the bezels, which are at 0 or, when
            selected, at 1.
        */
        var imageElement = [aView _cellDrawingElement:([image isCSSBased] ? imageName + @"-css" : imageName) forCell:self];

        imageElement.style.zIndex = "2";
    }
    else
    {
        _CPCellHideElement([aView _cellDrawingElement:imageName forCell:self]);
        _CPCellHideElement([aView _cellDrawingElement:imageName + @"-css" forCell:self]);
    }

    if (labelFrame)
        [self _drawLabel:label ofSegment:aSegment inFrame:labelFrame view:aView];
    else
        _CPCellHideElement([aView _cellDrawingElement:labelName forCell:self]);
}

/*
    Draws the menu indicator of a segment, centred in aFrame, or hides it
    if aFrame is empty or the theme gives no image.

    2026-12-10: The indicator is drawn by the cell, outside
    -drawSegment:inFrame:withView:, so that a subclass that draws its own
    content keeps the indicator. The theme's "menu-indicator-image" gives
    it in the segment's theme state, so that it takes the colour of the
    label.
*/
- (void)_drawMenuIndicatorOfSegment:(CPInteger)aSegment inFrame:(CGRect)aFrame view:(CPView)aView
{
    var name = @"segment-menu-indicator-" + aSegment,
        image = CGRectIsEmpty(aFrame) ? nil : [self _themeValueForAttribute:@"menu-indicator-image" forSegment:aSegment inView:aView];

    if (!image)
    {
        _CPCellHideElement([aView _cellDrawingElement:name forCell:self]);
        _CPCellHideElement([aView _cellDrawingElement:name + @"-css" forCell:self]);
        return;
    }

    var size = [image size] || CGSizeMakeZero(),
        imageFrame = CGRectMake(Math.round(CGRectGetMidX(aFrame) - size.width / 2.0), Math.round(CGRectGetMidY(aFrame) - size.height / 2.0), size.width, size.height);

    _CPCellDrawImage(aView, self, name, image, imageFrame);

    [aView _cellDrawingElement:([image isCSSBased] ? name + @"-css" : name) forCell:self].style.zIndex = "2";
}

/*
    Returns the size of anImage scaled by aScaling to fit aBox.
*/
- (CGSize)_scaledImageSize:(CPImage)anImage scaling:(CPImageScaling)aScaling inBox:(CGSize)aBox
{
    var size = [anImage size] || CGSizeMakeZero(),
        width = size.width,
        height = size.height;

    if (width <= 0.0 || height <= 0.0)
        return CGSizeMake(Math.max(0.0, width), Math.max(0.0, height));

    var fit = Math.min(aBox.width / width, aBox.height / height);

    switch (aScaling)
    {
        case CPImageScaleProportionallyDown:
            fit = Math.min(1.0, fit);
            return CGSizeMake(width * fit, height * fit);

        case CPImageScaleProportionallyUpOrDown:
            return CGSizeMake(width * fit, height * fit);

        case CPImageScaleAxesIndependently:
            return CGSizeMake(aBox.width, aBox.height);

        default:
            return CGSizeMake(width, height);
    }
}

/*
    Returns the left edge of content aWidth points wide, placed in aFrame by
    anAlignment.
*/
- (float)_leftOfWidth:(float)aWidth inFrame:(CGRect)aFrame alignment:(CPTextAlignment)anAlignment
{
    switch (anAlignment)
    {
        case CPRightTextAlignment:
            return CGRectGetMaxX(aFrame) - aWidth;

        case CPCenterTextAlignment:
            return CGRectGetMinX(aFrame) + (CGRectGetWidth(aFrame) - aWidth) / 2.0;

        /*
            2026-12-09: Justified alignment has no meaning for one line, so it
            places the content as left alignment does. Natural alignment
            follows the writing direction of the cell.
        */
        case CPNaturalTextAlignment:
            if ([self baseWritingDirection] === CPWritingDirectionRightToLeft)
                return CGRectGetMaxX(aFrame) - aWidth;

        default:
            return CGRectGetMinX(aFrame);
    }
}

/*
    Returns the top edge of content aHeight points high, placed in aFrame by
    the theme's "vertical-alignment" for the segment; centred without one.
*/
- (float)_topOfHeight:(float)aHeight inFrame:(CGRect)aFrame segment:(CPInteger)aSegment view:(CPView)aView
{
    switch ([self _themeValueForAttribute:@"vertical-alignment" forSegment:aSegment inView:aView])
    {
        case CPTopVerticalTextAlignment:
            return CGRectGetMinY(aFrame);

        case CPBottomVerticalTextAlignment:
            return CGRectGetMaxY(aFrame) - aHeight;

        default:
            return CGRectGetMinY(aFrame) + (CGRectGetHeight(aFrame) - aHeight) / 2.0;
    }
}

/*
    Draws aLabel, the label of a segment, in aFrame.
*/
- (void)_drawLabel:(CPString)aLabel ofSegment:(CPInteger)aSegment inFrame:(CGRect)aFrame view:(CPView)aView
{
    var element = [aView _cellDrawingElement:@"segment-label-" + aSegment forCell:self tagName:@"div"],
        style = element.style,
        font = [self font],
        mode = [self lineBreakMode],
        string = aLabel;

    _CPCellSetElementFrame(element, aFrame);

    if (mode === CPLineBreakByTruncatingHead || mode === CPLineBreakByTruncatingMiddle)
        string = _CPCellTruncatedString(aLabel, CGRectGetWidth(aFrame), mode, function(aString)
        {
            return [CPPlatformString sizeOfString:aString withFont:font forWidth:0].width;
        });

    element.textContent = string;

    var textColor = [self _themeValueForAttribute:@"text-color" forSegment:aSegment inView:aView] || [self _textColorInView:aView],
        shadowColor = [self _themeValueForAttribute:@"text-shadow-color" forSegment:aSegment inView:aView],
        shadowOffset = [self _themeValueForAttribute:@"text-shadow-offset" forSegment:aSegment inView:aView] || CGSizeMakeZero();

    style.font = font ? [font cssString] : "";
    style.color = [textColor cssString];
    style.textShadow = shadowColor ? shadowOffset.width + "px " + shadowOffset.height + "px 0px " + [shadowColor cssString] : "";
    style.textAlign = "left";
    style.zIndex = "2";

    _CPCellApplyLineBreakMode(element, mode, YES, NO, 0);
}

/*!
    Returns the kind of surface on which -drawSegment:inFrame:withView:
    draws the content of a segment. A subclass that draws its own bezel
    overrides this method to describe it; a subclass that draws its own
    content can use the result to choose an image that suits the surface.
    @param aSegment the index of the segment
*/
/*
    2026-12-09: The surface is emphasized where the theme draws a strong
    bezel behind the content: a segment that is selected and enabled, in an
    enabled cell, in the key window (Aristo3 draws it blue with white text).
    Otherwise it is normal.
*/
- (CPBackgroundStyle)interiorBackgroundStyleForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment],
        view = [self _themeView];

    if (!segment || !segment._isSelected || !segment._isEnabled || ![self isEnabled] || !view)
        return CPBackgroundStyleNormal;

    return [view hasThemeState:CPThemeStateKeyWindow] ? CPBackgroundStyleEmphasized : CPBackgroundStyleNormal;
}

@end
