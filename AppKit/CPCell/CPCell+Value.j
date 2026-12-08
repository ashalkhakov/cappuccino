/*
 *  CPCell+Value.j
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

@import <Foundation/CPAttributedString.j>

@import "CPCellCore.j"
@import "CPParagraphStyle.j"

/*
    A cell keeps two forms of its value. _objectValue is the object.
    _contents is the text that the cell shows: a CPString or a
    CPAttributedString. Without a formatter, _contents comes from the
    object. With a formatter, the formatter makes _contents from the object,
    or the object from the string that the cell is given. A formatter that
    rejects a value makes the object value invalid; -objectValue then
    returns nil and -stringValue returns the rejected text.
*/

/*
    Returns n, or 0 if n is not a number.
*/
function _CPCellNumber(n)
{
    return (typeof n === "number" && !isNaN(n)) ? n : 0;
}

@implementation CPCell (Value)

// MARK: - Object value

/*!
    Returns the value of the cell, or nil if the cell has no value or its
    value is not valid.
*/
- (id)objectValue
{
    return _hasValidObjectValue ? _objectValue : nil;
}

/*!
    Sets the value of the cell. With a formatter, the value is valid only
    if the formatter can make a string from it.
*/
- (void)setObjectValue:(id)anObject
{
    _objectValue = anObject;

    if (_formatter)
    {
        var string = [_formatter stringForObjectValue:anObject];

        _hasValidObjectValue = (string !== nil && string !== undefined);
        _contents = _hasValidObjectValue ? string : nil;

        return;
    }

    _hasValidObjectValue = YES;

    if (anObject === nil || anObject === undefined)
        _contents = nil;
    else if (anObject.isa && [anObject isKindOfClass:CPString])
        _contents = anObject;
    else if (anObject.isa && [anObject isKindOfClass:CPAttributedString])
        _contents = anObject;
    else if (anObject.isa && [anObject respondsToSelector:@selector(attributedStringValue)])
        _contents = [anObject attributedStringValue];
    else if (anObject.isa && [anObject respondsToSelector:@selector(stringValue)])
        _contents = [anObject stringValue];
    else if (anObject.isa)
        _contents = [anObject description];
    else
        _contents = String(anObject);
}

/*!
    Returns YES unless the formatter of the cell rejected its value.
*/
- (BOOL)hasValidObjectValue
{
    return _hasValidObjectValue;
}

// MARK: - String value

/*!
    Returns the text of the cell, or an empty string.
*/
- (CPString)stringValue
{
    if (_contents === nil || _contents === undefined)
        return @"";

    if (_contents.isa && [_contents isKindOfClass:CPAttributedString])
        return [_contents string];

    return _contents;
}

/*!
    Sets the value of the cell from a string, and makes the cell a text
    cell if it is not one. With a formatter, the formatter makes the object
    value from the string; if it cannot, the value becomes invalid and the
    cell keeps the string.
*/
- (void)setStringValue:(CPString)aString
{
    if (aString === nil || aString === undefined)
        aString = @"";

    if (_type !== CPTextCellType)
        [self setType:CPTextCellType];

    if (!_formatter)
    {
        [self setObjectValue:aString];
        return;
    }

    var object = nil;

    if ([_formatter getObjectValue:@ref(object) forString:aString errorDescription:nil])
        [self setObjectValue:object];
    else
    {
        _objectValue = nil;
        _contents = aString;
        _hasValidObjectValue = NO;
    }
}

// MARK: - Attributed string value

/*!
    Returns the value of the cell as an attributed string. A cell without
    an attributed string of its own builds one from its string value, with
    its font, its alignment, line break mode and writing direction in a
    paragraph style, and a text colour that shows whether it is enabled.
*/
- (CPAttributedString)attributedStringValue
{
    if (_formatter && _hasValidObjectValue && [_formatter respondsToSelector:@selector(attributedStringForObjectValue:withDefaultAttributes:)])
    {
        var formatted = [_formatter attributedStringForObjectValue:_objectValue withDefaultAttributes:[self _textAttributes]];

        if (formatted)
            return formatted;
    }

    if (_contents && _contents.isa && [_contents isKindOfClass:CPAttributedString])
        return _contents;

    return [[CPAttributedString alloc] initWithString:[self stringValue] attributes:[self _textAttributes]];
}

