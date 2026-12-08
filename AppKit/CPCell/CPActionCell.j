/*
 *  CPActionCell.j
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

@import "CPCell.j"

/*
    2026-12-08: Skeleton. Each method of the canonical NSActionCell API is
    declared and does nothing. Implementation follows.
*/

/*!
    @ingroup appkit
    @class CPActionCell

    A cell that displays text or an image, supplies the target and action
    that its control uses, and tracks the mouse: it highlights its area
    and sends its action to its target as the cursor moves.

    The control view of an action cell is the view in which the cell was
    last drawn. It is not a fixed owner.
*/
@implementation CPActionCell : CPCell
{
}

// MARK: - Target and action

- (id)target
{
    return nil;
}

- (void)setTarget:(id)aTarget
{
}

- (SEL)action
{
    return nil;
}

- (void)setAction:(SEL)anAction
{
}

- (CPInteger)tag
{
    return 0;
}

- (void)setTag:(CPInteger)aTag
{
}

// MARK: - Control view

- (CPView)controlView
{
    return nil;
}

- (void)setControlView:(CPView)aView
{
}

@end

// MARK: - Coding

@implementation CPActionCell (CPCoding)

- (id)initWithCoder:(CPCoder)aCoder
{
    return [super initWithCoder:aCoder];
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    [super encodeWithCoder:aCoder];
}

@end
