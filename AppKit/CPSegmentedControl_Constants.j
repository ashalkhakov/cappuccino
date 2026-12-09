/*
 *  CPSegmentedControl_Constants.j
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

/*
    2026-12-09: The constants of canonical AppKit's NSSegmentedControl.h,
    with the same values. They live in a file of their own because both
    CPSegmentedControl and CPSegmentedCell use them, and the control
    imports the cell: if the cell imported the control for the constants,
    the two files would import each other.
*/

/*!
    How a segmented control selects its segments as the user presses them.
*/
@typedef CPSegmentSwitchTracking
/*! Only one segment can be selected. */
CPSegmentSwitchTrackingSelectOne            = 0;
/*! Any number of segments can be selected. */
CPSegmentSwitchTrackingSelectAny            = 1;
/*! A segment is selected only while it is pressed. */
CPSegmentSwitchTrackingMomentary            = 2;
/*!
    A segment is selected only while it is pressed, and the control sends
    its action repeatedly while the press lasts.
*/
CPSegmentSwitchTrackingMomentaryAccelerator = 3;

/*!
    The look of a segmented control. Canonical AppKit draws
    CPSegmentStyleTexturedRounded and CPSegmentStyleCapsule with the same
    artwork since Mac OS X 10.10.
*/
@typedef CPSegmentStyle
CPSegmentStyleAutomatic       = 0;
CPSegmentStyleRounded         = 1;
CPSegmentStyleTexturedRounded = 2;
CPSegmentStyleRoundRect       = 3;
CPSegmentStyleTexturedSquare  = 4;
CPSegmentStyleCapsule         = 5;
CPSegmentStyleSmallSquare     = 6;
CPSegmentStyleSeparated       = 8;

/*!
    How a segmented control sizes the segments that have no fixed width.
*/
@typedef CPSegmentDistribution
/*! Each segment fits its content; the rest of the control stays empty. */
CPSegmentDistributionFit                = 0;
/*! The segments fill the control; extra space is shared out equally. */
CPSegmentDistributionFill               = 1;
/*! The segments fill the control and all have the same width. */
CPSegmentDistributionFillEqually        = 2;
/*! The segments fill the control in proportion to the width of their content. */
CPSegmentDistributionFillProportionally = 3;

/*!
    What a segmented control is for.
*/
@typedef CPSegmentedControlRole
CPSegmentedControlRoleAutomatic      = 0;
/*! The control switches between tabs of content. */
CPSegmentedControlRoleTabs           = 1;
/*! The control chooses a value. */
CPSegmentedControlRoleValueSelection = 2;
