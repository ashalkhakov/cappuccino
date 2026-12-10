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

@import <Foundation/CPURL.j>

@import "CPActionCell.j"
@import "CPPathControl_Constants.j"
@import "CPPathComponentCell.j"

@class CPAttributedString
@class CPColor
@class CPEvent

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

    The path, by probe:
    - The object value is the path: a URL, a string, or nil. A URL gives one
      component for each element of its path, titled with the element and
      holding the URL of the path up to it; the last holds the URL itself.
      There is no component for the host of a web URL. A string is split on
      "/", empty elements dropped, and each component holds the URL "///"
      followed by the path up to it, as canonical AppKit makes it. The
      object value stays the string, and -URL makes a URL from it. nil
      clears the path. Any other value raises.
    - For a file URL, canonical AppKit begins with a component for the
      volume, named as the Finder names it, with the system's icons for
      every component. A web application has no file system: Cappuccino
      shows the elements of the path only, without images.
    - Setting the component cells does not change the object value: the
      value stays the path last set.
    - A copy copies the component cells. Coding keeps them, with the style.
*/
@implementation CPPathCell : CPActionCell
{
    CPPathStyle             _pathStyle;
    CPArray                 _allowedTypes;
    id <CPPathCellDelegate> _delegate;
    CPArray                 _pathComponentCells;
    CPPathComponentCell     _clickedPathComponentCell;
    SEL                     _doubleAction;
    CPColor                 _backgroundColor;
    CPString                _placeholderString;
    CPAttributedString      _placeholderAttributedString;
}

/*!
    Returns the class of the component cells that the cell makes for a
    path. A subclass returns its own component cell class.
*/
+ (Class)pathComponentCellClass
{
    return [CPPathComponentCell class];
}

/*
    Sets the values that each initializer shares.
*/
- (void)_initCellDefaults
{
    [super _initCellDefaults];

    _pathStyle = CPPathStyleStandard;
    _allowedTypes = nil;
    _delegate = nil;
    _pathComponentCells = [];
    _clickedPathComponentCell = nil;
    _doubleAction = nil;
    _backgroundColor = nil;
    _placeholderString = nil;
    _placeholderAttributedString = nil;
}

// MARK: - Style and path

/*!
    Returns how the cell shows its path. The default is
    CPPathStyleStandard.
*/
- (CPPathStyle)pathStyle
{
    return _pathStyle;
}

- (void)setPathStyle:(CPPathStyle)aStyle
{
    _pathStyle = aStyle;
    [self _updateControlView];
}

/*!
    Returns the URL of the path: the object value if it is a URL, a URL
    made from it if it is a string, or nil.
*/
- (CPURL)URL
{
    var value = [self objectValue];

    if (!value)
        return nil;

    if (value.isa && [value isKindOfClass:CPURL])
        return value;

    return [CPURL URLWithString:value];
}

/*!
    Sets the path to the components of aURL, one component cell for each.
*/
- (void)setURL:(CPURL)aURL
{
    [self setObjectValue:aURL];
}

/*!
    Sets the path from a URL or a string, or clears it for nil.
    @param anObject a CPURL, a CPString or nil
    @throws CPInvalidArgumentException for any other value
*/
- (void)setObjectValue:(id)anObject
{
    var isURL = anObject && anObject.isa && [anObject isKindOfClass:CPURL],
        isString = anObject && anObject.isa && [anObject isKindOfClass:CPString];

    if (anObject && !isURL && !isString)
        [CPException raise:CPInvalidArgumentException reason:anObject + " should be a CPString or CPURL when calling setObjectValue: for CPPathCell"];

    [super setObjectValue:anObject];

    if (isURL)
        [self _setComponentCellsWithTitles:[self _titlesOfURL:anObject] URLs:[self _URLsOfURL:anObject]];
    else if (isString)
    {
        var titles = [self _elementsOfPath:anObject];

        [self _setComponentCellsWithTitles:titles URLs:titles.map(function(aTitle, anIndex)
        {
            return [CPURL URLWithString:@"///" + titles.slice(0, anIndex + 1).join(@"/")];
        })];
    }
    else
        [self setPathComponentCells:[]];
}

