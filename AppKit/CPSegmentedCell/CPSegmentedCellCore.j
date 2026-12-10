/*
 *  CPSegmentedCellCore.j
 *  AppKit
 *
 *  Created by David Richardson on 2026-12-09.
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

@import <Foundation/CPException.j>

@import "CPActionCell.j"
@import "CPSegmentedControl_Constants.j"

@class CPColor
@class CPImage
@class CPMenu
@class _CPSegmentedCellSegment

/*
    2026-12-09: The most segments that a cell can have. Canonical AppKit
    raises NSRangeException for a count above 2048 or below 0 (macOS 27.3).
*/
var CPSegmentedCellMaximumSegmentCount = 2048;

/*
    Raises CPRangeException for an index outside the segments of aCell, in
    the form of canonical AppKit's message.
*/
function _CPSegmentedCellRaiseRange(aCell, aSelectorName, anIndex, aBound)
{
    [CPException raise:CPRangeException
                reason:@"-[" + class_getName([aCell class]) + @" " + aSelectorName + @"]: index (" + anIndex + @") beyond bounds (" + aBound + @")"];
}

/*!
    @ingroup appkit
    @class CPSegmentedCell

    The cell of a segmented control. It holds the segments and their
    settings, selects segments by the tracking mode, tracks the pointer and
    draws the segments into the control view. CPSegmentedControl is a
    facade over it: the control's segment methods forward to the cell.
*/
/*
    2026-12-09: Selection. Apple documents little of it; the rules below
    are those of canonical AppKit (macOS 27.3), verified one by one.
    - selectedSegment is stored, not derived: it is the segment selected
      last. Deselecting that segment clears its flag and leaves
      selectedSegment pointing at it.
    - In select-one mode, selecting a segment deselects every other one.
    - In select-any mode, selecting a segment deselects none.
    - In the momentary modes, a segment is selected only while it is
      pressed. Selecting from code stores the index and sets no flag;
      selectedSegment reads -1. The stored index shows again when the cell
      leaves the momentary modes.
    - A change to select-one keeps the selected segment with the lowest
      index. A change to a momentary mode clears every flag. Neither
      changes the stored index.
    - Removing the segment that selectedSegment points at deselects every
      segment.
    - A disabled segment, or a disabled cell, can be selected from code.
*/
@implementation CPSegmentedCell : CPActionCell
{
    CPArray                     _segments;
    CPInteger                   _selectedSegment;
    CPSegmentSwitchTracking     _trackingMode;
    CPSegmentStyle              _segmentStyle;

    /* The segment under a press while the cell tracks, or -1 */
    CPInteger                   _trackedSegment;

    /* YES while a press waits to open the menu of the tracked segment */
    BOOL                        _isAwaitingSegmentMenu;

    /* Settings that canonical AppKit declares only on NSSegmentedControl */
    CPSegmentDistribution       _segmentDistribution;
    BOOL                        _isSpringLoaded;
    CPColor                     _selectedSegmentBezelColor;
    double                      _doubleValueForSelectedSegment;
    CPSegmentedControlRole      _role;
    CPControlBorderShape        _borderShape;
}

// MARK: - Initializing a cell

/*!
    Initializes a segmented cell with no segments.
*/
/*
    2026-12-09: Canonical AppKit's -[NSSegmentedCell init] makes a text cell
    (macOS 27.3), where CPCell's -init makes a null cell.
*/
- (id)init
{
    return [self initTextCell:@""];
}

/*
    Sets the values that each initializer shares.
*/
- (void)_initCellDefaults
{
    [super _initCellDefaults];

    _segments = [];
    _selectedSegment = -1;
    _trackingMode = CPSegmentSwitchTrackingSelectOne;
    _segmentStyle = CPSegmentStyleAutomatic;
    _trackedSegment = -1;
    _isAwaitingSegmentMenu = NO;

    _segmentDistribution = CPSegmentDistributionFill;
    _isSpringLoaded = NO;
    _selectedSegmentBezelColor = nil;
    _doubleValueForSelectedSegment = 0.0;
    _role = CPSegmentedControlRoleAutomatic;
    _borderShape = CPControlBorderShapeAutomatic;
}

