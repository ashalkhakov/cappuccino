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

@implementation CPCell (KeyboardUI)

- (BOOL)acceptsFirstResponder
{
    return NO;
}

- (BOOL)refusesFirstResponder
{
    return NO;
}

- (void)setRefusesFirstResponder:(BOOL)shouldRefuse
{
}

- (BOOL)showsFirstResponder
{
    return NO;
}

- (void)setShowsFirstResponder:(BOOL)shouldShow
{
}

/*
    2026-12-08: Cappuccino does not define CPFocusRingType (default 0,
    none 1, exterior 2). Integers stand in for it.
*/
+ (CPInteger)defaultFocusRingType
{
    return 0;
}

- (CPInteger)focusRingType
{
    return 0;
}

- (void)setFocusRingType:(CPInteger)aType
{
}

- (CGRect)focusRingMaskBoundsForFrame:(CGRect)cellFrame inView:(CPView)aView
{
    return CGRectMakeZero();
}

- (void)drawFocusRingMaskWithFrame:(CGRect)cellFrame inView:(CPView)aView
{
}

@end