/*
    Returns the non-empty elements of a path separated by "/".
*/
- (CPArray)_elementsOfPath:(CPString)aPath
{
    return (aPath || @"").split(@"/").filter(function(anElement)
    {
        return anElement.length > 0;
    });
}

/*
    Returns the titles of the components of aURL: the elements of its path,
    with percent escapes decoded.
*/
- (CPArray)_titlesOfURL:(CPURL)aURL
{
    return [self _elementsOfPath:[aURL path]].map(function(anElement)
    {
        try
        {
            return decodeURIComponent(anElement);
        }
        catch (anError)
        {
            return anElement;
        }
    });
}

/*
    Returns the URLs of the components of aURL: the path up to each
    element, resolved against aURL; the last is aURL itself.
*/
- (CPArray)_URLsOfURL:(CPURL)aURL
{
    var elements = [self _elementsOfPath:[aURL path]],
        count = elements.length;

    return elements.map(function(anElement, anIndex)
    {
        if (anIndex === count - 1)
            return aURL;

        return [[CPURL URLWithString:@"/" + elements.slice(0, anIndex + 1).join(@"/") relativeToURL:aURL] absoluteURL];
    });
}

/*
    Replaces the component cells with new ones, one for each title, each
    holding the URL at the same index.
*/
- (void)_setComponentCellsWithTitles:(CPArray)someTitles URLs:(CPArray)someURLs
{
    var cellClass = [[self class] pathComponentCellClass],
        cells = someTitles.map(function(aTitle, anIndex)
        {
            var cell = [[cellClass alloc] initTextCell:aTitle];

            [cell setURL:someURLs[anIndex]];

            return cell;
        });

    [self setPathComponentCells:cells];
}

/*!
    Returns the file types that may be dropped on the cell while it is
    editable, or nil for every type.
*/
- (CPArray)allowedTypes
{
    return _allowedTypes;
}

- (void)setAllowedTypes:(CPArray)someTypes
{
    _allowedTypes = someTypes ? [someTypes copy] : nil;
}

/*!
    Returns the delegate of the cell.
*/
- (id <CPPathCellDelegate>)delegate
{
    return _delegate;
}

- (void)setDelegate:(id <CPPathCellDelegate>)aDelegate
{
    _delegate = aDelegate;
}

// MARK: - Component cells

/*!
    Returns the component cells, one for each component of the path.
*/
- (CPArray)pathComponentCells
{
    return [_pathComponentCells copy];
}

/*!
    Sets the component cells. The cell keeps a copy of the array and the
    cells themselves, gives them its control view and control size, and
    keeps its object value.
*/
- (void)setPathComponentCells:(CPArray)someCells
{
    _pathComponentCells = someCells ? [someCells copy] : [];
    _clickedPathComponentCell = nil;

    var controlView = [self controlView],
        controlSize = [self controlSize];

    for (var i = 0, count = _pathComponentCells.length; i < count; i++)
    {
        [_pathComponentCells[i] setControlView:controlView];
        [_pathComponentCells[i] setControlSize:controlSize];
    }

    [self _updateControlView];
}

/*!
    Gives the component cells the cell's control view too.
*/
- (void)setControlView:(CPView)aView
{
    [super setControlView:aView];

    for (var i = 0, count = _pathComponentCells.length; i < count; i++)
        [_pathComponentCells[i] setControlView:aView];
}

/*!
    Sets the control size, and gives it to the component cells, as
    canonical AppKit documents.
*/
- (void)setControlSize:(CPControlSize)aSize
{
    [super setControlSize:aSize];

    for (var i = 0, count = _pathComponentCells.length; i < count; i++)
        [_pathComponentCells[i] setControlSize:aSize];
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
    return _clickedPathComponentCell;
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
    return _doubleAction;
}

- (void)setDoubleAction:(SEL)anAction
{
    _doubleAction = anAction;
}

/*!
    Returns the colour drawn behind the path, or nil for none.
*/
- (CPColor)backgroundColor
{
    return _backgroundColor;
}

