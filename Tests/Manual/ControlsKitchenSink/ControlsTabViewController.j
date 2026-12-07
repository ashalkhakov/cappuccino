/*
 * ControlsTabViewController.j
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

@implementation PopoverContentController : CPViewController
{
}

- (void)loadView
{
    var view = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 200.0, 100.0)],
        label = [[CPTextField alloc] initWithFrame:CGRectMake(20.0, 20.0, 160.0, 60.0)];

    [label setStringValue:@"This is a standard CPPopover with transient behavior."];
    [label setFont:[CPFont systemFontOfSize:12.0]];
    [label setLineBreakMode:CPLineBreakByWordWrapping];

    [view addSubview:label];
    [self setView:view];
}

@end

/*
    The view of the Controls tab. It holds two boxes side by side and gives each half of the width
    left by the three margins, so the boxes keep equal widths at any window width. Autoresizing
    masks only approximate an equal split, because a view shares a change of width among its
    flexible margins and its width in proportion to their sizes.
*/
@implementation _ControlsTabColumnsView : CPView
{
    CPView  _leftColumn;
    CPView  _rightColumn;
    float   _margin;
}

- (void)setLeftColumn:(CPView)aLeftView rightColumn:(CPView)aRightView margin:(float)aMargin
{
    _leftColumn = aLeftView;
    _rightColumn = aRightView;
    _margin = aMargin;

    [self addSubview:_leftColumn];
    [self addSubview:_rightColumn];
    [self resizeSubviewsWithOldSize:[self frameSize]];
}

- (void)resizeSubviewsWithOldSize:(CGSize)anOldSize
{
    if (!_leftColumn || !_rightColumn)
        return;

    var columnWidth = FLOOR((CGRectGetWidth([self bounds]) - 3.0 * _margin) / 2.0),
        leftFrame = [_leftColumn frame],
        rightFrame = [_rightColumn frame];

    [_leftColumn setFrame:CGRectMake(_margin, CGRectGetMinY(leftFrame), columnWidth, CGRectGetHeight(leftFrame))];
    [_rightColumn setFrame:CGRectMake(2.0 * _margin + columnWidth, CGRectGetMinY(rightFrame), columnWidth, CGRectGetHeight(rightFrame))];
}

@end

@implementation ControlsTabViewController : KitchenSinkTabViewController
{
    CPPopover _popover;
}

- (CPString)tabIdentifier
{
    return @"Controls";
}

- (CPString)tabLabel
{
    return @"Controls";
}

