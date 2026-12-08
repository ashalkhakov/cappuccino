/*
 *  CPCell+Editing.j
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

@class CPText

/*
    2026-12-08: -setUpFieldEditorAttributes:,
    -editWithFrame:inView:editor:delegate:event:,
    -selectWithFrame:inView:editor:delegate:start:length: and -endEditing:
    are not implemented yet. Cappuccino has no field editor: CPWindow has no
    fieldEditor:forObject:, and CPTextField edits through its own DOM input
    element.
*/

@implementation CPCell (Editing)

/*!
    Returns a field editor of the cell's own for editing in the view.
    CPCell returns nil, so the window supplies the field editor.
*/
- (CPText)fieldEditorForView:(CPView)aView
{
    return nil;
}

- (CPText)setUpFieldEditorAttributes:(CPText)textObject
{
    return textObject;
}

- (void)editWithFrame:(CGRect)aRect inView:(CPView)aView editor:(CPText)textObject delegate:(id)aDelegate event:(CPEvent)anEvent
{
}

- (void)selectWithFrame:(CGRect)aRect inView:(CPView)aView editor:(CPText)textObject delegate:(id)aDelegate start:(CPInteger)selStart length:(CPInteger)selLength
{
}

- (void)endEditing:(CPText)textObject
{
}

/*!
    Returns YES if the field editor posts text change notifications while
    the user edits marked text. CPCell returns NO.
*/
- (BOOL)wantsNotificationForMarkedText
{
    return NO;
}

@end
