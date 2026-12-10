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
    The Demos pane of the Segmented tab: two uses of a segmented control that the earlier
    CPSegmentedControl could not support, an audio transport bar and a zoom control. They are the
    test bed for the cell-based CPSegmentedControl: each demo is enabled and wired to its action
    once the control provides the API it needs, and until then it is in place, disabled, with a
    note that names that API.

    The zoom control works: its magnification segment has a menu. The transport bar waits for
    tool tips on its segments. Neither demo uses API that does not exist yet, so nothing here
    raises an exception or silently does nothing.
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
    SegmentedDemosZoomHeight    = 150.0,
    SegmentedDemosZoomLevels    = [0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 4.0];

/*
    The content of the zoom demo: a canvas drawn in its own coordinates, built to show faults in
    drawing at a magnification below 1.0, where the clip view's bounds are larger than its frame.
    The demo sizes the canvas so that it fills the visible area even at the smallest
    magnification, so that a canvas that ends short of the view is never mistaken for a fault.
    Every mark is in the canvas's coordinates:
    - a red hairline border round the whole canvas, which must stay whole at every magnification;
    - both diagonals, which must run unbroken into the four corners;
    - a grid every 10 points, darker every 50, labelled with its coordinates along the top and
      the left, so that a shift or a wrong scale can be read off the labels;
    - a circle and a square of the same size at the centre, which must stay round and square.
    A missing edge, a blank or stale band, or a label that does not match its line marks a fault.
    It is document content, so its colours do not follow the appearance.
*/
@implementation _SegmentedZoomContentView : CPView

- (void)drawRect:(CGRect)aRect
{
    var context = [[CPGraphicsContext currentContext] graphicsPort],
        bounds = [self bounds],
        width = CGRectGetWidth(bounds),
        height = CGRectGetHeight(bounds);

    CGContextSetFillColor(context, [CPColor colorWithWhite:0.98 alpha:1.0]);
    CGContextFillRect(context, bounds);

    [self _strokeGridInContext:context width:width height:height step:10.0 color:[CPColor colorWithWhite:0.90 alpha:1.0]];
    [self _strokeGridInContext:context width:width height:height step:50.0 color:[CPColor colorWithWhite:0.70 alpha:1.0]];

    CGContextSelectFont(context, [CPFont systemFontOfSize:9.0]);
    CGContextSetFillColor(context, [CPColor colorWithWhite:0.35 alpha:1.0]);

    for (var x = 50.0; x < width; x += 50.0)
        CGContextShowTextAtPoint(context, x + 2.0, 6.0, String(x));

    for (var y = 50.0; y < height; y += 50.0)
        CGContextShowTextAtPoint(context, 2.0, y + 6.0, String(y));

    CGContextSetStrokeColor(context, [CPColor colorWithRed:0.25 green:0.45 blue:0.90 alpha:1.0]);
    CGContextSetLineWidth(context, 1.0);
    CGContextBeginPath(context);
    CGContextMoveToPoint(context, 0.0, 0.0);
    CGContextAddLineToPoint(context, width, height);
    CGContextMoveToPoint(context, width, 0.0);
    CGContextAddLineToPoint(context, 0.0, height);
    CGContextStrokePath(context);

    CGContextSetStrokeColor(context, [CPColor colorWithWhite:0.25 alpha:1.0]);
    CGContextSetLineWidth(context, 2.0);
    CGContextStrokeEllipseInRect(context, CGRectMake(width / 2.0 - 110.0, height / 2.0 - 50.0, 100.0, 100.0));
    CGContextStrokeRect(context, CGRectMake(width / 2.0 + 10.0, height / 2.0 - 50.0, 100.0, 100.0));

    CGContextSetStrokeColor(context, [CPColor colorWithRed:0.90 green:0.15 blue:0.15 alpha:1.0]);
    CGContextSetLineWidth(context, 1.0);
    CGContextStrokeRect(context, CGRectInset(bounds, 0.5, 0.5));
}

