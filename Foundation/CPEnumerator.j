/*
 * CPEnumerator.j
 * Foundation
 *
 * Created by Francisco Tolmasky.
 * Copyright 2008, 280 North, Inc.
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

@import "CPObject.j"

/*!
    @class CPEnumerator
    @ingroup foundation
    @brief Defines an interface for enumerators.

    CPEnumerator is a superclass that defines an interface for subclasses
    to follow: a subclass implements -nextObject. The purpose of an
    enumerator is to be a convenient system for traversing over the elements
    of a collection of objects.
*/
@implementation CPEnumerator : CPObject

/*!
    Returns the next object in the collection.
    No particular ordering is guaranteed.
*/
- (id)nextObject
{
    return nil;
}

/*!
    Returns the objects the enumerator has not given yet, in the order
    -nextObject gives them, and leaves the enumerator exhausted.
*/
- (CPArray)allObjects
{
    var objects = [],
        object;

    // Not a falsy test: 0 and the empty string are objects of a collection.
    while ((object = [self nextObject]) != nil)
        objects.push(object);

    return objects;
}

@end
