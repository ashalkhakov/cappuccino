/*
 * KitchenSinkTabViewController.j
 * ControlsKitchenSink
 *
 * Copyright (c) 2026 Daniel Böhringer, David Richardson
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

/*
    The base class of the tab controllers. A subclass names its tab and builds its view in
    loadView.

    Disabling the controls of a tab records the enabled state of each control and restores it
    when the controls are enabled again. The walk goes down through container views (boxes,
    scroll views, split views and plain views) and stops at each control. A control's own
    subviews belong to the control, so only the control's setEnabled: is called. Scrollers stay
    enabled, so a disabled tab can still be scrolled. Text views are made read-only, because
    CPTextView is not a control.

    Controls that a tab creates while its controls are disabled (a new rule editor row, for
    example) are not disabled. On restore they are enabled, because a control without a recorded
    state defaults to enabled.

    HUD mode needs no work here. CPView sets and clears CPThemeStateHUD itself when a view moves
    into or out of a window with the HUD style mask (viewDidMoveToWindow).
*/

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

@implementation KitchenSinkTabViewController : CPViewController
{
    BOOL            _controlsEnabled;
    CPDictionary    _savedEnabledStates;
    CPDictionary    _savedEditableStates;
}

- (id)init
{
    self = [super init];

    if (self)
    {
        _controlsEnabled = YES;
        _savedEnabledStates = [CPDictionary dictionary];
        _savedEditableStates = [CPDictionary dictionary];
    }

    return self;
}

- (CPString)tabIdentifier
{
    return @"Tab";
}

- (CPString)tabLabel
{
    return @"Tab";
}

/*
    YES when the tab's view is in a window with the HUD style mask.
*/
- (BOOL)isHUD
{
    var window = [[self view] window];

    return !!(window && ([window styleMask] & CPHUDBackgroundWindowMask));
}

- (BOOL)areControlsEnabled
{
    return _controlsEnabled;
}

- (void)setControlsEnabled:(BOOL)flag
{
    var nextState = !!flag;

    if (_controlsEnabled === nextState)
        return;

    _controlsEnabled = nextState;

    if (!_controlsEnabled)
    {
        _savedEnabledStates = [CPDictionary dictionary];
        _savedEditableStates = [CPDictionary dictionary];
        [self _snapshotAndDisableView:[self view]];
    }
    else
    {
        [self _restoreView:[self view]];
        _savedEnabledStates = [CPDictionary dictionary];
        _savedEditableStates = [CPDictionary dictionary];
        [self synchronizeDependentControlStates];
    }
}

/*
    Subclasses with dynamically bound or conditionally enabled controls
    (e.g. dependent date pickers or bound buttons) override this hook to
    re-assert invariants after bulk restoration.
*/
- (void)synchronizeDependentControlStates
{
}

- (void)_snapshotAndDisableView:(CPView)aView
{
    var subviews = [aView subviews],
        count = [subviews count];

    for (var i = 0; i < count; i++)
    {
        var view = subviews[i],
            uid = [view UID];

        if ([view isKindOfClass:[CPScroller class]])
            continue;

        if ([view isKindOfClass:[CPControl class]])
        {
            [_savedEnabledStates setObject:[view isEnabled] forKey:uid];
            [view setEnabled:NO];
            continue;
        }

        if ([view isKindOfClass:[CPTextView class]])
        {
            [_savedEditableStates setObject:[view isEditable] forKey:uid];
            [view setEditable:NO];
            continue;
        }

        [self _snapshotAndDisableView:view];
    }
}

- (void)_restoreView:(CPView)aView
{
    var subviews = [aView subviews],
        count = [subviews count];

    for (var i = 0; i < count; i++)
    {
        var view = subviews[i],
            uid = [view UID];

        if ([view isKindOfClass:[CPScroller class]])
            continue;

        if ([view isKindOfClass:[CPControl class]])
        {
            var wasEnabled = [_savedEnabledStates objectForKey:uid];
            [view setEnabled:(wasEnabled != nil) ? wasEnabled : YES];
            continue;
        }

        if ([view isKindOfClass:[CPTextView class]])
        {
            var wasEditable = [_savedEditableStates objectForKey:uid];
            [view setEditable:(wasEditable != nil) ? wasEditable : YES];
            continue;
        }

        [self _restoreView:view];
    }
}

@end
