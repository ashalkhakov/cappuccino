/*
 *  CPCell+Geometry.j
 *  AppKit
 *
 *  Created by David Richardson on 2026-12-08.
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

@import "CPCellCore.j"

/*
    2026-12-08: The size and rectangle methods are not implemented yet.
    They depend on the drawing medium, which is not decided.
*/

@implementation CPCell (Geometry)

- (CGSize)cellSize
{
    return CGSizeMakeZero();
}

- (CGSize)cellSizeForBounds:(CGRect)aRect
{
    return CGSizeMakeZero();
}

- (CGRect)drawingRectForBounds:(CGRect)aRect
{
    return CGRectMakeZero();
}

- (CGRect)titleRectForBounds:(CGRect)aRect
{
    return CGRectMakeZero();
}

- (CGRect)imageRectForBounds:(CGRect)aRect
{
    return CGRectMakeZero();
}

/*!
    Returns the frame in which the full contents of the cell show when the
    frame of the cell is too small. CPCell returns an empty rectangle, so no
    expansion tool tip shows.
*/
- (CGRect)expansionFrameWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    return CGRectMakeZero();
}

@end
