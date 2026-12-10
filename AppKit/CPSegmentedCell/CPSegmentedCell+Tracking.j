/*
 *  CPSegmentedCell+Tracking.j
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

@import "CPSegmentedCellCore.j"
@import "CPEvent.j"

@class CPMenu

/*
    2026-12-09: Tracking follows CPCell's asynchronous session
    (CPCell+Tracking.j), with the rules of canonical AppKit:
    - The cell tracks until the primary button is released
      (+prefersTrackingUntilMouseUp is YES) and sends its action on the
      release (CPLeftMouseUpMask, CPCell's default). It is not continuous.
      These three are verified against AppKit (macOS 27.3).
    - The press follows the pointer: the segment under it is the tracked
      segment, highlighted while the press lasts. A disabled segment is
      never tracked. A release over a segment chooses that segment, not
      the one first pressed (verified by hand in Calendar). A release
      outside every enabled segment chooses none and sends no action.
    - Select-one selects the chosen segment; select-any toggles it. In the
      momentary modes the pressed segment reads as selected while it is
      pressed and during the action, and not after it.
    - Momentary accelerator mode behaves as momentary. Canonical AppKit
      documents this for hardware without pressure input. Browsers report
      no pressure apart from Safari's trackpad force, which Cappuccino does
      not read. doubleValueForSelectedSegment is therefore 1.0 while a
      segment is pressed (canonical AppKit's value at the press) and 0.0
      otherwise.
    Each change of the tracked segment tells the control view, which draws
    again.
*/

/*
    2026-12-10: Segment menus follow canonical AppKit (macOS 27.3):
    - A press held on an enabled segment that has a menu opens the menu,
      after about a quarter of a second (0.27 to 0.29 seconds measured from
      the press to the opening). A shorter click chooses the segment as any
      click does. The menu indicator changes only the drawing and the
      width: the menu opens on a held press with or without it.
    - Opening the menu ends the press: the segment is not chosen and no
      action is sent. Choosing an item sends only the item's action, and
      the selection does not change.
    - A right press shows the control's contextual menu, never a segment's
      menu: -menuForEvent:inRect:ofView: does not return a segment's menu.
    Cappuccino waits for the hold with CPEvent's periodic events, which
    reach the cell through its tracking session. When one arrives, the cell
    is waiting for no other event, so the session can end there and leave
    the press to the menu. The wait starts again when the press moves to another
    segment. The menu opens below the segment, aligned with its left edge,
    at least as wide as the segment, as a pull-down menu opens below its
    button; the theme's "menu-offset" moves it. While the menu is open the
    segment keeps its pressed look, as a pop-up button keeps its own.
*/
var CPSegmentedCellMenuDelay = 0.25;

@implementation CPSegmentedCell (Tracking)

/*!
    Returns YES: a segmented cell tracks until the primary button is
    released.
*/
+ (BOOL)prefersTrackingUntilMouseUp
{
    return YES;
}

/*
    Returns the index of the segment whose bezel contains aPoint in aFrame
    of aView, or -1. Where neighbours overlap, the first one wins.
*/
- (CPInteger)_segmentAtPoint:(CGPoint)aPoint inFrame:(CGRect)aFrame view:(CPView)aView
{
    var frames = [self _segmentFramesInFrame:aFrame inView:aView];

    for (var i = 0, count = frames.length; i < count; i++)
        if (CGRectContainsPoint(frames[i], aPoint))
            return i;

    return -1;
}

/*
    Makes the enabled segment under aPoint the tracked segment, or none,
    and tells the control view if it changed.
*/
- (void)_trackSegmentAtPoint:(CGPoint)aPoint inView:(CPView)aView
{
    var segment = _trackingSession ? [self _segmentAtPoint:aPoint inFrame:_trackingSession.frame view:aView] : -1;

    if (segment !== -1 && !_segments[segment]._isEnabled)
        segment = -1;

    if (segment === _trackedSegment)
        return;

    _trackedSegment = segment;
    _doubleValueForSelectedSegment = (segment !== -1 && _trackingMode === CPSegmentSwitchTrackingMomentaryAccelerator) ? 1.0 : 0.0;

    [self _updateControlView];
}

