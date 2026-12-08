/*
 * AppController.j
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
    ControlsKitchenSink shows the AppKit controls in the current theme, for manual testing and as
    a demonstration.

    The structure:
    - AppController builds the main menu, keeps the appearance choice (light, dark or automatic)
      in the user defaults, and opens one window controller for each window. File > New Window
      opens more windows, so that windows in different states can be compared.
    - KitchenSinkWindowController owns a window and its tab view. It holds the window's state:
      HUD mode and whether the controls are enabled. The View menu changes the state of the key
      window.
    - KitchenSinkTabViewController is the base class of the tab controllers. Each tab
      (Controls, Segmented, Sizes, Data & Rules, Outline, Browser, Dates) has its own subclass.
*/

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

@import "KitchenSinkWindowController.j"

var KitchenSinkWindowAutosaveName = @"KitchenSinkWindow",
    KitchenSinkAppearanceKey    = @"KitchenSinkAppearance",
    KitchenSinkAppearanceNames  = [CPAppearanceNameAqua, CPAppearanceNameDarkAqua, nil],
    KitchenSinkAppearanceTitles = [@"Light", @"Dark", @"Auto"],
    KitchenSinkAutoAppearance   = 2;

@implementation AppController : CPObject
{
    CPArray _windowControllers;
    int     _windowCounter;
}

