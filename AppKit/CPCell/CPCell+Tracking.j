/*
 *  CPCell+Tracking.j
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
@import "CPCursor.j"
@import "CPEvent.j"

@global CPApp

/*
    2026-12-08: In AppKit, -trackMouse:inRect:ofView:untilMouseUp: runs a
    modal event loop and returns when tracking ends. A browser cannot block
    for events, so CPCell tracks asynchronously:

    - -trackMouse:inRect:ofView:untilMouseUp: starts a tracking session and
      returns NO at once. The session gets each next event through
      -[CPApplication setCallback:forNextEventMatchingMask:untilDate:inMode:dequeue:].
    - The session calls -startTrackingAt:inView:,
      -continueTracking:at:inView: and -stopTracking:at:inView:mouseIsUp:
      as AppKit does, and sends the action on the events of the
      -sendActionOn: mask. Periodic actions use
      +[CPEvent startPeriodicEventsAfterDelay:withPeriod:], as in AppKit.
    - When the session ends, the cell sends
      -_cell:didStopTrackingWithResult:mouseIsUp: to the view, if the view
      responds to it. The result is the value that AppKit's method returns;
      mouseIsUp tells whether the primary button is released. The view gets
      this message once for each call of
      -trackMouse:inRect:ofView:untilMouseUp:. After a result with mouseIsUp
      NO, the view tracks the rest of the gesture itself, as NSControl does.
    - A change of the window of the view during a session cancels it.

    A session asks for one event at a time, so it holds no callback after
    it ends inside an event. CPApplication cannot remove an event callback:
    a session that -_cancelTracking ends between two events leaves one
    callback, which takes the next event of the gesture and ignores it. A
    new session on the same cell uses that callback instead.

*/

/*
    2026-12-08: The mask always includes CPPeriodicMask. A callback cannot
    be removed or changed, and a pending callback can serve a later session
    that is continuous. A session that is not continuous ignores periodic
    events.
*/
var CPCellTrackingEventMask = CPLeftMouseDraggedMask | CPLeftMouseUpMask | CPPeriodicMask;

@implementation CPCell (Tracking)

/*!
    Returns YES if the cell tracks the pointer until the primary button is
    released, NO if tracking stops when the pointer leaves the cell. CPCell
    returns NO.
*/
+ (BOOL)prefersTrackingUntilMouseUp
{
    return NO;
}

/*!
    Starts tracking the pointer in the cell and returns NO at once. Tracking
    continues asynchronously; when it ends, the cell sends
    -_cell:didStopTrackingWithResult:mouseIsUp: to the view. The result is
    YES if the primary button was released anywhere (untilMouseUp YES) or
    in cellFrame (untilMouseUp NO), otherwise NO.

    A disabled cell does not track. With untilMouseUp NO, the cell does not
    track if the event is outside cellFrame. In both cases the view gets
    the result NO at once.

    A call while the cell is tracking cancels the current session first.

    @param anEvent the event that starts tracking, usually a
    CPLeftMouseDown event
    @param cellFrame the frame of the cell in the coordinates of aView
    @param aView the view in which the cell is tracked; it becomes the
    control view of an action cell
    @param untilMouseUp YES to track until the primary button is released,
    NO to stop when the pointer leaves cellFrame
    @return NO
*/
- (BOOL)trackMouse:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView untilMouseUp:(BOOL)untilMouseUp
{
    /*
        2026-12-08: While it tracks, the cell reads theme values through the
        view in which it is tracked, as it does through the view in which it
        is drawn (see the theme values in CPCellCore.j).
    */
    var cell = self;

    [self _performWithActiveView:aView function:function()
    {
        [cell _startTrackingWithEvent:anEvent inRect:cellFrame ofView:aView untilMouseUp:untilMouseUp];
    }];

    return NO;
}

