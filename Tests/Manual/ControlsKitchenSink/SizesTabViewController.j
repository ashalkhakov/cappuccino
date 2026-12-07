/*
 * SizesTabViewController.j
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

@implementation SizesTabViewController : KitchenSinkTabViewController
{
}

- (CPString)tabIdentifier
{
    return @"Sizes";
}

- (CPString)tabLabel
{
    return @"Sizes";
}

- (void)loadView
{
    var containerView = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 520.0)];

    [self _addSizeColumnTo:containerView atX:20.0 controlSize:CPRegularControlSize title:@"Regular size"];
    [self _addSizeColumnTo:containerView atX:170.0 controlSize:CPSmallControlSize title:@"Small size"];
    [self _addSizeColumnTo:containerView atX:300.0 controlSize:CPMiniControlSize title:@"Mini size"];

    [self setView:containerView];
}

- (void)_addSizeColumnTo:(CPView)parentView atX:(float)xPos controlSize:(CPControlSize)aSize title:(CPString)title
{
    var y = 20.0,
        rowHeight = 40.0,
        width = (aSize === CPRegularControlSize) ? 110.0 : ((aSize === CPSmallControlSize) ? 95.0 : 85.0);

    var label = [CPTextField labelWithTitle:title];
    [label setFrameOrigin:CGPointMake(xPos, y)];
    [label setFont:[CPFont systemFontOfSize:13.0]];
    [parentView addSubview:label];
    y += 35.0;

    var popUp = [[CPPopUpButton alloc] initWithFrame:CGRectMake(xPos, y, width, 0.0)];
    [popUp addItemWithTitle:@"Item 1"];
    [popUp addItemWithTitle:@"Item 2"];
    [popUp setControlSize:aSize];
    [parentView addSubview:popUp];
    y += rowHeight;

    var tf = [[CPTextField alloc] initWithFrame:CGRectMake(xPos, y, width, 0.0)];
    [tf setStringValue:@"Input"];
    [tf setBezeled:YES];
    [tf setEditable:YES];
    [tf setControlSize:aSize];
    [tf setToolTip:@"Resized text field."];
    [parentView addSubview:tf];
    y += rowHeight;

    var stepper = [[CPStepper alloc] initWithFrame:CGRectMake(xPos, y, 13.0, 23.0)];
    [stepper setControlSize:aSize];
    [parentView addSubview:stepper];
    y += rowHeight;

    var dpWidth = width + (aSize === CPRegularControlSize ? 20.0 : 15.0),
        dp = [[CPDatePicker alloc] initWithFrame:CGRectMake(xPos, y, dpWidth, 28.0)];
    [dp setControlSize:aSize];
    [dp setDatePickerStyle:CPTextFieldAndStepperDatePickerStyle];
    [dp setDatePickerElements:CPYearMonthDayDatePickerElementFlag];
    [dp setDateValue:[CPDate date]];
    [parentView addSubview:dp];
    y += rowHeight;

    var cb = [CPCheckBox checkBoxWithTitle:@"Check"];
    [cb setFrameOrigin:CGPointMake(xPos, y)];
    [cb setControlSize:aSize];
    [cb sizeToFit];
    [parentView addSubview:cb];
    y += rowHeight;

    var btn = [[CPButton alloc] initWithFrame:CGRectMake(xPos, y, width, 24.0)];
    [btn setTitle:@"Button"];
    [btn setControlSize:aSize];
    [btn setToolTip:@"Standard button in " + title];
    [parentView addSubview:btn];
    y += rowHeight;

    var texBtn = [[CPButton alloc] initWithFrame:CGRectMake(xPos, y, width, 24.0)];
    [texBtn setTitle:@"Textured"];
    [texBtn setBezelStyle:CPTexturedSquareBezelStyle];
    [texBtn setControlSize:aSize];
    [parentView addSubview:texBtn];
    y += rowHeight;

    var roundTexBtn = [[CPButton alloc] initWithFrame:CGRectMake(xPos, y, width, 24.0)];
    [roundTexBtn setTitle:@"Round"];
    [roundTexBtn setBezelStyle:CPTexturedRoundedBezelStyle];
    [roundTexBtn setControlSize:aSize];
    [parentView addSubview:roundTexBtn];
    y += rowHeight;

    var rad1 = [CPRadio radioWithTitle:@"Radio"];
    [rad1 setFrameOrigin:CGPointMake(xPos, y)];
    [rad1 setControlSize:aSize];
    [rad1 setState:CPOnState];
    [rad1 sizeToFit];
    [parentView addSubview:rad1];
    y += 24.0;

    var rad2 = [CPRadio radioWithTitle:@"Radio"];
    [rad2 setFrameOrigin:CGPointMake(xPos, y)];
    [rad2 setControlSize:aSize];
    [rad2 sizeToFit];
    [parentView addSubview:rad2];
    y += rowHeight;

    var popUp2 = [[CPPopUpButton alloc] initWithFrame:CGRectMake(xPos, y, width, 24.0)];
    [popUp2 setPullsDown:YES];
    [popUp2 setControlSize:aSize];
    [parentView addSubview:popUp2];
}

@end
