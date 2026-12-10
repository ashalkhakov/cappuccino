/*
 * KitchenSinkTabRow.j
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
    The tab row of a kitchen sink window: a segmented control that chooses the item of a tab
    view without tabs. It is the pairing that canonical AppKit's NSTabViewController makes for
    its segmented-control tab style, built here in application code: the tab view still holds an
    item for each tab and shows the selected item's view; the row only chooses the item. Nothing
    in CPTabView is changed or worked round.

    The row shows a fixed number of tabs, KitchenSinkVisibleTabCount, and a last segment, the
    selector, that offers the other tabs in its segment menu. A fixed number keeps the row
    predictable as the application grows and as the window is resized, and needs no measuring.
    When every tab fits within that number and one more, the row shows them all and has no
    selector.

    The selector:
    - reads "…" while a shown tab is selected, and names the selected tab, selected itself, while
      a tab from its menu is selected, so that the row always says where the window is;
    - shows the menu indicator, which says that it holds a menu;
    - opens its menu on a click as well as on a held press. A segment that stands only for a
      menu has nothing else to do on a click, and canonical AppKit's held press alone would hide
      the very thing it is for. The click opens the menu with -popUpMenuPositioningItem:
      atLocation:inView:, the canonical way to show a menu from an action;
    - lists only the tabs that the row does not show, as a toolbar's overflow menu does, with a
      checkmark on the selected one.

    The owner of the tab view tells the row when the selection changes (-tabViewDidSelectItem),
    and the row rebuilds its segments.
*/

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

/*
    The number of tabs the row shows before its selector. Change it freely: the row follows.
*/
var KitchenSinkVisibleTabCount = 4;

@implementation KitchenSinkTabRow : CPObject
{
    CPTabView           _tabView;
    CPSegmentedControl  _control;
    CPMenu              _menu;
}

- (id)initWithTabView:(CPTabView)aTabView
{
    self = [super init];

    if (self)
    {
        _tabView = aTabView;
        _menu = [[CPMenu alloc] initWithTitle:@"More Tabs"];

        _control = [[CPSegmentedControl alloc] initWithFrame:CGRectMakeZero()];
        [_control setTrackingMode:CPSegmentSwitchTrackingSelectOne];
        [_control setTarget:self];
        [_control setAction:@selector(chooseSegment:)];
        [_control setAutoresizingMask:CPViewMinXMargin | CPViewMaxXMargin];

        [self tabViewDidSelectItem];
    }

    return self;
}

/*
    The segmented control that is the row. Its owner places it; the row keeps it centred on the
    point where it was placed when its width changes.
*/
- (CPSegmentedControl)control
{
    return _control;
}

/*
    Returns YES if the row has a selector, that is, if the tabs are more than the row shows and
    one more.
*/
- (BOOL)_hasSelector
{
    return [[_tabView tabViewItems] count] > KitchenSinkVisibleTabCount + 1;
}

/*
    Rebuilds the segments for the tab view's items and selection.
*/
- (void)tabViewDidSelectItem
{
    var items = [_tabView tabViewItems],
        count = [items count],
        selected = [_tabView indexOfTabViewItem:[_tabView selectedTabViewItem]],
        hasSelector = [self _hasSelector],
        shown = hasSelector ? KitchenSinkVisibleTabCount : count,
        oldFrame = [_control frame];

    [_control setSegmentCount:shown + (hasSelector ? 1 : 0)];

    for (var i = 0; i < shown; i++)
    {
        [_control setLabel:[items[i] label] forSegment:i];
        [_control setMenu:nil forSegment:i];
        [_control setShowsMenuIndicator:NO forSegment:i];
    }

    if (hasSelector)
    {
        var isHiddenSelected = selected >= shown;

        [self _fillMenuWithItems:items from:shown selected:selected];

        [_control setLabel:isHiddenSelected ? [items[selected] label] : @"…" forSegment:shown];
        [_control setMenu:_menu forSegment:shown];
        [_control setShowsMenuIndicator:YES forSegment:shown];
    }

    [self _showSelection];
    [_control sizeToFit];

    /*
        The row's width changes with the selector's label, so it is centred again on the centre
        it had.
    */
    if (CGRectGetWidth(oldFrame) > 0.0)
        [_control setFrameOrigin:CGPointMake(FLOOR(CGRectGetMidX(oldFrame) - CGRectGetWidth([_control frame]) / 2.0), CGRectGetMinY(oldFrame))];
}

/*
    Selects the segment of the selected tab: its own, or the selector for a tab from the menu.
*/
- (void)_showSelection
{
    var selected = [_tabView indexOfTabViewItem:[_tabView selectedTabViewItem]];

    [_control setSelectedSegment:([self _hasSelector] && selected >= KitchenSinkVisibleTabCount) ? KitchenSinkVisibleTabCount : selected];
}

/*
    Fills the selector's menu with the tabs from anIndex on, the selected one checked.
*/
- (void)_fillMenuWithItems:(CPArray)someItems from:(int)anIndex selected:(int)aSelectedIndex
{
    [_menu removeAllItems];

    for (var i = anIndex; i < someItems.length; i++)
    {
        var menuItem = [_menu addItemWithTitle:[someItems[i] label] action:@selector(chooseHiddenTab:) keyEquivalent:@""];

        [menuItem setTarget:self];
        [menuItem setTag:i];
        [menuItem setState:i === aSelectedIndex ? CPOnState : CPOffState];
    }
}

/*
    The row's action. A shown tab is selected at once. The selector opens its menu below the row,
    at the pointer; when the menu closes, the row shows the selection as it was, and a choice
    then selects its tab.

    2026-12-10: CPMenu calls the callback before it performs the chosen item's action, so the
    callback only restores the selection. Rebuilding the row there emptied and refilled the
    menu, and the chosen item was gone before its action could be sent.
*/
- (void)chooseSegment:(id)sender
{
    var segment = [sender selectedSegment];

    if (![self _hasSelector] || segment < KitchenSinkVisibleTabCount)
    {
        [_tabView selectTabViewItemAtIndex:segment];
        return;
    }

    var row = self,
        pointer = [_control convertPoint:[[CPApp currentEvent] locationInWindow] fromView:nil];

    if ([_control hasThemeState:CPThemeStateHUD])
        [_menu setThemeState:CPThemeStateHUD];
    else
        [_menu unsetThemeState:CPThemeStateHUD];

    [_menu popUpMenuPositioningItem:nil
                         atLocation:CGPointMake(pointer.x, CGRectGetMaxY([_control bounds]))
                             inView:_control
                           callback:function(aMenu)
    {
        [row _showSelection];
    }];
}

/*
    A tab from the selector's menu.
*/
- (void)chooseHiddenTab:(id)sender
{
    [_tabView selectTabViewItemAtIndex:[sender tag]];
}

@end
