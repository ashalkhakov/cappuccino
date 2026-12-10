/*
 * SegmentedDemosViewController.j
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
    The Demos pane of the Segmented tab: uses of a segmented control that developers may not have
    thought of, each a complete small interface. They are also the test bed for the cell-based
    CPSegmentedControl: a demo is enabled once the control provides the API it needs, and until
    then it is in place, disabled, with a note that names that API.

    - Navigation: Back and Forward, where a click steps once and a held press shows the history.
    - View Options: a view switcher whose segments each offer that view's sort order on a held
      press, without switching views.
    - Zoom: zoom out, the magnification and zoom in, where a click on the magnification returns
      to 100% and a held press offers every level.
    - Audio Transport: waits for tool tips on its segments.

    The first three show one pattern from three sides: a segment that acts on a click and offers
    choices on a held press. None of the demos uses API that does not exist yet, so nothing here
    raises an exception or silently does nothing.

    The pane has two columns, each a stack of demos.
*/

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

@import "KitchenSinkColumnsView.j"

var SegmentedDemosMargin        = 15.0,
    SegmentedDemosInnerX        = 15.0,
    SegmentedDemosControlHeight = 24.0,
    SegmentedDemosCaptionHeight = 16.0,
    SegmentedDemosRowGap        = 10.0,
    SegmentedDemosNoteHeight    = 64.0,
    SegmentedDemosZoomHeight    = 110.0,
    SegmentedDemosPlaces        = [@"Home", @"Music", @"Photos"],
    SegmentedDemosViews         = [@"List", @"Icons", @"Grid"],
    SegmentedDemosSortOrders    = [@"Name", @"Date Modified", @"Size"],
    SegmentedDemosZoomLevels    = [0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 4.0];

/*
    The content of the zoom demo: figures on a grid, all of them views styled with CSS, so that
    nothing is drawn into a canvas. The grid is the CSS background of the content view, and each
    figure is a view with a CSS colour: a fill, a border, rounded corners. The figures sit in a
    group that stays at the centre of the content view however large it grows; the demo sizes the
    content view to fill the visible area even at the smallest magnification. It is document
    content, so its colours do not follow the appearance.

    A press and drag anywhere on the content pans the view, as in a drawing or image
    application: the content follows the pointer at any magnification. The cursor changes only
    with the press: the closed hand while the content is held, the arrow again on the release.
    A press on a figure pans too, because the figures pass their pointer events up to this view.
*/
@implementation _SegmentedZoomContentView : CPView
{
    CPView  _figures;
    CGPoint _panStartLocation;
    CGPoint _panStartOrigin;
}

- (id)initWithFrame:(CGRect)aFrame
{
    self = [super initWithFrame:aFrame];

    if (self)
    {
        [self setBackgroundColor:[CPColor colorWithCSSDictionary:@{
            @"background-color": @"rgb(247, 247, 247)",
            @"background-image": @"linear-gradient(to right, rgb(209, 209, 209) 1px, transparent 1px), linear-gradient(to bottom, rgb(209, 209, 209) 1px, transparent 1px)",
            @"background-size": @"20px 20px"
        }]];

        _figures = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 320.0, 240.0)];

        [self _addFigure:CGRectMake(20.0, 20.0, 80.0, 80.0) style:@{ @"background-color": @"rgb(242, 115, 115)", @"border-radius": @"50%" }];
        [self _addFigure:CGRectMake(140.0, 40.0, 100.0, 60.0) style:@{ @"background-color": @"rgb(102, 153, 242)" }];
        [self _addFigure:CGRectMake(260.0, 120.0, 60.0, 100.0) style:@{ @"background-color": @"rgb(115, 204, 128)", @"border-radius": @"50%" }];
        [self _addFigure:CGRectMake(40.0, 140.0, 140.0, 80.0) style:@{ @"border": @"2px solid rgb(77, 77, 77)", @"box-sizing": @"border-box" }];

        [self addSubview:_figures];
        [self _centreFigures];
    }

    return self;
}

- (void)_addFigure:(CGRect)aFrame style:(CPDictionary)aStyle
{
    var figure = [[CPView alloc] initWithFrame:aFrame];

    [figure setBackgroundColor:[CPColor colorWithCSSDictionary:aStyle]];
    [_figures addSubview:figure];
}

