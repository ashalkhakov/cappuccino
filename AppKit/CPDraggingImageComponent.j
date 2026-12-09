/*
 *  CPDraggingImageComponent.j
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

@import <Foundation/CPException.j>
@import <Foundation/CPGeometry.j>
@import <Foundation/CPObject.j>
@import <Foundation/CPString.j>

/*
    2026-12-09: The keys have the same string values as canonical
    AppKit's NSDraggingImageComponentIconKey ("icon") and
    NSDraggingImageComponentLabelKey ("label"). Apple's header does not
    give the values; they are the values of the constants in the macOS 27
    SDK. With the same values, a key read from data written for canonical
    AppKit compares equal.
*/

/*!
    The key of a component that is an image of the dragged item.
*/
CPDraggingImageComponentIconKey = @"icon";

/*!
    The key of a component that is a text label of the dragged item, for
    example a file name.
*/
CPDraggingImageComponentLabelKey = @"label";

/*!
    @ingroup appkit
    @class CPDraggingImageComponent

    One part of the image of a dragged item: an image, a label, or a part
    that the application names itself. The parts of an item are drawn in
    order, each over the one before it.

    The key must be unique among the components of one item. The contents
    are the object that gives the look of the component, usually a CPImage.
    The frame is in the coordinates of the item's bounds: its origin is the
    item's top left corner. The item does not clip its components.
*/

/*
    2026-12-09: Canonical AppKit composes a drag image from components
    through its drag session API, NSDraggingItem and NSDraggingSession.
    Cappuccino has no counterpart of that API yet. The class exists so that the methods
    that return components, such as
    -[CPCell draggingImageComponentsWithFrame:inView:], have their declared
    return type. Cappuccino drags a view
    (-[CPView dragView:at:offset:event:pasteboard:source:slideBack:]), so a
    future drag session can accept a CPView as contents as well as a
    CPImage. Canonical AppKit accepts an NSImage or anything a CALayer
    accepts.

    Canonical AppKit's NSDraggingImageComponent does not conform to
    NSCopying or NSCoding, so this class does not conform to CPCopying or
    CPCoding.
*/
@implementation CPDraggingImageComponent : CPObject
{
    CPString    _key;
    id          _contents;
    CGRect      _frame;
}

/*!
    Returns a new component with the key aKey, no contents and a zero
    frame.
    @param aKey the key of the component
*/
+ (CPDraggingImageComponent)draggingImageComponentWithKey:(CPString)aKey
{
    return [[self alloc] initWithKey:aKey];
}

/*!
    Initializes a component with the key aKey, no contents and a zero
    frame. This is the designated initializer.
    @param aKey the key of the component
*/
- (id)initWithKey:(CPString)aKey
{
    /*
        2026-12-09: The superclass initializer is called directly, because
        -init of this class raises (see -init).
    */
    self = [super init];

    if (self)
    {
        /*
            2026-12-09: Canonical AppKit accepts a nil key and keeps it;
            this class does the same. A nil key is not unique among the components of
            an item, so a drag session cannot tell such components apart.
        */
        _key = aKey;
        _contents = nil;
        _frame = CGRectMakeZero();
    }

    return self;
}

/*!
    Not available. Use -initWithKey:. Raises CPInvalidArgumentException.
*/
- (id)init
{
    /*
        2026-12-09: Canonical AppKit declares -init unavailable, so a call
        to it does not compile. Objective-J has no such check, so the call raises at
        run time. Implication: +new raises too, and so does any code that
        makes a component with -init.
    */
    [CPException raise:CPInvalidArgumentException
                reason:@"-[CPDraggingImageComponent init] is unavailable; use -initWithKey:"];

    return nil;
}

/*!
    Returns the key of the component.
*/
- (CPString)key
{
    return _key;
}

/*!
    Sets the key of the component. The key must be unique among the
    components of one dragged item.
    @param aKey the new key
*/
- (void)setKey:(CPString)aKey
{
    /*
        2026-12-09: Canonical AppKit copies the key. A CPString cannot
        change after it is made, so keeping the string gives the same
        result.
    */
    _key = aKey;
}

/*!
    Returns the object that gives the look of the component, or nil.
*/
- (id)contents
{
    return _contents;
}

/*!
    Sets the object that gives the look of the component, usually a
    CPImage. The component keeps the object; it does not copy it.
    @param anObject the new contents, or nil
*/
- (void)setContents:(id)anObject
{
    _contents = anObject;
}

/*!
    Returns the frame of the component, in the coordinates of the bounds of
    its dragged item.
*/
- (CGRect)frame
{
    /*
        2026-12-09: In canonical AppKit the frame is an NSRect, a value. A CGRect in
        Cappuccino is an object, so the component stores and returns copies,
        as -[CPView frame] does. A change to a rectangle that was set or
        returned does not change the component.
    */
    return CGRectMakeCopy(_frame);
}

/*!
    Sets the frame of the component, in the coordinates of the bounds of
    its dragged item.
    @param aFrame the new frame
*/
- (void)setFrame:(CGRect)aFrame
{
    _frame = CGRectMakeCopy(aFrame);
}

/*!
    Returns a description of the component: its key, frame and contents.
*/
- (CPString)description
{
    /*
        2026-12-09: The order and labels follow the description of
        canonical AppKit's NSDraggingImageComponent: key, frame, contents.
        The prefix is the description of CPObject. A nil key or nil contents
        read "nil", as nil does in other Cappuccino descriptions; canonical
        AppKit writes "(null)".
    */
    return [super description] +
           @" key:" + (_key === nil ? @"nil" : _key) +
           @" frame:" + CGStringFromRect(_frame) +
           @" contents:" + (_contents ? [_contents description] : @"nil");
}

@end
