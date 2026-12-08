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

@implementation CPCell (Tracking)

+ (BOOL)prefersTrackingUntilMouseUp
{
    return NO;
}

/*
    2026-12-08: In AppKit this method runs a modal event loop until the
    mouse goes up or leaves the cell, then returns. A browser cannot
    block for events. Cappuccino gets each next event through
    -[CPApplication setTarget:selector:forNextEventMatchingMask:untilDate:inMode:dequeue:].
*/
- (BOOL)trackMouse:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView untilMouseUp:(BOOL)untilMouseUp
{
    return NO;
}

- (BOOL)startTrackingAt:(CGPoint)startPoint inView:(CPView)aView
{
    return NO;
}

- (BOOL)continueTracking:(CGPoint)lastPoint at:(CGPoint)currentPoint inView:(CPView)aView
{
    return NO;
}

- (void)stopTracking:(CGPoint)lastPoint at:(CGPoint)stopPoint inView:(CPView)aView mouseIsUp:(BOOL)mouseIsUp
{
}

/*
    2026-12-08: AppKit returns the two values through pointers.
    Cappuccino passes references made with @ref().
*/
- (void)getPeriodicDelay:(Function)delayRef interval:(Function)intervalRef
{
}

- (CPCellHitResult)hitTestForEvent:(CPEvent)anEvent inRect:(CGRect)cellFrame ofView:(CPView)aView
{
    return CPCellHitNone;
}

- (void)resetCursorRect:(CGRect)cellFrame inView:(CPView)aView
{
}

@end