- (void)_centreFigures
{
    if (!_figures)
        return;

    var size = [_figures frameSize];

    [_figures setFrameOrigin:CGPointMake(FLOOR((CGRectGetWidth([self bounds]) - size.width) / 2.0), FLOOR((CGRectGetHeight([self bounds]) - size.height) / 2.0))];
}

- (void)setFrameSize:(CGSize)aSize
{
    [super setFrameSize:aSize];
    [self _centreFigures];
}

/*
    The frame of the group of figures, in the content view's coordinates.
*/
- (CGRect)figuresFrame
{
    return [_figures frame];
}


/*
    Starts a pan: remembers where the pointer was pressed, in the window, and where the visible
    area began, in this view.
*/
- (void)mouseDown:(CPEvent)anEvent
{
    _panStartLocation = [anEvent locationInWindow];
    _panStartOrigin = CGPointMakeCopy([[self superview] bounds].origin);

    [[CPCursor closedHandCursor] set];
}

/*
    Moves the visible area against the pointer, so that the content follows it. The pointer moves
    in window points; at a magnification m, one window point is 1 / m points of this view.
*/
- (void)mouseDragged:(CPEvent)anEvent
{
    var scrollView = [self enclosingScrollView],
        clipView = [scrollView contentView],
        location = [anEvent locationInWindow],
        magnification = [scrollView magnification],
        origin = CGPointMake(_panStartOrigin.x - (location.x - _panStartLocation.x) / magnification,
                             _panStartOrigin.y - (location.y - _panStartLocation.y) / magnification);

    [clipView scrollToPoint:origin];
    [scrollView reflectScrolledClipView:clipView];
}

/*
    Ends a pan: the arrow returns.
*/
- (void)mouseUp:(CPEvent)anEvent
{
    [[CPCursor arrowCursor] set];
}

@end

@implementation SegmentedDemosViewController : CPViewController
{
    CPSegmentedControl  _navigationControl;
    CPSegmentedControl  _placesControl;
    CPArray             _backHistory;
    CPArray             _forwardHistory;
    CPString            _currentPlace;

    CPSegmentedControl  _viewControl;
    CPTextField         _viewDescription;
    CPArray             _sortOrders;

    CPSegmentedControl  _transportControl;
    CPSegmentedControl  _zoomControl;
    CPMenu              _zoomMenu;
    CPScrollView        _zoomScrollView;
}

