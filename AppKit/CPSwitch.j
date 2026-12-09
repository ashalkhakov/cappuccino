/*
 *  CPSwitch.j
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

@import "CPControl.j"
@import "CPWorkspace.j"

@global CPApp

/*
    2026-12-09: Canonical AppKit's switch slides its knob, and fades its
    track to the new colour, when the user toggles it, and when state is set
    through the animator proxy; a plain -setState: moves the knob at once.
    Cappuccino animates the user's toggles (a click, a release after a drag,
    the Space key) with a CSS transition on the knob's position and the
    track's colour. The transition is set before the knob moves, and is off
    while the knob follows a drag. With reduced motion
    (-[CPWorkspace accessibilityDisplayShouldReduceMotion]) nothing
    animates. Setting state through an animator proxy does not animate yet.
*/
var CPSwitchAnimationDuration = @"150ms";

/*!
    @ingroup appkit
    @class CPSwitch

    A control for one setting that is either on or off, drawn as a knob on
    a track. A click toggles it; the knob can also be dragged to either
    side.
*/
/*
    2026-12-09: Canonical AppKit's NSSwitch (macOS 10.15) is an NSControl
    without a cell: +cellClass is nil (macOS 27.3). Its only property of its
    own is state; target, action, enabled state and control size come from
    the control. Behaviour, verified against canonical AppKit unless noted:
    - The switch keeps the value it is given (objectValue, integerValue),
      and state reports off for 0, mixed for -1 and on for any other value.
      Apple documents that any value other than off is drawn as on.
    - It is off, enabled and not continuous when made, accepts first
      responder, and sends its action on the release of a press.
    - A press tracks the pointer horizontally until the release, also
      outside the switch (checked by hand): the knob follows it and, on the
      release, settles on the nearer side; the midpoint decides. A click
      without a drag toggles the switch (assumed; the usual behaviour).
    - The action is sent when the state changes (assumed; a release that
      leaves the knob on its side changes nothing to act on).
    - The Space key toggles a focused switch, as it does a button. A check
      by hand did not show it, but the switch accepts first responder, and
      a focusable control that the keyboard cannot operate is a dead end.
    The size comes from the theme ("min-size", per control size), so that
    each theme sets the proportions. Canonical AppKit's switch is 54 by 24
    points at every control size on macOS 27; Aristo3 keeps the
    proportions of its other controls.
*/
@implementation CPSwitch : CPControl
{
    /* While a press is tracked: YES, and where the knob's left edge is */
    BOOL    _isTrackingKnob;
    float   _trackedKnobLeft;
    float   _trackingOffset;
    float   _trackingStartX;
    BOOL    _trackingMoved;

    /* YES when the next layout follows the user's toggle and animates */
    BOOL    _animatesNextLayout;
}

+ (CPString)defaultThemeClass
{
    return @"switch";
}

+ (CPDictionary)themeAttributes
{
    return @{
            @"track-color": [CPNull null],
            @"knob-color": [CPNull null],
            @"knob-inset": 2.0
        };
}

/*!
    Returns nil: a switch has no cell, as in canonical AppKit.
*/
+ (Class)cellClass
{
    return nil;
}

- (id)initWithFrame:(CGRect)aFrame
{
    self = [super initWithFrame:aFrame];

    if (self)
    {
        [self setObjectValue:CPOffState];
        _isTrackingKnob = NO;
    }

    return self;
}

- (id)initWithCoder:(CPCoder)aCoder
{
    self = [super initWithCoder:aCoder];

    if (self)
    {
        _isTrackingKnob = NO;

        /* The theme state follows the decoded value. */
        [self setObjectValue:[self objectValue]];
    }

    return self;
}

// MARK: - State

/*!
    Returns the position of the switch: CPOffState, CPOnState, or
    CPMixedState if that value was set.
*/
- (CPInteger)state
{
    var value = [self integerValue];

    if (value === CPOffState || value === CPMixedState)
        return value;

    return CPOnState;
}

