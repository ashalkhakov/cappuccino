/*
 *  CPSegmentedCell.j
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
    CPSegmentedCell is divided by responsibility, as CPCell is.
    CPSegmentedCellCore.j holds the class, its segments, the selection and
    the tracking mode; each other file holds a category and imports
    CPSegmentedCellCore.j. This file imports them all, so an import of
    CPSegmentedCell.j brings the complete class.
*/

@import "CPSegmentedCellCore.j"
@import "CPSegmentedCell+Segments.j"
@import "CPSegmentedCell+Geometry.j"
@import "CPSegmentedCell+Drawing.j"
@import "CPSegmentedCell+Tracking.j"
@import "CPSegmentedCell+KeyboardUI.j"
@import "CPSegmentedCell+ControlSupport.j"
@import "CPSegmentedCell+Coding.j"
