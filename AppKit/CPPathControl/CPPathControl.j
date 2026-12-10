/*
 *  CPPathControl.j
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


@import "CPControl.j"
@import "CPPathControl_Constants.j"
@import "CPPathControlItem.j"
@import "CPPathComponentCell.j"
@import "CPPathCell.j"

@class CPAttributedString
@class CPColor
@class CPMenu
@class CPURL

/*!
    @ingroup appkit
    @class CPPathControl

    A control that shows a path, such as the location of a file or of an
    item in a hierarchy, as a row of components, each with an image and a
    title. A click on a component sends the action, with -clickedPathItem
    that component; the application decides what the click means. In the
    pop-up style the control shows the last component and offers the whole
    path in a menu.

    CPPathControl is a facade over its cell, a CPPathCell, as canonical
    AppKit's NSPathControl is over NSPathCell.
*/
/*
    2026-12-10: The defaults are canonical AppKit's (macOS 27.3, by probe):
    the standard style, editable, no allowed types, no placeholder, no
    background colour, no items, no URL, no menu.
*/
@implementation CPPathControl : CPControl
{
}

/*!
    Returns the class of the cell that a new path control uses: CPPathCell.
*/
+ (Class)cellClass
{
    return [CPPathCell class];
}

+ (CPString)defaultThemeClass
{
    return @"path-control";
}

// MARK: - Path

/*!
    Returns the URL of the path, which is also the control's object value,
    or nil.
*/
- (CPURL)URL
{
    return nil;
}

/*!
    Sets the path to the components of aURL, replacing the items with one
    for each component.
*/
- (void)setURL:(CPURL)aURL
{
}

/*!
    Returns the items the control shows, one for each component of the
    path. The array is a copy; the items in it are the control's own, and a
    change to one shows in the control.
*/
- (CPArray)pathItems
{
    return [];
}

/*!
    Sets the items the control shows. The control keeps a copy of the array
    and the items themselves. It does not change the URL.
*/
- (void)setPathItems:(CPArray)someItems
{
}

/*!
    Returns the item that was clicked, or nil. It is valid while the action
    or the double action is sent.
*/
- (CPPathControlItem)clickedPathItem
{
    return nil;
}

// MARK: - Style and behaviour

/*!
    Returns how the control shows its path. The default is
    CPPathStyleStandard.
*/
- (CPPathStyle)pathStyle
{
    return CPPathStyleStandard;
}

- (void)setPathStyle:(CPPathStyle)aStyle
{
}

/*!
    Returns YES if a drop, or a choice in the pop-up style's menu, can
    change the path. The default is YES.
*/
- (BOOL)isEditable
{
    return YES;
}

- (void)setEditable:(BOOL)shouldBeEditable
{
}

/*!
    Returns the file types that may be dropped while the control is
    editable, or nil for every type.
*/
- (CPArray)allowedTypes
{
    return nil;
}

- (void)setAllowedTypes:(CPArray)someTypes
{
}

/*!
    Returns the action sent when a component is double-clicked.
*/
- (SEL)doubleAction
{
    return nil;
}

- (void)setDoubleAction:(SEL)anAction
{
}

/*!
    Returns the delegate of the control.
*/
- (id <CPPathControlDelegate>)delegate
{
    return nil;
}

- (void)setDelegate:(id <CPPathControlDelegate>)aDelegate
{
}

/*!
    Sets which drag operations a component dragged out of the control
    allows, within the application (isLocal YES) or outside it. Canonical
    AppKit allows every operation within the application and none outside.
*/
- (void)setDraggingSourceOperationMask:(CPDragOperation)aMask forLocal:(BOOL)isLocal
{
}

// MARK: - Appearance

/*!
    Returns the colour drawn behind the path, or nil for none.
*/
- (CPColor)backgroundColor
{
    return nil;
}

- (void)setBackgroundColor:(CPColor)aColor
{
}

/*!
    Returns the text shown while the path has no components.
*/
- (CPString)placeholderString
{
    return nil;
}

- (void)setPlaceholderString:(CPString)aString
{
}

/*!
    Returns the attributed text shown while the path has no components.
*/
- (CPAttributedString)placeholderAttributedString
{
    return nil;
}

- (void)setPlaceholderAttributedString:(CPAttributedString)anAttributedString
{
}

/*!
    Returns the menu of the pop-up style, or nil.
*/
- (CPMenu)menu
{
    return nil;
}

- (void)setMenu:(CPMenu)aMenu
{
}

@end

/*
    Canonical AppKit deprecated these in 10.14 in favour of the items; they
    are kept for compatibility.
*/
@implementation CPPathControl (CPDeprecated)

/*!
    Returns the component cell that was clicked, or nil. Deprecated: use
    -clickedPathItem.
*/
- (CPPathComponentCell)clickedPathComponentCell
{
    return nil;
}

/*!
    Returns the component cells. Deprecated: use -pathItems.
*/
- (CPArray)pathComponentCells
{
    return [];
}

/*!
    Sets the component cells. Deprecated: use -setPathItems:.
*/
- (void)setPathComponentCells:(CPArray)someCells
{
}

@end
