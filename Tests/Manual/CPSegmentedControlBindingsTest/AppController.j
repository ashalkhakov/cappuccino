/*
 * AppController.j
 * CPSegmentedControlBindings
 *
 * Created by You on November 24, 2012.
 * Copyright 2012, Your Company All rights reserved.
 */

CPLogRegister(CPLogConsole)

@import <Foundation/CPObject.j>

@implementation AppController : CPObject
{
    CPWindow    theWindow; //this "outlet" is connected automatically by the Cib
}

- (void)applicationDidFinishLaunching:(CPNotification)aNotification
{
}

- (void)awakeFromCib
{
    [theWindow setFullPlatformWindow:YES];
    [self _addExplanation];
}

/*
    Puts the purpose of the test and its steps on the window, below the
    table. The controls come from the cib; the text is added in code, so that
    the cib keeps only what nib2cib converts.
*/
- (void)_addExplanation
{
    var text = [
            @"Tests CPSegmentedControl selection bindings decoded from a CIB (CPSelectedIndexBinding, CPSelectedLabelBinding, CPSelectedTagBinding) without target-action handlers.",
            @"",
            @"Setup",
            @"Each table row represents a model object with index, label, and tag properties managed by a CPArrayController. The three segmented controls are bound to selection.index, selection.label, and selection.tag. The labels to the right of the table display the current values of the selected row; + inserts a row with random values and - removes the selected row.",
            @"",
            @"Verification",
            @"1. Select a row: each segmented control selects the segment matching the row (Index:n, Labeln, Tag:n).",
            @"2. Click segments in each control: the selected table row and the summary labels update immediately.",
            @"3. Click + to add rows and select each in turn: the controls track the newly selected row.",
            @"4. Click empty space in the table to clear the selection: the summary labels read \"No Selection\", the controls clear their selection, and clicking a segment updates only the control."
        ].join("\n"),
        label = [[CPTextField alloc] initWithFrame:CGRectMake(35.0, 370.0, 620.0, 230.0)];

    [label setStringValue:text];
    [label setEditable:NO];
    [label setSelectable:YES];
    [label setBezeled:NO];
    [label setDrawsBackground:NO];
    [label setLineBreakMode:CPLineBreakByWordWrapping];
    [label setFont:[CPFont systemFontOfSize:12.0]];

    [[theWindow contentView] addSubview:label];
}

@end

@implementation ArrayController : CPArrayController
{
}

- (id)newObject
{
    var randIndex = FLOOR(RAND() * 3),
        randLabel = ["Label1", "Label2", "Label3", nil][FLOOR(RAND() * 4)],
        randTag = FLOOR(RAND() * 3);

    return [CPDictionary dictionaryWithObjectsAndKeys:randIndex, @"index", randLabel, @"label", randTag, @"tag"];
}

@end