- (void)applicationDidFinishLaunching:(CPNotification)aNotification
{
    _windowControllers = [];
    _windowCounter = 0;

    /*
        2026-12-07: A window controller replaces its window when HUD mode changes. An observer
        registered on the first window never saw the replacement close, so the controller stayed
        in _windowControllers. Observing every window and matching the controller's current
        window covers replacement windows.
    */
    [[CPNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(_windowWillClose:)
                                                 name:CPWindowWillCloseNotification
                                               object:nil];

    [self applyAppearanceChoice:[self savedAppearanceChoice]];
    [self _buildMainMenu];
    [self newWindow:self];
}

- (IBAction)newWindow:(id)sender
{
    /*
        One window keeps its frame and state across launches: the first window opened while no
        other window holds the autosave name. It opens with the saved state (HUD mode, enabled
        controls, appearance), and setting the name gives it its saved frame. Further windows
        open at an offset in the default state, so they can be compared with it.
    */
    var isPrimary = [_windowControllers indexOfObjectPassingTest:function(aController) { return [aController windowFrameAutosaveName] === KitchenSinkWindowAutosaveName; }] === CPNotFound,
        state = isPrimary ? [KitchenSinkWindowController savedState] : nil,
        offset = (_windowCounter % 6) * 28.0,
        rect = CGRectMake(50.0 + offset, 50.0 + offset, KitchenSinkDefaultWindowSize.width, KitchenSinkDefaultWindowSize.height),
        wc = [[KitchenSinkWindowController alloc] initWithContentRect:rect
                                                               isHUD:state ? !![state objectForKey:@"isHUD"] : NO
                                                             enabled:state ? !![state objectForKey:@"areControlsEnabled"] : YES];

    _windowCounter++;

    if (isPrimary)
    {
        [wc setWindowFrameAutosaveName:KitchenSinkWindowAutosaveName];

        if (state && [state objectForKey:@"appearanceChoice"] != nil)
            [wc setAppearanceChoice:[state objectForKey:@"appearanceChoice"]];
    }

    [_windowControllers addObject:wc];

    [wc showWindow:self];
}

- (void)_windowWillClose:(CPNotification)aNotification
{
    var closingWindow = [aNotification object],
        count = [_windowControllers count];

    for (var i = count - 1; i >= 0; i--)
    {
        var wc = _windowControllers[i];
        if ([wc window] === closingWindow)
        {
            [_windowControllers removeObjectAtIndex:i];
            break;
        }
    }
}

- (void)orderFrontFontPanel:(id)sender
{
    [[CPFontManager sharedFontManager] orderFrontFontPanel:self];
}

// --------------------------------------------------------------------------------
// Menu Construction
// --------------------------------------------------------------------------------

- (void)_buildMainMenu
{
    var mainMenu = [CPApp mainMenu];

    while ([mainMenu numberOfItems] > 0)
        [mainMenu removeItemAtIndex:0];

    // Application Menu
    var applicationName = [[CPBundle mainBundle] objectForInfoDictionaryKey:@"CPBundleName"] || @"ControlsKitchenSink",
        applicationMenu = [[CPMenu alloc] initWithTitle:applicationName],
        appItem = [mainMenu insertItemWithTitle:applicationName action:nil keyEquivalent:nil atIndex:0];

    [applicationMenu addItemWithTitle:@"About " + applicationName action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
    [mainMenu setSubmenu:applicationMenu forItem:appItem];

    // File Menu
    var fileItem = [mainMenu insertItemWithTitle:@"File" action:nil keyEquivalent:nil atIndex:[mainMenu numberOfItems]],
        fileMenu = [[CPMenu alloc] initWithTitle:@"File"];

    [fileMenu addItemWithTitle:@"New Window" action:@selector(newWindow:) keyEquivalent:@"n"];
    [fileMenu addItem:[CPMenuItem separatorItem]];
    [fileMenu addItemWithTitle:@"Close Window" action:@selector(performClose:) keyEquivalent:@"w"];
    [mainMenu setSubmenu:fileMenu forItem:fileItem];

    // Edit Menu
    var editItem = [mainMenu insertItemWithTitle:@"Edit" action:nil keyEquivalent:nil atIndex:[mainMenu numberOfItems]],
        editMenu = [[CPMenu alloc] initWithTitle:@"Edit"];

    [editMenu addItemWithTitle:@"Cut" action:@selector(cut:) keyEquivalent:@"x"];
    [editMenu addItemWithTitle:@"Copy" action:@selector(copy:) keyEquivalent:@"c"];
    [editMenu addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"];
    [editMenu addItemWithTitle:@"Delete" action:@selector(delete:) keyEquivalent:@""];
    [editMenu addItemWithTitle:@"Select All" action:@selector(selectAll:) keyEquivalent:@"a"];
    [editMenu addItemWithTitle:@"Undo" action:@selector(undo:) keyEquivalent:@"z"];
    [editMenu addItemWithTitle:@"Redo" action:@selector(redo:) keyEquivalent:@"Z"];
    [mainMenu setSubmenu:editMenu forItem:editItem];

    // Format Menu
    var formatItem = [mainMenu insertItemWithTitle:@"Format" action:nil keyEquivalent:nil atIndex:[mainMenu numberOfItems]],
        formatMenu = [[CPMenu alloc] initWithTitle:@"Format"];

    [formatMenu addItemWithTitle:@"Font Panel" action:@selector(orderFrontFontPanel:) keyEquivalent:@"t"];
    [formatMenu addItem:[CPMenuItem separatorItem]];
    [formatMenu addItemWithTitle:@"Bold" action:@selector(bold:) keyEquivalent:@"b"];
    [formatMenu addItemWithTitle:@"Italic" action:@selector(italic:) keyEquivalent:@"i"];
    [formatMenu addItemWithTitle:@"Underline" action:@selector(underline:) keyEquivalent:@"u"];
    [formatMenu addItem:[CPMenuItem separatorItem]];
    [formatMenu addItemWithTitle:@"Align Left" action:@selector(alignLeft:) keyEquivalent:@"{"];
    [formatMenu addItemWithTitle:@"Center" action:@selector(alignCenter:) keyEquivalent:@"|"];
    [formatMenu addItemWithTitle:@"Align Right" action:@selector(alignRight:) keyEquivalent:@"}"];
    [formatMenu addItemWithTitle:@"Justify" action:@selector(alignJustified:) keyEquivalent:@""];
    [mainMenu setSubmenu:formatMenu forItem:formatItem];

    // View Menu
    var viewItem = [mainMenu insertItemWithTitle:@"View" action:nil keyEquivalent:nil atIndex:[mainMenu numberOfItems]],
        viewMenu = [[CPMenu alloc] initWithTitle:@"View"];

    // Window-targeted state toggles (routed via responder chain to key window's controller)
    [viewMenu addItemWithTitle:@"Controls Enabled" action:@selector(toggleControlsEnabled:) keyEquivalent:@"e"];
    [viewMenu addItemWithTitle:@"HUD Mode" action:@selector(toggleHUDMode:) keyEquivalent:@"h"];
    [viewMenu addItem:[CPMenuItem separatorItem]];

    var appearanceItem = [viewMenu addItemWithTitle:@"Appearance" action:nil keyEquivalent:@""],
        appearanceMenu = [[CPMenu alloc] initWithTitle:@"Appearance"],
        savedChoice = [self savedAppearanceChoice];

    for (var i = 0; i < KitchenSinkAppearanceTitles.length; i++)
    {
        var choiceItem = [appearanceMenu addItemWithTitle:KitchenSinkAppearanceTitles[i]
                                                   action:@selector(chooseAppearance:)
                                            keyEquivalent:@""];
        [choiceItem setTarget:self];
        [choiceItem setTag:i];
        [choiceItem setState:(i === savedChoice) ? CPOnState : CPOffState];
    }

    [viewMenu setSubmenu:appearanceMenu forItem:appearanceItem];
    [mainMenu setSubmenu:viewMenu forItem:viewItem];

    // Window Menu
    var windowMenu = [[CPMenu alloc] initWithTitle:@"Window"];

    [windowMenu addItemWithTitle:@"Minimize" action:@selector(performMiniaturize:) keyEquivalent:@"m"];
    [windowMenu addItemWithTitle:@"Zoom" action:@selector(performZoom:) keyEquivalent:@""];
    [windowMenu addItem:[CPMenuItem separatorItem]];
    [windowMenu addItemWithTitle:@"Bring All to Front" action:@selector(arrangeInFront:) keyEquivalent:@""];
    [CPApp setWindowsMenu:windowMenu];

    var windowItem = [mainMenu insertItemWithTitle:@"Window" action:nil keyEquivalent:nil atIndex:[mainMenu numberOfItems]];
    [mainMenu setSubmenu:windowMenu forItem:windowItem];

    [CPMenu setMenuBarVisible:YES];
}

// --------------------------------------------------------------------------------
// Appearance Persistence
// --------------------------------------------------------------------------------

- (int)savedAppearanceChoice
{
    var choice = [[CPUserDefaults standardUserDefaults] objectForKey:KitchenSinkAppearanceKey];
    return (choice == nil) ? KitchenSinkAutoAppearance : choice;
}

- (void)applyAppearanceChoice:(int)aChoice
{
    var name = KitchenSinkAppearanceNames[aChoice];
    [CPApp setAppearance:name ? [CPAppearance appearanceNamed:name] : nil];
}

- (void)chooseAppearance:(id)sender
{
    var choice = [sender tag],
        items = [[sender menu] itemArray];

    for (var i = 0; i < items.length; i++)
        [items[i] setState:([items[i] tag] === choice) ? CPOnState : CPOffState];

    [[CPUserDefaults standardUserDefaults] setObject:choice forKey:KitchenSinkAppearanceKey];
    [self applyAppearanceChoice:choice];
}

@end