/*
    Starts a tracking session; see -trackMouse:inRect:ofView:untilMouseUp:.
*/
- (void)_startTrackingWithEvent:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView untilMouseUp:(BOOL)untilMouseUp
{
    /*
        2026-12-08: AppKit's modal loop cannot overlap a second call. Here a
        second call can come before the first session ends, so it cancels
        that session; each call still gets exactly one result.
    */
    [self _cancelTracking];
    [self setControlView:aView];

    var point = [aView convertPoint:[anEvent locationInWindow] fromView:nil];

    /*
        2026-12-08: Apple documents that a disabled cell does not track.
        With untilMouseUp NO, tracking stops when the pointer is outside
        cellFrame, so it does not start there; GNUstep makes the same test
        before -startTrackingAt:inView:.
    */
    if (![self isEnabled] || (!untilMouseUp && !CGRectContainsPoint(cellFrame, point)))
    {
        [self _sendTrackingResult:NO mouseIsUp:NO toView:aView];
        return;
    }

    var isMouseDown = [anEvent type] === CPLeftMouseDown,
        session = {
            view: aView,
            window: [aView window],
            frame: CGRectMakeCopy(cellFrame),
            untilMouseUp: !!untilMouseUp,
            lastPoint: point,
            continues: NO,
            isPeriodic: NO
        };

    /*
        2026-12-08: A control calls this method again with a drag event when
        the pointer comes back into the cell. Only a press sets the flags
        and sends the action on CPLeftMouseDownMask, so that one press
        counts once.
    */
    if (isMouseDown)
        _mouseDownFlags = [anEvent modifierFlags];

    _trackingSession = session;

    session.continues = [self startTrackingAt:point inView:aView];

    if (_trackingSession !== session)
        return;

    if (isMouseDown && (_sendActionMask & CPLeftMouseDownMask))
    {
        [self _sendActionFromView:aView sender:aView];

        if (_trackingSession !== session)
            return;
    }

    /*
        2026-12-08: AppKit sends periodic actions on NSPeriodic events, which
        +[NSEvent startPeriodicEventsAfterDelay:withPeriod:] generates with
        the values of -getPeriodicDelay:interval:. CPEvent has the same
        mechanism, so the cell uses it rather than a timer of its own.
    */
    if (_sendActionMask & CPPeriodicMask)
    {
        var delay = 0.0,
            interval = 0.0;

        [self getPeriodicDelay:@ref(delay) interval:@ref(interval)];
        [CPEvent startPeriodicEventsAfterDelay:delay withPeriod:interval];

        session.isPeriodic = YES;
    }

    [self _awaitTrackingEvent];
}

/*!
    Starts tracking the pointer in the cell.
    @return YES if the cell sends its action continuously or as the pointer
    is dragged
*/
- (BOOL)startTrackingAt:(CGPoint)startPoint inView:(CPView)aView
{
    return (_sendActionMask & (CPPeriodicMask | CPLeftMouseDraggedMask)) !== 0;
}

/*!
    Returns YES if tracking continues. -trackMouse:inRect:ofView:untilMouseUp:
    calls it for each drag event after -startTrackingAt:inView: returns YES,
    until it returns NO.
    @return YES if the cell sends its action continuously or as the pointer
    is dragged
*/
- (BOOL)continueTracking:(CGPoint)lastPoint at:(CGPoint)currentPoint inView:(CPView)aView
{
    return (_sendActionMask & (CPPeriodicMask | CPLeftMouseDraggedMask)) !== 0;
}

/*!
    Stops tracking the pointer in the cell. CPCell does nothing.
    @param mouseIsUp YES if the primary button was released, NO if the
    pointer left the cell or tracking was cancelled
*/
- (void)stopTracking:(CGPoint)lastPoint at:(CGPoint)stopPoint inView:(CPView)aView mouseIsUp:(BOOL)mouseIsUp
{
}

/*!
    Returns the modifier flags of the last primary-button press that the
    cell tracked, or 0.
*/
- (unsigned)mouseDownFlags
{
    return _mouseDownFlags;
}

/*!
    Returns the delay before the first periodic action and the interval
    between periodic actions, in seconds. CPCell returns 0.2 and 0.025.
    AppKit returns the values through pointers; Cappuccino takes references
    made with @ref().
    @param delayRef a reference that receives the delay
    @param intervalRef a reference that receives the interval
*/
- (void)getPeriodicDelay:(Function)delayRef interval:(Function)intervalRef
{
    @deref(delayRef) = 0.2;
    @deref(intervalRef) = 0.025;
}

