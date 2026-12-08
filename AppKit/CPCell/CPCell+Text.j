/*
 *  CPCell+Text.j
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

@class CPFont

@implementation CPCell (Text)

- (CPTextAlignment)alignment
{
    return CPNaturalTextAlignment;
}

- (void)setAlignment:(CPTextAlignment)anAlignment
{
}

- (CPFont)font
{
    return nil;
}

- (void)setFont:(CPFont)aFont
{
}

- (CPLineBreakMode)lineBreakMode
{
    return CPLineBreakByWordWrapping;
}

- (void)setLineBreakMode:(CPLineBreakMode)aMode
{
}

- (BOOL)wraps
{
    return YES;
}

- (void)setWraps:(BOOL)shouldWrap
{
}

- (BOOL)truncatesLastVisibleLine
{
    return NO;
}

- (void)setTruncatesLastVisibleLine:(BOOL)shouldTruncate
{
}

- (BOOL)usesSingleLineMode
{
    return NO;
}

- (void)setUsesSingleLineMode:(BOOL)shouldUseSingleLineMode
{
}

- (CPWritingDirection)baseWritingDirection
{
    return CPWritingDirectionNatural;
}

- (void)setBaseWritingDirection:(CPWritingDirection)aDirection
{
}

/*
    2026-12-08: Cappuccino does not define CPUserInterfaceLayoutDirection
    (left to right 0, right to left 1). Integers stand in for it.
*/
- (CPInteger)userInterfaceLayoutDirection
{
    return 0;
}

- (void)setUserInterfaceLayoutDirection:(CPInteger)aDirection
{
}

- (BOOL)allowsEditingTextAttributes
{
    return NO;
}

- (void)setAllowsEditingTextAttributes:(BOOL)shouldAllow
{
}

- (BOOL)importsGraphics
{
    return NO;
}

- (void)setImportsGraphics:(BOOL)shouldImport
{
}

- (BOOL)allowsUndo
{
    return NO;
}

- (void)setAllowsUndo:(BOOL)shouldAllowUndo
{
}

@end
