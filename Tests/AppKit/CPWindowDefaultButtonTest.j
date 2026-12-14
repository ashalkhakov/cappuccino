@import <AppKit/AppKit.j>

/*
    A text field that is typed in without a DOM: the test says what its input
    element holds.
*/
@implementation DefaultButtonTestTextField : CPTextField
{
    JSObject typed;
}

- (void)type:(CPString)aString
{
    typed = { value: aString };
}

- (DOMElement)_inputElement
{
    if (!typed)
        typed = { value: [self stringValue] };

    return typed;
}

@end

@implementation DefaultButtonTestTarget : CPObject
{
    CPArray log @accessors;
    CPArray rows @accessors;
}

- (id)init
{
    if (self = [super init])
    {
        log = [];
        rows = [@"a", @"b"];
    }

    return self;
}

- (void)pressDefaultButton:(id)sender
{
    log.push(@"default button");
}

- (void)fieldAction:(id)sender
{
    log.push(@"field action " + [sender stringValue]);
}

- (void)controlTextDidEndEditing:(CPNotification)aNotification
{
    log.push(@"end editing");
}

- (CPInteger)numberOfRowsInTableView:(CPTableView)aTableView
{
    return rows.length;
}

- (id)tableView:(CPTableView)aTableView objectValueForTableColumn:(CPTableColumn)aColumn row:(CPInteger)aRow
{
    return rows[aRow];
}

- (void)tableView:(CPTableView)aTableView setObjectValue:(id)aValue forTableColumn:(CPTableColumn)aColumn row:(CPInteger)aRow
{
    rows[aRow] = aValue;
    log.push(@"row " + aRow + " set " + aValue);
}

@end

@implementation CPWindowDefaultButtonTest : OJTestCase
{
    CPWindow                    theWindow;
    CPButton                    button;
    DefaultButtonTestTextField  textField;
    DefaultButtonTestTarget     target;
}

- (void)setUp
{
    [[CPApplication alloc] init];

    theWindow = [[CPWindow alloc] initWithContentRect:CGRectMake(0, 0, 400, 300) styleMask:CPWindowNotSizable];
    target = [DefaultButtonTestTarget new];

    button = [[CPButton alloc] initWithFrame:CGRectMake(10, 10, 80, 24)];
    [button setTarget:target];
    [button setAction:@selector(pressDefaultButton:)];
    [[theWindow contentView] addSubview:button];
    [theWindow setDefaultButton:button];

    textField = [[DefaultButtonTestTextField alloc] initWithFrame:CGRectMake(10, 50, 200, 24)];
    [textField setEditable:YES];
    [textField setDelegate:target];
    [[theWindow contentView] addSubview:textField];

    [theWindow makeKeyAndOrderFront:nil];
}

- (void)pressReturn
{
    [CPApp sendEvent:[CPEvent keyEventWithType:CPKeyDown
                                      location:CGPointMakeZero()
                                 modifierFlags:0
                                     timestamp:0
                                  windowNumber:[theWindow windowNumber]
                                       context:nil
                                    characters:CPCarriageReturnCharacter
                   charactersIgnoringModifiers:CPCarriageReturnCharacter
                                     isARepeat:NO
                                       keyCode:CPReturnKeyCode]];
}

- (void)testReturnPressesTheDefaultButton
{
    [theWindow makeFirstResponder:theWindow];
    [self pressReturn];

    [self assert:[@"default button"] equals:[target log]];
}

- (void)testReturnInATextFieldWithoutAnActionPressesTheDefaultButton
{
    // As in Cocoa: a text field that has nobody to tell of the Return leaves it to the window.
    [theWindow makeFirstResponder:textField];
    [textField type:@"typed"];
    [self pressReturn];

    [self assert:@"typed" equals:[textField stringValue]];
    [self assert:[@"end editing", @"default button"] equals:[target log]];
}

- (void)testReturnInATextFieldWhoseActionIsTakenDoesNotPressTheDefaultButton
{
    [textField setTarget:target];
    [textField setAction:@selector(fieldAction:)];

    [theWindow makeFirstResponder:textField];
    [textField type:@"typed"];
    [self pressReturn];

    [self assert:[@"end editing", @"field action typed"] equals:[target log]];

    // The key was spent on that Return only.
    [theWindow makeFirstResponder:theWindow];
    [target setLog:[]];
    [self pressReturn];

    [self assert:[@"default button"] equals:[target log]];
}

- (void)testReturnInATextFieldWhoseActionNobodyTakesPressesTheDefaultButton
{
    [textField setTarget:nil];
    [textField setAction:@selector(nobodyHasThisAction:)];

    [theWindow makeFirstResponder:textField];
    [textField type:@"typed"];
    [self pressReturn];

    [self assert:[@"end editing", @"default button"] equals:[target log]];
}

- (CPTableView)tableWithAnEditedCell
{
    var tableView = [[CPTableView alloc] initWithFrame:CGRectMake(0, 100, 300, 150)],
        column = [[CPTableColumn alloc] initWithIdentifier:@"value"];

    [column setEditable:YES];
    [column setDataView:[[DefaultButtonTestTextField alloc] initWithFrame:CGRectMakeZero()]];
    [tableView addTableColumn:column];
    [tableView setDataSource:target];
    [[theWindow contentView] addSubview:tableView];
    [theWindow makeFirstResponder:tableView];

    [tableView selectRowIndexes:[CPIndexSet indexSetWithIndex:1] byExtendingSelection:NO];
    [tableView editColumn:0 row:1 withEvent:nil select:YES];

    return tableView;
}

- (void)testReturnInATableCellBeingEditedDoesNotPressTheDefaultButton
{
    var tableView = [self tableWithAnEditedCell],
        cell = [theWindow firstResponder];

    [self assert:DefaultButtonTestTextField equals:[cell class]];

    [cell type:@"edited"];
    [self pressReturn];

    // The Return ended the editing of the cell, and that is all it did.
    [self assert:[@"a", @"edited"] equals:[target rows]];
    [self assert:[@"row 1 set edited"] equals:[target log]];
    [self assert:tableView equals:[theWindow firstResponder]];

    // The next Return is the default button's again.
    [target setLog:[]];
    [self pressReturn];

    [self assert:[@"default button"] equals:[target log]];
}

- (void)testATableCellWhoseEditingEndsWithoutReturnLeavesTheNextReturnAlone
{
    var tableView = [self tableWithAnEditedCell],
        cell = [theWindow firstResponder];

    [cell type:@"edited"];
    [theWindow makeFirstResponder:theWindow];
    [target setLog:[]];
    [self pressReturn];

    [self assert:[@"default button"] equals:[target log]];
}

@end
