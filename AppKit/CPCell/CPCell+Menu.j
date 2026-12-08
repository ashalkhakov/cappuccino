/*
 *  CPCell+Menu.j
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

@class CPMenu

@implementation CPCell (Menu)

/*!
    Returns the menu that a new cell of the class gets. CPCell returns nil.
*/
+ (CPMenu)defaultMenu
{
    return nil;
}

/*!
    Returns the contextual menu of the cell.
*/
- (CPMenu)menu
{
    return _menu;
}

/*!
    Sets the contextual menu of the cell.
*/
- (void)setMenu:(CPMenu)aMenu
{
    _menu = aMenu;
}

/*!
    Returns the menu for an event in the cell. CPCell returns -menu.
    Subclasses can return a menu that depends on the event and on the area
    of the cell where it occurs.
*/
- (CPMenu)menuForEvent:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView
{
    return [self menu];
}

@end