/*!
    Sets the position of the switch. Any value other than CPOffState is
    drawn as on.
    @param aState the new state
*/
- (void)setState:(CPInteger)aState
{
    [self setObjectValue:aState];
}

/*!
    Returns the state that a click gives: on if the switch is off,
    otherwise off.
*/
- (CPInteger)nextState
{
    return [self state] === CPOffState ? CPOnState : CPOffState;
}

/*
    The theme state of the switch: selected when on, as Cappuccino themes
    give the on state of a control.
*/
- (void)setObjectValue:(id)aValue
{
    [super setObjectValue:aValue];

    if ([self state] === CPOffState)
        [self unsetThemeState:CPThemeStateSelected];
    else
        [self setThemeState:CPThemeStateSelected];
}

// MARK: - Sizing

/*!
    Resizes the switch to the size of its theme for its control size.
*/
- (void)sizeToFit
{
    var minSize = [self currentValueForThemeAttribute:@"min-size"];

    if (minSize && minSize.width > 0 && minSize.height > 0)
        [self setFrameSize:CGSizeMake(minSize.width, minSize.height)];
}

// MARK: - Drawing

/*
    The frame of the track, which fills the bounds.
*/
- (CGRect)_trackRect
{
    return [self bounds];
}

/*
    The width of the knob, a circle as high as the track less the inset
    above and below.
*/
- (float)_knobDiameter
{
    var inset = [self currentValueForThemeAttribute:@"knob-inset"] || 0.0;

    return Math.max(0.0, CGRectGetHeight([self bounds]) - 2.0 * inset);
}

/*
    The left edges of the knob at the off and on positions.
*/
- (float)_knobLeftForState:(BOOL)isOn
{
    var inset = [self currentValueForThemeAttribute:@"knob-inset"] || 0.0;

    return isOn ? CGRectGetWidth([self bounds]) - inset - [self _knobDiameter] : inset;
}

- (CGRect)_knobRect
{
    var inset = [self currentValueForThemeAttribute:@"knob-inset"] || 0.0,
        diameter = [self _knobDiameter],
        left = _isTrackingKnob ? _trackedKnobLeft : [self _knobLeftForState:[self state] !== CPOffState];

    return CGRectMake(left, inset, diameter, diameter);
}

- (CGRect)rectForEphemeralSubviewNamed:(CPString)aName
{
    if (aName === @"track-view")
        return [self _trackRect];

    if (aName === @"knob-view")
        return [self _knobRect];

    return [super rectForEphemeralSubviewNamed:aName];
}

- (CPView)createEphemeralSubviewNamed:(CPString)aName
{
    if (aName === @"track-view" || aName === @"knob-view")
        return [[CPView alloc] initWithFrame:CGRectMakeZero()];

    return [super createEphemeralSubviewNamed:aName];
}

- (void)layoutSubviews
{
    var animates = _animatesNextLayout && !_isTrackingKnob && ![[CPWorkspace sharedWorkspace] accessibilityDisplayShouldReduceMotion],
        knobTransition = animates ? @"left " + CPSwitchAnimationDuration + @" ease-out" : @"",
        trackTransition = animates ? @"background-color " + CPSwitchAnimationDuration + @" ease-out" : @"";

    _animatesNextLayout = NO;

    [self _setTransition:knobTransition ofEphemeralSubviewNamed:@"knob-view"];
    [self _setTransition:trackTransition ofEphemeralSubviewNamed:@"track-view"];

    var trackView = [self layoutEphemeralSubviewNamed:@"track-view"
                                           positioned:CPWindowBelow
                      relativeToEphemeralSubviewNamed:@"knob-view"],
        knobView = [self layoutEphemeralSubviewNamed:@"knob-view"
                                          positioned:CPWindowAbove
                     relativeToEphemeralSubviewNamed:@"track-view"];

    [trackView setBackgroundColor:[self currentValueForThemeAttribute:@"track-color"]];
    [knobView setBackgroundColor:[self currentValueForThemeAttribute:@"knob-color"]];
}

