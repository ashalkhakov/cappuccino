/*
 * KitchenSinkColumnsView.j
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
    A view that holds two columns side by side. It gives each column half of the width left by
    the three margins, so the columns keep equal widths at any window width. Each column keeps
    its top edge and its height. A view with a left column only gives it the whole width
    inside the two outer margins.

    An optional bottom view takes the whole width inside the outer margins. It keeps its top
    edge and fills the height down to the bottom margin, so it grows with the window.

    Autoresizing masks only approximate an equal split, because a view shares a change of width
    among its flexible margins and its width in proportion to their sizes.
*/
@implementation KitchenSinkColumnsView : CPView
{
    CPView  _leftColumn;
    CPView  _rightColumn;
    CPView  _bottomView;
    float   _margin;
}

- (void)setLeftColumn:(CPView)aLeftView rightColumn:(CPView)aRightView margin:(float)aMargin
{
    _leftColumn = aLeftView;
    _rightColumn = aRightView;
    _margin = aMargin;

    [self addSubview:_leftColumn];

    if (_rightColumn)
        [self addSubview:_rightColumn];

    [self resizeSubviewsWithOldSize:[self frameSize]];
}

- (void)setBottomView:(CPView)aView
{
    _bottomView = aView;

    [self addSubview:_bottomView];
    [self resizeSubviewsWithOldSize:[self frameSize]];
}

- (void)resizeSubviewsWithOldSize:(CGSize)anOldSize
{
    var bounds = [self bounds],
        fullWidth = CGRectGetWidth(bounds) - 2.0 * _margin;

    if (_leftColumn && !_rightColumn)
    {
        var singleFrame = [_leftColumn frame];

        [_leftColumn setFrame:CGRectMake(_margin, CGRectGetMinY(singleFrame), fullWidth, CGRectGetHeight(singleFrame))];
    }
    else if (_leftColumn)
    {
        var columnWidth = FLOOR((CGRectGetWidth(bounds) - 3.0 * _margin) / 2.0),
            leftFrame = [_leftColumn frame],
            rightFrame = [_rightColumn frame];

        [_leftColumn setFrame:CGRectMake(_margin, CGRectGetMinY(leftFrame), columnWidth, CGRectGetHeight(leftFrame))];
        [_rightColumn setFrame:CGRectMake(2.0 * _margin + columnWidth, CGRectGetMinY(rightFrame), columnWidth, CGRectGetHeight(rightFrame))];
    }

    if (_bottomView)
    {
        var bottomY = CGRectGetMinY([_bottomView frame]);

        [_bottomView setFrame:CGRectMake(_margin, bottomY, fullWidth, MAX(0.0, CGRectGetHeight(bounds) - bottomY - _margin))];
    }
}

@end
