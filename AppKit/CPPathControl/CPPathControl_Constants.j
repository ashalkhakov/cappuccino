/*
 *  CPPathControl_Constants.j
 *  AppKit
 *
 *  Created by David Richardson on 2026-12-10.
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

@import <Foundation/CPObject.j>

@class CPDraggingInfo
@class CPMenu
@class CPOpenPanel
@class CPPasteboard
@class CPPathCell
@class CPPathComponentCell
@class CPPathControl
@class CPPathControlItem

/*
    The constants and protocols of the path control family, shared by
    CPPathControl and CPPathCell without circular imports.
*/

/*!
    How a path control shows its path.
    - CPPathStyleStandard: every component, each with its image and title,
      the middle ones shortened when the path does not fit.
    - CPPathStylePopUp: the last component only, as a pop-up button; a
      click shows the whole path in a menu.
    - CPPathStyleNavigationBar: kept for compatibility only; canonical
      AppKit deprecated it in 10.7.
*/
@typedef CPPathStyle
CPPathStyleStandard         = 0;
CPPathStyleNavigationBar    = 1;
CPPathStylePopUp            = 2;

/*!
    The optional methods of a path control's delegate: dragging components
    out and dropping onto the control, and customizing the pop-up style's
    menu and open panel.
*/
@protocol CPPathControlDelegate <CPObject>

@optional
- (BOOL)pathControl:(CPPathControl)aPathControl shouldDragItem:(CPPathControlItem)aPathItem withPasteboard:(CPPasteboard)aPasteboard;
- (BOOL)pathControl:(CPPathControl)aPathControl shouldDragPathComponentCell:(CPPathComponentCell)aPathComponentCell withPasteboard:(CPPasteboard)aPasteboard;
- (CPDragOperation)pathControl:(CPPathControl)aPathControl validateDrop:(id <CPDraggingInfo>)anInfo;
- (BOOL)pathControl:(CPPathControl)aPathControl acceptDrop:(id <CPDraggingInfo>)anInfo;
- (void)pathControl:(CPPathControl)aPathControl willDisplayOpenPanel:(CPOpenPanel)anOpenPanel;
- (void)pathControl:(CPPathControl)aPathControl willPopUpMenu:(CPMenu)aMenu;

@end

/*!
    The optional methods of a path cell's delegate, for the pop-up style.
*/
@protocol CPPathCellDelegate <CPObject>

@optional
- (void)pathCell:(CPPathCell)aPathCell willDisplayOpenPanel:(CPOpenPanel)anOpenPanel;
- (void)pathCell:(CPPathCell)aPathCell willPopUpMenu:(CPMenu)aMenu;

@end