- (void)loadView
{
    var containerView = [[KitchenSinkColumnsView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        boxWidth = (CGRectGetWidth([containerView bounds]) - 3.0 * SegmentedDemosMargin) / 2.0,
        leftColumn = [self _columnWithBoxes:[[self _makeNavigationBoxWithWidth:boxWidth], [self _makeViewOptionsBoxWithWidth:boxWidth]] width:boxWidth],
        rightColumn = [self _columnWithBoxes:[[self _makeZoomBoxWithWidth:boxWidth], [self _makeTransportBoxWithWidth:boxWidth]] width:boxWidth];

    [containerView setLeftColumn:leftColumn rightColumn:rightColumn margin:SegmentedDemosMargin];
    [self setView:containerView];
}

/*
    A column of demos: the boxes one above another, a margin apart, each as wide as the column.
*/
- (CPView)_columnWithBoxes:(CPArray)someBoxes width:(float)aWidth
{
    var column = [[CPView alloc] initWithFrame:CGRectMake(0.0, 20.0, aWidth, 0.0)],
        y = 0.0;

    for (var i = 0; i < someBoxes.length; i++)
    {
        var box = someBoxes[i];

        [box setFrame:CGRectMake(0.0, y, aWidth, CGRectGetHeight([box frame]))];
        [box setAutoresizingMask:CPViewWidthSizable];
        [column addSubview:box];

        y += CGRectGetHeight([box frame]) + SegmentedDemosMargin;
    }

    [column setFrameSize:CGSizeMake(aWidth, MAX(0.0, y - SegmentedDemosMargin))];

    return column;
}

// --------------------------------------------------------------------------------
// Navigation
// --------------------------------------------------------------------------------

/*
    Back and Forward with history, as in a browser: a momentary pair where a click steps once
    and a press held on either segment shows the places in that direction, the nearest first.
    Neither segment shows the menu indicator, as in Safari: the history is there for those who
    know to hold. A segment with nowhere to go is disabled, and its menu is empty, so a held press
    opens nothing.

    A select-one control below stands for the content: choosing a place goes there, and it
    always shows where the history has arrived.
*/
- (CPBox)_makeNavigationBoxWithWidth:(float)aWidth
{
    var box = [[CPBox alloc] initWithFrame:CGRectMake(0.0, 0.0, aWidth, 100.0)],
        content = [box contentView],
        y = 10.0;

    [box setTitle:@"Navigation"];

    _backHistory = [];
    _forwardHistory = [];
    _currentPlace = SegmentedDemosPlaces[0];

    y = [self _addCaption:@"Back and forward; hold either for its history" toView:content atY:y width:aWidth];

    _navigationControl = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(SegmentedDemosInnerX, y, 0.0, SegmentedDemosControlHeight)];
    [_navigationControl setSegmentCount:2];
    [_navigationControl setLabel:@"‹" forSegment:0];
    [_navigationControl setLabel:@"›" forSegment:1];
    [_navigationControl setWidth:32.0 forSegment:0];
    [_navigationControl setWidth:32.0 forSegment:1];
    [_navigationControl setMenu:[[CPMenu alloc] initWithTitle:@"Back"] forSegment:0];
    [_navigationControl setMenu:[[CPMenu alloc] initWithTitle:@"Forward"] forSegment:1];
    [_navigationControl setTrackingMode:CPSegmentSwitchTrackingMomentary];
    [_navigationControl sizeToFit];
    [_navigationControl setTarget:self];
    [_navigationControl setAction:@selector(navigate:)];
    [content addSubview:_navigationControl];
    y += SegmentedDemosControlHeight + SegmentedDemosRowGap;

    _placesControl = [CPSegmentedControl segmentedControlWithLabels:SegmentedDemosPlaces
                                                       trackingMode:CPSegmentSwitchTrackingSelectOne
                                                             target:self
                                                             action:@selector(choosePlace:)];
    [_placesControl setFrameOrigin:CGPointMake(SegmentedDemosInnerX, y)];
    [content addSubview:_placesControl];
    y += SegmentedDemosControlHeight + SegmentedDemosRowGap;

    y = [self _addNote:@"Choose places below to build a history. Click Back or Forward to step once; hold either to jump to any place in its history."
                toView:content
                   atY:y
                 width:aWidth];

    [box setFrameSize:CGSizeMake(aWidth, y + 25.0)];
    [self _updateNavigation];

    return box;
}

/*
    The places control's action: go to the chosen place.
*/
- (void)choosePlace:(id)sender
{
    var place = SegmentedDemosPlaces[[sender selectedSegment]];

    if (!place || place === _currentPlace)
        return;

    _backHistory.push(_currentPlace);
    _forwardHistory = [];
    _currentPlace = place;

    [self _updateNavigation];
}

/*
    The navigation control's action: one step back or forward. The control is momentary, so the
    selected segment is the one clicked.
*/
- (void)navigate:(id)sender
{
    [self _moveInHistory:[sender selectedSegment] === 0 ? -1 : 1];
}

/*
    A place from a history menu. Its tag is the number of steps, negative going back.
*/
- (void)chooseHistoryItem:(id)sender
{
    [self _moveInHistory:[sender tag]];
}

- (void)_moveInHistory:(int)aCount
{
    for (var i = 0; i < Math.abs(aCount); i++)
    {
        if (aCount < 0 && _backHistory.length)
        {
            _forwardHistory.push(_currentPlace);
            _currentPlace = _backHistory.pop();
        }
        else if (aCount > 0 && _forwardHistory.length)
        {
            _backHistory.push(_currentPlace);
            _currentPlace = _forwardHistory.pop();
        }
    }

    [self _updateNavigation];
}

/*
    Shows the current place, enables each direction that has somewhere to go, and fills each
    history menu with its places, the nearest first.
*/
- (void)_updateNavigation
{
    [_placesControl setSelectedSegment:[SegmentedDemosPlaces indexOfObject:_currentPlace]];
    [_navigationControl setEnabled:_backHistory.length > 0 forSegment:0];
    [_navigationControl setEnabled:_forwardHistory.length > 0 forSegment:1];

    [self _fillHistoryMenu:[_navigationControl menuForSegment:0] withPlaces:_backHistory direction:-1];
    [self _fillHistoryMenu:[_navigationControl menuForSegment:1] withPlaces:_forwardHistory direction:1];
}

- (void)_fillHistoryMenu:(CPMenu)aMenu withPlaces:(CPArray)somePlaces direction:(int)aDirection
{
    [aMenu removeAllItems];

    for (var i = somePlaces.length - 1, steps = 1; i >= 0; i--, steps++)
    {
        var item = [aMenu addItemWithTitle:somePlaces[i] action:@selector(chooseHistoryItem:) keyEquivalent:@""];

        [item setTarget:self];
        [item setTag:aDirection * steps];
    }
}

// --------------------------------------------------------------------------------
// View Options
// --------------------------------------------------------------------------------

/*
    A view switcher with options: a select-one control that chooses how a folder is shown, where
    a press held on any segment offers that view's sort order. Each view keeps its own order, and
    the menu shows it with a checkmark. Every segment shows the menu indicator, because nothing
    else would tell the user that the options are there.

    Choosing an order does not switch views, as in canonical AppKit, where a menu choice never
    changes the selection: holding Icons while List is shown sets the order that Icons will use.
    The description below follows the view that is shown.
*/
- (CPBox)_makeViewOptionsBoxWithWidth:(float)aWidth
{
    var box = [[CPBox alloc] initWithFrame:CGRectMake(0.0, 0.0, aWidth, 100.0)],
        content = [box contentView],
        y = 10.0;

    [box setTitle:@"View Options"];

    _sortOrders = SegmentedDemosViews.map(function() { return SegmentedDemosSortOrders[0]; });

    y = [self _addCaption:@"Choose a view; hold any view for its sort order" toView:content atY:y width:aWidth];

    _viewControl = [CPSegmentedControl segmentedControlWithLabels:SegmentedDemosViews
                                                     trackingMode:CPSegmentSwitchTrackingSelectOne
                                                           target:self
                                                           action:@selector(chooseView:)];

    for (var i = 0; i < SegmentedDemosViews.length; i++)
    {
        [_viewControl setMenu:[self _makeSortMenuForView:i] forSegment:i];
        [_viewControl setShowsMenuIndicator:YES forSegment:i];
    }

    [_viewControl setSelectedSegment:0];
    [_viewControl sizeToFit];
    [_viewControl setFrameOrigin:CGPointMake(SegmentedDemosInnerX, y)];
    [content addSubview:_viewControl];
    y += SegmentedDemosControlHeight + SegmentedDemosRowGap;

    _viewDescription = [CPTextField labelWithTitle:@""];
    [_viewDescription setFrame:CGRectMake(SegmentedDemosInnerX, y, aWidth - 2.0 * SegmentedDemosInnerX, 20.0)];
    [_viewDescription setAutoresizingMask:CPViewWidthSizable];
    [content addSubview:_viewDescription];
    y += 20.0 + SegmentedDemosRowGap;

    y = [self _addNote:@"Hold a view that is not shown and change its order: the view stays as it is, and the order waits for that view."
                toView:content
                   atY:y
                 width:aWidth];

    [box setFrameSize:CGSizeMake(aWidth, y + 25.0)];
    [self _updateViewDescription];

    return box;
}

/*
    The sort menu of one view. Each item's tag is the view's index times ten plus the order's
    index.
*/
- (CPMenu)_makeSortMenuForView:(int)aView
{
    var menu = [[CPMenu alloc] initWithTitle:SegmentedDemosViews[aView]];

    for (var i = 0; i < SegmentedDemosSortOrders.length; i++)
    {
        var item = [menu addItemWithTitle:@"Sort by " + SegmentedDemosSortOrders[i] action:@selector(chooseSortOrder:) keyEquivalent:@""];

        [item setTarget:self];
        [item setTag:aView * 10 + i];
        [item setState:i === 0 ? CPOnState : CPOffState];
    }

    return menu;
}

/*
    The view control's action: show the chosen view with its own order.
*/
- (void)chooseView:(id)sender
{
    [self _updateViewDescription];
}

/*
    An order from a view's menu: it becomes that view's order, and the checkmark moves to it.
*/
- (void)chooseSortOrder:(id)sender
{
    var view = FLOOR([sender tag] / 10),
        order = [sender tag] % 10,
        items = [[_viewControl menuForSegment:view] itemArray];

    _sortOrders[view] = SegmentedDemosSortOrders[order];

    for (var i = 0; i < items.length; i++)
        [items[i] setState:i === order ? CPOnState : CPOffState];

    [self _updateViewDescription];
}

- (void)_updateViewDescription
{
    var view = [_viewControl selectedSegment];

    [_viewDescription setStringValue:SegmentedDemosViews[view] + @" view, sorted by " + _sortOrders[view]];
}

// --------------------------------------------------------------------------------
// Audio Transport
// --------------------------------------------------------------------------------

/*
    An audio transport bar: Previous, Rewind, Play or Pause, Fast Forward and Next, in one
    momentary control. In AppKit Rewind and Fast Forward repeat their action while held, which
    is the momentary accelerator tracking mode, and each segment has a tool tip. The labels are
    the Unicode transport symbols, because the theme has no transport images.
*/
- (CPBox)_makeTransportBoxWithWidth:(float)aWidth
{
    var box = [[CPBox alloc] initWithFrame:CGRectMake(0.0, 0.0, aWidth, 100.0)],
        content = [box contentView],
        labels = [@"⏮", @"⏪", @"▶", @"⏩", @"⏭"],
        y = 10.0;

    [box setTitle:@"Audio Transport"];

    y = [self _addCaption:@"Previous, rewind, play, fast forward, next" toView:content atY:y width:aWidth];

    _transportControl = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(SegmentedDemosInnerX, y, 0.0, SegmentedDemosControlHeight)];
    [_transportControl setSegmentCount:labels.length];

    for (var i = 0; i < labels.length; i++)
    {
        [_transportControl setLabel:labels[i] forSegment:i];
        [_transportControl setTag:i forSegment:i];
    }

    [_transportControl sizeToFit];
    [_transportControl setTrackingMode:CPSegmentSwitchTrackingMomentary];
    [_transportControl setEnabled:NO];
    [content addSubview:_transportControl];
    y += SegmentedDemosControlHeight + SegmentedDemosRowGap;

    y = [self _addNote:@"Waits for momentary accelerator tracking, so that holding rewind or fast forward repeats its action, and for a tool tip on each segment. Enabled when the cell-based CPSegmentedControl provides them."
                toView:content
                   atY:y
                 width:aWidth];

    [box setFrameSize:CGSizeMake(aWidth, y + 25.0)];

    return box;
}

