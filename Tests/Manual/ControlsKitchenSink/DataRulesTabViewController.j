/*
 * DataRulesTabViewController.j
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

// --------------------------------------------------------------------------------
// RuleDelegate
// --------------------------------------------------------------------------------

@implementation RuleDelegate : CPObject
{
}

- (int)ruleEditor:(CPRuleEditor)editor numberOfChildrenForCriterion:(id)criterion withRowType:(CPRuleEditorRowType)rowType
{
    if (rowType === CPRuleEditorRowTypeCompound)
    {
        if (criterion == nil)
            return 2;

        if (criterion === CPOrPredicateType || criterion === CPAndPredicateType)
            return 1;

        return 0;
    }

    if (rowType === CPRuleEditorRowTypeSimple)
    {
        if (criterion == nil)
            return 2;
        if (criterion === @"animal")
            return 2;
        if (criterion === @"legs")
            return 3;
        if ([self isOperator:criterion])
            return 1;
    }

    return 0;
}

- (id)ruleEditor:(CPRuleEditor)editor child:(int)index forCriterion:(id)criterion withRowType:(CPRuleEditorRowType)rowType
{
    if (rowType === CPRuleEditorRowTypeCompound)
    {
        if (criterion == nil)
            return (index === 0) ? CPOrPredicateType : CPAndPredicateType;

        return @"_static_text_";
    }

    if (criterion == nil)
        return (index === 0) ? @"animal" : @"legs";

    if (criterion === @"animal")
        return (index === 0) ? @"contains" : @"is";

    if (criterion === @"legs")
    {
        if (index === 0) return @">";
        if (index === 1) return @"<";
        return @"==";
    }

    if ([self isOperator:criterion])
        return @"_value_";

    return nil;
}

- (id)ruleEditor:(CPRuleEditor)editor displayValueForCriterion:(id)criterion inRow:(int)row
{
    if (criterion === CPOrPredicateType) return @"Any";
    if (criterion === CPAndPredicateType) return @"All";
    if (criterion === @"_static_text_") return @"of the following are true";

    if (criterion === @"_value_")
    {
        var field = [[CPTextField alloc] initWithFrame:CGRectMake(0.0, 0.0, 100.0, 24.0)];
        [field setEditable:YES];
        [field setBezeled:YES];
        [field setBackgroundColor:[CPColor whiteColor]];
        [field setPlaceholderString:@"Value"];
        [field setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
        return field;
    }

    if (criterion === @"animal") return @"Animal Name";
    if (criterion === @"legs") return @"Leg Count";
    if (criterion === @"contains") return @"contains";
    if (criterion === @"is") return @"is";
    if (criterion === @">") return @"is greater than";
    if (criterion === @"<") return @"is less than";
    if (criterion === @"==") return @"is equal to";

    return criterion;
}

- (BOOL)isOperator:(id)criterion
{
    return (criterion === @"contains" || criterion === @"is" ||
            criterion === @">" || criterion === @"<" || criterion === @"==");
}

- (CPDictionary)ruleEditor:(CPRuleEditor)editor predicatePartsForCriterion:(id)criterion withDisplayValue:(id)value inRow:(int)row
{
    var result = [CPMutableDictionary dictionary];

    if (criterion === CPOrPredicateType || criterion === CPAndPredicateType)
    {
        [result setObject:criterion forKey:CPRuleEditorPredicateCompoundType];
        return result;
    }

    if (criterion === @"_static_text_")
        return nil;

    [result setObject:CPDirectPredicateModifier forKey:CPRuleEditorPredicateComparisonModifier];
    [result setObject:CPCaseInsensitivePredicateOption forKey:CPRuleEditorPredicateOptions];

    if (criterion === @"animal" || criterion === @"legs")
    {
        [result setObject:[CPExpression expressionForKeyPath:criterion]
                   forKey:CPRuleEditorPredicateLeftExpression];
    }
    else if ([self isOperator:criterion])
    {
        var operatorType = CPEqualToPredicateOperatorType;

        if (criterion === @"contains") operatorType = CPContainsPredicateOperatorType;
        else if (criterion === @"is")  operatorType = CPEqualToPredicateOperatorType;
        else if (criterion === @"==")  operatorType = CPEqualToPredicateOperatorType;
        else if (criterion === @">")   operatorType = CPGreaterThanPredicateOperatorType;
        else if (criterion === @"<")   operatorType = CPLessThanPredicateOperatorType;

        [result setObject:operatorType forKey:CPRuleEditorPredicateOperatorType];
    }
    else if (criterion === @"_value_")
    {
        if ([value respondsToSelector:@selector(validateEditing)])
            [value validateEditing];

        var typedValue = [value stringValue],
            criteria = [editor criteriaForRow:row];

        if ([criteria count] > 0 && [criteria objectAtIndex:0] === @"legs")
            typedValue = [value intValue];

        [result setObject:[CPExpression expressionForConstantValue:typedValue]
                   forKey:CPRuleEditorPredicateRightExpression];
    }

    return result;
}

@end

// --------------------------------------------------------------------------------
// DataRulesTabViewController
// --------------------------------------------------------------------------------

@implementation DataRulesTabViewController : KitchenSinkTabViewController
{
    CPArrayController   _arrayController;
    CPRuleEditor        _ruleEditor;
    RuleDelegate        _ruleDelegate;
    CPTextField         _predicateField;
    CPTextView          _textView;
    CPButton            _minusButton;
}

- (id)init
{
    self = [super init];

    if (self)
    {
        _arrayController = [[CPArrayController alloc] init];
        [_arrayController setContent:[
            [CPDictionary dictionaryWithObjectsAndKeys:@"Cat", @"animal", 4, @"legs"],
            [CPDictionary dictionaryWithObjectsAndKeys:@"Duck", @"animal", 2, @"legs"],
            [CPDictionary dictionaryWithObjectsAndKeys:@"Centipede", @"animal", 100, @"legs"],
            [CPDictionary dictionaryWithObjectsAndKeys:@"Spider", @"animal", 8, @"legs"],
            [CPDictionary dictionaryWithObjectsAndKeys:@"Snake", @"animal", 0, @"legs"]
        ]];
        [_arrayController setEditable:YES];
    }

    return self;
}

- (CPString)tabIdentifier
{
    return @"Table";
}

- (CPString)tabLabel
{
    return @"Data & Rules";
}

- (void)loadView
{
    var containerView = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        bounds = [containerView bounds],
        ruleEditorHeight = 140.0;

    // --- RULE EDITOR SECTION ---
    var ruleContainer = [[CPScrollView alloc] initWithFrame:CGRectMake(0.0, 0.0, CGRectGetWidth(bounds), ruleEditorHeight)];
    [ruleContainer setAutohidesScrollers:YES];
    [ruleContainer setBorderType:CPBezelBorder];
    [ruleContainer setAutoresizingMask:CPViewWidthSizable];

    _ruleEditor = [[CPRuleEditor alloc] initWithFrame:CGRectMake(0.0, 0.0, CGRectGetWidth(bounds), ruleEditorHeight)];
    [_ruleEditor setRowHeight:25.0];
    [_ruleEditor setCanRemoveAllRows:YES];
    [_ruleEditor setAutoresizingMask:CPViewWidthSizable];

    _ruleDelegate = [[RuleDelegate alloc] init];
    [_ruleEditor setDelegate:_ruleDelegate];
    [_ruleEditor setTarget:self];
    [_ruleEditor setAction:@selector(ruleEditorAction:)];
    [_ruleEditor addRow:self];

    [ruleContainer setDocumentView:_ruleEditor];
    [containerView addSubview:ruleContainer];

    _predicateField = [[CPTextField alloc] initWithFrame:CGRectMake(10.0, ruleEditorHeight + 5.0, CGRectGetWidth(bounds) - 20.0, 20.0)];
    [_predicateField setEditable:NO];
    [_predicateField setFont:[CPFont systemFontOfSize:11.0]];
    [_predicateField setTextColor:[CPColor secondaryLabelColor]];
    [_predicateField setStringValue:@"(Predicate will appear here)"];
    [_predicateField setAutoresizingMask:CPViewWidthSizable];
    [containerView addSubview:_predicateField];

    [[CPNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(ruleEditorRowsDidChange:)
                                                 name:CPRuleEditorRowsDidChangeNotification
                                               object:_ruleEditor];

    // --- SPLIT VIEW SECTION ---
    var splitY = ruleEditorHeight + 30.0,
        splitHeight = CGRectGetHeight(bounds) - splitY,
        splitView = [[CPSplitView alloc] initWithFrame:CGRectMake(0.0, splitY, CGRectGetWidth(bounds), splitHeight)];

    [splitView setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
    [splitView setVertical:NO];

    // Top Pane: Table + ButtonBar
    var topPaneWrapper = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, CGRectGetWidth(bounds), splitHeight / 2.0)],
        buttonBarHeight = 32.0;

    [topPaneWrapper setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];

    var tableScroll = [[CPScrollView alloc] initWithFrame:CGRectMake(0.0, 0.0, CGRectGetWidth(bounds), CGRectGetHeight([topPaneWrapper bounds]) - buttonBarHeight)];
    [tableScroll setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
    [tableScroll setAutohidesScrollers:YES];

    var tableView = [[CPTableView alloc] initWithFrame:[tableScroll bounds]];
    [tableView setUsesAlternatingRowBackgroundColors:YES];
    [tableView setCornerView:nil];
    [tableView bind:CPSelectionIndexesBinding toObject:_arrayController withKeyPath:@"selectionIndexes" options:nil];
    [tableView bind:@"sortDescriptors" toObject:_arrayController withKeyPath:@"sortDescriptors" options:nil];

    var colAnimal = [[CPTableColumn alloc] initWithIdentifier:@"animal"];
    [[colAnimal headerView] setStringValue:@"Animal"];
    [colAnimal setWidth:150.0];
    [colAnimal setEditable:YES];
    var animalCell = [[CPTextField alloc] initWithFrame:CGRectMakeZero()];
    [animalCell setEditable:YES];
    [colAnimal setDataView:animalCell];
    [tableView addTableColumn:colAnimal];
    [colAnimal bind:CPValueBinding toObject:_arrayController withKeyPath:@"arrangedObjects.animal" options:nil];

    var colLegs = [[CPTableColumn alloc] initWithIdentifier:@"legs"];
    [[colLegs headerView] setStringValue:@"Legs"];
    [colLegs setWidth:100.0];
    [colLegs setEditable:YES];
    var legsCell = [[CPTextField alloc] initWithFrame:CGRectMakeZero()];
    [legsCell setEditable:YES];
    [colLegs setDataView:legsCell];
    [tableView addTableColumn:colLegs];
    [colLegs bind:CPValueBinding toObject:_arrayController withKeyPath:@"arrangedObjects.legs" options:nil];

    [tableScroll setDocumentView:tableView];
    [topPaneWrapper addSubview:tableScroll];

    var buttonBar = [[CPButtonBar alloc] initWithFrame:CGRectMake(0.0, CGRectGetHeight([topPaneWrapper bounds]) - buttonBarHeight, CGRectGetWidth(bounds), buttonBarHeight)];
    [buttonBar setAutoresizingMask:CPViewWidthSizable | CPViewMinYMargin];

    [buttonBar setHasResizeControl:NO];

    var plusBtn = [CPButtonBar plusButton];
    [plusBtn setTarget:_arrayController];
    [plusBtn setAction:@selector(add:)];
    [plusBtn setEnabled:YES];
    [plusBtn setToolTip:@"Add a new animal row."];

    _minusButton = [CPButtonBar minusButton];
    [_minusButton setTarget:_arrayController];
    [_minusButton setAction:@selector(remove:)];
    [_minusButton bind:CPEnabledBinding toObject:_arrayController withKeyPath:@"canRemove" options:nil];
    [_minusButton setToolTip:@"Remove selected animal."];

    [buttonBar setButtons:[plusBtn, _minusButton]];
    [topPaneWrapper addSubview:buttonBar];

    // Bottom Pane: Rich Text View
    var textScroll = [[CPScrollView alloc] initWithFrame:CGRectMake(0.0, 0.0, CGRectGetWidth(bounds), splitHeight / 2.0)];
    [textScroll setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
    [textScroll setAutohidesScrollers:YES];
    [textScroll setHasHorizontalRuler:YES];
    [textScroll setRulersVisible:YES];

    _textView = [[CPTextView alloc] initWithFrame:[textScroll bounds]];
    [_textView setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
    [_textView setEditable:YES];
    [_textView setRichText:YES];
    [_textView setString:@"Enter an animal name such as 'Duck' in the rule editor above to filter the table dynamically.\nMove the columns around!\n\nBTW: this is a Rich Text enabled CPTextView."];
    [_textView setFont:[CPFont fontWithName:@"Courier" size:13.0]];

    [textScroll setDocumentView:_textView];
    [_textView updateRuler];

    [splitView addSubview:topPaneWrapper];
    [splitView addSubview:textScroll];
    [containerView addSubview:splitView];

    [self setView:containerView];
}

- (void)synchronizeDependentControlStates
{
    if (_minusButton && _arrayController)
        [_minusButton setEnabled:[_arrayController canRemove]];
}

- (void)ruleEditorAction:(id)sender
{
    [self ruleEditorRowsDidChange:nil];
}

- (void)ruleEditorRowsDidChange:(CPNotification)note
{
    var predicate = [_ruleEditor predicate];

    if (predicate)
        [_predicateField setStringValue:[predicate predicateFormat]];
    else
        [_predicateField setStringValue:@"(Incomplete Predicate)"];

    [_arrayController setFilterPredicate:predicate];
}

@end
