/*
 *  CPCell+TargetAction.j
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

@import <Foundation/CPTimer.j>

@import "CPCellCore.j"

@global CPApp

@implementation CPCell (TargetAction)

// MARK: - Target, action and tag

/*
    CPCell has no target, action or tag of its own. The getters return the
    AppKit defaults and the setters raise CPInternalInconsistencyException.
    CPActionCell implements all three.
*/

/*!
    Returns the target of the cell. CPCell returns nil.
*/
- (id)target
{
    return nil;
}

/*!
    CPCell raises CPInternalInconsistencyException.
*/
- (void)setTarget:(id)aTarget
{
    [CPException raise:CPInternalInconsistencyException reason:@"-[CPCell setTarget:]: a CPCell has no target; use a CPActionCell"];
}

/*!
    Returns the action of the cell. CPCell returns nil.
*/
- (SEL)action
{
    return nil;
}

/*!
    CPCell raises CPInternalInconsistencyException.
*/
- (void)setAction:(SEL)anAction
{
    [CPException raise:CPInternalInconsistencyException reason:@"-[CPCell setAction:]: a CPCell has no action; use a CPActionCell"];
}

/*!
    Returns the tag of the cell. CPCell returns -1.
*/
- (CPInteger)tag
{
    return -1;
}

/*!
    CPCell raises CPInternalInconsistencyException.
*/
- (void)setTag:(CPInteger)aTag
{
    [CPException raise:CPInternalInconsistencyException reason:@"-[CPCell setTag:]: a CPCell has no tag; use a CPActionCell"];
}

// MARK: - Sending the action

/*!
    Sets the events on which the cell sends its action while it tracks the
    pointer. Only CPLeftMouseDownMask, CPLeftMouseUpMask,
    CPLeftMouseDraggedMask and CPPeriodicMask have an effect. The default
    is CPLeftMouseUpMask.
    @return the previous mask
*/
- (CPInteger)sendActionOn:(CPInteger)aMask
{
    var previousMask = _sendActionMask;

    _sendActionMask = aMask;

    return previousMask;
}

/*!
    Returns YES if the cell sends its action continuously while it tracks
    the pointer.
*/
- (BOOL)isContinuous
{
    return (_sendActionMask & CPPeriodicMask) !== 0;
}

/*!
    Sets whether the cell sends its action continuously while it tracks the
    pointer. CPCell sets or clears CPPeriodicMask; a subclass that sends its
    action as the pointer is dragged overrides this to use
    CPLeftMouseDraggedMask.
*/
- (void)setContinuous:(BOOL)shouldBeContinuous
{
    if (shouldBeContinuous)
        _sendActionMask |= CPPeriodicMask;
    else
        _sendActionMask &= ~CPPeriodicMask;
}

/*!
    Returns YES if the control of the cell sends its action when editing of
    the cell ends.
*/
- (BOOL)sendsActionOnEndEditing
{
    return _sendsActionOnEndEditing;
}

/*!
    Sets whether the control of the cell sends its action when editing of
    the cell ends.
*/
- (void)setSendsActionOnEndEditing:(BOOL)shouldSend
{
    _sendsActionOnEndEditing = !!shouldSend;
}

/*!
    Simulates a click on the cell. A disabled cell does nothing. The cell
    highlights in its control view, goes to its next state and sends its
    action to its target. The sender is the control view if there is one,
    otherwise anObject. Raises CPInternalInconsistencyException if the
    action cannot be sent.
    @param anObject the sender to use if the cell has no control view
*/
- (void)performClick:(id)anObject
{
    if (![self isEnabled])
        return;

    var controlView = [self controlView],
        action = [self action];

    /*
        2026-12-08: Apple documents only that the cell sends its action. The
        highlight and the change to the next state make the click visible
        and give a check box or radio cell its new state before the target
        reads it, as a real click does; GNUstep does the same.
    */
    if (controlView)
        [self highlight:YES withFrame:[controlView bounds] inView:controlView];

    try
    {
        [self setNextState];

        if (action && ![self _sendActionFromView:controlView sender:anObject])
            [CPException raise:CPInternalInconsistencyException reason:@"-[CPCell performClick:]: the action " + CPStringFromSelector(action) + " could not be sent"];
    }
    finally
    {
        if (controlView)
        {
            /*
                2026-12-08: The highlight goes after 0.1 seconds, the delay
                that -[CPControl performClick:] uses. A browser shows no
                change that is undone in the same turn of the event loop.
            */
            var cell = self;

            [CPTimer scheduledTimerWithTimeInterval:0.1 callback:function()
            {
                [cell highlight:NO withFrame:[controlView bounds] inView:controlView];
            } repeats:NO];
        }
    }
}

/*
    Sends the action of the cell to its target. A control view that
    implements -sendAction:to: sends it; otherwise CPApp sends it, from the
    view if there is one, or from aSender.
    Returns YES if the action was sent, NO if the cell has no action or no
    object received it.
*/
- (BOOL)_sendActionFromView:(CPView)aView sender:(id)aSender
{
    var action = [self action];

    /*
        2026-12-08: AppKit cells send their action through the control,
        with -[NSControl sendAction:to:]. CPControl's version also updates
        the value binding, so the control's own method is used when the
        view has one.

        2026-12-09: The control's method is called also when the cell has no
        action. A control bound to a model without an action, such as a
        segmented control bound by its selected index, writes a change to
        the model only in -sendAction:to:; without the call, a press changed
        the control and not the model. With no action, CPControl's method
        updates the bindings and sends nothing.
    */
    if (aView && [aView respondsToSelector:@selector(sendAction:to:)])
        return [aView sendAction:action to:[self target]];

    if (!action)
        return NO;

    return [CPApp sendAction:action to:[self target] from:(aView || aSender)];
}

@end