// --------------------------------------------------------------------------------
// Zoom
// --------------------------------------------------------------------------------

/*
    A zoom control over a scroll view: zoom out, the magnification, and zoom in. The middle
    segment shows the magnification and has a menu of levels, marked by the menu indicator. As in
    AppKit, a click on it returns to actual size, centred on the figures, and a press held on it
    opens the menu. Zoom out
    and zoom in step through the same levels as the menu. CPScrollView has AppKit's magnification
    API; this scroll view allows magnification from 25% to 400%, with 100% in the middle of the
    levels.
*/
- (CPBox)_makeZoomBoxWithWidth:(float)aWidth
{
    var box = [[CPBox alloc] initWithFrame:CGRectMake(0.0, 0.0, aWidth, 100.0)],
        content = [box contentView],
        y = 10.0;

    [box setTitle:@"Zoom"];

    y = [self _addCaption:@"Zoom out, magnification, zoom in" toView:content atY:y width:aWidth];

    _zoomControl = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(SegmentedDemosInnerX, y, 0.0, SegmentedDemosControlHeight)];
    [_zoomControl setSegmentCount:3];
    [_zoomControl setLabel:@"−" forSegment:0];
    [_zoomControl setLabel:@"100%" forSegment:1];
    [_zoomControl setLabel:@"+" forSegment:2];

    for (var i = 0; i < 3; i++)
        [_zoomControl setTag:i forSegment:i];

    _zoomMenu = [self _makeZoomMenu];
    [_zoomControl setMenu:_zoomMenu forSegment:1];
    [_zoomControl setShowsMenuIndicator:YES forSegment:1];
    [_zoomControl sizeToFit];
    [_zoomControl setTrackingMode:CPSegmentSwitchTrackingMomentary];
    [_zoomControl setTarget:self];
    [_zoomControl setAction:@selector(zoom:)];
    [content addSubview:_zoomControl];
    y += SegmentedDemosControlHeight + SegmentedDemosRowGap;

    _zoomScrollView = [[CPScrollView alloc] initWithFrame:CGRectMake(SegmentedDemosInnerX, y, aWidth - 2.0 * SegmentedDemosInnerX, SegmentedDemosZoomHeight)];
    [_zoomScrollView setBorderType:CPBezelBorder];
    [_zoomScrollView setAutohidesScrollers:YES];
    [_zoomScrollView setAllowsMagnification:YES];
    [_zoomScrollView setMinMagnification:SegmentedDemosZoomLevels[0]];
    [_zoomScrollView setMaxMagnification:SegmentedDemosZoomLevels[SegmentedDemosZoomLevels.length - 1]];
    [_zoomScrollView setAutoresizingMask:CPViewWidthSizable];
    [_zoomScrollView setDocumentView:[[_SegmentedZoomContentView alloc] initWithFrame:CGRectMake(0.0, 0.0, 400.0, 300.0)]];
    [_zoomScrollView setPostsFrameChangedNotifications:YES];
    [[CPNotificationCenter defaultCenter] addObserver:self selector:@selector(zoomScrollViewFrameDidChange:) name:CPViewFrameDidChangeNotification object:_zoomScrollView];
    [self _sizeZoomCanvas];
    [content addSubview:_zoomScrollView];
    y += SegmentedDemosZoomHeight + SegmentedDemosRowGap;

    y = [self _addNote:@"Press and drag anywhere in the view to pan it. Click the magnification to return to 100%; hold it to choose a level or Zoom to Fit."
                toView:content
                   atY:y
                 width:aWidth];

    [box setFrameSize:CGSizeMake(aWidth, y + 25.0)];

    return box;
}