/*!
    Sets the value of the cell from an attributed string, and makes the
    cell a text cell if it is not one. With a formatter, the formatter makes
    the object value from the string; if it cannot, the value becomes
    invalid and the cell keeps the attributed string.
*/
- (void)setAttributedStringValue:(CPAttributedString)anAttributedString
{
    if (_type !== CPTextCellType)
        [self setType:CPTextCellType];

    if (!_formatter)
    {
        [self setObjectValue:anAttributedString];
        return;
    }

    var object = nil;

    if ([_formatter getObjectValue:@ref(object) forString:[anAttributedString string] errorDescription:nil])
        [self setObjectValue:object];
    else
    {
        _objectValue = nil;
        _contents = anAttributedString;
        _hasValidObjectValue = NO;
    }
}

/*
    The attributes of the text that the cell shows.
*/
- (CPDictionary)_textAttributes
{
    var attributes = @{},
        paragraphStyle = [[CPParagraphStyle defaultParagraphStyle] mutableCopy];

    [paragraphStyle setAlignment:[self alignment]];
    [paragraphStyle setLineBreakMode:[self lineBreakMode]];
    [paragraphStyle setBaseWritingDirection:_baseWritingDirection];

    [attributes setObject:paragraphStyle forKey:CPParagraphStyleAttributeName];
    /*
        2026-12-08: Apple documents that the attributes include the font,
        the alignment and whether the cell is enabled. The text colour
        shows whether it is enabled, as Apple's text of a disabled cell is
        grey. The line break mode and writing direction complete the
        paragraph style, so the string draws as the cell does.
    */
    [attributes setObject:(_isEnabled ? [CPColor controlTextColor] : [CPColor disabledControlTextColor]) forKey:CPForegroundColorAttributeName];

    var font = [self font];

    if (font)
        [attributes setObject:font forKey:CPFontAttributeName];

    return attributes;
}

// MARK: - Numeric values

/*!
    Returns the value of the cell as a double, or 0 if the cell is not a
    text cell or its value cannot be read as a number.
*/
- (double)doubleValue
{
    /*
        2026-12-08: Apple documents that the numeric values are 0 if the
        cell is not a text cell, even when its object value is a number.
    */
    if (_type !== CPTextCellType)
        return 0.0;

    var object = [self objectValue];

    if (typeof object === "number")
        return _CPCellNumber(object);

    if (object && object.isa && ![object isKindOfClass:CPString] && [object respondsToSelector:@selector(doubleValue)])
        return _CPCellNumber([object doubleValue]);

    return _CPCellNumber(parseFloat([self stringValue]));
}

/*!
    Sets the value of the cell to a double.
*/
- (void)setDoubleValue:(double)aValue
{
    [self setObjectValue:aValue];
}

/*!
    Returns the value of the cell as a float, or 0 if the cell is not a
    text cell or its value cannot be read as a number.
*/
- (float)floatValue
{
    return [self doubleValue];
}

/*!
    Sets the value of the cell to a float.
*/
- (void)setFloatValue:(float)aValue
{
    [self setObjectValue:aValue];
}

/*!
    Returns the value of the cell as an integer, or 0 if the cell is not a
    text cell or its value cannot be read as a number.
*/
- (CPInteger)integerValue
{
    /*
        2026-12-08: Apple documents that the numeric values are 0 if the
        cell is not a text cell, even when its object value is a number.
    */
    if (_type !== CPTextCellType)
        return 0;

    var object = [self objectValue];

    if (typeof object === "number")
        return Math.trunc(_CPCellNumber(object));

    if (object && object.isa && ![object isKindOfClass:CPString] && [object respondsToSelector:@selector(integerValue)])
        return Math.trunc(_CPCellNumber([object integerValue]));

    return _CPCellNumber(parseInt([self stringValue], 10));
}

