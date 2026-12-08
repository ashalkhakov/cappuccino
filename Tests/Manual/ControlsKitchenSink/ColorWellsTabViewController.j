/*
 * ColorWellsTabViewController.j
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

@import "KitchenSinkTabViewController.j"
@import "KitchenSinkColumnsView.j"

/*
    The Color Wells tab shows colour wells with three colours. A click on a well opens the
    shared colour panel, which then sets the colour of that well.
*/

@implementation ColorWellsTabViewController : KitchenSinkTabViewController
{
}

- (CPString)tabIdentifier
{
    return @"ColorWells";
}

- (CPString)tabLabel
{
    return @"Color Wells";
}

- (void)loadView
{
    var containerView = [[KitchenSinkColumnsView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        margin = 15.0,
        innerX = 15.0,
        startY = 15.0,
        boxTopY = 20.0,
        wellWidth = 36.0,
        wellHeight = 24.0;

    var wellBox = [[CPBox alloc] initWithFrame:CGRectMake(margin, boxTopY, CGRectGetWidth([containerView bounds]) - 2.0 * margin, 100.0)];
    [wellBox setTitle:@"Color Wells"];

    var wellContent = [wellBox contentView];

    var colorWell1 = [[CPColorWell alloc] initWithFrame:CGRectMake(innerX, startY, wellWidth, wellHeight)];
    [colorWell1 setColor:[CPColor colorWithRed:1.0 green:0.55 blue:0.65 alpha:1.0]];
    [colorWell1 setToolTip:@"Pastel Pink"];
    [wellContent addSubview:colorWell1];

    var colorWell2 = [[CPColorWell alloc] initWithFrame:CGRectMake(innerX + 44.0, startY, wellWidth, wellHeight)];
    [colorWell2 setColor:[CPColor colorWithRed:0.75 green:0.60 blue:0.85 alpha:1.0]];
    [colorWell2 setToolTip:@"Pastel Purple"];
    [wellContent addSubview:colorWell2];

    var colorWell3 = [[CPColorWell alloc] initWithFrame:CGRectMake(innerX + 88.0, startY, wellWidth, wellHeight)];
    [colorWell3 setColor:[CPColor colorWithRed:0.45 green:0.75 blue:1.0 alpha:1.0]];
    [colorWell3 setToolTip:@"Pastel Blue"];
    [wellContent addSubview:colorWell3];

    [wellBox setFrameSize:CGSizeMake(CGRectGetWidth([wellBox frame]), startY + wellHeight + 30.0)];

    [containerView setLeftColumn:wellBox rightColumn:nil margin:margin];
    [self setView:containerView];
}

@end
