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
    The Demos pane of the Segmented tab: two uses of a segmented control that the present
    CPSegmentedControl cannot support, an audio transport bar and a zoom control. Each demo is in
    place now and disabled, and its caption names the API it waits for. They are the test bed for
    the cell-based CPSegmentedControl: when it provides that API, each demo is enabled and wired
    to its action.

    Both demos use only API that exists today, so nothing here raises an exception or silently
    does nothing.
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
    SegmentedDemosZoomHeight    = 150.0;

/*
    The content of the zoom demo: a grid with a few shapes, drawn at a fixed size so that a
    change of magnification is easy to see. It is document content, so its colours do not follow
    the appearance.
*/
@implementation _SegmentedZoomContentView : CPView

- (void)drawRect:(CGRect)aRect
{
    var context = [[CPGraphicsContext currentContext] graphicsPort],
        bounds = [self bounds],
        width = CGRectGetWidth(bounds),
        height = CGRectGetHeight(bounds);

    CGContextSetFillColor(context, [CPColor colorWithWhite:0.97 alpha:1.0]);
    CGContextFillRect(context, bounds);

    CGContextSetStrokeColor(context, [CPColor colorWithWhite:0.82 alpha:1.0]);
    CGContextSetLineWidth(context, 1.0);
    CGContextBeginPath(context);

    for (var x = 0.5; x < width; x += 20.0)
    {
        CGContextMoveToPoint(context, x, 0.0);
        CGContextAddLineToPoint(context, x, height);
    }

    for (var y = 0.5; y < height; y += 20.0)
    {
        CGContextMoveToPoint(context, 0.0, y);
        CGContextAddLineToPoint(context, width, y);
    }

    CGContextStrokePath(context);

    CGContextSetFillColor(context, [CPColor colorWithRed:0.95 green:0.45 blue:0.45 alpha:1.0]);
    CGContextFillEllipseInRect(context, CGRectMake(40.0, 40.0, 80.0, 80.0));

    CGContextSetFillColor(context, [CPColor colorWithRed:0.40 green:0.60 blue:0.95 alpha:1.0]);
    CGContextFillRect(context, CGRectMake(160.0, 60.0, 100.0, 60.0));

    CGContextSetFillColor(context, [CPColor colorWithRed:0.45 green:0.80 blue:0.50 alpha:1.0]);
    CGContextFillEllipseInRect(context, CGRectMake(280.0, 160.0, 60.0, 100.0));

    CGContextSetStrokeColor(context, [CPColor colorWithWhite:0.3 alpha:1.0]);
    CGContextSetLineWidth(context, 2.0);
    CGContextStrokeRect(context, CGRectMake(60.0, 180.0, 140.0, 80.0));
}

@end

@implementation SegmentedDemosViewController : CPViewController
{
    CPSegmentedControl  _transportControl;
    CPSegmentedControl  _zoomControl;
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
    A zoom control over a scroll view: zoom out, the magnification with a menu of levels, and
    zoom in. In AppKit the middle segment opens its menu on a click and shows the menu indicator.

    The content side works today: CPScrollView has AppKit's magnification API, and this scroll
    view allows magnification. Only the control waits.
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

    [_zoomControl sizeToFit];
    [_zoomControl setTrackingMode:CPSegmentSwitchTrackingMomentary];
    [_zoomControl setEnabled:NO];
    [content addSubview:_zoomControl];
    y += SegmentedDemosControlHeight + SegmentedDemosRowGap;

    _zoomScrollView = [[CPScrollView alloc] initWithFrame:CGRectMake(SegmentedDemosInnerX, y, aWidth - 2.0 * SegmentedDemosInnerX, SegmentedDemosZoomHeight)];
    [_zoomScrollView setBorderType:CPBezelBorder];
    [_zoomScrollView setAutohidesScrollers:YES];
    [_zoomScrollView setAllowsMagnification:YES];
    [_zoomScrollView setAutoresizingMask:CPViewWidthSizable];
    [_zoomScrollView setDocumentView:[[_SegmentedZoomContentView alloc] initWithFrame:CGRectMake(0.0, 0.0, 400.0, 300.0)]];
    [content addSubview:_zoomScrollView];
    y += SegmentedDemosZoomHeight + SegmentedDemosRowGap;

    y = [self _addNote:@"Waits for a menu on the magnification segment that opens on a click, with the menu indicator: 25%, 50%, 100%, 200% and Fit. Enabled when the cell-based CPSegmentedControl provides them."
                toView:content
                   atY:y
                 width:aWidth];

    [box setFrameSize:CGSizeMake(aWidth, y + 25.0)];

    return box;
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
