/*
 *  CPCellCore.j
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

@import <Foundation/CPObject.j>

@import "CPControl.j"
@import "CPFont.j"

@class CPImage
@class CPMenu

/*
    2026-12-08: The constants that NSCell.h declares and that Cappuccino
    already has stay where they are for now: the control states,
    CPCellImagePosition, CPImageScaling, CPControlSize and CPLineBreakMode
    in CPControl.j; the cell style masks in CPButton.j. Reason: this step
    only adds classes and changes no existing file. The constants move to
    CPCell when CPControl starts to use CPCell.

    Not declared: controlTint, which Apple marks deprecated, and
    accessibility, which needs a design of its own.
*/

@typedef CPControlStateValue
CPControlStateValueMixed = CPMixedState;
CPControlStateValueOff   = CPOffState;
CPControlStateValueOn    = CPOnState;

@typedef CPCellType
CPNullCellType  = 0;
CPTextCellType  = 1;
CPImageCellType = 2;

@typedef CPCellAttribute
CPCellDisabled               = 0;
CPCellState                  = 1;
CPPushInCell                 = 2;
CPCellEditable               = 3;
CPChangeGrayCell             = 4;
CPCellHighlighted            = 5;
CPCellLightsByContents       = 6;
CPCellLightsByGray           = 7;
CPChangeBackgroundCell       = 8;
CPCellLightsByBackground     = 9;
CPCellIsBordered             = 10;
CPCellHasOverlappingImage    = 11;
CPCellHasImageHorizontal     = 12;
CPCellHasImageOnLeftOrBottom = 13;
CPCellChangesContents        = 14;
CPCellIsInsetButton          = 15;
CPCellAllowsMixedState       = 16;

@typedef CPCellHitResult
CPCellHitNone             = 0;
CPCellHitContentArea      = 1 << 0;
CPCellHitEditableTextArea = 1 << 1;
CPCellHitTrackableArea    = 1 << 2;

@typedef CPBackgroundStyle
CPBackgroundStyleNormal     = 0;
CPBackgroundStyleEmphasized = 1;
CPBackgroundStyleRaised     = 2;
CPBackgroundStyleLowered    = 3;

CPBadComparisonException = @"CPBadComparisonException";

/*
    The title that a cell gets when -setType: converts it to a text cell.
    2026-12-08: Apple documents "a default title" but not its text. "Cell"
    is not verified against AppKit; GNUstep uses "title".
*/
var CPCellDefaultTitle = @"Cell";

/*!
    @ingroup appkit
    @class CPCell

    A mechanism to display text or images in a view without the overhead
    of a view of its own. A cell is not a view: it has no DOM element and
    no place in the view hierarchy. It draws only into the view that it
    is given.

    A cell is a text cell, an image cell or a null cell (see -type). Many
    accessors depend on the type: -font is nil unless the cell is a text
    cell, -image is nil unless it is an image cell, and the numeric value
    accessors return 0 unless it is a text cell.
*/
@implementation CPCell : CPObject
{
    CPCellType          _type;

    /* Value */
    id                  _objectValue;
    id                  _contents;
    BOOL                _hasValidObjectValue;
    CPFormatter         _formatter;
    id                  _representedObject;

    /* State */
    CPControlStateValue _state;
    BOOL                _allowsMixedState;

    /* Target and action */
    int                 _sendActionMask;
    BOOL                _sendsActionOnEndEditing;
    unsigned            _mouseDownFlags;

    /* Tracking */
    JSObject            _trackingSession;
    BOOL                _hasPendingTrackingEvent;

    /* Attributes */
    BOOL                _isEnabled;
    BOOL                _isEditable;
    BOOL                _isSelectable;
    BOOL                _wasSelectableBeforeEditable;
    BOOL                _isScrollable;
    BOOL                _isBordered;
    BOOL                _isBezeled;
    BOOL                _isHighlighted;
    BOOL                _allowsUndo;
    CPImage             _image;
    CPControlSize       _controlSize;
    CPBackgroundStyle   _backgroundStyle;
    CPString            _identifier;

    /* Text attributes */
    CPTextAlignment     _alignment;
    CPFont              _font;
    CPLineBreakMode     _lineBreakMode;
    BOOL                _truncatesLastVisibleLine;
    BOOL                _usesSingleLineMode;
    CPWritingDirection  _baseWritingDirection;
    CPInteger           _userInterfaceLayoutDirection;
    BOOL                _allowsEditingTextAttributes;
    BOOL                _importsGraphics;

    /* Menu, keyboard and focus */
    CPMenu              _menu;
    BOOL                _refusesFirstResponder;
    BOOL                _showsFirstResponder;
    CPInteger           _focusRingType;

    /* The view of the current drawing, tracking or hit-testing call */
    CPView              _activeView;

    /* Editing: the field editor and the view in which it edits */
    CPText              _fieldEditor;
    CPView              _editingView;
}

