/*
 *  CPCell+Drawing.j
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

@implementation CPCell (Drawing)

- (void)drawWithFrame:(CGRect)aFrame inView:(CPView)aView
{
}

- (void)drawInteriorWithFrame:(CGRect)aFrame inView:(CPView)aView
{
}

- (void)drawWithExpansionFrame:(CGRect)aFrame inView:(CPView)aView
{
}

- (void)highlight:(BOOL)shouldHighlight withFrame:(CGRect)aFrame inView:(CPView)aView
{
}

- (CPColor)highlightColorWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    return nil;
}

- (void)calcDrawInfo:(CGRect)aRect
{
}

/*
    2026-12-08: Cappuccino has no CPDraggingImageComponent class.
*/
- (CPArray)draggingImageComponentsWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    return [];
}

@end
