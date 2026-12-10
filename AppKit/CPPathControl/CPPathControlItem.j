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
@implementation CPPathControlItem : CPObject
{
}

/*!
    Returns the title of the component.
*/
- (CPString)title
{
    return nil;
}

- (void)setTitle:(CPString)aTitle
{
}

/*!
    Returns the title of the component with its attributes.
*/
- (CPAttributedString)attributedTitle
{
    return nil;
}

- (void)setAttributedTitle:(CPAttributedString)anAttributedTitle
{
}

/*!
    Returns the image shown before the title, or nil.
*/
- (CPImage)image
{
    return nil;
}

- (void)setImage:(CPImage)anImage
{
}

/*!
    Returns the URL of the path from its beginning up to this component,
    or nil for a component that was not made from a URL.
*/
- (CPURL)URL
{
    return nil;
}

@end