// MARK: - Initializing a cell

/*!
    Initializes a null cell: a cell that is neither a text cell nor an
    image cell.
*/
/*
    2026-12-08: Apple lists -init, -initTextCell:, -initImageCell: and
    -initWithCoder: as four designated initializers, so -init does not call
    -initTextCell:. Apple documents the null cell type as the default for a
    cell that is not a text or image cell (-hitTestForEvent:inRect:ofView:).
    Not verified against AppKit; GNUstep's -init makes a text cell.
*/
- (id)init
{
    self = [super init];

    if (self)
        [self _initCellDefaults];

    return self;
}

/*!
    Initializes a text cell with the system font and the string.
    @param aString the initial string value
*/
- (id)initTextCell:(CPString)aString
{
    self = [super init];

    if (self)
    {
        [self _initCellDefaults];

        _type = CPTextCellType;
        _objectValue = aString;
        _contents = aString;
    }

    return self;
}

/*!
    Initializes an image cell with the image.
    @param anImage the image; if nil, no image is set
*/
- (id)initImageCell:(CPImage)anImage
{
    self = [super init];

    if (self)
    {
        [self _initCellDefaults];

        _type = CPImageCellType;
        _image = anImage;
    }

    return self;
}

/*
    Sets the values that each initializer shares. The runtime gives each
    instance variable null; these are the AppKit defaults.
*/
- (void)_initCellDefaults
{
    _type = CPNullCellType;

    _objectValue = nil;
    _contents = nil;
    _hasValidObjectValue = YES;
    _formatter = nil;
    _representedObject = nil;

    _state = CPOffState;
    _allowsMixedState = NO;

    _sendActionMask = CPLeftMouseUpMask;
    _sendsActionOnEndEditing = NO;
    _mouseDownFlags = 0;

    _trackingSession = nil;
    _hasPendingTrackingEvent = NO;

    _isEnabled = YES;
    _isEditable = NO;
    _isSelectable = NO;
    _wasSelectableBeforeEditable = NO;
    _isScrollable = NO;
    _isBordered = NO;
    _isBezeled = NO;
    _isHighlighted = NO;
    /*
        2026-12-08: Apple documents no default for allowsUndo. Subclasses
        that edit text, such as a text field cell, set it to YES.
    */
    _allowsUndo = NO;
    _image = nil;
    _controlSize = CPRegularControlSize;
    _backgroundStyle = CPBackgroundStyleNormal;
    _identifier = nil;

    /*
        2026-12-08: nil means "not set". The font, the alignment and the
        line break mode then come from the theme of the view, and failing
        that from the AppKit default (decided 2026-12-08: a value set on the
        cell wins, then the theme value, then the default). A stored default
        would hide the theme value.
    */
    _alignment = nil;
    _font = nil;
    _lineBreakMode = nil;
    _truncatesLastVisibleLine = NO;
    _usesSingleLineMode = NO;
    _baseWritingDirection = CPWritingDirectionNatural;
    _userInterfaceLayoutDirection = 0;
    _allowsEditingTextAttributes = NO;
    _importsGraphics = NO;

    _menu = [[self class] defaultMenu];
    _refusesFirstResponder = NO;
    _showsFirstResponder = NO;
    _focusRingType = [[self class] defaultFocusRingType];

    _activeView = nil;
    _fieldEditor = nil;
    _editingView = nil;
}

// MARK: - Type and state

/*!
    Returns the type of the cell: CPNullCellType, CPTextCellType or
    CPImageCellType.
*/
- (CPCellType)type
{
    return _type;
}

/*!
    Sets the type of the cell. A cell that becomes a text cell gets a
    default title and the system font at the default size. A cell does not
    become an image cell here: it becomes one when it is given an image
    that is not nil.
*/
- (void)setType:(CPCellType)aType
{
    if (aType === _type)
        return;

    switch (aType)
    {
        case CPTextCellType:
            _type = CPTextCellType;
            _objectValue = CPCellDefaultTitle;
            _contents = CPCellDefaultTitle;
            _hasValidObjectValue = YES;
            /*
                2026-12-08: Apple documents that the cell gets the system
                font. The font is not stored: -font gives the theme font of
                the view or the system font while no font is set.
            */
            break;

        case CPNullCellType:
            _type = CPNullCellType;
            break;

        case CPImageCellType:
            break;
    }
}

/*!
    Returns the state of the cell: CPOnState, CPOffState or CPMixedState.
*/
- (CPControlStateValue)state
{
    return _state;
}

