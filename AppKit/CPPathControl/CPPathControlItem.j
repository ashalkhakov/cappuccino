/*
 *  CPPathControlItem.j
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

@import "CPPathComponentCell.j"

@class CPAttributedString
@class CPImage
@class CPURL

/*!
    @ingroup appkit
    @class CPPathControlItem

    One component of the path a path control shows: its title, its image,
    and the URL of the path up to it. Canonical AppKit asks that the class
    is not subclassed.
*/
/*
    2026-12-10: An item is a view onto a component cell, as in canonical
    AppKit (macOS 27.3, by probe): a new item's title is "Field", the value
    of a new component cell; the title and the attributed title are the
    cell's string and attributed string values, so setting either sets the
    other; and a change to the item shows in the control, and a change to
    the cell shows in the item.
*/
@implementation CPPathControlItem : CPObject
{
    CPPathComponentCell _componentCell;
}

/*
    Returns the item for aCell: the one the cell already has, or a new one
    that becomes the cell's item.
*/
+ (CPPathControlItem)_itemForPathComponentCell:(CPPathComponentCell)aCell
{
    return aCell._pathItem || [[self alloc] _initWithPathComponentCell:aCell];
}

- (id)init
{
    return [self _initWithPathComponentCell:[[CPPathComponentCell alloc] init]];
}

- (id)_initWithPathComponentCell:(CPPathComponentCell)aCell
{
    self = [super init];

    if (self)
    {
        _componentCell = aCell;
        aCell._pathItem = self;
    }

    return self;
}

/*
    The component cell behind the item.
*/
- (CPPathComponentCell)_pathComponentCell
{
    return _componentCell;
}

/*!
    Returns the title of the component.
*/
- (CPString)title
{
    return [_componentCell stringValue];
}

- (void)setTitle:(CPString)aTitle
{
    [_componentCell setStringValue:aTitle];
    [_componentCell _updateControlView];
}

/*!
    Returns the title of the component with its attributes.
*/
- (CPAttributedString)attributedTitle
{
    return [_componentCell attributedStringValue];
}

- (void)setAttributedTitle:(CPAttributedString)anAttributedTitle
{
    [_componentCell setAttributedStringValue:anAttributedTitle];
    [_componentCell _updateControlView];
}

/*!
    Returns the image shown before the title, or nil.
*/
- (CPImage)image
{
    return [_componentCell image];
}

- (void)setImage:(CPImage)anImage
{
    [_componentCell setImage:anImage];
}

/*!
    Returns the URL of the path from its beginning up to this component,
    or nil for a component that was not made from a URL.
*/
- (CPURL)URL
{
    return [_componentCell URL];
}

@end

var CPPathControlItemCellKey = @"CPPathControlItemCellKey";

@implementation CPPathControlItem (CPCoding)

- (id)initWithCoder:(CPCoder)aCoder
{
    return [self _initWithPathComponentCell:[aCoder decodeObjectForKey:CPPathControlItemCellKey] || [[CPPathComponentCell alloc] init]];
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    [aCoder encodeObject:_componentCell forKey:CPPathControlItemCellKey];
}

@end
