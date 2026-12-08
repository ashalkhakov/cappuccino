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

@import "CPCellCore.j"

@class CPAttributedString

@implementation CPCell (Value)

- (id)objectValue
{
    return nil;
}

- (void)setObjectValue:(id)anObject
{
}

- (BOOL)hasValidObjectValue
{
    return NO;
}

- (CPString)stringValue
{
    return @"";
}

- (void)setStringValue:(CPString)aString
{
}

- (int)intValue
{
    return 0;
}

- (void)setIntValue:(int)aValue
{
}

- (CPInteger)integerValue
{
    return 0;
}

- (void)setIntegerValue:(CPInteger)aValue
{
}

- (float)floatValue
{
    return 0.0;
}

- (void)setFloatValue:(float)aValue
{
}

- (double)doubleValue
{
    return 0.0;
}

- (void)setDoubleValue:(double)aValue
{
}

- (CPAttributedString)attributedStringValue
{
    return nil;
}

- (void)setAttributedStringValue:(CPAttributedString)anAttributedString
{
}

- (CPComparisonResult)compare:(id)otherCell
{
    return CPOrderedSame;
}

- (void)takeIntValueFrom:(id)sender
{
}

- (void)takeIntegerValueFrom:(id)sender
{
}

- (void)takeFloatValueFrom:(id)sender
{
}

- (void)takeDoubleValueFrom:(id)sender
{
}

- (void)takeStringValueFrom:(id)sender
{
}

- (void)takeObjectValueFrom:(id)sender
{
}

- (CPFormatter)formatter
{
    return nil;
}

- (void)setFormatter:(CPFormatter)aFormatter
{
}

- (id)representedObject
{
    return nil;
}

- (void)setRepresentedObject:(id)anObject
{
}

@end