/*!
    Starts tracking at the segment under startPoint. Returns YES, so that
    the cell follows the pointer as it is dragged.
*/
- (BOOL)startTrackingAt:(CGPoint)startPoint inView:(CPView)aView
{
    [self _trackSegmentAtPoint:startPoint inView:aView];
    [self _awaitMenuOfTrackedSegment];

    return YES;
}

/*!
    Follows the pointer to the segment under currentPoint. Returns YES.
*/
- (BOOL)continueTracking:(CGPoint)lastPoint at:(CGPoint)currentPoint inView:(CPView)aView
{
    var previousSegment = _trackedSegment;

    [self _trackSegmentAtPoint:currentPoint inView:aView];

    if (_trackedSegment !== previousSegment)
        [self _awaitMenuOfTrackedSegment];

    return YES;
}

/*
    Starts the wait for a held press if the tracked segment has a menu with
    items, and otherwise ends any wait.
*/
- (void)_awaitMenuOfTrackedSegment
{
    [self _stopAwaitingSegmentMenu];

    var menu = _trackedSegment !== -1 ? _segments[_trackedSegment]._menu : nil;

    if (!menu || [menu numberOfItems] <= 0)
        return;

    _isAwaitingSegmentMenu = YES;

    /*
        The first periodic event comes one period after the start.
    */
    [CPEvent startPeriodicEventsAfterDelay:0.0 withPeriod:CPSegmentedCellMenuDelay];
}

/*
    Ends the wait for a held press, if there is one.
*/
- (void)_stopAwaitingSegmentMenu
{
    if (!_isAwaitingSegmentMenu)
        return;

    _isAwaitingSegmentMenu = NO;
    [CPEvent stopPeriodicEvents];
}

/*
    Opens the menu of the tracked segment when the press has been held; the
    other events of the session go to CPCell.
*/
- (void)_handleTrackingEvent:(CPEvent)anEvent
{
    if ([anEvent type] === CPPeriodic && _isAwaitingSegmentMenu && _trackingSession)
    {
        [self _openMenuOfTrackedSegment];
        return;
    }

    [super _handleTrackingEvent:anEvent];
}

/*
    Ends the press without choosing a segment and opens the menu of the
    tracked segment below it. CPCell calls -_handleTrackingEvent: with no
    further event awaited, so ending the session here leaves the press to
    the menu.
*/
- (void)_openMenuOfTrackedSegment
{
    var segment = _trackedSegment,
        session = _trackingSession,
        view = session.view,
        menu = _segments[segment]._menu,
        frame = [self _segmentFramesInFrame:session.frame inView:view][segment];

    [self _cancelTracking];

    if (![view window])
        return;

    [self _setTrackedSegment:segment];

    var cell = self,
        offset = [self _themeValueForAttribute:@"menu-offset" forSegment:segment inView:view] || CGSizeMakeZero(),
        location = CGPointMake(CGRectGetMinX(frame) + offset.width, CGRectGetMaxY(frame) + offset.height),
        minimumWidth = [menu minimumWidth];

    if ([view hasThemeState:CPThemeStateHUD])
        [menu setThemeState:CPThemeStateHUD];
    else
        [menu unsetThemeState:CPThemeStateHUD];

    [menu setMinimumWidth:Math.max(minimumWidth, CGRectGetWidth(frame))];

    [menu _popUpMenuPositioningItem:nil
                         atLocation:location
                               topY:CGRectGetMinY(frame)
                            bottomY:CGRectGetMaxY(frame)
                             inView:view
                           callback:function(aMenu)
    {
        [aMenu setMinimumWidth:minimumWidth];
        [cell _clearTrackedSegment];
    }];
}

