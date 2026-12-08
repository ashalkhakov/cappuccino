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

/*
    2026-12-08: Cappuccino does not define CPUserInterfaceLayoutDirection
    (left to right 0, right to left 1). Integers stand in for it. Reason:
    the type belongs to the view and application classes, not to CPCell;
    it is added there, and the integers keep the same values.
*/

@implementation CPCell (Text)

// MARK: - Alignment and font

/*!
    Returns the alignment of the text of the cell: the alignment set on the
    cell, or the theme value of the view, or CPNaturalTextAlignment.
*/
- (CPTextAlignment)alignment
{
    if (_alignment !== nil)
        return _alignment;

    var themeValue = [self _themeValueForAttribute:@"alignment" inView:[self _themeView]];

    return themeValue !== nil ? themeValue : CPNaturalTextAlignment;
}

/*!
    Sets the alignment of the text of the cell.
*/
- (void)setAlignment:(CPTextAlignment)anAlignment
{
    _alignment = anAlignment;
}

/*!
    Returns the font of the cell, or nil if the cell is not a text cell: the
    font set on the cell, or the theme font of the view, or the system font
    at the default size.
*/
- (CPFont)font
{
    if (_type !== CPTextCellType)
        return nil;

    /*
        2026-12-08: The default is the system font at the default size, not
        the size for the control size: Apple documents that a text cell gets
        "the system font at the default size", and that a change of control
        size does not change the font.
    */
    return _font
        || [self _themeValueForAttribute:@"font" inView:[self _themeView]]
        || [CPFont systemFontOfSize:[CPFont systemFontSize]];
}

/*!
    Sets the font of the cell, and makes the cell a text cell if it is not
    one.
*/
- (void)setFont:(CPFont)aFont
{
    if (_type !== CPTextCellType)
        [self setType:CPTextCellType];

    _font = aFont;
}

// MARK: - Line breaks and wrapping

/*!
    Returns the line break mode of the text of the cell: the mode set on
    the cell, or the theme value of the view, or CPLineBreakByWordWrapping.
*/
- (CPLineBreakMode)lineBreakMode
{
    if (_lineBreakMode !== nil)
        return _lineBreakMode;

    var themeValue = [self _themeValueForAttribute:@"line-break-mode" inView:[self _themeView]];

    /*
        2026-12-08: Apple documents no default line break mode for NSCell.
        GNUstep uses word wrapping; not verified against AppKit. It agrees
        with -isScrollable: a cell that does not scroll wraps.
    */
    return themeValue !== nil ? themeValue : CPLineBreakByWordWrapping;
}

/*!
    Sets the line break mode of the text of the cell.
*/
- (void)setLineBreakMode:(CPLineBreakMode)aMode
{
    _lineBreakMode = aMode;
}

/*!
    Returns YES if the line break mode wraps by word or by character.
*/
- (BOOL)wraps
{
    var mode = [self lineBreakMode];

    return mode === CPLineBreakByWordWrapping || mode === CPLineBreakByCharWrapping;
}

/*!
    Sets whether the cell wraps its text. YES sets the line break mode to
    CPLineBreakByWordWrapping and makes the cell not scrollable. NO sets a
    wrapping line break mode to CPLineBreakByClipping.
*/
- (void)setWraps:(BOOL)shouldWrap
{
    if (shouldWrap)
    {
        _lineBreakMode = CPLineBreakByWordWrapping;
        _isScrollable = NO;
    }
    /*
        2026-12-08: Apple documents only the YES case. NO keeps a truncating
        line break mode, because truncation does not wrap; it changes only a
        wrapping mode, to clipping, as GNUstep does.
    */
    else if ([self wraps])
        _lineBreakMode = CPLineBreakByClipping;
}

/*!
    Returns YES if the cell truncates the last visible line of text that
    does not fit, and adds an ellipsis. It has an effect only with a
    wrapping line break mode.
*/
- (BOOL)truncatesLastVisibleLine
{
    return _truncatesLastVisibleLine;
}

/*!
    Sets whether the cell truncates the last visible line of text that does
    not fit.
*/
- (void)setTruncatesLastVisibleLine:(BOOL)shouldTruncate
{
    _truncatesLastVisibleLine = !!shouldTruncate;
}

/*!
    Returns YES if the cell lays out and draws its text on one line.
*/
- (BOOL)usesSingleLineMode
{
    return _usesSingleLineMode;
}

/*!
    Sets whether the cell lays out and draws its text on one line. A cell in
    single line mode ignores -wraps and treats a wrapping line break mode as
    CPLineBreakByClipping.
*/
- (void)setUsesSingleLineMode:(BOOL)shouldUseSingleLineMode
{
    _usesSingleLineMode = !!shouldUseSingleLineMode;
}

// MARK: - Direction

/*!
    Returns the base writing direction of the text of the cell. The default
    is CPWritingDirectionNatural.
*/
- (CPWritingDirection)baseWritingDirection
{
    return _baseWritingDirection;
}

/*!
    Sets the base writing direction of the text of the cell.
*/
- (void)setBaseWritingDirection:(CPWritingDirection)aDirection
{
    _baseWritingDirection = aDirection;
}

/*!
    Returns the layout direction of the components of the cell: 0 for left
    to right, 1 for right to left.
*/
- (CPInteger)userInterfaceLayoutDirection
{
    return _userInterfaceLayoutDirection;
}

/*!
    Sets the layout direction of the components of the cell.
*/
- (void)setUserInterfaceLayoutDirection:(CPInteger)aDirection
{
    _userInterfaceLayoutDirection = aDirection;
}

// MARK: - Rich text

/*!
    Returns YES if the user can change the font and other attributes of the
    text of the cell.
*/
- (BOOL)allowsEditingTextAttributes
{
    return _allowsEditingTextAttributes;
}

/*!
    Sets whether the user can change the attributes of the text of the
    cell. NO also stops the cell from importing graphics.
*/
- (void)setAllowsEditingTextAttributes:(BOOL)shouldAllow
{
    _allowsEditingTextAttributes = !!shouldAllow;

    if (!_allowsEditingTextAttributes)
        _importsGraphics = NO;
}

/*!
    Returns YES if the cell can import images into its text.
*/
- (BOOL)importsGraphics
{
    return _importsGraphics;
}

/*!
    Sets whether the cell can import images into its text. YES also lets
    the user change the attributes of the text.
*/
- (void)setImportsGraphics:(BOOL)shouldImport
{
    _importsGraphics = !!shouldImport;

    /*
        2026-12-08: Apple documents that a cell that cannot edit text
        attributes cannot import graphics. The reverse follows: a cell that
        imports graphics must allow attribute editing. GNUstep does the
        same.
    */
    if (_importsGraphics)
        _allowsEditingTextAttributes = YES;
}

@end