/*!
    Returns where an event falls in the cell, as a mask of CPCellHitResult
    values.
    - An image cell: CPCellHitContentArea if the event is in its image,
      otherwise CPCellHitNone.
    - A text cell with text: CPCellHitContentArea if the event is in its
      title rectangle, with CPCellHitEditableTextArea if the cell is
      enabled; otherwise CPCellHitNone. A text cell without text returns
      CPCellHitNone.
    - A null cell: CPCellHitContentArea, with CPCellHitTrackableArea if the
      cell is enabled.
    @param anEvent the event
    @param cellFrame the frame of the cell in the coordinates of aView
    @param aView the view that shows the cell
*/
- (CPCellHitResult)hitTestForEvent:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView
{
    var cell = self;

    return [self _performWithActiveView:aView function:function()
    {
        var point = [aView convertPoint:[anEvent locationInWindow] fromView:nil];

        switch ([cell type])
        {
            case CPImageCellType:
                if ([cell image] && CGRectContainsPoint([cell _imageFrameInRect:[cell imageRectForBounds:cellFrame]], point))
                    return CPCellHitContentArea;

                return CPCellHitNone;

            /*
                2026-12-08: Apple documents a hit "in the text". The title
                rectangle stands for the text: the bounds of the glyphs need
                a DOM to measure, and the title rectangle is where the text
                draws and where editing starts.
            */
            case CPTextCellType:
                if (![[cell stringValue] length] || !CGRectContainsPoint([cell titleRectForBounds:cellFrame], point))
                    return CPCellHitNone;

                return CPCellHitContentArea | ([cell isEnabled] ? CPCellHitEditableTextArea : 0);
        }

        /*
            2026-12-08: Apple documents that a null cell returns the content
            area, and the trackable area too if it is enabled and would
            track. An enabled cell tracks; GNUstep makes the same test.
        */
        return CPCellHitContentArea | ([cell isEnabled] ? CPCellHitTrackableArea : 0);
    }];
}

/*!
    Adds a cursor rectangle that shows the I-beam cursor over the visible
    part of the cell in aView, if the cell is an enabled text cell that is
    selectable or editable. A view calls this from its -resetCursorRects.
    @param cellFrame the frame of the cell in the coordinates of aView
    @param aView the view that shows the cell
*/
- (void)resetCursorRect:(CGRect)cellFrame inView:(CPView)aView
{
    if ([self type] !== CPTextCellType || ![self isEnabled] || !([self isSelectable] || [self isEditable]))
        return;

    /*
        2026-12-08: AppKit documents that cursor rectangles are not clipped
        by superviews, and that the caller must confine each rectangle to
        the visible rectangle of the view. The cell is that caller, so it
        adds only the visible part of its frame, and nothing when no part is
        visible. Otherwise the I-beam would show over what lies outside the
        visible part, for example in a clip view.
    */
    var visibleFrame = CGRectIntersection(cellFrame, [aView visibleRect]);

    if (CGRectIsEmpty(visibleFrame))
        return;

    [aView addCursorRect:visibleFrame cursor:[CPCursor IBeamCursor]];
}

// MARK: - Tracking session

/*
    Asks CPApp for the next event of the gesture, unless a request is
    already pending.
*/
- (void)_awaitTrackingEvent
{
    if (_hasPendingTrackingEvent)
        return;

    _hasPendingTrackingEvent = YES;

    var cell = self;

    [CPApp setCallback:function(anEvent)
    {
        [cell _trackingEvent:anEvent];
    } forNextEventMatchingMask:CPCellTrackingEventMask untilDate:nil inMode:nil dequeue:YES];
}

/*
    Handles the next event of the gesture, with the view of the session as
    the view through which the cell reads theme values.
*/
- (void)_trackingEvent:(CPEvent)anEvent
{
    _hasPendingTrackingEvent = NO;

    var cell = self,
        view = _trackingSession ? _trackingSession.view : nil;

    [self _performWithActiveView:view function:function()
    {
        [cell _handleTrackingEvent:anEvent];
    }];
}