/*
    Returns the segment at anIndex, or nil if there is none.

    2026-12-09: Canonical AppKit's per-segment accessors ignore an index
    outside the segments (see CPSegmentedCell+Segments.j); the selection
    accessors raise instead (macOS 27.3).
*/
- (_CPSegmentedCellSegment)_segmentAtIndex:(CPInteger)anIndex
{
    if (typeof anIndex !== "number" || anIndex < 0 || anIndex >= _segments.length || anIndex !== Math.floor(anIndex))
        return nil;

    return _segments[anIndex];
}

/*
    Raises CPRangeException unless anIndex is the index of a segment.
*/
- (void)_validateSegment:(CPInteger)anIndex selectorName:(CPString)aSelectorName
{
    if (![self _segmentAtIndex:anIndex])
        _CPSegmentedCellRaiseRange(self, aSelectorName, anIndex, _segments.length - 1);
}

/*
    Raises CPInternalInconsistencyException unless the tracking mode is one
    of the four that canonical AppKit defines.

    2026-12-09: Canonical AppKit stores tracking modes 4 to 7 (see
    -setTrackingMode:) but raises NSInternalInconsistencyException, "Unknown
    tracking mode", when it next selects a segment or reads whether one is
    selected: -isSelectedForSegment:, -setSelected:YES forSegment:,
    -setSelectedSegment: with an index, -selectSegmentWithTag: and
    -setObjectValue: raise. Deselecting a segment, -setSelectedSegment:-1,
    reading -selectedSegment and -setSegmentCount: do not (macOS 27.3).
*/
- (void)_validateTrackingMode
{
    if (_trackingMode > CPSegmentSwitchTrackingMomentaryAccelerator)
        [CPException raise:CPInternalInconsistencyException reason:@"Unknown tracking mode " + _trackingMode];
}

/*
    Returns YES in the two momentary tracking modes.
*/
- (BOOL)_isMomentary
{
    return _trackingMode === CPSegmentSwitchTrackingMomentary || _trackingMode === CPSegmentSwitchTrackingMomentaryAccelerator;
}

// MARK: - Theme values

/*
    Returns the theme state of a segment in aView: the theme state of the
    cell in aView, with the segment's own selected and disabled states in
    place of the cell's selected and highlighted states. The segment under
    a press is highlighted, and in the momentary modes also selected.

    2026-12-09: Each segment has a look of its own: the theme of the
    control gives the bezel and text values for a selected and a disabled
    segment (Aristo3, and the present CPSegmentedControl's per-segment
    theme states). A cell that is disabled disables every segment.
*/
- (ThemeState)_themeStateForSegment:(CPInteger)aSegment inView:(CPView)aView
{
    var state = [self _themeStateInView:aView].without(CPThemeStateSelected).without(CPThemeStateHighlighted),
        segment = [self _segmentAtIndex:aSegment];

    if (!segment)
        return state;

    if (segment._isSelected || ([self _isMomentary] && aSegment === _trackedSegment))
        state = state.and(CPThemeStateSelected);

    if (aSegment === _trackedSegment)
        state = state.and(CPThemeStateHighlighted);

    if (!segment._isEnabled)
        state = state.and(CPThemeStateDisabled);

    return state;
}

/*
    Returns the value of a theme attribute of aView in the theme state of a
    segment, or nil if the view has no such attribute or no value for it.
*/
- (id)_themeValueForAttribute:(CPString)aName forSegment:(CPInteger)aSegment inView:(CPView)aView
{
    if (!aView || ![aView hasThemeAttribute:aName])
        return nil;

    var value = [aView valueForThemeAttribute:aName inState:[self _themeStateForSegment:aSegment inView:aView]];

    if (value === nil || value === undefined || value === [CPNull null])
        return nil;

    return value;
}

