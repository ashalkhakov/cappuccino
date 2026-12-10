/*
 *  CPPathCell.j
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

@import "CPActionCell.j"
@import "CPPathControl_Constants.j"
@import "CPPathComponentCell.j"

@class CPAttributedString
@class CPColor
@class CPEvent
@class CPURL

/*!
    @ingroup appkit
    @class CPPathCell

    The cell of a path control. It keeps a path component cell for each
    component of the path, and draws and tracks them in the standard or the
    pop-up style.
*/
/*
    2026-12-10: The defaults are canonical AppKit's (macOS 27.3, by probe):
    the standard style, no allowed types (all are allowed), no background
    colour (the light blue that Apple's header describes is no longer
    drawn), no placeholder, no components; the action is sent on the
    release, CPCell's default.
*/
@implementation CPPathCell : CPActionCell
{
}

/*!
    Returns the class of the component cells that the cell makes for a
    path. A subclass returns its own component cell class.
*/
+ (Class)pathComponentCellClass
{
    return [CPPathComponentCell class];
}

// MARK: - Style and path

/*!
    Returns how the cell shows its path. The default is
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
    Returns the URL of the path, or nil.
*/
- (CPURL)URL
{
    return nil;
}

/*!
    Sets the path to the components of aURL, one component cell for each.
*/
- (void)setURL:(CPURL)aURL
{
}

/*!
    Returns the file types that may be dropped on the cell while it is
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
    Returns the delegate of the cell.
*/
- (id <CPPathCellDelegate>)delegate
{
    return nil;
}

- (void)setDelegate:(id <CPPathCellDelegate>)aDelegate
{
}

// MARK: - Component cells

/*!
    Returns the component cells, one for each component of the path.
*/
- (CPArray)pathComponentCells
{
    return [];
}

- (void)setPathComponentCells:(CPArray)someCells
{
}

/*!
    Returns the rectangle of aCell within aFrame of aView, or a zero
    rectangle if the cell is not one of the components or is not visible.
*/
- (CGRect)rectOfPathComponentCell:(CPPathComponentCell)aCell withFrame:(CGRect)aFrame inView:(CPView)aView
{
    return CGRectMakeZero();
}

/*!
    Returns the component cell at aPoint within aFrame of aView, or nil.
*/
- (CPPathComponentCell)pathComponentCellAtPoint:(CGPoint)aPoint withFrame:(CGRect)aFrame inView:(CPView)aView
{
    return nil;
}

/*!
    Returns the component cell that was clicked, or nil. It is valid while
    the action or the double action is sent.
*/
- (CPPathComponentCell)clickedPathComponentCell
{
    return nil;
}

// MARK: - Pointer

/*!
    Expands the shortened component under the pointer. The control calls
    this from a tracking area over each component.
*/
- (void)mouseEntered:(CPEvent)anEvent withFrame:(CGRect)aFrame inView:(CPView)aView
{
}

/*!
    Ends the expansion of the component that the pointer left.
*/
- (void)mouseExited:(CPEvent)anEvent withFrame:(CGRect)aFrame inView:(CPView)aView
{
}

// MARK: - Actions and appearance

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

@end
