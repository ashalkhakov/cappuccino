/*
 *  CPSegmentedCell+KeyboardUI.j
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

@implementation CPSegmentedCell (KeyboardUI)

/*!
    Gives keyboard focus to the next segment. After the last segment, focus
    goes to the first.
*/
- (void)makeNextSegmentKey
{
}

/*!
    Gives keyboard focus to the previous segment. Before the first segment,
    focus goes to the last.
*/
- (void)makePreviousSegmentKey
{
}

@end
