/*
 *  CPCell+KeyboardUI.j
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
    2026-12-08: Cappuccino does not define CPFocusRingType (default 0,
    none 1, exterior 2). Integers stand in for it. Reason: the type belongs
    to CPView, not to CPCell; it is added there, and the integers keep the
    same values.
*/

@implementation CPCell (KeyboardUI)

// MARK: - First responder

/*!
    Returns YES if the cell can become first responder now: it is enabled
    and does not refuse first responder status.
*/
- (BOOL)acceptsFirstResponder
{
    return [self isEnabled] && ![self refusesFirstResponder];
}

/*!
    Returns YES if the cell refuses first responder status.
*/
- (BOOL)refusesFirstResponder
{
    return _refusesFirstResponder;
}

/*!
    Sets whether the cell refuses first responder status.
*/
- (void)setRefusesFirstResponder:(BOOL)shouldRefuse
{
    _refusesFirstResponder = !!shouldRefuse;
}

/*!
    Returns YES if the cell shows that it is first responder. CPCell draws
    no indicator; subclasses use this value to decide whether to draw one.
*/
- (BOOL)showsFirstResponder
{
    return _showsFirstResponder;
}

/*!
    Sets whether the cell shows that it is first responder.
*/
- (void)setShowsFirstResponder:(BOOL)shouldShow
{
    _showsFirstResponder = !!shouldShow;
}

// MARK: - Focus ring

/*!
    Returns the focus ring type that a new cell of the class gets: 0, the
    default type.
*/
+ (CPInteger)defaultFocusRingType
{
    return 0;
}

/*!
    Returns the focus ring type of the cell.
*/
- (CPInteger)focusRingType
{
    return _focusRingType;
}

/*!
    Sets the focus ring type of the cell.
*/
- (void)setFocusRingType:(CPInteger)aType
{
    _focusRingType = aType;
}

/*!
    Returns the bounds of the focus ring mask in the coordinates of the
    view. CPCell returns an empty rectangle; a subclass that draws a focus
    ring overrides this.
*/
- (CGRect)focusRingMaskBoundsForFrame:(CGRect)cellFrame inView:(CPView)aView
{
    return CGRectMakeZero();
}

/*!
    Draws the focus ring mask of the cell. CPCell does nothing.
*/
- (void)drawFocusRingMaskWithFrame:(CGRect)cellFrame inView:(CPView)aView
{
}

@end
