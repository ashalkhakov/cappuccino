/*
 * CPCibAuxiliaryActionConnector.j
 * AppKit
 *
 * Copyright 2026, The Cappuccino Project.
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

@import "CPCibConnector.j"

var CPCibAuxiliaryActionConnectorTriggerKey = @"CPCibAuxiliaryActionConnectorTriggerKey";

/*!
    The connection of an action a control has beside its action: a table view's
    double action, which Interface Builder writes as
    <action trigger="doubleAction" selector="..." target="..."/>. The trigger names
    the action: the source is sent set<Trigger>: with the selector, and its target is
    the destination.
*/
@implementation CPCibAuxiliaryActionConnector : CPCibConnector
{
    CPString    _trigger @accessors(property=trigger);
}

- (id)initWithCoder:(CPCoder)aCoder
{
    if (self = [super initWithCoder:aCoder])
        _trigger = [aCoder decodeObjectForKey:CPCibAuxiliaryActionConnectorTriggerKey];

    return self;
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    [super encodeWithCoder:aCoder];

    [aCoder encodeObject:_trigger forKey:CPCibAuxiliaryActionConnectorTriggerKey];
}

- (void)establishConnection
{
    var selectorName = _label,
        selectorNameLength = [selectorName length];

    if (selectorNameLength && selectorName.charAt(selectorNameLength - 1) !== ':')
        selectorName += ':';

    var selector = CPSelectorFromString(selectorName),
        setter = [_trigger length] ? CPSelectorFromString(@"set" + _trigger.charAt(0).toUpperCase() + _trigger.substring(1) + @":") : nil;

    // An action the source does not have is not a reason to stop loading the cib.
    if (!selector || !setter || ![_source respondsToSelector:setter])
    {
        CPLog.warn(@"Could not connect the " + _trigger + @" " + selectorName + @" of " + [_source description]);
        return;
    }

    if (_destination && ![_destination respondsToSelector:selector])
        CPLog.warn(@"Could not connect the " + _trigger + @" " + selectorName + @" to target of class " + [_destination className]);

    [_source performSelector:setter withObject:selector];

    if (_destination && [_source respondsToSelector:@selector(setTarget:)])
        [_source setTarget:_destination];
}

@end
