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

/*
    2026-12-08: -trackMouse:inRect:ofView:untilMouseUp:,
    -hitTestForEvent:inRect:ofView: and -resetCursorRect:inView: are not
    implemented yet. In AppKit, -trackMouse:inRect:ofView:untilMouseUp:
    runs a modal event loop until the primary button is released or the
    pointer leaves the cell, then
    returns. A browser cannot block for events. Cappuccino gets each next
    event through
    -[CPApplication setTarget:selector:forNextEventMatchingMask:untilDate:inMode:dequeue:].
*/

@implementation CPCell (Tracking)

/*!
    Returns YES if the cell tracks the pointer until the primary button is
    released, NO if tracking stops when the pointer leaves the cell. CPCell returns NO.
*/
+ (BOOL)prefersTrackingUntilMouseUp
{
    return NO;
}

- (BOOL)trackMouse:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView untilMouseUp:(BOOL)untilMouseUp
{
    return NO;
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
    Returns YES if tracking continues.
    @return YES if the cell sends its action continuously or as the pointer
    is dragged
*/
- (BOOL)continueTracking:(CGPoint)lastPoint at:(CGPoint)currentPoint inView:(CPView)aView
{
    return (_sendActionMask & (CPPeriodicMask | CPLeftMouseDraggedMask)) !== 0;
}

/*!
    Stops tracking the pointer in the cell. CPCell does nothing.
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

- (CPCellHitResult)hitTestForEvent:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView
{
    return CPCellHitNone;
}

- (void)resetCursorRect:(CGRect)cellFrame inView:(CPView)aView
{
}

@end
