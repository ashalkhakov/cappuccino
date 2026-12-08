/*
 * KitchenSinkFlowView.j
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

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>


/*
    A view that lays out a row of controls above one view that fills the rest of its height.

    The controls go from left to right in the order they were added. A control that does not
    fit in the width left on a row goes to the start of the next row, so a narrow window wraps
    the controls instead of overlapping them. A break always starts a new row, which keeps a
    group of controls together. Each control keeps its own size and is centred vertically in
    its row.

    The fill view takes the whole width inside the insets, and the height below the last row.
*/
@implementation KitchenSinkFlowView : CPView
{
    CPArray _flowItems;
    CPView  _fillView;
    float   _inset;
    float   _spacing;
}

- (id)initWithFrame:(CGRect)aFrame
{
    if (self = [super initWithFrame:aFrame])
    {
        _flowItems = [];
        _inset = 15.0;
        _spacing = 8.0;
    }

    return self;
}

- (void)addFlowView:(CPView)aView
{
    _flowItems.push(aView);
    [self addSubview:aView];
    [self resizeSubviewsWithOldSize:[self frameSize]];
}

- (void)addFlowBreak
{
    _flowItems.push(nil);
}

- (void)setFillView:(CPView)aView
{
    if (_fillView)
        [_fillView removeFromSuperview];

    _fillView = aView;

    if (_fillView)
        [self addSubview:_fillView];

    [self resizeSubviewsWithOldSize:[self frameSize]];
}

- (void)resizeSubviewsWithOldSize:(CGSize)anOldSize
{
    var bounds = [self bounds],
        maxX = CGRectGetWidth(bounds) - _inset,
        x = _inset,
        y = _spacing,
        rowHeight = 0.0,
        rowViews = [];

    var finishRow = function()
    {
        for (var i = 0; i < rowViews.length; i++)
        {
            var view = rowViews[i],
                frame = [view frame];

            [view setFrameOrigin:CGPointMake(CGRectGetMinX(frame), y + FLOOR((rowHeight - CGRectGetHeight(frame)) / 2.0))];
        }

        if (rowViews.length)
            y += rowHeight + _spacing;

        x = _inset;
        rowHeight = 0.0;
        rowViews = [];
    };

    for (var i = 0; i < _flowItems.length; i++)
    {
        var item = _flowItems[i];

        if (!item)
        {
            finishRow();
            continue;
        }

        var size = [item frameSize];

        if (rowViews.length && x + size.width > maxX)
            finishRow();

        [item setFrameOrigin:CGPointMake(x, CGRectGetMinY([item frame]))];
        rowViews.push(item);
        x += size.width + _spacing;
        rowHeight = MAX(rowHeight, size.height);
    }

    finishRow();

    if (_fillView)
        [_fillView setFrame:CGRectMake(_inset, y, CGRectGetWidth(bounds) - 2.0 * _inset, MAX(0.0, CGRectGetHeight(bounds) - y - _inset))];
}

@end
