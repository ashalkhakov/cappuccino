/*
 *  CPPathComponentCell.j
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

@import "CPTextFieldCell.j"

@class CPImage
@class CPPathControlItem
@class CPURL

/*!
    @ingroup appkit
    @class CPPathComponentCell

    The cell that draws one component of a path cell's path. Its string
    value is the component's title; it adds the component's image and the
    URL of the path up to it.
*/
/*
    2026-12-10: A path control item is a view onto its component cell, as in
    canonical AppKit (macOS 27.3, by probe): the item's title is the cell's
    string value, so a change to either shows in both. The cell keeps a
    reference to its item, so that the control returns the same item for
    the same cell each time.

    The image is the component's own, kept apart from CPCell's image:
    -[CPCell setImage:] makes a cell an image cell, and a component cell
    stays a text cell that shows its image beside its title.
*/
@implementation CPPathComponentCell : CPTextFieldCell
{
    CPImage             _componentImage;
    CPURL               _URL;
    CPPathControlItem   _pathItem;
}

/*!
    Returns the image shown before the title, or nil.
*/
- (CPImage)image
{
    return _componentImage;
}

- (void)setImage:(CPImage)anImage
{
    _componentImage = anImage;
    [self _updateControlView];
}

/*!
    Returns the URL of the path up to this component, or nil.
*/
- (CPURL)URL
{
    return _URL;
}

- (void)setURL:(CPURL)aURL
{
    _URL = aURL;
}

/*!
    Returns a copy of the cell. The copy has no item of its own yet.
*/
- (id)copy
{
    var copy = [super copy];

    copy._pathItem = nil;

    return copy;
}

@end

var CPPathComponentCellImageKey = @"CPPathComponentCellImageKey",
    CPPathComponentCellURLKey   = @"CPPathComponentCellURLKey";

@implementation CPPathComponentCell (CPCoding)

- (id)initWithCoder:(CPCoder)aCoder
{
    self = [super initWithCoder:aCoder];

    if (self)
    {
        _componentImage = [aCoder decodeObjectForKey:CPPathComponentCellImageKey];
        _URL = [aCoder decodeObjectForKey:CPPathComponentCellURLKey];
    }

    return self;
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    [super encodeWithCoder:aCoder];

    if (_componentImage)
        [aCoder encodeObject:_componentImage forKey:CPPathComponentCellImageKey];

    if (_URL)
        [aCoder encodeObject:_URL forKey:CPPathComponentCellURLKey];
}

@end