/*!
    Sets the state of the cell. A cell with two states treats 0 as
    CPOffState and any other value as CPOnState. A cell with three states
    treats 0 as CPOffState, a negative value as CPMixedState and a positive
    value as CPOnState.
*/
- (void)setState:(CPControlStateValue)aState
{
    if (_allowsMixedState)
        _state = aState < 0 ? CPMixedState : (aState > 0 ? CPOnState : CPOffState);
    else
        _state = aState ? CPOnState : CPOffState;
}

/*!
    Returns YES if the cell has three states (on, off and mixed), NO if it
    has two.
*/
- (BOOL)allowsMixedState
{
    return _allowsMixedState;
}

/*!
    Sets whether the cell has three states. A cell in the mixed state that
    loses the mixed state goes to CPOnState.
*/
- (void)setAllowsMixedState:(BOOL)shouldAllowMixedState
{
    _allowsMixedState = !!shouldAllowMixedState;
    [self setState:_state];
}

/*!
    Returns the state that follows the current state. A cell with three
    states cycles on, off, mixed. A cell with two states toggles.
*/
- (CPControlStateValue)nextState
{
    if (_allowsMixedState)
    {
        switch (_state)
        {
            case CPOnState:
                return CPOffState;

            case CPOffState:
                return CPMixedState;

            default:
                return CPOnState;
        }
    }

    return _state === CPOffState ? CPOnState : CPOffState;
}

/*!
    Sets the state of the cell to its next state.
*/
- (void)setNextState
{
    [self setState:[self nextState]];
}

// MARK: - Theme values

/*
    2026-12-08: A cell has no theme of its own. It reads theme values from
    the view in which it is drawn, tracked or hit-tested, for that call
    only; outside such a call, from its control view. Theme data stays
    keyed on the control classes (design of 2026-12-06).
*/

/*
    Returns the view through which the cell reads theme values.
*/
- (CPView)_themeView
{
    return _activeView || [self controlView];
}

/*
    Runs aFunction with aView as the view of the current call, and restores
    the previous view after it, also if aFunction raises.
*/
- (id)_performWithActiveView:(CPView)aView function:(Function)aFunction
{
    var previousView = _activeView;

    _activeView = aView;

    try
    {
        return aFunction();
    }
    finally
    {
        _activeView = previousView;
    }
}

/*
    Returns the theme state of the cell in aView: the states of the view,
    with the cell's own states for enabled, highlighted, on and control
    size in place of the view's.
*/
- (ThemeState)_themeStateInView:(CPView)aView
{
    var state = ([aView themeState] || CPThemeStateNormal)
            .without(CPThemeStateDisabled)
            .without(CPThemeStateHighlighted)
            .without(CPThemeStateSelected)
            .without(CPThemeStateControlSizeRegular)
            .without(CPThemeStateControlSizeSmall)
            .without(CPThemeStateControlSizeMini)
            .without(CPThemeStateControlSizeLarge);

    if (!_isEnabled)
        state = state.and(CPThemeStateDisabled);

    if (_isHighlighted)
        state = state.and(CPThemeStateHighlighted);

    /*
        2026-12-08: Cappuccino themes give the on state of a control as
        CPThemeStateSelected (CPButton and CPSegmentedControl), so a cell in
        the on state reads the selected values. The mixed state has no theme
        state of its own and reads the normal values.
    */
    if (_state === CPOnState)
        state = state.and(CPThemeStateSelected);

    return state.and(CPControlSizeThemeStates[_controlSize] || CPThemeStateControlSizeRegular);
}

/*
    Returns the value of a theme attribute of aView in the theme state of
    the cell, or nil if the view has no such attribute or no value for it.
*/
- (id)_themeValueForAttribute:(CPString)aName inView:(CPView)aView
{
    if (!aView || ![aView hasThemeAttribute:aName])
        return nil;

    var value = [aView valueForThemeAttribute:aName inState:[self _themeStateInView:aView]];

    if (value === nil || value === undefined || value === [CPNull null])
        return nil;

    return value;
}

// MARK: - Control view

/*!
    Returns the view associated with the cell. CPCell returns nil;
    CPActionCell returns the view in which the cell was last drawn.
*/
/*
    2026-12-08: AppKit documents that NSCell returns nil and does nothing
    in the setter, and that NSActionCell keeps the view in which it was
    last drawn. A plain cell has no target or action, so it needs no
    control view.
*/
- (CPView)controlView
{
    return nil;
}

/*!
    CPCell does nothing; CPActionCell stores the view.
*/
- (void)setControlView:(CPView)aView
{
}

@end
