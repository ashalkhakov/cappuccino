/*
 * KitchenSinkToolbarController.j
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
    The delegate of a kitchen sink window's toolbar. It builds the toolbar items and nothing
    more: the window controller holds the window's state and handles the actions. Each control
    takes its state from the window controller when the toolbar builds it, and sends its action
    to the window controller.

    The items, from the right edge:
    - Colors opens the color panel.
    - Appearance sets the appearance of this window: Light, Dark, or Auto, which follows
      View > Appearance.
    - Style sets the window's style: Normal or HUD. A change of style replaces the window, and
      the new window's toolbar builds new controls that show the new state.

    Style and Appearance are select-one segmented controls with a text label on each segment.
    In AppKit each is an NSToolbarItemGroup with a select-one selection mode, which AppKit draws
    as a segmented control. Cappuccino has no CPToolbarItemGroup yet, so a plain toolbar item
    takes the segmented control as its view. The control's API is the same in both forms.
    Images on the segments wait for the cell-based CPSegmentedControl.

    The segments have no tool tips of their own, because CPSegmentedControl has no
    setToolTip:forSegment: yet. Each toolbar item's tool tip names its choices.
*/

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

var KitchenSinkStyleItemIdentifier      = @"StyleItem",
    KitchenSinkAppearanceItemIdentifier = @"AppearanceItem",
    KitchenSinkColorsItemIdentifier     = @"ColorsItem",
    KitchenSinkStyleTitles              = [@"Normal", @"HUD"],
    KitchenSinkAppearanceTitles         = [@"Light", @"Dark", @"Auto"],
    KitchenSinkSegmentedControlHeight   = 24.0;

@implementation KitchenSinkToolbarController : CPObject
{
    id  _windowController;
}

- (id)initWithWindowController:(id)aWindowController
{
    self = [super init];

    if (self)
        _windowController = aWindowController;

    return self;
}

/*
    A new toolbar for a window in the given style. A HUD window and a normal window use
    different identifiers, because toolbars with the same identifier follow each other's
    configuration.
*/
- (CPToolbar)makeToolbarForHUD:(BOOL)isHUD
{
    var toolbar = [[CPToolbar alloc] initWithIdentifier:@"KitchenSinkToolbar" + (isHUD ? @"HUD" : @"Aqua")];

    [toolbar setDelegate:self];
    [toolbar setVisible:YES];

    return toolbar;
}

// --------------------------------------------------------------------------------
// Toolbar Delegate
// --------------------------------------------------------------------------------

- (CPArray)toolbarAllowedItemIdentifiers:(CPToolbar)aToolbar
{
    return [KitchenSinkStyleItemIdentifier, KitchenSinkAppearanceItemIdentifier, KitchenSinkColorsItemIdentifier, CPToolbarSpaceItemIdentifier, CPToolbarFlexibleSpaceItemIdentifier];
}

/*
    A fixed space separates adjacent segmented controls, and the window settings from the panels.
*/
- (CPArray)toolbarDefaultItemIdentifiers:(CPToolbar)aToolbar
{
    return [CPToolbarFlexibleSpaceItemIdentifier,
            KitchenSinkStyleItemIdentifier,
            CPToolbarSpaceItemIdentifier,
            KitchenSinkAppearanceItemIdentifier,
            CPToolbarSpaceItemIdentifier,
            KitchenSinkColorsItemIdentifier];
}

- (CPToolbarItem)toolbar:(CPToolbar)aToolbar itemForItemIdentifier:(CPString)anItemIdentifier willBeInsertedIntoToolbar:(BOOL)flag
{
    var item = [[CPToolbarItem alloc] initWithItemIdentifier:anItemIdentifier];

    if (anItemIdentifier === KitchenSinkStyleItemIdentifier)
    {
        var control = [self _segmentedControlWithTitles:KitchenSinkStyleTitles
                                        selectedSegment:[_windowController isHUD] ? 1 : 0
                                                 action:@selector(chooseWindowStyle:)];

        [self _setControl:control ofItem:item label:@"Style"];
        [item setToolTip:@"The style of this window: Normal, or HUD."];
    }
    else if (anItemIdentifier === KitchenSinkAppearanceItemIdentifier)
    {
        var control = [self _segmentedControlWithTitles:KitchenSinkAppearanceTitles
                                        selectedSegment:[_windowController appearanceChoice]
                                                 action:@selector(chooseWindowAppearance:)];

        [self _setControl:control ofItem:item label:@"Appearance"];
        [item setToolTip:@"The appearance of this window: Light, Dark, or Auto, which follows View > Appearance."];
    }
    else if (anItemIdentifier === KitchenSinkColorsItemIdentifier)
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

// --------------------------------------------------------------------------------
// Controls
// --------------------------------------------------------------------------------

/*
    A select-one segmented control with one segment for each title. Each segment's tag is its
    index. The action goes to the window controller.
*/
- (CPSegmentedControl)_segmentedControlWithTitles:(CPArray)titles selectedSegment:(int)aSegment action:(SEL)anAction
{
    var count = titles.length,
        control = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(0.0, 0.0, 0.0, KitchenSinkSegmentedControlHeight)];

    [control setSegmentCount:count];
    [control setTrackingMode:CPSegmentSwitchTrackingSelectOne];

    for (var i = 0; i < count; i++)
    {
        [control setLabel:titles[i] forSegment:i];
        [control setTag:i forSegment:i];
    }

    /*
        No segment has a width of its own, so each takes the width of its label, the font and the
        theme's content inset. The control is sized to the end of its last segment.
    */
    [control setFrameSize:CGSizeMake(CGRectGetMaxX([control frameForSegment:count - 1]), KitchenSinkSegmentedControlHeight)];

    [control setSelectedSegment:aSegment];
    [control setTarget:_windowController];
    [control setAction:anAction];

    return control;
}

- (void)_setControl:(CPControl)aControl ofItem:(CPToolbarItem)anItem label:(CPString)aLabel
{
    var size = [aControl frame].size;

    [anItem setLabel:aLabel];
    [anItem setPaletteLabel:aLabel];
    [anItem setView:aControl];
    [anItem setMinSize:size];
    [anItem setMaxSize:size];
}

@end