// MARK: - Segments and selection

/*!
    Returns the number of segments.
*/
- (CPInteger)segmentCount
{
    return _segments.length;
}

/*!
    Sets the number of segments. New segments are added at the end with
    default settings; segments past the new count are removed. Removing the
    segment that -selectedSegment returns deselects every segment.
    @param aCount the new number of segments, from 0 to 2048
    @throws CPRangeException if aCount is below 0 or above 2048
*/
- (void)setSegmentCount:(CPInteger)aCount
{
    if (aCount < 0 || aCount > CPSegmentedCellMaximumSegmentCount)
        _CPSegmentedCellRaiseRange(self, @"setSegmentCount:", aCount, CPSegmentedCellMaximumSegmentCount);

    aCount = Math.floor(aCount);

    while (_segments.length < aCount)
        _segments.push([[_CPSegmentedCellSegment alloc] init]);

    if (_segments.length > aCount)
        _segments.splice(aCount, _segments.length - aCount);

    if (_selectedSegment >= aCount)
        [self setSelectedSegment:-1];

    [self _updateControlView];
}

/*
    Inserts new segments with default settings at each index of
    someIndexes, as -[CPArray insertObjects:atIndexes:] places objects. The
    index that -selectedSegment stores moves with its segment.

    2026-12-09: Canonical NSSegmentedCell can only add segments at the end
    (-setSegmentCount:). CPSegmentedControl keeps the
    -insertSegments:atIndexes: of its earlier form for compatibility, and
    uses this method for it.
*/
- (void)_insertSegmentsAtIndexes:(CPIndexSet)someIndexes
{
    if (_segments.length + [someIndexes count] > CPSegmentedCellMaximumSegmentCount)
        _CPSegmentedCellRaiseRange(self, @"_insertSegmentsAtIndexes:", _segments.length + [someIndexes count], CPSegmentedCellMaximumSegmentCount);

    [self _cancelTracking];

    var cell = self;

    [someIndexes enumerateIndexesUsingBlock:function(anIndex, stop)
    {
        cell._segments.splice(anIndex, 0, [[_CPSegmentedCellSegment alloc] init]);

        if (cell._selectedSegment >= anIndex)
            cell._selectedSegment++;
    }];

    [self _updateControlView];
}

/*
    Removes the segments at someIndexes. The index that -selectedSegment
    stores moves with its segment; if that segment is removed, it becomes
    -1 and the other segments keep their selection.

    2026-12-09: For CPSegmentedControl's -removeSegmentsAtIndexes:, kept
    from its earlier form for compatibility, with that form's handling of
    the selection. Canonical -setSegmentCount:, which removes segments only
    at the end, deselects every segment instead.
*/
- (void)_removeSegmentsAtIndexes:(CPIndexSet)someIndexes
{
    [self _cancelTracking];

    var cell = self;

    [someIndexes enumerateIndexesWithOptions:CPEnumerationReverse usingBlock:function(anIndex, stop)
    {
        if (anIndex < 0 || anIndex >= cell._segments.length)
            return;

        cell._segments.splice(anIndex, 1);

        if (cell._selectedSegment === anIndex)
            cell._selectedSegment = -1;
        else if (cell._selectedSegment > anIndex)
            cell._selectedSegment--;
    }];

    [self _updateControlView];
}

/*!
    Returns the index of the segment selected last, or -1 if there is none.
    In the momentary modes, the pressed segment, or -1 if none is pressed.
*/
- (CPInteger)selectedSegment
{
    if ([self _isMomentary])
        return _trackedSegment;

    return _selectedSegment;
}