/*
    Sets the CSS transition of an ephemeral subview, if it exists already: a
    new subview appears in place, without animation.
*/
- (void)_setTransition:(CPString)aTransition ofEphemeralSubviewNamed:(CPString)aName
{
    var view = [self ephemeralSubviewNamed:aName];

    if (CPDOMAvailable && view && view._DOMElement)
        view._DOMElement.style.transition = aTransition;
}

// MARK: - Tracking

- (void)mouseDown:(CPEvent)anEvent
{
    if (![self isEnabled])
        return;

    var point = [self convertPoint:[anEvent locationInWindow] fromView:nil],
        knobLeft = [self _knobLeftForState:[self state] !== CPOffState];

    _isTrackingKnob = YES;
    _trackedKnobLeft = knobLeft;
    _trackingOffset = point.x - knobLeft;
    _trackingStartX = point.x;
    _trackingMoved = NO;

    [self highlight:YES];
    [self _awaitTrackingEvent];
}

- (void)_awaitTrackingEvent
{
    [CPApp setTarget:self selector:@selector(_trackSwitch:) forNextEventMatchingMask:CPLeftMouseDraggedMask | CPLeftMouseUpMask untilDate:nil inMode:nil dequeue:YES];
}

/*
    Follows a press: the knob moves with the pointer between its two
    positions; on the release it settles on the nearer side, or a click
    without a drag toggles the switch.
*/
- (void)_trackSwitch:(CPEvent)anEvent
{
    if (!_isTrackingKnob)
        return;

    var point = [self convertPoint:[anEvent locationInWindow] fromView:nil],
        offLeft = [self _knobLeftForState:NO],
        onLeft = [self _knobLeftForState:YES];

    /*
        2026-12-09: A press that moves no more than 2 points counts as a
        click, so a slight movement of the hand does not turn a click into a
        drag. The threshold is Cappuccino's choice; Apple documents none.
    */
    if (Math.abs(point.x - _trackingStartX) > 2.0)
        _trackingMoved = YES;

    if ([anEvent type] === CPLeftMouseUp)
    {
        var isOn = _trackingMoved ? (_trackedKnobLeft - offLeft > (onLeft - offLeft) / 2.0) : ([self state] === CPOffState);

        _isTrackingKnob = NO;
        [self highlight:NO];
        [self _setOn:isOn];

        return;
    }

    if (_trackingMoved)
    {
        _trackedKnobLeft = Math.min(onLeft, Math.max(offLeft, point.x - _trackingOffset));
        [self setNeedsLayout];
    }

    [self _awaitTrackingEvent];
}

/*
    Sets the switch on or off from the user's action, and sends the action
    if the state changed.
*/
- (void)_setOn:(BOOL)isOn
{
    var newState = isOn ? CPOnState : CPOffState,
        changed = newState !== [self state];

    _animatesNextLayout = YES;

    if (changed)
        [self setState:newState];
    else
        [self setNeedsLayout];

    if (changed)
        [self sendAction:[self action] to:[self target]];
}

- (void)mouseUp:(CPEvent)anEvent
{
}

// MARK: - Keyboard

/*!
    Returns YES if the switch is enabled: a focused switch toggles with the
    Space key.
*/
- (BOOL)acceptsFirstResponder
{
    return [self isEnabled];
}

- (void)keyDown:(CPEvent)anEvent
{
    if ([anEvent charactersIgnoringModifiers] === CPSpaceFunctionKey)
        [self performClick:self];
    else
        [super keyDown:anEvent];
}

/*!
    Toggles the switch and sends its action, as a click does.
    @param sender the object that asks for the click
*/
- (void)performClick:(id)sender
{
    if (![self isEnabled])
        return;

    [self _setOn:[self state] === CPOffState];
}

@end
