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
    segment, counted from 0.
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
}

/*!
    Returns the width of a segment, or 0 if the segment is sized to fit its
    content.
    @param aSegment the index of the segment
*/
- (float)widthForSegment:(CPInteger)aSegment
{
    return 0.0;
}

/*!
    Sets the image of a segment.
    @param anImage the image, or nil
    @param aSegment the index of the segment
*/
- (void)setImage:(CPImage)anImage forSegment:(CPInteger)aSegment
{
}

/*!
    Returns the image of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPImage)imageForSegment:(CPInteger)aSegment
{
    return nil;
}

/*!
    Sets how the image of a segment is scaled to fit the segment.
    @param aScaling the image scaling
    @param aSegment the index of the segment
*/
- (void)setImageScaling:(CPImageScaling)aScaling forSegment:(CPInteger)aSegment
{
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
    return CPImageScaleNone;
}

/*!
    Sets the label of a segment.
    @param aLabel the label
    @param aSegment the index of the segment
*/
- (void)setLabel:(CPString)aLabel forSegment:(CPInteger)aSegment
{
}

/*!
    Returns the label of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPString)labelForSegment:(CPInteger)aSegment
{
    return nil;
}

/*!
    Selects or deselects a segment. Depending on the tracking mode,
    selecting a segment deselects the others.
    @param isSelected YES to select the segment, NO to deselect it
    @param aSegment the index of the segment
*/
- (void)setSelected:(BOOL)isSelected forSegment:(CPInteger)aSegment
{
}

/*!
    Returns whether a segment is selected.
    @param aSegment the index of the segment
*/
- (BOOL)isSelectedForSegment:(CPInteger)aSegment
{
    return NO;
}

/*!
    Enables or disables a segment. A disabled segment does not respond to
    the pointer.
    @param isEnabled YES to enable the segment, NO to disable it
    @param aSegment the index of the segment
*/
- (void)setEnabled:(BOOL)isEnabled forSegment:(CPInteger)aSegment
{
}

/*!
    Returns whether a segment is enabled.
    @param aSegment the index of the segment
*/
- (BOOL)isEnabledForSegment:(CPInteger)aSegment
{
    return YES;
}

/*!
    Sets the menu of a segment.
    @param aMenu the menu, or nil
    @param aSegment the index of the segment
*/
- (void)setMenu:(CPMenu)aMenu forSegment:(CPInteger)aSegment
{
}

/*!
    Returns the menu of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPMenu)menuForSegment:(CPInteger)aSegment
{
    return nil;
}

/*!
    Sets the tool tip of a segment.
    @param aToolTip the tool tip, or nil
    @param aSegment the index of the segment
*/
- (void)setToolTip:(CPString)aToolTip forSegment:(CPInteger)aSegment
{
}

/*!
    Returns the tool tip of a segment, or nil.
    @param aSegment the index of the segment
*/
- (CPString)toolTipForSegment:(CPInteger)aSegment
{
    return nil;
}

/*!
    Sets the tag of a segment.
    @param aTag the tag
    @param aSegment the index of the segment
*/
- (void)setTag:(CPInteger)aTag forSegment:(CPInteger)aSegment
{
}

/*!
    Returns the tag of a segment.
    @param aSegment the index of the segment
*/
- (CPInteger)tagForSegment:(CPInteger)aSegment
{
    return 0;
}

@end
