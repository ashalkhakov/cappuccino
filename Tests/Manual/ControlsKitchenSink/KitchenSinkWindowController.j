/*
 * KitchenSinkWindowController.j
 * ControlsKitchenSink
 *
 * Copyright (c) 2026 Daniel Böhringer, David Richardson
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

/*
    Owns one kitchen sink window and its tab view. HUD mode needs the HUD style mask, which is
    fixed when a window is created, so a change of HUD mode replaces the window and moves the tab
    view into the new window.
*/

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

@import "KitchenSinkTabViewController.j"
@import "ControlsTabViewController.j"
@import "SizesTabViewController.j"
@import "DataRulesTabViewController.j"
@import "OutlineTabViewController.j"
@import "DatesTabViewController.j"

@implementation KitchenSinkWindowController : CPWindowController
{
    BOOL        _isHUD;
    BOOL        _areControlsEnabled;
    CPTabView   _tabView;
    CPArray     _tabControllers;
}

- (id)initWithContentRect:(CGRect)aRect isHUD:(BOOL)isHUD enabled:(BOOL)isEnabled
{
    var styleMask = [self _styleMaskForHUD:isHUD],
        theWindow = [[CPWindow alloc] initWithContentRect:aRect styleMask:styleMask];

    self = [super initWithWindow:theWindow];

    if (self)
    {
        _isHUD = !!isHUD;
        _areControlsEnabled = !!isEnabled;

        [self _configureWindow:theWindow];
        [self _buildTabs];
        [self _applyStateToTabs];
    }

    return self;
}

- (unsigned)_styleMaskForHUD:(BOOL)isHUD
{
    var mask = CPTitledWindowMask | CPClosableWindowMask | CPMiniaturizableWindowMask | CPResizableWindowMask;

    if (isHUD)
        mask |= CPHUDBackgroundWindowMask;

    return mask;
}

- (void)_updateWindowTitleForWindow:(CPWindow)aWindow
{
    var themeLabel = _isHUD ? @"HUD Theme" : @"Aristo3 Theme",
        stateLabel = _areControlsEnabled ? @"Enabled" : @"Disabled";

    [aWindow setTitle:[CPString stringWithFormat:@"%@ (%@)", themeLabel, stateLabel]];
}

- (void)_configureWindow:(CPWindow)aWindow
{
    [aWindow setMinSize:CGSizeMake(520.0, 420.0)];
    [self _updateWindowTitleForWindow:aWindow];

    var toolbar = [[CPToolbar alloc] initWithIdentifier:@"KitchenSinkToolbar" + (_isHUD ? @"HUD" : @"Aqua")];
    [toolbar setDelegate:self];
    [toolbar setVisible:YES];
    [aWindow setToolbar:toolbar];
}

- (void)_buildTabs
{
    var window = [self window],
        contentView = [window contentView],
        bounds = [contentView bounds];

    _tabView = [[CPTabView alloc] initWithFrame:bounds];
    [_tabView setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];

    _tabControllers = [
        [[ControlsTabViewController alloc] init],
        [[SizesTabViewController alloc] init],
        [[DataRulesTabViewController alloc] init],
        [[OutlineTabViewController alloc] init],
        [[DatesTabViewController alloc] init]
    ];

    var count = [_tabControllers count];

    for (var i = 0; i < count; i++)
    {
        var controller = _tabControllers[i],
            item = [[CPTabViewItem alloc] initWithIdentifier:[controller tabIdentifier]],
            view = [controller view];

        [view setFrame:[_tabView bounds]];
        [view setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];

        [item setLabel:[controller tabLabel]];
        [item setView:view];
        [_tabView addTabViewItem:item];
    }

    [contentView addSubview:_tabView];
}

- (void)_applyStateToTabs
{
    var count = [_tabControllers count];

    for (var i = 0; i < count; i++)
    {
        var controller = _tabControllers[i];
        [controller setControlsEnabled:_areControlsEnabled];
        [controller synchronizeDependentControlStates];
    }
}

