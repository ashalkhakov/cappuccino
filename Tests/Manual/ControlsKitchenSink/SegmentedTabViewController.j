/*
 * SegmentedTabViewController.j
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
    The Segmented tab shows CPSegmentedControl in two panes, chosen by a segmented control at the
    top of the tab. Basics holds samples of each use on the left and an inspector over one live
    control on the right. Demos holds fuller uses that the cell-based CPSegmentedControl makes
    possible, a zoom control and an audio transport bar (SegmentedDemosViewController.j).

    The pane switcher is itself one of the most common uses of a segmented control: a select-one
    control that chooses the pane of a tab view without tabs.

    A segmented control is one control with several segments, not a row of buttons. It has one
    target and one action; the action tells which segment the user chose through selectedSegment
    and selectedTag. The tracking mode decides what a click does:
    - Select one: one segment is selected at a time, like a set of radio buttons.
    - Select any: each segment turns on and off on its own, like a set of check boxes.
    - Momentary: a segment is selected only while it is pressed, like a set of push buttons.

    This tab shows only what the present CPSegmentedControl supports. Segment styles, segment
    distribution, the momentary accelerator mode, per-segment tool tips and the menu indicator
    are AppKit API that Cappuccino does not have yet. Each comes to this tab with its API, in the
    cell-based CPSegmentedControl.
    A menu can be set on a segment (setMenu:forSegment:), but a click does not show it yet, so
    no sample uses it.
*/

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

@import "KitchenSinkTabViewController.j"
@import "KitchenSinkColumnsView.j"
@import "SegmentedDemosViewController.j"

var SegmentedTabMargin          = 15.0,
    SegmentedTabInnerX          = 15.0,
    SegmentedTabControlHeight   = 24.0,
    SegmentedTabCaptionHeight   = 16.0,
    SegmentedTabRowGap          = 10.0,
    SegmentedTabFieldHeight     = 25.0,
    SegmentedTabMaximumCount    = 6,
    SegmentedTabTrackingModes   = [CPSegmentSwitchTrackingSelectOne, CPSegmentSwitchTrackingSelectAny, CPSegmentSwitchTrackingMomentary],
    SegmentedTabTrackingTitles  = [@"Select One", @"Select Any", @"Momentary"];

@implementation SegmentedTabViewController : KitchenSinkTabViewController
{
    CPTabView                       _paneTabView;
    SegmentedDemosViewController    _demosController;

    CPDictionary        _sampleNames;
    CPTextField         _actionField;

    CPSegmentedControl  _inspectedControl;
    CPScrollView        _inspectedScrollView;
    CPTextField         _inspectedCaption;
    int                 _inspectedSelection;
    CPTextField         _countField;
    CPStepper           _countStepper;
    CPPopUpButton       _trackingPopUp;
    CPPopUpButton       _segmentPopUp;
    CPTextField         _labelField;
    CPTextField         _widthField;
    CPTextField         _tagField;
    CPCheckBox          _enabledCheckBox;
    CPCheckBox          _selectedCheckBox;
}

- (CPString)tabIdentifier
{
    return @"Segmented";
}

- (CPString)tabLabel
{
    return @"Segmented";
}

- (void)loadView
{
    var tabView = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 500.0)],
        switcherY = 10.0,
        paneY = switcherY + SegmentedTabControlHeight + 4.0,
        switcher = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(0.0, switcherY, 0.0, SegmentedTabControlHeight)];

    [switcher setSegmentCount:2];
    [switcher setLabel:@"Basics" forSegment:0];
    [switcher setLabel:@"Demos" forSegment:1];
    [switcher sizeToFit];
    [switcher setSelectedSegment:0];
    [switcher setTarget:self];
    [switcher setAction:@selector(choosePane:)];
    [switcher setFrameOrigin:CGPointMake(FLOOR((CGRectGetWidth([tabView bounds]) - CGRectGetWidth([switcher frame])) / 2.0), switcherY)];
    [switcher setAutoresizingMask:CPViewMinXMargin | CPViewMaxXMargin];
    [tabView addSubview:switcher];

    _paneTabView = [[CPTabView alloc] initWithFrame:CGRectMake(0.0, paneY, CGRectGetWidth([tabView bounds]), CGRectGetHeight([tabView bounds]) - paneY)];
    [_paneTabView setTabViewType:CPNoTabsNoBorder];
    [_paneTabView setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
    [tabView addSubview:_paneTabView];

    _demosController = [[SegmentedDemosViewController alloc] init];

    [self _addPane:[self _makeBasicsView] identifier:@"Basics"];
    [self _addPane:[_demosController view] identifier:@"Demos"];

    [self setView:tabView];
    [self _refreshInspector];
}