/*!
    Selects the segment at anIndex. In select-one mode, every other segment
    is deselected; in select-any mode, none is. -1 deselects every segment.
    @param anIndex the index of the segment to select, or -1
    @throws CPRangeException if anIndex is neither -1 nor the index of a
    segment
*/
- (void)setSelectedSegment:(CPInteger)anIndex
{
    if (anIndex === -1)
    {
        for (var i = 0, count = _segments.length; i < count; i++)
            _segments[i]._isSelected = NO;

        _selectedSegment = -1;
        [self _updateControlView];
        return;
    }

    [self _validateSegment:anIndex selectorName:@"setSelectedSegment:"];
    [self _validateTrackingMode];
    [self _selectSegment:anIndex];
    [self _updateControlView];
}

/*
    Selects the segment at anIndex, a valid index, by the tracking mode.
*/
- (void)_selectSegment:(CPInteger)anIndex
{
    _selectedSegment = anIndex;

    if ([self _isMomentary])
        return;

    if (_trackingMode === CPSegmentSwitchTrackingSelectOne)
        for (var i = 0, count = _segments.length; i < count; i++)
            _segments[i]._isSelected = NO;

    _segments[anIndex]._isSelected = YES;
}

/*!
    Selects the first segment whose tag is aTag. Returns YES if such a
    segment exists. If none does, the selection does not change and the
    method returns NO.
    @param aTag the tag of the segment to select
*/
- (BOOL)selectSegmentWithTag:(CPInteger)aTag
{
    for (var i = 0, count = _segments.length; i < count; i++)
    {
        if (_segments[i]._tag === aTag)
        {
            [self setSelectedSegment:i];
            return YES;
        }
    }

    return NO;
}

/*!
    Returns how the cell selects segments as the user presses them.
*/
- (CPSegmentSwitchTracking)trackingMode
{
    return _trackingMode;
}

/*!
    Sets how the cell selects segments as the user presses them. A change
    to select-one keeps only the selected segment with the lowest index; a
    change to a momentary mode deselects every segment. Neither changes the
    index that -selectedSegment stores.
    @param aMode the new tracking mode
*/
- (void)setTrackingMode:(CPSegmentSwitchTracking)aMode
{
    /*
        2026-12-09: Canonical AppKit keeps the low three bits of the mode:
        9 becomes 1, 100 becomes 4 and -1 becomes 7 (macOS 27.3). Modes 4
        to 7 are stored, but selecting raises (see -_validateTrackingMode).
    */
    _trackingMode = aMode & 7;

    if ([self _isMomentary])
    {
        for (var i = 0, count = _segments.length; i < count; i++)
            _segments[i]._isSelected = NO;
    }
    else if (_trackingMode === CPSegmentSwitchTrackingSelectOne)
    {
        var isKept = NO;

        for (var i = 0, count = _segments.length; i < count; i++)
        {
            if (!_segments[i]._isSelected)
                continue;

            if (isKept)
                _segments[i]._isSelected = NO;
            else
                isKept = YES;
        }
    }

    [self _updateControlView];
}

/*!
    Returns the look of the segments.
*/
- (CPSegmentStyle)segmentStyle
{
    return _segmentStyle;
}

/*!
    Sets the look of the segments.
    @param aStyle the new segment style
    @throws CPInternalInconsistencyException if aStyle is not a segment
    style
*/
- (void)setSegmentStyle:(CPSegmentStyle)aStyle
{
    /*
        2026-12-09: Canonical AppKit maps the unused value 7 to
        CPSegmentStyleRounded, and 9 and 10 to CPSegmentStyleSeparated; it
        raises NSInternalInconsistencyException for other values, such as
        -1 (macOS 27.3). Cappuccino does the same.
    */
    switch (aStyle)
    {
        case CPSegmentStyleAutomatic:
        case CPSegmentStyleRounded:
        case CPSegmentStyleTexturedRounded:
        case CPSegmentStyleRoundRect:
        case CPSegmentStyleTexturedSquare:
        case CPSegmentStyleCapsule:
        case CPSegmentStyleSmallSquare:
        case CPSegmentStyleSeparated:
            _segmentStyle = aStyle;
            break;

        case 7:
            _segmentStyle = CPSegmentStyleRounded;
            break;

        case 9:
        case 10:
            _segmentStyle = CPSegmentStyleSeparated;
            break;

        default:
            [CPException raise:CPInternalInconsistencyException reason:@"Unknown segmented cell style " + aStyle];
    }

    [self _updateControlView];
}