/*
    The menu of the magnification segment: Zoom to Fit, then a level for each step, so that the
    levels form one scale with 100% in the middle. Each level's tag is its percentage, and the
    current level has a checkmark.
*/
- (CPMenu)_makeZoomMenu
{
    var menu = [[CPMenu alloc] initWithTitle:@"Magnification"];

    [[menu addItemWithTitle:@"Zoom to Fit" action:@selector(zoomToFit:) keyEquivalent:@""] setTarget:self];
    [menu addItem:[CPMenuItem separatorItem]];

    for (var i = 0; i < SegmentedDemosZoomLevels.length; i++)
    {
        var level = SegmentedDemosZoomLevels[i],
            item = [menu addItemWithTitle:Math.round(level * 100.0) + @"%" action:@selector(chooseZoomLevel:) keyEquivalent:@""];

        [item setTarget:self];
        [item setTag:Math.round(level * 100.0)];
        [item setState:level === 1.0 ? CPOnState : CPOffState];
    }

    return menu;
}

/*
    The zoom control's action. The control is momentary, so the selected segment is the one
    clicked: zoom out, actual size, or zoom in.
*/
- (void)zoom:(id)sender
{
    var magnification = [_zoomScrollView magnification];

    switch ([sender selectedSegment])
    {
        case 0:
            var lower = SegmentedDemosZoomLevels.filter(function(aLevel) { return aLevel < magnification - 0.001; });
            [self _setMagnification:lower.length ? lower[lower.length - 1] : SegmentedDemosZoomLevels[0]];
            break;

        case 1:
            [self _centreOnFiguresAtMagnification:1.0];
            break;

        case 2:
            var higher = SegmentedDemosZoomLevels.filter(function(aLevel) { return aLevel > magnification + 0.001; });
            [self _setMagnification:higher.length ? higher[0] : SegmentedDemosZoomLevels[SegmentedDemosZoomLevels.length - 1]];
            break;
    }
}

