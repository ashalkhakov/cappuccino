/*
 *  CPSegmentedCell+Segments.j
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

@class CPImage
@class CPMenu

/*
    The settings of each segment. Every method takes the index of a
    segment, counted from 0. An index outside the segments is ignored, as
    canonical AppKit ignores it: a setter changes nothing, and a getter
    returns nil, NO, 0, CPImageScaleNone for the image scaling or -1 for
    the tag (macOS 27.3). The selection methods raise instead (see the
    selection rules in CPSegmentedCellCore.j). Widths and image scalings are
    stored as given, as canonical AppKit stores them, even when they are
    not valid.

    A change that alters the look of the segments tells the control view,
    as CPActionCell does for a change of value (-_updateControlView). Tags
    and tool tips do not alter the look.
*/
@implementation CPSegmentedCell (Segments)

/*!
    Sets the width of a segment. A width of 0 sizes the segment to fit its
    content.
    @param aWidth the width, or 0
    @param aSegment the index of the segment
*/
- (void)setWidth:(float)aWidth forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._width = aWidth;

    [self _updateControlView];
}

/*!
    Returns the width of a segment, or 0 if the segment is sized to fit its
    content.
    @param aSegment the index of the segment
*/
- (float)widthForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._width : 0.0;
}

/*!
    Sets the image of a segment.
    @param anImage the image, or nil
    @param aSegment the index of the segment
*/
- (void)setImage:(CPImage)anImage forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._image = anImage;

    [self _updateControlView];
}

/*!
    Returns the image of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPImage)imageForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._image : nil;
}

/*!
    Sets how the image of a segment is scaled to fit the segment.
    @param aScaling the image scaling
    @param aSegment the index of the segment
*/
- (void)setImageScaling:(CPImageScaling)aScaling forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._imageScaling = aScaling;

    [self _updateControlView];
}

/*!
    Returns how the image of a segment is scaled to fit the segment.
    @param aSegment the index of the segment
*/
/*
    2026-12-09: The default is CPImageScaleNone. Apple does not document
    it; canonical AppKit returns NSImageScaleNone for a new segment (macOS
    27.3).
*/
- (CPImageScaling)imageScalingForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._imageScaling : CPImageScaleNone;
}

/*!
    Sets the label of a segment.
    @param aLabel the label
    @param aSegment the index of the segment
*/
- (void)setLabel:(CPString)aLabel forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._label = aLabel;

    [self _updateControlView];
}

/*!
    Returns the label of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPString)labelForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._label : nil;
}

/*!
    Selects or deselects a segment. Selecting a segment makes it the one
    that -selectedSegment returns and, in select-one mode, deselects every
    other segment. Deselecting does not change -selectedSegment.
    @param isSelected YES to select the segment, NO to deselect it
    @param aSegment the index of the segment
    @throws CPRangeException if aSegment is not the index of a segment
*/
- (void)setSelected:(BOOL)isSelected forSegment:(CPInteger)aSegment
{
    [self _validateSegment:aSegment selectorName:@"setSelected:forSegment:"];

    if (isSelected)
        [self _validateTrackingMode];

    if (isSelected)
        [self _selectSegment:aSegment];
    else
        _segments[aSegment]._isSelected = NO;

    [self _updateControlView];
}

/*!
    Returns whether a segment is selected.
    @param aSegment the index of the segment
    @throws CPRangeException if aSegment is not the index of a segment
*/
- (BOOL)isSelectedForSegment:(CPInteger)aSegment
{
    [self _validateSegment:aSegment selectorName:@"isSelectedForSegment:"];
    [self _validateTrackingMode];

    /* In the momentary modes, the pressed segment is selected while it is pressed. */
    if ([self _isMomentary])
        return aSegment === _trackedSegment;

    return _segments[aSegment]._isSelected;
}

/*!
    Enables or disables a segment. A disabled segment does not respond to
    the pointer.
    @param isEnabled YES to enable the segment, NO to disable it
    @param aSegment the index of the segment
*/
- (void)setEnabled:(BOOL)isEnabled forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._isEnabled = !!isEnabled;

    [self _updateControlView];
}

/*!
    Returns whether a segment is enabled.
    @param aSegment the index of the segment
*/
- (BOOL)isEnabledForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._isEnabled : NO;
}

/*!
    Sets the menu of a segment.
    @param aMenu the menu, or nil
    @param aSegment the index of the segment
*/
- (void)setMenu:(CPMenu)aMenu forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._menu = aMenu;

    [self _updateControlView];
}

/*!
    Returns the menu of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPMenu)menuForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._menu : nil;
}

/*!
    Sets the tool tip of a segment.
    @param aToolTip the tool tip, or nil
    @param aSegment the index of the segment
*/
- (void)setToolTip:(CPString)aToolTip forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._toolTip = aToolTip;
}

/*!
    Returns the tool tip of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPString)toolTipForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._toolTip : nil;
}

/*!
    Sets the tag of a segment.
    @param aTag the tag
    @param aSegment the index of the segment
*/
- (void)setTag:(CPInteger)aTag forSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    if (segment)
        segment._tag = aTag;
}

/*!
    Returns the tag of a segment.
    @param aSegment the index of the segment
*/
- (CPInteger)tagForSegment:(CPInteger)aSegment
{
    var segment = [self _segmentAtIndex:aSegment];

    return segment ? segment._tag : -1;
}

@end