// MARK: - Value

/*!
    Returns the index of the selected segment, as -selectedSegment does.
*/
/*
    2026-12-09: Canonical AppKit's NSSegmentedCell reports the selected
    segment as its object value, and as its integer and double values; its
    string value stays empty (macOS 27.3). Apple does not document it.
*/
- (id)objectValue
{
    [self _validateControlViewEditing];
    return [self selectedSegment];
}

/*!
    Selects the segment whose index is the integer value of anObject. A
    value that is nil, or that is not the index of a segment, is ignored.
    @param anObject a number, or a string that holds a number
*/
/*
    2026-12-09: Canonical AppKit truncates the value (1.7 selects segment
    1), reads a string as an integer ("x" selects segment 0) and ignores
    nil, -1 and indexes past the last segment (macOS 27.3). The string
    value of the cell does not change.
*/
- (void)setObjectValue:(id)anObject
{
    var index;

    if (anObject === nil || anObject === undefined)
        return;

    if (typeof anObject === "number")
        index = Math.trunc(anObject);
    else if (typeof anObject === "string")
        index = parseInt(anObject, 10) || 0;
    else if (anObject.isa && [anObject respondsToSelector:@selector(intValue)])
        index = [anObject intValue];
    else
        return;

    if (index >= 0 && index < _segments.length)
        [self setSelectedSegment:index];
}

/*!
    Selects the segment at the rounded value of aValue.
    @throws CPRangeException if the rounded value is neither -1 nor the
    index of a segment
*/
/*
    2026-12-09: Unlike -setObjectValue:, canonical AppKit's numeric setters
    pass the value to -setSelectedSegment: (macOS 27.3). The double and
    float setters round (0.6 selects segment 1, 2.9 segment 3), the integer
    setters truncate; -1 deselects every segment, and an index past the
    last segment raises NSRangeException.
*/
- (void)setDoubleValue:(double)aValue
{
    [self setSelectedSegment:Math.round(aValue)];
}

- (void)setFloatValue:(float)aValue
{
    [self setDoubleValue:aValue];
}

- (void)setIntegerValue:(CPInteger)aValue
{
    [self setSelectedSegment:Math.trunc(aValue)];
}

- (void)setIntValue:(int)aValue
{
    [self setIntegerValue:aValue];
}

@end

/*
    The settings of one segment. Private to CPSegmentedCell.
*/
@implementation _CPSegmentedCellSegment : CPObject
{
    float               _width;
    CPImage             _image;
    CPImageScaling      _imageScaling;
    CPString            _label;
    BOOL                _isSelected;
    BOOL                _isEnabled;
    CPMenu              _menu;
    CPString            _toolTip;
    CPInteger           _tag;
    CPTextAlignment     _alignment;
    BOOL                _showsMenuIndicator;
}

- (id)init
{
    self = [super init];

    if (self)
    {
        _width = 0.0;
        _image = nil;
        _imageScaling = CPImageScaleNone;
        _label = nil;
        _isSelected = NO;
        _isEnabled = YES;
        _menu = nil;
        _toolTip = nil;
        _tag = 0;
        _alignment = CPCenterTextAlignment;
        _showsMenuIndicator = NO;
    }

    return self;
}

/*
    Returns a copy that shares the image and the menu.
*/
- (id)copy
{
    var copy = [[[self class] alloc] init];

    copy._width = _width;
    copy._image = _image;
    copy._imageScaling = _imageScaling;
    copy._label = _label;
    copy._isSelected = _isSelected;
    copy._isEnabled = _isEnabled;
    copy._menu = _menu;
    copy._toolTip = _toolTip;
    copy._tag = _tag;
    copy._alignment = _alignment;
    copy._showsMenuIndicator = _showsMenuIndicator;

    return copy;
}

@end
