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

@import "CPCellCore.j"

@implementation CPCell (TargetAction)

/*
    2026-12-08: In AppKit, NSCell has no target, action or tag of its
    own. Its setters raise CPInternalInconsistencyException; CPActionCell
    implements them.
*/

- (id)target
{
    return nil;
}

- (void)setTarget:(id)aTarget
{
}

- (SEL)action
{
    return nil;
}

- (void)setAction:(SEL)anAction
{
}

- (CPInteger)tag
{
    return -1;
}

- (void)setTag:(CPInteger)aTag
{
}

- (CPInteger)sendActionOn:(CPInteger)aMask
{
    return 0;
}

- (BOOL)isContinuous
{
    return NO;
}

- (void)setContinuous:(BOOL)shouldBeContinuous
{
}

- (BOOL)sendsActionOnEndEditing
{
    return NO;
}

- (void)setSendsActionOnEndEditing:(BOOL)shouldSend
{
}

- (void)performClick:(id)sender
{
}

@end
