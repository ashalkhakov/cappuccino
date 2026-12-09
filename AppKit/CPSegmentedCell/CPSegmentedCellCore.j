/*
 *  CPSegmentedCellCore.j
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

@import "CPActionCell.j"
@import "CPSegmentedControl_Constants.j"

/*!
    @ingroup appkit
    @class CPSegmentedCell

    The cell of a segmented control. It holds the segments and their
    settings, selects segments by the tracking mode, tracks the pointer and
    draws the segments into the control view. CPSegmentedControl is a
    facade over it: the control's segment methods forward to the cell.
*/
@implementation CPSegmentedCell : CPActionCell
{
}

// MARK: - Segments and selection

/*!
    Returns the number of segments.
*/
- (CPInteger)segmentCount
{
    return 0;
}

/*!
    Sets the number of segments. New segments are added at the end with
    default settings; segments past the new count are removed.
    @param aCount the new number of segments
*/
- (void)setSegmentCount:(CPInteger)aCount
{
}

/*!
    Returns the index of the selected segment, or -1 if no segment is
    selected. In select-any mode, the segment that was selected last.
*/
- (CPInteger)selectedSegment
{
    return -1;
}

/*!
    Selects the segment at anIndex. Depending on the tracking mode, other
    segments are deselected. -1 deselects every segment.
    @param anIndex the index of the segment to select, or -1
*/
- (void)setSelectedSegment:(CPInteger)anIndex
{
}

/*!
    Selects the first segment whose tag is aTag. Returns YES if such a
    segment exists, NO otherwise.
    @param aTag the tag of the segment to select
*/
- (BOOL)selectSegmentWithTag:(CPInteger)aTag
{
    return NO;
}

/*!
    Returns how the cell selects segments as the user presses them.
*/
- (CPSegmentSwitchTracking)trackingMode
{
    return CPSegmentSwitchTrackingSelectOne;
}

/*!
    Sets how the cell selects segments as the user presses them.
    @param aMode the new tracking mode
*/
- (void)setTrackingMode:(CPSegmentSwitchTracking)aMode
{
}

/*!
    Returns the look of the segments.
*/
- (CPSegmentStyle)segmentStyle
{
    return CPSegmentStyleAutomatic;
}

/*!
    Sets the look of the segments.
    @param aStyle the new segment style
*/
- (void)setSegmentStyle:(CPSegmentStyle)aStyle
{
}

@end