/*
    Handles the next event of the gesture.
*/
- (void)_handleTrackingEvent:(CPEvent)anEvent
{
    var type = [anEvent type],
        session = _trackingSession;

    /* The session was cancelled between two events: ignore this event. */
    if (!session)
        return;

    var view = session.view;

    /*
        2026-12-08: A view that moves to another window, or leaves its
        window, during a session has coordinates that no longer match the
        events. AppKit's modal loop cannot meet this case; the cell cancels.
    */
    if ([view window] !== session.window)
    {
        [self _cancelTracking];
        return;
    }

    if (type === CPPeriodic)
    {
        if (session.isPeriodic)
            [self _sendActionFromView:view sender:view];

        if (_trackingSession === session)
            [self _awaitTrackingEvent];

        return;
    }

    var point = [view convertPoint:[anEvent locationInWindow] fromView:nil],
        isInside = CGRectContainsPoint(session.frame, point);

    /*
        2026-12-08: Apple documents the result: with untilMouseUp YES, YES
        for a release anywhere; with untilMouseUp NO, YES for a release in
        cellFrame. A release outside cellFrame without a drag before it
        counts as the pointer leaving the cell.
    */
    if (type === CPLeftMouseUp)
    {
        [self _stopTrackingAt:point result:(isInside || session.untilMouseUp) mouseIsUp:YES];
        return;
    }

    if (!isInside && !session.untilMouseUp)
    {
        [self _stopTrackingAt:point result:NO mouseIsUp:NO];
        return;
    }

    /*
        2026-12-08: Apple documents that -continueTracking:at:inView: is
        called for drag events after -startTrackingAt:inView: returns YES,
        until it returns NO; tracking itself continues until the release.
    */
    if (session.continues)
    {
        session.continues = [self continueTracking:session.lastPoint at:point inView:view];

        if (_trackingSession !== session)
            return;
    }

    if (_sendActionMask & CPLeftMouseDraggedMask)
    {
        [self _sendActionFromView:view sender:view];

        if (_trackingSession !== session)
            return;
    }

    session.lastPoint = point;

    [self _awaitTrackingEvent];
}

/*
    Ends the session. aResult is YES if the primary button was released
    anywhere (untilMouseUp YES) or in the cell (untilMouseUp NO); the cell
    then goes to its next state and sends its action on CPLeftMouseUpMask.
    mouseIsUp tells the view whether the primary button is released.
*/
- (void)_stopTrackingAt:(CGPoint)aPoint result:(BOOL)aResult mouseIsUp:(BOOL)mouseIsUp
{
    var session = _trackingSession,
        view = session.view;

    _trackingSession = nil;

    if (session.isPeriodic)
        [CPEvent stopPeriodicEvents];

    /*
        2026-12-08: Apple documents the flag of -stopTracking:at:inView:mouseIsUp:
        as YES for a release and NO when the pointer left the cell, so a
        release that does not count passes NO. A release that counts sets
        the next state before the action, so the target reads the new state;
        Apple does not document this step, GNUstep does it in this method.
    */
    [self stopTracking:session.lastPoint at:aPoint inView:view mouseIsUp:aResult];

    if (aResult)
    {
        [self setNextState];

        if (_sendActionMask & CPLeftMouseUpMask)
            [self _sendActionFromView:view sender:view];
    }

    [self _sendTrackingResult:aResult mouseIsUp:mouseIsUp toView:view];
}

/*
    Cancels the session, if there is one: the cell stops tracking as if the
    pointer had left it, and the view gets the result NO. A control calls
    this when it can no longer track, for example when it leaves its window.
*/
- (void)_cancelTracking
{
    var session = _trackingSession;

    if (!session)
        return;

    _trackingSession = nil;

    if (session.isPeriodic)
        [CPEvent stopPeriodicEvents];

    [self stopTracking:session.lastPoint at:session.lastPoint inView:session.view mouseIsUp:NO];
    [self _sendTrackingResult:NO mouseIsUp:NO toView:session.view];
}

/*
    Returns YES while a session is active.
*/
- (BOOL)_isTracking
{
    return !!_trackingSession;
}

/*
    Tells the view that tracking ended.

    2026-12-08: The message is private. It replaces the return value of
    AppKit's method, which a browser cannot give, and the control needs it
    to finish its own tracking. It stays private so that no public API is
    added that AppKit does not have.
*/
- (void)_sendTrackingResult:(BOOL)aResult mouseIsUp:(BOOL)mouseIsUp toView:(CPView)aView
{
    if (aView && [aView respondsToSelector:@selector(_cell:didStopTrackingWithResult:mouseIsUp:)])
        [aView _cell:self didStopTrackingWithResult:aResult mouseIsUp:mouseIsUp];
}

@end