- (void)setBackgroundColor:(CPColor)aColor
{
    _backgroundColor = aColor;
    [self _updateControlView];
}

/*!
    Returns the text shown while the path has no components.
*/
- (CPString)placeholderString
{
    return _placeholderString;
}

- (void)setPlaceholderString:(CPString)aString
{
    _placeholderString = aString;
    [self _updateControlView];
}

/*!
    Returns the attributed text shown while the path has no components. It
    is drawn in place of the plain placeholder when both are set.
*/
- (CPAttributedString)placeholderAttributedString
{
    return _placeholderAttributedString;
}

- (void)setPlaceholderAttributedString:(CPAttributedString)anAttributedString
{
    _placeholderAttributedString = anAttributedString;
    [self _updateControlView];
}

// MARK: - Copying

/*!
    Returns a copy of the cell, with copies of its component cells.
*/
- (id)copy
{
    var copy = [super copy];

    copy._pathComponentCells = _pathComponentCells.map(function(aCell)
    {
        return [aCell copy];
    });
    copy._clickedPathComponentCell = nil;

    return copy;
}

@end

var CPPathCellPathStyleKey                  = @"CPPathCellPathStyleKey",
    CPPathCellComponentCellsKey             = @"CPPathCellComponentCellsKey",
    CPPathCellAllowedTypesKey               = @"CPPathCellAllowedTypesKey",
    CPPathCellDelegateKey                   = @"CPPathCellDelegateKey",
    CPPathCellDoubleActionKey               = @"CPPathCellDoubleActionKey",
    CPPathCellBackgroundColorKey            = @"CPPathCellBackgroundColorKey",
    CPPathCellPlaceholderStringKey          = @"CPPathCellPlaceholderStringKey",
    CPPathCellPlaceholderAttributedKey      = @"CPPathCellPlaceholderAttributedStringKey";

@implementation CPPathCell (CPCoding)

- (id)initWithCoder:(CPCoder)aCoder
{
    self = [super initWithCoder:aCoder];

    if (self)
    {
        _pathStyle = [aCoder decodeIntForKey:CPPathCellPathStyleKey];
        _pathComponentCells = [aCoder decodeObjectForKey:CPPathCellComponentCellsKey] || [];
        _allowedTypes = [aCoder decodeObjectForKey:CPPathCellAllowedTypesKey];
        _delegate = [aCoder decodeObjectForKey:CPPathCellDelegateKey];
        _backgroundColor = [aCoder decodeObjectForKey:CPPathCellBackgroundColorKey];
        _placeholderString = [aCoder decodeObjectForKey:CPPathCellPlaceholderStringKey];
        _placeholderAttributedString = [aCoder decodeObjectForKey:CPPathCellPlaceholderAttributedKey];

        var doubleAction = [aCoder decodeObjectForKey:CPPathCellDoubleActionKey];

        _doubleAction = doubleAction ? CPSelectorFromString(doubleAction) : nil;
    }

    return self;
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    [super encodeWithCoder:aCoder];

    [aCoder encodeInt:_pathStyle forKey:CPPathCellPathStyleKey];
    [aCoder encodeObject:_pathComponentCells forKey:CPPathCellComponentCellsKey];

    if (_allowedTypes)
        [aCoder encodeObject:_allowedTypes forKey:CPPathCellAllowedTypesKey];

    if (_delegate)
        [aCoder encodeConditionalObject:_delegate forKey:CPPathCellDelegateKey];

    if (_doubleAction)
        [aCoder encodeObject:CPStringFromSelector(_doubleAction) forKey:CPPathCellDoubleActionKey];

    if (_backgroundColor)
        [aCoder encodeObject:_backgroundColor forKey:CPPathCellBackgroundColorKey];

    if (_placeholderString)
        [aCoder encodeObject:_placeholderString forKey:CPPathCellPlaceholderStringKey];

    if (_placeholderAttributedString)
        [aCoder encodeObject:_placeholderAttributedString forKey:CPPathCellPlaceholderAttributedKey];
}

@end
