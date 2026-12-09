/*
 *  CPSegmentedCell+ControlSupport.j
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

@class CPColor

/*
    2026-12-09: Canonical AppKit's NSSegmentedControl declares settings
    that NSSegmentedCell does not: the alignment and the menu indicator of
    each segment, the distribution of the segments, spring loading, the
    bezel colour of the selected segment, the double value of the selected
    segment, the role and the border shape. CPSegmentedControl is a facade over its cell and
    keeps no segment state of its own, so the cell stores these settings
    too. The methods are private: the public API of CPSegmentedCell matches
    NSSegmentedCell, and these settings are public only on the control.
*/
@implementation CPSegmentedCell (ControlSupport)

/*
    The alignment of the content of a segment. Canonical AppKit's default
    is centred.
*/
- (CPTextAlignment)_alignmentForSegment:(CPInteger)aSegment
{
    return CPCenterTextAlignment;
}

- (void)_setAlignment:(CPTextAlignment)anAlignment forSegment:(CPInteger)aSegment
{
}

/*
    Whether a segment with a menu shows a menu indicator.
*/
- (BOOL)_showsMenuIndicatorForSegment:(CPInteger)aSegment
{
    return NO;
}

- (void)_setShowsMenuIndicator:(BOOL)shouldShow forSegment:(CPInteger)aSegment
{
}

/*
    How the segments without a fixed width share the width of the control.
    Canonical AppKit's default is CPSegmentDistributionFill.
*/
- (CPSegmentDistribution)_segmentDistribution
{
    return CPSegmentDistributionFill;
}

- (void)_setSegmentDistribution:(CPSegmentDistribution)aDistribution
{
}

/*
    Whether the control sends its action when a drag rests over a segment.

    2026-12-09: Canonical AppKit sends the action of a spring-loaded control
    on a deep press, or when a drag rests over it. Browsers report no
    pressure for a press, so Cappuccino can offer only the second trigger.
*/
- (BOOL)_isSpringLoaded
{
    return NO;
}

- (void)_setSpringLoaded:(BOOL)isSpringLoaded
{
}

/*
    The colour of the bezel of the selected segment, in looks that use one;
    nil for the colour of the theme.
*/
- (CPColor)_selectedSegmentBezelColor
{
    return nil;
}

- (void)_setSelectedSegmentBezelColor:(CPColor)aColor
{
}

/*
    In momentary accelerator mode, the value that the selected segment sends
    while it is pressed.

    2026-12-09: In any other tracking mode, canonical AppKit's
    -[NSSegmentedControl doubleValueForSelectedSegment] raises
    NSGenericException (macOS 27.3). The control's public method does the
    same; this private method only returns the stored value.
*/
- (double)_doubleValueForSelectedSegment
{
    return 0.0;
}

/*
    What the control is for.
*/
- (CPSegmentedControlRole)_role
{
    return CPSegmentedControlRoleAutomatic;
}

- (void)_setRole:(CPSegmentedControlRole)aRole
{
}

/*
    The shape of the control's border.
*/
- (CPControlBorderShape)_borderShape
{
    return CPControlBorderShapeAutomatic;
}

- (void)_setBorderShape:(CPControlBorderShape)aShape
{
}

@end
