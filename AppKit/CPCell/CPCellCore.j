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

@class CPImage

/*
    2026-12-08: Skeleton. Each method of the canonical NSCell API is
    declared and does nothing. A getter returns the AppKit default for a
    new text cell. Implementation follows.

    The constants that NSCell.h declares and that Cappuccino already has
    stay where they are for now: the control states, CPCellImagePosition,
    CPImageScaling, CPControlSize and CPLineBreakMode in CPControl.j; the
    cell style masks in CPButton.j.

    Not declared: the API that Apple marks deprecated (entryType,
    setEntryType:, isEntryAcceptable:, setFloatingPointFormat:left:right:,
    mnemonic, mnemonicLocation, setMnemonicLocation:, setTitleWithMnemonic:,
    controlTint, setControlTint:, mouseDownFlags). Accessibility is not
    declared.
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

/*!
    @ingroup appkit
    @class CPCell

    A mechanism to display text or images in a view without the overhead
    of a view of its own. A cell is not a view: it has no DOM element and
    no place in the view hierarchy. It draws only into the view that it
    is given.
*/
@implementation CPCell : CPObject
{
}

// MARK: - Initializing a cell

- (id)init
{
    return [self initTextCell:@""];
}

- (id)initTextCell:(CPString)aString
{
    return [super init];
}

- (id)initImageCell:(CPImage)anImage
{
    return [super init];
}

// MARK: - Type and state

- (CPCellType)type
{
    return CPTextCellType;
}

- (void)setType:(CPCellType)aType
{
}

- (CPControlStateValue)state
{
    return CPOffState;
}

- (void)setState:(CPControlStateValue)aState
{
}

- (BOOL)allowsMixedState
{
    return NO;
}

- (void)setAllowsMixedState:(BOOL)shouldAllowMixedState
{
}

- (CPControlStateValue)nextState
{
    return CPOnState;
}

- (void)setNextState
{
}

// MARK: - Control view

- (CPView)controlView
{
    return nil;
}

- (void)setControlView:(CPView)aView
{
}

@end