- (void)loadView
{
    var containerView = [[_ControlsTabColumnsView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        margin = 15.0,
        availableWidth = CGRectGetWidth([containerView bounds]),
        boxWidth = (availableWidth - (margin * 3.0)) / 2.0,
        innerX = 15.0,
        startY = 15.0,
        gapY = 32.0,
        controlWidth = boxWidth - (innerX * 2.0),
        fieldHeight = 25.0,
        boxTopY = 20.0;

    // --- LEFT BOX ---
    var leftBox = [[CPBox alloc] initWithFrame:CGRectMake(margin, boxTopY, boxWidth, 100.0)];
    [leftBox setTitle:@"Input & Controls"];

    var leftContent = [leftBox contentView],
        currentY = startY;

    // Buttons
    var pushButton = [[CPButton alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [pushButton setTitle:@"Push Button (Ctx Aware)"];
    [pushButton setBezelStyle:CPRoundedBezelStyle];
    [pushButton setToolTip:@"Opens a standard CPAlert, or a HUD alert when HUD mode is active."];
    [pushButton setTarget:self];
    [pushButton setAction:@selector(performPushButtonAction:)];
    [pushButton setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:pushButton];
    currentY += gapY;

    var gradientButton = [[CPButton alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [gradientButton setTitle:@"Gradient (Popover)"];
    [gradientButton setBezelStyle:CPSmallSquareBezelStyle];
    [gradientButton setToolTip:@"Shows a transient CPPopover anchored to this button."];
    [gradientButton setTarget:self];
    [gradientButton setAction:@selector(showPopover:)];
    [gradientButton setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:gradientButton];
    currentY += gapY;

    var roundRectButton = [[CPButton alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [roundRectButton setTitle:@"Round (Sheet Alert)"];
    [roundRectButton setBezelStyle:CPRoundRectBezelStyle];
    [roundRectButton setToolTip:@"Demonstrates a document-modal sheet alert attached to the window."];
    [roundRectButton setTarget:self];
    [roundRectButton setAction:@selector(showSheetAlert:)];
    [roundRectButton setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:roundRectButton];
    currentY += gapY + 5.0;

    // Text Inputs
    var placeholderField = [[CPTextField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [placeholderField setEditable:YES];
    [placeholderField setBezeled:YES];
    [placeholderField setPlaceholderString:@"Placeholder"];
    [placeholderField setToolTip:@"Type something here. It has a placeholder."];
    [placeholderField setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:placeholderField];
    currentY += gapY;

    var textField = [[CPTextField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [textField setEditable:YES];
    [textField setBezeled:YES];
    [textField setStringValue:@"Text Field"];
    [textField setToolTip:@"A standard editable text field."];
    [textField setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:textField];
    currentY += gapY;

    var searchField = [[CPSearchField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [searchField setPlaceholderString:@"Search..."];
    [searchField setToolTip:@"CPSearchField includes a search icon and clear button."];
    [searchField setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:searchField];
    currentY += gapY;

    var tokenField = [[CPTokenField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [tokenField setObjectValue:["Token", "Field"]];
    [tokenField setToolTip:@"CPTokenField tokenizes inputs separated by commas."];
    [tokenField setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:tokenField];
    currentY += gapY + 20.0;

    // Sliders
    var tickSlider = [[CPSlider alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth - 40.0, 24.0)];
    [tickSlider setToolTip:@"A horizontal slider."];
    [tickSlider setAutoresizingMask:CPViewWidthSizable];
    [leftContent addSubview:tickSlider];

    var vSlider = [[CPSlider alloc] initWithFrame:CGRectMake(innerX + controlWidth - 30.0, currentY - 5.0, 24.0, 60.0)];
    [vSlider setToolTip:@"A vertical slider."];
    [vSlider setAutoresizingMask:CPViewMinXMargin];
    [leftContent addSubview:vSlider];

    var knob = [[CPSlider alloc] initWithFrame:CGRectMake(innerX, currentY + 25.0, 32.0, 32.0)];
    [knob setSliderType:CPCircularSlider];
    [knob setToolTip:@"CPCircularSlider (Knob)."];
    [leftContent addSubview:knob];

    // Color Wells
    var wellWidth = 36.0,
        wellHeight = 24.0,
        wellY = currentY + 29.0;

    var colorWell1 = [[CPColorWell alloc] initWithFrame:CGRectMake(innerX + 48.0, wellY, wellWidth, wellHeight)];
    [colorWell1 setColor:[CPColor colorWithRed:1.0 green:0.55 blue:0.65 alpha:1.0]];
    [colorWell1 setToolTip:@"Pastel Pink"];
    [leftContent addSubview:colorWell1];

    var colorWell2 = [[CPColorWell alloc] initWithFrame:CGRectMake(innerX + 92.0, wellY, wellWidth, wellHeight)];
    [colorWell2 setColor:[CPColor colorWithRed:0.75 green:0.60 blue:0.85 alpha:1.0]];
    [colorWell2 setToolTip:@"Pastel Purple"];
    [leftContent addSubview:colorWell2];

    var colorWell3 = [[CPColorWell alloc] initWithFrame:CGRectMake(innerX + 136.0, wellY, wellWidth, wellHeight)];
    [colorWell3 setColor:[CPColor colorWithRed:0.45 green:0.75 blue:1.0 alpha:1.0]];
    [colorWell3 setToolTip:@"Pastel Blue"];
    [leftContent addSubview:colorWell3];

    currentY += 60.0;
    [leftBox setFrameSize:CGSizeMake(boxWidth, currentY + 15.0)];

    // --- RIGHT BOX ---
    var rightBoxX = margin + boxWidth + margin,
        rightBox = [[CPBox alloc] initWithFrame:CGRectMake(rightBoxX, boxTopY, boxWidth, 100.0)];

    [rightBox setTitle:@"Selection & Status"];

    var rightContent = [rightBox contentView];
    currentY = startY;

    // Date Picker
    var datePicker = [[CPDatePicker alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [datePicker setDatePickerStyle:CPTextFieldAndStepperDatePickerStyle];
    [datePicker setDateValue:[CPDate date]];
    [datePicker setToolTip:@"Pick a date using the stepper or type it in."];
    [datePicker setAutoresizingMask:CPViewWidthSizable];
    [rightContent addSubview:datePicker];
    currentY += gapY;

    // Menus
    var comboBox = [[CPComboBox alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [comboBox setPlaceholderString:@"Combo Box"];
    [comboBox addItemsWithObjectValues:["Alpha", "Beta", "Gamma"]];
    [comboBox setToolTip:@"Type a new value or select one from the dropdown."];
    [comboBox setAutoresizingMask:CPViewWidthSizable];
    [rightContent addSubview:comboBox];
    currentY += gapY;

    var pullDown = [[CPPopUpButton alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight) pullsDown:YES];
    [pullDown addItemWithTitle:@"Pull Down Menu"];
    [pullDown addItemWithTitle:@"Action A"];
    [pullDown addItemWithTitle:@"Action B"];
    [pullDown setToolTip:@"A Pull Down menu executes actions."];
    [pullDown setAutoresizingMask:CPViewWidthSizable];
    [rightContent addSubview:pullDown];
    currentY += gapY;

    var popUp = [[CPPopUpButton alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight) pullsDown:NO];
    [popUp addItemWithTitle:@"PopUp Item 1"];
    [popUp addItemWithTitle:@"PopUp Item 2"];
    [popUp setToolTip:@"A Pop Up Button is for selection."];
    [popUp setAutoresizingMask:CPViewWidthSizable];
    [rightContent addSubview:popUp];
    currentY += gapY + 5.0;

    // Toggles
    var cbOn = [CPCheckBox checkBoxWithTitle:@"On"];
    [cbOn setFrameOrigin:CGPointMake(innerX, currentY)];
    [cbOn setState:CPOnState];
    [cbOn setToolTip:@"This checkbox is currently checked."];
    [rightContent addSubview:cbOn];

    var cbOff = [CPCheckBox checkBoxWithTitle:@"Off"];
    [cbOff setFrameOrigin:CGPointMake(innerX + 50.0, currentY)];
    [cbOff setState:CPOffState];
    [cbOff setToolTip:@"This checkbox is unchecked."];
    [rightContent addSubview:cbOff];

    var cbBoth = [CPCheckBox checkBoxWithTitle:@"Mixed"];
    [cbBoth setFrameOrigin:CGPointMake(innerX + 100.0, currentY)];
    [cbBoth setState:CPMixedState];
    [cbBoth setToolTip:@"This checkbox is in a mixed state."];
    [rightContent addSubview:cbBoth];
    currentY += gapY;

    var radio1 = [CPRadio radioWithTitle:@"Radio A"];
    [radio1 setFrameOrigin:CGPointMake(innerX, currentY)];
    [radio1 setState:CPOnState];
    [radio1 setToolTip:@"Radio Group Option A."];
    [radio1 setTarget:self];
    [radio1 setAction:@selector(dummyAction:)];
    [rightContent addSubview:radio1];

    var radio2 = [CPRadio radioWithTitle:@"Radio B"];
    [radio2 setFrameOrigin:CGPointMake(innerX + 80.0, currentY)];
    [radio2 setToolTip:@"Radio Group Option B."];
    [radio2 setTarget:self];
    [radio2 setAction:@selector(dummyAction:)];
    [rightContent addSubview:radio2];
    currentY += gapY + 15.0;

    // Progress & Level Indicator
    var stepperWidth = 19.0,
        alignRightX = innerX + controlWidth - stepperWidth,
        levelWidth = alignRightX - innerX - 5.0;

    var levelInd = [[CPLevelIndicator alloc] initWithFrame:CGRectMake(innerX, currentY + 2.0, levelWidth, 18.0)];
    [levelInd setMaxValue:5.0];
    [levelInd setDoubleValue:3.0];
    [levelInd setLevelIndicatorStyle:CPDiscreteCapacityLevelIndicatorStyle];
    [levelInd setToolTip:@"Visualizes a discrete level (3 out of 5)."];
    [levelInd setAutoresizingMask:CPViewWidthSizable];
    [rightContent addSubview:levelInd];

    var levelStepper = [[CPStepper alloc] initWithFrame:CGRectMake(alignRightX, currentY, stepperWidth, fieldHeight)];
    [levelStepper setMinValue:0.0];
    [levelStepper setMaxValue:5.0];
    [levelStepper setDoubleValue:3.0];
    [levelStepper setValueWraps:NO];
    [levelStepper setToolTip:@"Adjust the level indicator."];
    [levelStepper setAutoresizingMask:CPViewMinXMargin];
    [rightContent addSubview:levelStepper];
    [levelInd bind:CPValueBinding toObject:levelStepper withKeyPath:@"doubleValue" options:nil];
    currentY += gapY;

    var spinner = [[CPProgressIndicator alloc] initWithFrame:CGRectMake(innerX, currentY, 24.0, 24.0)];
    [spinner setStyle:CPProgressIndicatorSpinningStyle];
    [spinner setIndeterminate:YES];
    [spinner setControlSize:CPRegularControlSize];
    [spinner startAnimation:self];
    [spinner setToolTip:@"Indeterminate spinning indicator."];
    [rightContent addSubview:spinner];

    var circProg = [[CPProgressIndicator alloc] initWithFrame:CGRectMake(innerX + 40.0, currentY, 24.0, 24.0)];
    [circProg setStyle:CPProgressIndicatorSpinningStyle];
    [circProg setIndeterminate:NO];
    [circProg setControlSize:CPRegularControlSize];
    [circProg setDoubleValue:65.0];
    [circProg setMaxValue:100.0];
    [circProg setToolTip:@"Determinate circular progress."];
    [rightContent addSubview:circProg];

    var stepper = [[CPStepper alloc] initWithFrame:CGRectMake(alignRightX, currentY, stepperWidth, 27.0)];
    [stepper setValueWraps:NO];
    [stepper setAutorepeat:YES];
    [stepper setMinValue:0.0];
    [stepper setMaxValue:100.0];
    [stepper setDoubleValue:65.0];
    [stepper setAutoresizingMask:CPViewMinXMargin];
    [rightContent addSubview:stepper];

    [circProg bind:CPValueBinding toObject:stepper withKeyPath:@"doubleValue" options:nil];
    currentY += 35.0;

    var detProgress = [[CPProgressIndicator alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, 16.0)];
    [detProgress setStyle:CPProgressIndicatorBarStyle];
    [detProgress setIndeterminate:NO];
    [detProgress setMinValue:0.0];
    [detProgress setMaxValue:100.0];
    [detProgress bind:CPValueBinding toObject:stepper withKeyPath:@"doubleValue" options:nil];
    [detProgress setToolTip:@"Determinate progress bar."];
    [detProgress setAutoresizingMask:CPViewWidthSizable];
    [rightContent addSubview:detProgress];
    currentY += 20.0;

    var progressBar = [[CPProgressIndicator alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, 16.0)];
    [progressBar setStyle:CPProgressIndicatorBarStyle];
    [progressBar setIndeterminate:YES];
    [progressBar startAnimation:self];
    [progressBar setToolTip:@"Indeterminate progress bar."];
    [progressBar setAutoresizingMask:CPViewWidthSizable];
    [rightContent addSubview:progressBar];
    currentY += gapY;

    var maxHeight = MAX(CGRectGetHeight([leftBox frame]), currentY + 15.0);
    [leftBox setFrameSize:CGSizeMake(boxWidth, maxHeight)];
    [rightBox setFrameSize:CGSizeMake(boxWidth, maxHeight)];

    [containerView setLeftColumn:leftBox rightColumn:rightBox margin:margin];
    [self setView:containerView];
}

// --------------------------------------------------------------------------------
// Actions
// --------------------------------------------------------------------------------

- (void)dummyAction:(id)sender
{
}

- (void)performPushButtonAction:(id)sender
{
    if ([self isHUD])
        [self showHUDAlert:sender];
    else
        [self showStandardAlert:sender];
}

- (void)showStandardAlert:(id)sender
{
    var alert = [[CPAlert alloc] init];
    [alert setTitle:@"Standard Alert"];
    [alert setMessageText:@"Informational Alert"];
    [alert setInformativeText:@"This is a standard CPAlert with CPInformationalAlertStyle."];
    [alert setAlertStyle:CPInformationalAlertStyle];
    [alert addButtonWithTitle:@"OK"];
    [alert runModal];
}

- (void)showHUDAlert:(id)sender
{
    var alert = [[CPAlert alloc] init];
    [alert setTitle:@"HUD Alert"];
    [alert setMessageText:@"Critical HUD Alert"];
    [alert setInformativeText:@"This alert uses CPCriticalAlertStyle with the HUD theme."];
    [alert setAlertStyle:CPCriticalAlertStyle];
    [alert setTheme:[CPTheme defaultHudTheme]];
    [alert addButtonWithTitle:@"Destroy"];
    [alert addButtonWithTitle:@"Cancel"];
    [alert runModal];
}

- (void)showSheetAlert:(id)sender
{
    var alert = [[CPAlert alloc] init];
    [alert setMessageText:@"Document Warning"];
    [alert setInformativeText:@"This is a document-modal sheet attached to the parent window."];
    [alert setAlertStyle:CPWarningAlertStyle];
    [alert addButtonWithTitle:@"Save"];
    [alert addButtonWithTitle:@"Cancel"];

    if ([self isHUD])
        [alert setTheme:[CPTheme defaultHudTheme]];

    [alert beginSheetModalForWindow:[[self view] window]
                      modalDelegate:self
                     didEndSelector:@selector(alertDidEnd:returnCode:contextInfo:)
                        contextInfo:@"SheetContext"];
}

- (void)alertDidEnd:(CPAlert)anAlert returnCode:(CPInteger)returnCode contextInfo:(id)context
{
    CPLog.info(@"Alert ended. Return Code: %d. Context: %@", returnCode, context);
}

- (void)showPopover:(id)sender
{
    if (!_popover)
    {
        _popover = [[CPPopover alloc] init];
        [_popover setContentViewController:[[PopoverContentController alloc] init]];
        [_popover setBehavior:CPPopoverBehaviorTransient];
    }

    [_popover showRelativeToRect:[sender bounds] ofView:sender preferredEdge:CPMinYEdge];
}

@end