- (void)_addPane:(CPView)aView identifier:(CPString)anIdentifier
{
    var item = [[CPTabViewItem alloc] initWithIdentifier:anIdentifier];

    [aView setFrame:[_paneTabView bounds]];
    [aView setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
    [item setLabel:anIdentifier];
    [item setView:aView];
    [_paneTabView addTabViewItem:item];
}

- (void)choosePane:(id)sender
{
    [_paneTabView selectTabViewItemAtIndex:[sender selectedSegment]];
}

/*
    The Basics pane: the samples and the inspector, side by side.
*/
- (CPView)_makeBasicsView
{
    var containerView = [[KitchenSinkColumnsView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        boxWidth = (CGRectGetWidth([containerView bounds]) - 3.0 * SegmentedTabMargin) / 2.0,
        samplesBox = [self _makeSamplesBoxWithWidth:boxWidth],
        inspectorBox = [self _makeInspectorBoxWithWidth:boxWidth],
        height = MAX(CGRectGetHeight([samplesBox frame]), CGRectGetHeight([inspectorBox frame]));

    [samplesBox setFrameSize:CGSizeMake(boxWidth, height)];
    [inspectorBox setFrameSize:CGSizeMake(boxWidth, height)];

    [containerView setLeftColumn:samplesBox rightColumn:inspectorBox margin:SegmentedTabMargin];

    return containerView;
}

// --------------------------------------------------------------------------------
// Samples
// --------------------------------------------------------------------------------

- (CPBox)_makeSamplesBoxWithWidth:(float)aWidth
{
    var box = [[CPBox alloc] initWithFrame:CGRectMake(SegmentedTabMargin, 20.0, aWidth, 100.0)],
        content = [box contentView],
        y = 10.0,
        control;

    [box setTitle:@"Samples"];
    _sampleNames = [CPDictionary dictionary];

    /*
        Select one. One segment is always selected; choosing another deselects the first. This is
        the usual control for a choice of view or of period.
    */
    y = [self _addCaption:@"Select one" toView:content atY:y];
    control = [self _sampleWithLabels:[@"Day", @"Week", @"Month", @"Year"] name:@"Select one" atY:y inView:content];
    [control setSelectedSegment:1];
    y += SegmentedTabControlHeight + SegmentedTabRowGap;

    /*
        Select any. Each segment is on or off on its own, as in a group of text styles. With this
        mode selectedSegment is the segment pressed last; isSelectedForSegment: gives the state of
        each segment.
    */
    y = [self _addCaption:@"Select any" toView:content atY:y];
    control = [self _sampleWithLabels:[@"Bold", @"Italic", @"Underline"] name:@"Select any" atY:y inView:content];
    [control setTrackingMode:CPSegmentSwitchTrackingSelectAny];
    y += SegmentedTabControlHeight + SegmentedTabRowGap;

    /*
        Momentary. A segment is selected only while it is pressed, and the action tells which
        segment was pressed. This is the add, remove and action group under a list. The segments
        carry images only.
    */
    y = [self _addCaption:@"Momentary, images only" toView:content atY:y];
    control = [self _sampleWithLabels:[@"", @"", @""] name:@"Momentary" atY:y inView:content];
    [control setTrackingMode:CPSegmentSwitchTrackingMomentary];
    [control setImage:[CPImage imageNamed:CPImageNameAddTemplate] forSegment:0];
    [control setImage:[CPImage imageNamed:CPImageNameRemoveTemplate] forSegment:1];
    [control setImage:[CPImage imageNamed:CPImageNameActionTemplate] forSegment:2];
    [control sizeToFit];
    y += SegmentedTabControlHeight + SegmentedTabRowGap;

    /*
        A label and an image on each segment.
    */
    y = [self _addCaption:@"Labels and images" toView:content atY:y];
    control = [self _sampleWithLabels:[@"Add", @"Remove"] name:@"Labels and images" atY:y inView:content];
    [control setImage:[CPImage imageNamed:CPImageNameAddTemplate] forSegment:0];
    [control setImage:[CPImage imageNamed:CPImageNameRemoveTemplate] forSegment:1];
    [control sizeToFit];
    [control setSelectedSegment:0];
    y += SegmentedTabControlHeight + SegmentedTabRowGap;

    /*
        Fixed widths. Without a width of its own, a segment takes the width of its content and
        the theme's insets. setWidth:forSegment: gives a fixed width, here the same for each
        segment whatever its label.
    */
    y = [self _addCaption:@"Fixed widths" toView:content atY:y];
    control = [self _sampleWithLabels:[@"S", @"Medium", @"L"] name:@"Fixed widths" atY:y inView:content];

    for (var i = 0; i < 3; i++)
        [control setWidth:80.0 forSegment:i];

    [control sizeToFit];
    [control setSelectedSegment:0];
    y += SegmentedTabControlHeight + SegmentedTabRowGap;

    /*
        A disabled segment. setEnabled:forSegment: disables one segment; the others still work.
    */
    y = [self _addCaption:@"A disabled segment" toView:content atY:y];
    control = [self _sampleWithLabels:[@"Left", @"Centre", @"Right"] name:@"Disabled segment" atY:y inView:content];
    [control setEnabled:NO forSegment:1];
    [control setSelectedSegment:0];
    y += SegmentedTabControlHeight + SegmentedTabRowGap;

    /*
        Control sizes: regular, small and mini, side by side.
    */
    y = [self _addCaption:@"Regular, small and mini" toView:content atY:y];

    var x = SegmentedTabInnerX,
        sizes = [CPRegularControlSize, CPSmallControlSize, CPMiniControlSize],
        sizeNames = [@"Regular", @"Small", @"Mini"];

    for (var i = 0; i < sizes.length; i++)
    {
        control = [self _sampleWithLabels:[@"A", @"B"] name:sizeNames[i] atY:y inView:content];
        [control setControlSize:sizes[i]];
        [control sizeToFit];
        [control setFrameOrigin:CGPointMake(x, y)];
        [control setSelectedSegment:0];
        x += CGRectGetWidth([control frame]) + 10.0;
    }

    y += SegmentedTabControlHeight + SegmentedTabRowGap + 5.0;

    /*
        The action of every sample, and of the inspected control, is written here.
    */
    y = [self _addCaption:@"Last action" toView:content atY:y];

    _actionField = [[CPTextField alloc] initWithFrame:CGRectMake(SegmentedTabInnerX, y, aWidth - 2.0 * SegmentedTabInnerX, SegmentedTabFieldHeight)];
    [_actionField setEditable:NO];
    [_actionField setSelectable:YES];
    [_actionField setBezeled:YES];
    [_actionField setStringValue:@"(none)"];
    [_actionField setAutoresizingMask:CPViewWidthSizable];
    [content addSubview:_actionField];
    y += SegmentedTabFieldHeight + SegmentedTabRowGap;

    [box setFrameSize:CGSizeMake(aWidth, y + 25.0)];

    return box;
}

/*
    A select-one control with one segment for each label, at the left of a row. Each segment's
    tag is its index. The control is sized to its segments with -sizeToFit: a segmented control
    does not resize itself, so code that builds one sizes it, here and again after any change
    to its segments.
*/
- (CPSegmentedControl)_sampleWithLabels:(CPArray)labels name:(CPString)aName atY:(float)y inView:(CPView)aView
{
    var control = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(SegmentedTabInnerX, y, 0.0, SegmentedTabControlHeight)];

    [control setSegmentCount:labels.length];

    for (var i = 0; i < labels.length; i++)
    {
        [control setLabel:labels[i] forSegment:i];
        [control setTag:i forSegment:i];
    }

    [control sizeToFit];
    [control setTarget:self];
    [control setAction:@selector(sampleAction:)];
    [aView addSubview:control];

    [_sampleNames setObject:aName forKey:[control UID]];

    return control;
}

- (float)_addCaption:(CPString)aCaption toView:(CPView)aView atY:(float)y
{
    var caption = [CPTextField labelWithTitle:aCaption];

    [caption setFont:[CPFont systemFontOfSize:11.0]];
    [caption setTextColor:[CPColor secondaryLabelColor]];
    [caption setFrameOrigin:CGPointMake(SegmentedTabInnerX, y)];
    [aView addSubview:caption];

    return y + SegmentedTabCaptionHeight + 2.0;
}

- (void)sampleAction:(id)sender
{
    [_actionField setStringValue:[self _describeActionOf:sender named:[_sampleNames objectForKey:[sender UID]]]];
}

/*
    The segment that sent the action, its tag, and the segments selected after it. A momentary
    control deselects its segment after the action, so the description shows it as selected.
*/
- (CPString)_describeActionOf:(CPSegmentedControl)aControl named:(CPString)aName
{
    var segment = [aControl selectedSegment],
        selected = [];

    for (var i = 0; i < [aControl segmentCount]; i++)
        if ([aControl isSelectedForSegment:i])
            selected.push(i);

    if (segment < 0)
        return [CPString stringWithFormat:@"%@: no segment", aName];

    return [CPString stringWithFormat:@"%@: segment %d, tag %d; selected [%@]", aName, segment, [aControl tagForSegment:segment], selected.join(@", ")];
}

// --------------------------------------------------------------------------------
// Inspector
// --------------------------------------------------------------------------------

/*
    The inspector changes one live control. Each field calls the control's own API, so the
    control shows the result of exactly that call. The Segment pop-up chooses the segment that
    the fields below it show and change; a click on the control chooses it too.
*/
- (CPBox)_makeInspectorBoxWithWidth:(float)aWidth
{
    var box = [[CPBox alloc] initWithFrame:CGRectMake(2.0 * SegmentedTabMargin + aWidth, 20.0, aWidth, 100.0)],
        content = [box contentView],
        fieldX = SegmentedTabInnerX + 75.0,
        fieldWidth = aWidth - fieldX - SegmentedTabInnerX,
        y = 10.0;

    [box setTitle:@"Inspector"];

    /*
        The caption above the inspected control names the selected segment and says whether it
        is out of view. Its value is bound to selectionCaption (see Selection Binding).
    */
    _inspectedCaption = [CPTextField labelWithTitle:@""];
    [_inspectedCaption setFont:[CPFont systemFontOfSize:11.0]];
    [_inspectedCaption setTextColor:[CPColor secondaryLabelColor]];
    [_inspectedCaption setFrame:CGRectMake(SegmentedTabInnerX, y, aWidth - 2.0 * SegmentedTabInnerX, SegmentedTabCaptionHeight)];
    [_inspectedCaption setAutoresizingMask:CPViewWidthSizable];
    [content addSubview:_inspectedCaption];
    y += SegmentedTabCaptionHeight + 2.0;

    _inspectedControl = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(0.0, 0.0, 0.0, SegmentedTabControlHeight)];
    [_inspectedControl setSegmentCount:3];

    for (var i = 0; i < 3; i++)
    {
        [_inspectedControl setLabel:[self _defaultLabelForSegment:i] forSegment:i];
        [_inspectedControl setTag:i forSegment:i];
    }

    [_inspectedControl sizeToFit];
    [_inspectedControl setSelectedSegment:0];
    [_inspectedControl setTarget:self];
    [_inspectedControl setAction:@selector(inspectedControlAction:)];

    /*
        The inspected control is sized again after each change, so it grows with each segment
        added, and soon becomes wider than the box.
        It is the document view of a scroll view as wide as the box, which scrolls horizontally
        only, so the control can grow without moving anything else in the tab.

        The scroll view uses legacy scrollers. The global style follows the browser, and overlay
        scrollers show only while the user scrolls, which gives no sign that the control is wider
        than the box. A legacy scroller that hides automatically shows exactly when the control
        overflows.
    */
    var scrollerHeight = [CPScroller scrollerWidth];

    _inspectedScrollView = [[CPScrollView alloc] initWithFrame:CGRectMake(SegmentedTabInnerX, y, aWidth - 2.0 * SegmentedTabInnerX, SegmentedTabControlHeight + scrollerHeight)];
    [_inspectedScrollView setScrollerStyle:CPScrollerStyleLegacy];
    [_inspectedScrollView setHasVerticalScroller:NO];
    [_inspectedScrollView setHasHorizontalScroller:YES];
    [_inspectedScrollView setAutohidesScrollers:YES];
    [_inspectedScrollView setBorderType:CPNoBorder];
    [_inspectedScrollView setAutoresizingMask:CPViewWidthSizable];
    [_inspectedScrollView setDocumentView:_inspectedControl];
    [content addSubview:_inspectedScrollView];

    [self _bindInspectedSelection];
    y += SegmentedTabControlHeight + scrollerHeight + SegmentedTabRowGap;

    // Control-wide settings

    [self _addRowLabel:@"Segments:" toView:content atY:y];
    _countField = [[CPTextField alloc] initWithFrame:CGRectMake(fieldX, y, 40.0, SegmentedTabFieldHeight)];
    [_countField setEditable:NO];
    [_countField setBezeled:YES];
    [content addSubview:_countField];

    _countStepper = [[CPStepper alloc] initWithFrame:CGRectMake(fieldX + 44.0, y, 19.0, SegmentedTabFieldHeight)];
    [_countStepper setMinValue:1];
    [_countStepper setMaxValue:SegmentedTabMaximumCount];
    [_countStepper setValueWraps:NO];
    [_countStepper setTarget:self];
    [_countStepper setAction:@selector(segmentCountChanged:)];
    [content addSubview:_countStepper];
    y += SegmentedTabFieldHeight + SegmentedTabRowGap;

    [self _addRowLabel:@"Tracking:" toView:content atY:y];
    _trackingPopUp = [[CPPopUpButton alloc] initWithFrame:CGRectMake(fieldX, y, fieldWidth, SegmentedTabFieldHeight) pullsDown:NO];
    [_trackingPopUp addItemsWithTitles:SegmentedTabTrackingTitles];
    [_trackingPopUp setAutoresizingMask:CPViewWidthSizable];
    [_trackingPopUp setTarget:self];
    [_trackingPopUp setAction:@selector(trackingModeChanged:)];
    [content addSubview:_trackingPopUp];
    y += SegmentedTabFieldHeight + 2.0 * SegmentedTabRowGap;

    // Per-segment settings

    [self _addRowLabel:@"Segment:" toView:content atY:y];
    _segmentPopUp = [[CPPopUpButton alloc] initWithFrame:CGRectMake(fieldX, y, fieldWidth, SegmentedTabFieldHeight) pullsDown:NO];
    [_segmentPopUp setAutoresizingMask:CPViewWidthSizable];
    [_segmentPopUp setTarget:self];
    [_segmentPopUp setAction:@selector(segmentChosen:)];
    [content addSubview:_segmentPopUp];
    y += SegmentedTabFieldHeight + SegmentedTabRowGap;

    [self _addRowLabel:@"Label:" toView:content atY:y];
    _labelField = [self _addFieldToView:content atX:fieldX y:y width:fieldWidth action:@selector(labelChanged:)];
    y += SegmentedTabFieldHeight + SegmentedTabRowGap;

    /*
        A width of 0 gives the segment the width of its content.
    */
    [self _addRowLabel:@"Width:" toView:content atY:y];
    _widthField = [self _addFieldToView:content atX:fieldX y:y width:fieldWidth action:@selector(widthChanged:)];
    [_widthField setPlaceholderString:@"0 is automatic"];
    y += SegmentedTabFieldHeight + SegmentedTabRowGap;

    [self _addRowLabel:@"Tag:" toView:content atY:y];
    _tagField = [self _addFieldToView:content atX:fieldX y:y width:fieldWidth action:@selector(tagChanged:)];
    y += SegmentedTabFieldHeight + SegmentedTabRowGap;

    _enabledCheckBox = [CPCheckBox checkBoxWithTitle:@"Enabled"];
    [_enabledCheckBox setFrameOrigin:CGPointMake(fieldX, y)];
    [_enabledCheckBox setTarget:self];
    [_enabledCheckBox setAction:@selector(segmentEnabledChanged:)];
    [content addSubview:_enabledCheckBox];

    _selectedCheckBox = [CPCheckBox checkBoxWithTitle:@"Selected"];
    [_selectedCheckBox setFrameOrigin:CGPointMake(fieldX + 90.0, y)];
    [_selectedCheckBox setTarget:self];
    [_selectedCheckBox setAction:@selector(segmentSelectedChanged:)];
    [content addSubview:_selectedCheckBox];
    y += SegmentedTabFieldHeight + SegmentedTabRowGap;

    [box setFrameSize:CGSizeMake(aWidth, y + 25.0)];

    return box;
}

- (void)_addRowLabel:(CPString)aTitle toView:(CPView)aView atY:(float)y
{
    var label = [CPTextField labelWithTitle:aTitle];

    [label setFrameOrigin:CGPointMake(SegmentedTabInnerX, y + 4.0)];
    [aView addSubview:label];
}

/*
    An editable field that sends its action on Return and when editing ends.
*/
- (CPTextField)_addFieldToView:(CPView)aView atX:(float)x y:(float)y width:(float)aWidth action:(SEL)anAction
{
    var field = [[CPTextField alloc] initWithFrame:CGRectMake(x, y, aWidth, SegmentedTabFieldHeight)];

    [field setEditable:YES];
    [field setBezeled:YES];
    [field setSendsActionOnEndEditing:YES];
    [field setAutoresizingMask:CPViewWidthSizable];
    [field setTarget:self];
    [field setAction:anAction];
    [aView addSubview:field];

    return field;
}

- (CPString)_defaultLabelForSegment:(int)aSegment
{
    return [CPString stringWithFormat:@"Segment %d", aSegment];
}

/*
    The index of the segment that the per-segment fields show.
*/
- (int)_inspectedSegment
{
    return MAX([_segmentPopUp indexOfSelectedItem], 0);
}

/*
    Sets every inspector field from the control, and rebuilds the Segment pop-up for the
    present segment count.
*/
- (void)_refreshInspector
{
    var count = [_inspectedControl segmentCount],
        segment = MIN([self _inspectedSegment], count - 1);

    [_countField setIntegerValue:count];
    [_countStepper setIntegerValue:count];
    [_trackingPopUp selectItemAtIndex:[SegmentedTabTrackingModes indexOfObject:[_inspectedControl trackingMode]]];

    [_segmentPopUp removeAllItems];

    for (var i = 0; i < count; i++)
        [_segmentPopUp addItemWithTitle:[CPString stringWithFormat:@"%d", i]];

    [_segmentPopUp selectItemAtIndex:segment];

    [_labelField setStringValue:[_inspectedControl labelForSegment:segment] || @""];
    [_widthField setStringValue:[CPString stringWithFormat:@"%d", [_inspectedControl widthForSegment:segment]]];
    [_tagField setStringValue:[CPString stringWithFormat:@"%d", [_inspectedControl tagForSegment:segment]]];
    [_enabledCheckBox setState:[_inspectedControl isEnabledForSegment:segment] ? CPOnState : CPOffState];
    [_selectedCheckBox setState:[_inspectedControl isSelectedForSegment:segment] ? CPOnState : CPOffState];

    [self _synchronizeInspectedSelection];
}

// --------------------------------------------------------------------------------
// Inspector Actions
// --------------------------------------------------------------------------------

/*
    A click on the inspected control writes the action and makes the clicked segment the
    inspected one.
*/
- (void)inspectedControlAction:(id)sender
{
    var segment = [sender selectedSegment];

    [_actionField setStringValue:[self _describeActionOf:sender named:@"Inspected control"]];

    if (segment >= 0)
        [_segmentPopUp selectItemAtIndex:segment];

    [self _refreshInspector];
}

/*
    New segments get a default label, so that each has a width. A segment without a label or
    an image is only as wide as the theme's insets.
*/
- (void)segmentCountChanged:(id)sender
{
    var oldCount = [_inspectedControl segmentCount],
        newCount = [sender integerValue];

    [_inspectedControl setSegmentCount:newCount];

    for (var i = oldCount; i < newCount; i++)
    {
        [_inspectedControl setLabel:[self _defaultLabelForSegment:i] forSegment:i];
        [_inspectedControl setTag:i forSegment:i];
    }

    [_inspectedControl sizeToFit];
    [self _refreshInspector];

    /*
        A new segment may lie beyond the right edge. Flashing the scrollers draws the eye to the
        change.
    */
    if (newCount > oldCount)
        [_inspectedScrollView flashScrollers];
}

- (void)trackingModeChanged:(id)sender
{
    [_inspectedControl setTrackingMode:SegmentedTabTrackingModes[[sender indexOfSelectedItem]]];
    [self _updateSelectionBinding];
    [self _refreshInspector];
}

/*
    The fields edit the chosen segment, so the segment is scrolled into view first.
*/
- (void)segmentChosen:(id)sender
{
    [_inspectedControl scrollRectToVisible:[_inspectedControl frameForSegment:[self _inspectedSegment]]];
    [self _refreshInspector];
}

- (void)labelChanged:(id)sender
{
    [_inspectedControl setLabel:[sender stringValue] forSegment:[self _inspectedSegment]];
    [_inspectedControl sizeToFit];
    [self _refreshInspector];
}

- (void)widthChanged:(id)sender
{
    var width = MAX(parseFloat([sender stringValue]) || 0.0, 0.0);

    [_inspectedControl setWidth:width forSegment:[self _inspectedSegment]];
    [_inspectedControl sizeToFit];
    [self _refreshInspector];
}

- (void)tagChanged:(id)sender
{
    [_inspectedControl setTag:[sender intValue] forSegment:[self _inspectedSegment]];
    [self _refreshInspector];
}

- (void)segmentEnabledChanged:(id)sender
{
    [_inspectedControl setEnabled:[sender state] === CPOnState forSegment:[self _inspectedSegment]];
}

- (void)segmentSelectedChanged:(id)sender
{
    [_inspectedControl setSelected:[sender state] === CPOnState forSegment:[self _inspectedSegment]];
    [self _refreshInspector];
}

// --------------------------------------------------------------------------------
// Selection Binding
// --------------------------------------------------------------------------------

/*
    The inspected control's selectedIndex binding is bound to inspectedSelection. A click on the
    control sets inspectedSelection through the binding; a change of inspectedSelection selects a
    segment of the control. This uses CPSegmentedControl's selection binding in both directions.

    A segmented control's selection bindings work only in select-one mode, where one index
    describes the selection; -bind:toObject:withKeyPath:options: refuses them in the other modes.
    So the binding exists only while the control is in select-one mode
    (_updateSelectionBinding). In select-any mode, a bound control re-selected a segment as soon
    as the user deselected it: deselecting leaves selectedSegment on that segment, and the
    binding wrote the same index back to the control, which selected it again.

    The caption's value binding is bound to selectionCaption, which depends on
    inspectedSelection. It also depends on what part of the control is visible, which changes when
    the user scrolls, when the window resizes the scroll view, or when the control changes width.
    Those changes are not key-value observable, so
    the controller announces a change of selectionCaption itself (_selectionCaptionDidChange).
*/
- (void)_bindInspectedSelection
{
    _inspectedSelection = [_inspectedControl selectedSegment];

    [self _updateSelectionBinding];
    [_inspectedCaption bind:CPValueBinding toObject:self withKeyPath:@"selectionCaption" options:nil];

    var clipView = [_inspectedScrollView contentView];

    /*
        Scrolling moves the clip view's bounds; resizing the window changes its frame. Either
        changes which segments are in view.
    */
    [clipView setPostsBoundsChangedNotifications:YES];
    [clipView setPostsFrameChangedNotifications:YES];
    [[CPNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(_inspectedVisibleRectDidChange:)
                                                 name:CPViewBoundsDidChangeNotification
                                               object:clipView];
    [[CPNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(_inspectedVisibleRectDidChange:)
                                                 name:CPViewFrameDidChangeNotification
                                               object:clipView];
}

/*
    Binds the inspected control's selection while it is in select-one mode, and unbinds it in the
    other modes.
*/
- (void)_updateSelectionBinding
{
    var isBound = !![_inspectedControl infoForBinding:CPSelectedIndexBinding],
        shouldBind = [_inspectedControl trackingMode] === CPSegmentSwitchTrackingSelectOne;

    if (shouldBind && !isBound)
        [_inspectedControl bind:CPSelectedIndexBinding toObject:self withKeyPath:@"inspectedSelection" options:nil];
    else if (!shouldBind && isBound)
        [_inspectedControl unbind:CPSelectedIndexBinding];
}

- (int)inspectedSelection
{
    return _inspectedSelection;
}

- (void)setInspectedSelection:(int)aSegment
{
    _inspectedSelection = aSegment;
}

+ (CPSet)keyPathsForValuesAffectingSelectionCaption
{
    return [CPSet setWithObjects:@"inspectedSelection"];
}

/*
    How many segments are selected, and which of them the scroll view does not show whole, by
    their numbers in the Segment pop-up. A momentary control keeps no selection.
*/
- (CPString)selectionCaption
{
    if ([_inspectedControl trackingMode] === CPSegmentSwitchTrackingMomentary)
        return @"Inspected control: momentary, no lasting selection";

    var count = 0,
        hidden = [];

    for (var i = 0, segmentCount = [_inspectedControl segmentCount]; i < segmentCount; i++)
    {
        if (![_inspectedControl isSelectedForSegment:i])
            continue;

        count++;

        var visibility = [self _visibilityOfSegment:i];

        if (visibility !== @"")
            hidden.push(@"segment " + i + visibility.substring(1));
    }

    if (count === 0)
        return @"Inspected control: no segment selected";

    return [CPString stringWithFormat:@"Inspected control: %d selected%@", count, hidden.length ? @"; " + hidden.join(@", ") : @""];
}

/*
    ", out of view" or ", partly out of view" for a segment that the scroll view does not show
    whole, otherwise an empty string.
*/
- (CPString)_visibilityOfSegment:(int)aSegment
{
    var segmentFrame = [_inspectedControl frameForSegment:aSegment],
        visibleRect = [_inspectedScrollView documentVisibleRect];

    if (!CGRectIntersectsRect(visibleRect, segmentFrame))
        return @", out of view";

    if (!CGRectContainsRect(visibleRect, segmentFrame))
        return @", partly out of view";

    return @"";
}

/*
    A change the binding does not see: the inspector changed the selection, the segments or the
    tracking mode through the control's API. Setting inspectedSelection through key-value coding
    tells the binding and the caption.
*/
- (void)_synchronizeInspectedSelection
{
    [self setValue:[_inspectedControl selectedSegment] forKey:@"inspectedSelection"];
    [self _selectionCaptionDidChange];
}

- (void)_inspectedVisibleRectDidChange:(CPNotification)aNotification
{
    [self _selectionCaptionDidChange];
}

- (void)_selectionCaptionDidChange
{
    [self willChangeValueForKey:@"selectionCaption"];
    [self didChangeValueForKey:@"selectionCaption"];
}

@end
