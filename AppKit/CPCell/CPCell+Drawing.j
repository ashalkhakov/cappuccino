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

/*
    2026-12-08: -drawWithFrame:inView:, -drawInteriorWithFrame:inView: and
    -draggingImageComponentsWithFrame:inView: are not implemented yet. The
    cell draws into the view that it is given and owns no elements; the
    medium of the drawing is not decided. Cappuccino has no
    CPDraggingImageComponent class.
*/

@implementation CPCell (Drawing)

- (void)drawWithFrame:(CGRect)aFrame inView:(CPView)aView
{
}

- (void)drawInteriorWithFrame:(CGRect)aFrame inView:(CPView)aView
{
}

/*!
    Draws the cell in an expansion frame. CPCell calls
    -drawWithFrame:inView:.
    @param aFrame the frame in which to draw
    @param aView the view in which to draw; it can differ from the view in
    which the cell usually appears
*/
- (void)drawWithExpansionFrame:(CGRect)aFrame inView:(CPView)aView
{
    [self drawWithFrame:aFrame inView:aView];
}

/*!
    Sets whether the cell is highlighted and asks the view to redraw the
    frame of the cell. A disabled cell cannot be highlighted.
    @param shouldHighlight YES to highlight the cell, NO to remove the
    highlight
*/
- (void)highlight:(BOOL)shouldHighlight withFrame:(CGRect)aFrame inView:(CPView)aView
{
    shouldHighlight = !!shouldHighlight;

    if (shouldHighlight && ![self isEnabled])
        return;

    if (shouldHighlight === [self isHighlighted])
        return;

    /*
        2026-12-08: Apple documents that this method redraws the cell. The
        drawing medium is not decided yet, so the cell asks the view to
        redraw its frame, which works with any medium.
    */
    [self setHighlighted:shouldHighlight];
    [aView setNeedsDisplayInRect:aFrame];
}

/*!
    Returns the colour of the selection highlight of the cell. CPCell
    returns +[CPColor selectedControlColor].
*/
- (CPColor)highlightColorWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    return [CPColor selectedControlColor];
}

/*!
    Recalculates the geometry of the cell. CPCell does nothing.
*/
- (void)calcDrawInfo:(CGRect)aRect
{
}

- (CPArray)draggingImageComponentsWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    return [];
}

@end