- (void)_recreateWindowForHUD:(BOOL)isHUD
{
    var oldWindow = [self window],
        frame = oldWindow ? [oldWindow frame] : CGRectMake(50.0, 50.0, 560.0, 500.0),
        wasVisible = oldWindow ? [oldWindow isVisible] : YES,
        styleMask = [self _styleMaskForHUD:isHUD],
        newWindow = [[CPWindow alloc] initWithContentRect:frame styleMask:styleMask];

    if (_tabView)
        [_tabView removeFromSuperview];

    [self _configureWindow:newWindow];
    [self setWindow:newWindow];

    if (_tabView)
    {
        var contentView = [newWindow contentView];
        [_tabView setFrame:[contentView bounds]];
        [_tabView setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
        [contentView addSubview:_tabView];
    }

    [self _applyStateToTabs];

    if (wasVisible)
        [newWindow makeKeyAndOrderFront:self];

    if (oldWindow)
    {
        [oldWindow orderOut:self];
        [oldWindow close];
    }
}

// --------------------------------------------------------------------------------
// State Toggles & Menu Validation
// --------------------------------------------------------------------------------

- (BOOL)isHUD
{
    return _isHUD;
}

- (void)setHUD:(BOOL)flag
{
    var nextHUD = !!flag;

    if (_isHUD === nextHUD)
        return;

    _isHUD = nextHUD;
    [self _recreateWindowForHUD:_isHUD];
}

- (BOOL)areControlsEnabled
{
    return _areControlsEnabled;
}

- (void)setControlsEnabled:(BOOL)flag
{
    var nextEnabled = !!flag;

    if (_areControlsEnabled === nextEnabled)
        return;

    _areControlsEnabled = nextEnabled;
    [self _updateWindowTitleForWindow:[self window]];

    var count = [_tabControllers count];
    for (var i = 0; i < count; i++)
    {
        [_tabControllers[i] setControlsEnabled:_areControlsEnabled];
        [_tabControllers[i] synchronizeDependentControlStates];
    }
}

- (IBAction)toggleControlsEnabled:(id)sender
{
    [self setControlsEnabled:!_areControlsEnabled];
}

- (IBAction)toggleHUDMode:(id)sender
{
    [self setHUD:!_isHUD];
}

- (BOOL)validateMenuItem:(CPMenuItem)aMenuItem
{
    var action = [aMenuItem action];

    if (action === @selector(toggleControlsEnabled:))
    {
        [aMenuItem setState:_areControlsEnabled ? CPOnState : CPOffState];
        return YES;
    }

    if (action === @selector(toggleHUDMode:))
    {
        [aMenuItem setState:_isHUD ? CPOnState : CPOffState];
        return YES;
    }

    return YES;
}

// --------------------------------------------------------------------------------
// Toolbar Delegate
// --------------------------------------------------------------------------------

- (CPArray)toolbarAllowedItemIdentifiers:(CPToolbar)aToolbar
{
    return [@"ColorsItem", CPToolbarFlexibleSpaceItemIdentifier];
}

- (CPArray)toolbarDefaultItemIdentifiers:(CPToolbar)aToolbar
{
    return [CPToolbarFlexibleSpaceItemIdentifier, @"ColorsItem"];
}

- (CPToolbarItem)toolbar:(CPToolbar)aToolbar itemForItemIdentifier:(CPString)anItemIdentifier willBeInsertedIntoToolbar:(BOOL)flag
{
    var item = [[CPToolbarItem alloc] initWithItemIdentifier:anItemIdentifier];

    if (anItemIdentifier === @"ColorsItem")
    {
        [item setLabel:@"Colors"];
        [item setPaletteLabel:@"Colors"];
        [item setImage:[CPImage imageNamed:CPImageNameColorPanel]];
        [item setAlternateImage:[CPImage imageNamed:CPImageNameColorPanelHighlighted]];
        [item setTarget:CPApp];
        [item setAction:@selector(orderFrontColorPanel:)];
        [item setToolTip:@"Open the standard system Color Panel."];
    }

    return item;
}

@end
