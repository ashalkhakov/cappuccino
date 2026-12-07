/*
 * NSBrowser.j
 * nib2cib
 *
 * Created by Andrew Hankinson.
 * Copyright 2013.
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
@import <AppKit/CPBrowser.j>
@import <AppKit/CPTextField.j>
@import <AppKit/CPColor.j>

@import "NSCell.j"

/*
    The keys and NSBrFlags bits that ibtool writes for an NSBrowser, found by compiling a probe
    xib on 2026-12-07 (four browsers, each differing in one or two attributes):
    - NSBrFlags: 0x4000000 separates columns (always set for a titled browser); 0x80000000
      allows multiple selection; 0x20000 set when empty selection is NOT allowed; 0x10000000
      titled; 0x8000000 takes its title from the previous column (set by default).
    - NSColumnResizingType: 0 none, 1 automatic, 2 user, as CPBrowser's constants.
    - NSNumberOfVisibleColumns: the maximum number of visible columns, always written.
    - NSPreferedColumnWidth: the default column width. NSMinColumnWidth, NSBrowserRowHeight.
    CPBrowser has no column titles yet, so the title bits are not read.
*/
@implementation CPBrowser (NSCoding)

- (id)NS_initWithCoder:(CPCoder)aCoder
{
    if (self = [super NS_initWithCoder:aCoder])
    {
        var flags = [aCoder decodeIntForKey:@"NSBrFlags"];

        /*
            2026-12-07: A browser from a cib drew no column dividers, had no column resizing and
            showed no columns under automatic resizing. This method does not run CPBrowser's
            _init, so the instance variables added for dividers and column resizing were
            undefined when the cib was written, and the browser decoded them as NO and 0. They
            now start at CPBrowser's defaults, then take the nib's values where it has them.
        */
        _separatesColumns = (flags & 0x4000000) ? YES : NO;
        _columnDividers = [];
        _emptyColumns = [];
        _columnResizingType = [aCoder containsValueForKey:@"NSColumnResizingType"] ? [aCoder decodeIntForKey:@"NSColumnResizingType"] : CPBrowserAutoColumnResizing;
        _maxVisibleColumns = [aCoder containsValueForKey:@"NSNumberOfVisibleColumns"] ? [aCoder decodeIntForKey:@"NSNumberOfVisibleColumns"] : 3;

        _defaultColumnWidth = [aCoder containsValueForKey:@"NSPreferedColumnWidth"] ? [aCoder decodeFloatForKey:@"NSPreferedColumnWidth"] : 140.0;

        /*
            2026-12-07: A browser from a cib had an image column 0 points wide. The image width
            was never set, so the cib held null. A nib holds no image width; the browser takes
            CPBrowser's default.
        */
        _imageWidth = 23.0;

        /*
            2026-12-07: Every converted browser allowed multiple selection, and allowed an empty
            selection only when it was titled. The selection settings were read from the title
            bits: 0x08000000, which ibtool sets by default, and 0x10000000.
        */
        _columnWidths = [];
        _allowsEmptySelection     = (flags & 0x20000) ? NO : YES;
        _allowsMultipleSelection  = (flags & 0x80000000) ? YES : NO;
        _minColumnWidth = [aCoder decodeFloatForKey:@"NSMinColumnWidth"];
        _rowHeight = [aCoder decodeFloatForKey:@"NSBrowserRowHeight"];

        /*
            2026-12-07: A browser from a cib drew white text on the selected row of a column
            without focus, on the theme's light grey. The prototype view set white as its own
            text colour for every selected data view, which replaced the theme's colour for a
            row selected without focus. CPBrowser's own prototype view had the same override,
            now removed; the theme gives both colours, so this one sets none either.
        */
        _prototypeView = [[CPTextField alloc] initWithFrame:CGRectMakeZero()];
        [_prototypeView setVerticalAlignment:CPCenterVerticalTextAlignment];
        [_prototypeView setLineBreakMode:CPLineBreakByTruncatingTail];
    }

    return self;
}

@end

@implementation NSBrowser : CPBrowser

- (id)initWithCoder:(CPCoder)aCoder
{
    self = [self NS_initWithCoder:aCoder];

    if (self)
    {
        var cell = [aCoder decodeObjectForKey:@"NSCell"];
        [self NS_initWithCell:cell];
    }

    return self;
}

- (Class)classForKeyedArchiver
{
    return [CPBrowser class];
}

@end

/*
    2026-12-07: nib2cib refused every xib that contained a browser: "NSBrowserCell objects are
    not supported by nib2cib". NSBrowser's coder holds its cell under NSCell, which ibtool writes
    as an NSBrowserCell, and nib2cib had no class for it. As in AppKit, NSBrowserCell is an NSCell
    subclass; NSCell decodes it, and NSBrowser reads the cell in NS_initWithCell:. CPBrowser has
    no cell, so nothing of it goes into the cib.
*/
@implementation NSBrowserCell : NSCell

@end