/*
    A level from the magnification menu.
*/
- (void)chooseZoomLevel:(id)sender
{
    [self _setMagnification:[sender tag] / 100.0];
}

/*
    Sizes the canvas to fill the scroll view at the smallest magnification, and never below 400
    by 300 points. The scroll view's whole frame stands in for the visible area, which is smaller
    by its border and any scrollers, so the canvas always reaches the far edges.
*/
- (void)_sizeZoomCanvas
{
    var size = [_zoomScrollView frameSize],
        minMagnification = [_zoomScrollView minMagnification];

    [[_zoomScrollView documentView] setFrameSize:CGSizeMake(Math.ceil(MAX(400.0, size.width / minMagnification)), Math.ceil(MAX(300.0, size.height / minMagnification)))];
    [self _centreOnFiguresAtMagnification:[_zoomScrollView magnification]];
}

/*
    Sets the magnification and brings the figures to the centre of the visible area.
*/
- (void)_centreOnFiguresAtMagnification:(float)aMagnification
{
    var figures = [[_zoomScrollView documentView] figuresFrame];

    [_zoomScrollView setMagnification:aMagnification centeredAtPoint:CGPointMake(CGRectGetMidX(figures), CGRectGetMidY(figures))];
    [self _showMagnification];
}

/*
    The scroll view widens with the window, so the canvas grows with it, and the figures come back
    to the centre.
*/
- (void)zoomScrollViewFrameDidChange:(CPNotification)aNotification
{
    [self _sizeZoomCanvas];
}

