/*
 *  CPCell+Attributes.j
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

@class CPImage

@implementation CPCell (Attributes)

- (CPInteger)cellAttribute:(CPCellAttribute)anAttribute
{
    return 0;
}

- (void)setCellAttribute:(CPCellAttribute)anAttribute to:(CPInteger)aValue
{
}

- (BOOL)isEnabled
{
    return YES;
}

- (void)setEnabled:(BOOL)shouldBeEnabled
{
}

- (BOOL)isEditable
{
    return NO;
}

- (void)setEditable:(BOOL)shouldBeEditable
{
}

- (BOOL)isSelectable
{
    return NO;
}

- (void)setSelectable:(BOOL)shouldBeSelectable
{
}

- (BOOL)isScrollable
{
    return NO;
}

- (void)setScrollable:(BOOL)shouldBeScrollable
{
}

- (BOOL)isBordered
{
    return NO;
}

- (void)setBordered:(BOOL)shouldBeBordered
{
}

- (BOOL)isBezeled
{
    return NO;
}

- (void)setBezeled:(BOOL)shouldBeBezeled
{
}

- (BOOL)isOpaque
{
    return NO;
}

- (BOOL)isHighlighted
{
    return NO;
}

- (void)setHighlighted:(BOOL)shouldBeHighlighted
{
}

- (CPString)title
{
    return @"";
}

- (void)setTitle:(CPString)aTitle
{
}

- (CPImage)image
{
    return nil;
}

- (void)setImage:(CPImage)anImage
{
}

- (CPControlSize)controlSize
{
    return CPRegularControlSize;
}

- (void)setControlSize:(CPControlSize)aSize
{
}

- (CPBackgroundStyle)backgroundStyle
{
    return CPBackgroundStyleNormal;
}

- (void)setBackgroundStyle:(CPBackgroundStyle)aStyle
{
}

- (CPBackgroundStyle)interiorBackgroundStyle
{
    return CPBackgroundStyleNormal;
}

- (CPString)keyEquivalent
{
    return @"";
}

- (CPString)identifier
{
    return nil;
}

- (void)setIdentifier:(CPString)anIdentifier
{
}

@end