/*!
    Sets the value of the cell to an integer. A fraction is discarded.
*/
- (void)setIntegerValue:(CPInteger)aValue
{
    [self setObjectValue:Math.trunc(_CPCellNumber(aValue))];
}

/*!
    Returns the value of the cell as an integer. Use -integerValue.
*/
- (int)intValue
{
    return [self integerValue];
}

/*!
    Sets the value of the cell to an integer. Use -setIntegerValue:.
*/
- (void)setIntValue:(int)aValue
{
    [self setIntegerValue:aValue];
}

// MARK: - Comparing cells

/*!
    Compares the string values of the receiver and another cell, without
    regard to case.
    @param otherCell a CPCell; any other object raises CPBadComparisonException
*/
- (CPComparisonResult)compare:(id)otherCell
{
    if (!otherCell || !otherCell.isa || ![otherCell isKindOfClass:[CPCell class]])
        [CPException raise:CPBadComparisonException reason:@"-[CPCell compare:] requires a CPCell, not " + [otherCell description]];

    return [[self stringValue] caseInsensitiveCompare:[otherCell stringValue]];
}

// MARK: - Deriving values

/*!
    Sets the value of the cell to the integer value of the sender.
*/
- (void)takeIntValueFrom:(id)sender
{
    [self setIntValue:[sender intValue]];
}

/*!
    Sets the value of the cell to the integer value of the sender.
*/
- (void)takeIntegerValueFrom:(id)sender
{
    [self setIntegerValue:[sender integerValue]];
}

/*!
    Sets the value of the cell to the float value of the sender.
*/
- (void)takeFloatValueFrom:(id)sender
{
    [self setFloatValue:[sender floatValue]];
}

/*!
    Sets the value of the cell to the double value of the sender.
*/
- (void)takeDoubleValueFrom:(id)sender
{
    [self setDoubleValue:[sender doubleValue]];
}

/*!
    Sets the value of the cell to the string value of the sender.
*/
- (void)takeStringValueFrom:(id)sender
{
    [self setStringValue:[sender stringValue]];
}

/*!
    Sets the value of the cell to the object value of the sender.
*/
- (void)takeObjectValueFrom:(id)sender
{
    [self setObjectValue:[sender objectValue]];
}

// MARK: - Formatter

/*!
    Returns the formatter of the cell.
*/
- (CPFormatter)formatter
{
    return _formatter;
}

/*!
    Sets the formatter of the cell. The new formatter tries to format the
    current object value. If it cannot, it tries to read the current text
    as an object value. If it cannot do either, the cell keeps its current
    text and its value becomes invalid.
*/
- (void)setFormatter:(CPFormatter)aFormatter
{
    if (aFormatter === _formatter)
        return;

    var string = [self stringValue],
        object = _hasValidObjectValue ? _objectValue : nil;

    _formatter = aFormatter;

    if (!_formatter)
    {
        [self setObjectValue:(object !== nil && object !== undefined) ? object : string];
        return;
    }

    if (object !== nil && object !== undefined)
    {
        var formatted = [_formatter stringForObjectValue:object];

        if (formatted !== nil && formatted !== undefined)
        {
            [self setObjectValue:object];
            return;
        }
    }

    var parsed = nil;

    if ([_formatter getObjectValue:@ref(parsed) forString:string errorDescription:nil])
        [self setObjectValue:parsed];
    else
    {
        _objectValue = nil;
        _contents = string;
        _hasValidObjectValue = NO;
    }
}

// MARK: - Represented object

/*!
    Returns the object that the cell represents.
*/
- (id)representedObject
{
    return _representedObject;
}

/*!
    Sets the object that the cell represents. A copy of the cell does not
    keep it.
*/
- (void)setRepresentedObject:(id)anObject
{
    _representedObject = anObject;
}

@end