/*
    Zoom to Fit: the largest magnification at which all the figures are visible, with a margin,
    centred on them.
*/
- (void)zoomToFit:(id)sender
{
    var visibleSize = [[_zoomScrollView contentView] frameSize],
        figures = CGRectInset([[_zoomScrollView documentView] figuresFrame], -20.0, -20.0);

    [self _centreOnFiguresAtMagnification:MIN(visibleSize.width / CGRectGetWidth(figures), visibleSize.height / CGRectGetHeight(figures))];
}

/*
    Sets the magnification of the scroll view, keeping the centre of the visible area in place,
    as canonical AppKit does. The magnification then shows on the magnification segment, and the
    menu's checkmark moves to its level; a magnification between levels, as Zoom to Fit gives,
    has none.
*/
- (void)_setMagnification:(float)aMagnification
{
    [_zoomScrollView setMagnification:aMagnification];
    [self _showMagnification];
}

- (void)_showMagnification
{
    var percentage = Math.round([_zoomScrollView magnification] * 100.0),
        items = [_zoomMenu itemArray];

    [_zoomControl setLabel:percentage + @"%" forSegment:1];

    for (var i = 0; i < items.length; i++)
        if ([items[i] action] === @selector(chooseZoomLevel:))
            [items[i] setState:[items[i] tag] === percentage ? CPOnState : CPOffState];
}

// --------------------------------------------------------------------------------
// Captions and Notes
// --------------------------------------------------------------------------------

- (float)_addCaption:(CPString)aCaption toView:(CPView)aView atY:(float)y width:(float)aWidth
{
    var caption = [CPTextField labelWithTitle:aCaption];

    [caption setFont:[CPFont systemFontOfSize:11.0]];
    [caption setTextColor:[CPColor secondaryLabelColor]];
    [caption setFrame:CGRectMake(SegmentedDemosInnerX, y, aWidth - 2.0 * SegmentedDemosInnerX, SegmentedDemosCaptionHeight)];
    [caption setAutoresizingMask:CPViewWidthSizable];
    [aView addSubview:caption];

    return y + SegmentedDemosCaptionHeight + 2.0;
}

/*
    A wrapping note that says what a demo waits for.
*/
- (float)_addNote:(CPString)aNote toView:(CPView)aView atY:(float)y width:(float)aWidth
{
    var note = [CPTextField labelWithTitle:aNote];

    [note setFont:[CPFont systemFontOfSize:11.0]];
    [note setTextColor:[CPColor secondaryLabelColor]];
    [note setLineBreakMode:CPLineBreakByWordWrapping];
    [note setFrame:CGRectMake(SegmentedDemosInnerX, y, aWidth - 2.0 * SegmentedDemosInnerX, SegmentedDemosNoteHeight)];
    [note setAutoresizingMask:CPViewWidthSizable];
    [aView addSubview:note];

    return y + SegmentedDemosNoteHeight;
}

@end