/*
    Strokes grid lines every aStep points, on whole-pixel centres at a magnification of 1.0.
*/
- (void)_strokeGridInContext:(CGContext)aContext width:(float)aWidth height:(float)aHeight step:(float)aStep color:(CPColor)aColor
{
    CGContextSetStrokeColor(aContext, aColor);
    CGContextSetLineWidth(aContext, 1.0);
    CGContextBeginPath(aContext);

    for (var x = aStep + 0.5; x < aWidth; x += aStep)
    {
        CGContextMoveToPoint(aContext, x, 0.0);
        CGContextAddLineToPoint(aContext, x, aHeight);
    }

    for (var y = aStep + 0.5; y < aHeight; y += aStep)
    {
        CGContextMoveToPoint(aContext, 0.0, y);
        CGContextAddLineToPoint(aContext, aWidth, y);
    }

    CGContextStrokePath(aContext);
}

@end

@implementation SegmentedDemosViewController : CPViewController
{
    CPSegmentedControl  _transportControl;
    CPSegmentedControl  _zoomControl;
    CPMenu              _zoomMenu;
    CPScrollView        _zoomScrollView;
}

- (void)loadView
{
    var containerView = [[KitchenSinkColumnsView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        boxWidth = (CGRectGetWidth([containerView bounds]) - 3.0 * SegmentedDemosMargin) / 2.0,
        transportBox = [self _makeTransportBoxWithWidth:boxWidth],
        zoomBox = [self _makeZoomBoxWithWidth:boxWidth],
        height = MAX(CGRectGetHeight([transportBox frame]), CGRectGetHeight([zoomBox frame]));

    [transportBox setFrameSize:CGSizeMake(boxWidth, height)];
    [zoomBox setFrameSize:CGSizeMake(boxWidth, height)];

    [containerView setLeftColumn:transportBox rightColumn:zoomBox margin:SegmentedDemosMargin];
    [self setView:containerView];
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
    var box = [[CPBox alloc] initWithFrame:CGRectMake(SegmentedDemosMargin, 20.0, aWidth, 100.0)],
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
    AppKit, a click on it returns to actual size, and a press held on it opens the menu. Zoom out
    and zoom in step through the same levels as the menu. CPScrollView has AppKit's magnification
    API; this scroll view allows magnification from 25% to 400%.

    The levels put 100% in the middle, with three below it and three above, because drawing below
    a magnification of 1.0 is where faults appear; the content view shows them.
*/
- (CPBox)_makeZoomBoxWithWidth:(float)aWidth
{
    var box = [[CPBox alloc] initWithFrame:CGRectMake(2.0 * SegmentedDemosMargin + aWidth, 20.0, aWidth, 100.0)],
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

    y = [self _addNote:@"Click the magnification for 100%; hold it for a level or Zoom to Fit. At every level the red border, the diagonals and the grid labels must be whole."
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
            [self _setMagnification:1.0];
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
}

/*
    The scroll view widens with the window, so the canvas grows with it.
*/
- (void)zoomScrollViewFrameDidChange:(CPNotification)aNotification
{
    [self _sizeZoomCanvas];
}

/*
    Zoom to Fit: the largest magnification at which the whole document is visible.
*/
- (void)zoomToFit:(id)sender
{
    var visibleSize = [[_zoomScrollView contentView] frameSize],
        documentSize = [[_zoomScrollView documentView] frameSize];

    [self _setMagnification:MIN(visibleSize.width / documentSize.width, visibleSize.height / documentSize.height)];
}

/*
    Sets the magnification of the scroll view, shows it on the magnification segment, and moves
    the menu's checkmark to its level; a magnification between levels, as Zoom to Fit gives, has
    none.
*/
- (void)_setMagnification:(float)aMagnification
{
    [_zoomScrollView setMagnification:aMagnification];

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