/*!
    Stops tracking. If the primary button was released over an enabled
    segment, select-one selects it and select-any toggles it.
*/
- (void)stopTracking:(CGPoint)lastPoint at:(CGPoint)stopPoint inView:(CPView)aView mouseIsUp:(BOOL)mouseIsUp
{
    /*
        The session has ended by now, so the tracked segment is the one that
        -_stopTrackingAt:result:mouseIsUp: found under the release.
    */
    if (!mouseIsUp || _trackedSegment === -1)
        return;

    switch (_trackingMode)
    {
        case CPSegmentSwitchTrackingSelectOne:
            [self setSelectedSegment:_trackedSegment];
            break;

        case CPSegmentSwitchTrackingSelectAny:
            [self setSelected:!_segments[_trackedSegment]._isSelected forSegment:_trackedSegment];
            break;
    }
}

/*
    Ends the session. A release counts only over an enabled segment, so a
    release elsewhere sends no action. After the action, no segment is
    tracked: in the momentary modes the pressed segment reads as selected
    no longer.

    2026-12-09: CPCell counts every release when the cell tracks until the
    release, and then goes to its next state; the segmented cell keeps that
    step, as Apple documents no other, and its state does not affect the
    look of the segments.
*/
- (void)_stopTrackingAt:(CGPoint)aPoint result:(BOOL)aResult mouseIsUp:(BOOL)mouseIsUp
{
    var view = _trackingSession ? _trackingSession.view : nil;

    [self _stopAwaitingSegmentMenu];

    if (view)
        [self _trackSegmentAtPoint:aPoint inView:view];

    [super _stopTrackingAt:aPoint result:(aResult && _trackedSegment !== -1) mouseIsUp:mouseIsUp];

    [self _clearTrackedSegment];
}

/*
    Cancels the session: no segment is chosen, and none stays tracked.
*/
- (void)_cancelTracking
{
    [self _stopAwaitingSegmentMenu];
    [super _cancelTracking];
    [self _clearTrackedSegment];
}

/*
    Highlights the segment at anIndex, or none for -1, outside a tracking
    session.

    2026-12-09: For CPSegmentedControl's -drawSegmentBezel:highlight:, kept
    from its earlier form for compatibility, which a control that tracks
    the pointer itself (CPTabView's tabs) uses. The cell uses it too, to
    keep a segment pressed while its menu is open. The segment becomes the
    tracked segment, so in the momentary modes it also reads as selected,
    as a pressed segment does.
*/
- (void)_setTrackedSegment:(CPInteger)anIndex
{
    var segment = (anIndex !== -1 && [self _segmentAtIndex:anIndex]) ? anIndex : -1;

    if (segment === _trackedSegment)
        return;

    _trackedSegment = segment;
    [self _updateControlView];
}

/*
    Ends the tracked segment, and tells the control view if there was one.
*/
- (void)_clearTrackedSegment
{
    if (_trackedSegment === -1)
        return;

    _trackedSegment = -1;
    _doubleValueForSelectedSegment = 0.0;

    [self _updateControlView];
}

/*!
    Returns where an event falls in the cell: CPCellHitContentArea and
    CPCellHitTrackableArea over an enabled segment in an enabled cell,
    CPCellHitContentArea over any other segment, otherwise CPCellHitNone.
    @param anEvent the event
    @param cellFrame the frame of the cell in the coordinates of aView
    @param aView the view that shows the cell
*/
- (CPCellHitResult)hitTestForEvent:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView
{
    var cell = self;

    return [self _performWithActiveView:aView function:function()
    {
        var point = [aView convertPoint:[anEvent locationInWindow] fromView:nil],
            segment = [cell _segmentAtPoint:point inFrame:cellFrame view:aView];

        if (segment === -1)
            return CPCellHitNone;

        return CPCellHitContentArea | ([cell isEnabled] && cell._segments[segment]._isEnabled ? CPCellHitTrackableArea : 0);
    }];
}

@end
