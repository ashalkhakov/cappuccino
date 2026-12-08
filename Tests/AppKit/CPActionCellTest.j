/*
 * CPActionCellTest.j
 * AppKit Tests
 *
 * Tests of CPActionCell against the NSActionCell contract.
 */

@import <AppKit/AppKit.j>

@implementation CPActionCellTest : OJTestCase
{
}

- (void)setUp
{
    // This will init the global var CPApp which are used internally in the AppKit
    [[CPApplication alloc] init];
}

- (id)roundTrip:(id)anObject
{
    return [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:anObject]];
}

// MARK: - Target, action and tag

- (void)testDefaults
{
    var cell = [[CPActionCell alloc] initTextCell:@"Action"];

    [self assertNull:[cell target]];
    [self assertNull:[cell action]];
    [self assert:0 equals:[cell tag]];
    [self assertNull:[cell controlView]];
}

- (void)testTargetActionAndTag
{
    var cell = [[CPActionCell alloc] init],
        target = [_CPActionCellTestTarget new];

    [cell setTarget:target];
    [cell setAction:@selector(cellAction:)];
    [cell setTag:7];

    [self assert:target same:[cell target]];
    [self assert:@selector(cellAction:) equals:[cell action]];
    [self assert:7 equals:[cell tag]];
}

- (void)testTheControlViewIsKept
{
    var cell = [[CPActionCell alloc] init],
        view = [[CPView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];

    [cell setControlView:view];

    [self assert:view same:[cell controlView]];
}

// MARK: - Control view messages

- (void)testChangesUpdateTheControlView
{
    var cell = [[CPActionCell alloc] initTextCell:@""],
        view = [[_CPActionCellTestControlView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];

    [cell setControlView:view];

    [cell setObjectValue:@"object"];
    [self assert:1 equals:[view updateCount]];

    [cell setIntegerValue:3];
    [self assert:2 equals:[view updateCount]];

    [cell setAttributedStringValue:[[CPAttributedString alloc] initWithString:@"attributed" attributes:@{}]];
    [self assertTrue:[view updateCount] > 2];

    var count = [view updateCount];

    [cell setStringValue:@"string"];
    [self assertTrue:[view updateCount] > count];

    count = [view updateCount];
    [cell setEnabled:NO];
    [self assert:count + 1 equals:[view updateCount]];

    [cell setBordered:YES];
    [self assert:count + 2 equals:[view updateCount]];

    [cell setBezeled:YES];
    [self assert:count + 3 equals:[view updateCount]];

    [cell setAlignment:CPCenterTextAlignment];
    [self assert:count + 4 equals:[view updateCount]];

    [cell setFont:[CPFont systemFontOfSize:20.0]];
    [self assert:count + 5 equals:[view updateCount]];

    [cell setImage:[[CPImage alloc] initWithContentsOfFile:@"cell.png" size:CGSizeMake(16.0, 16.0)]];
    [self assert:count + 6 equals:[view updateCount]];

    [self assert:cell same:[view lastUpdatedCell]];
}

- (void)testReadingAValueValidatesEditingFirst
{
    var cell = [[CPActionCell alloc] initTextCell:@"5"],
        view = [[_CPActionCellTestControlView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];

    [cell setControlView:view];

    [cell objectValue];
    [self assertTrue:[view validateCount] >= 1];

    var count = [view validateCount];

    [cell stringValue];
    [self assertTrue:[view validateCount] > count];

    count = [view validateCount];
    [cell attributedStringValue];
    [self assertTrue:[view validateCount] > count];

    count = [view validateCount];
    [cell doubleValue];
    [self assertTrue:[view validateCount] > count];

    count = [view validateCount];
    [cell floatValue];
    [self assertTrue:[view validateCount] > count];

    count = [view validateCount];
    [cell integerValue];
    [self assertTrue:[view validateCount] > count];

    count = [view validateCount];
    [cell intValue];
    [self assertTrue:[view validateCount] > count];
}

- (void)testAViewWithoutTheMessagesGetsNone
{
    var cell = [[CPActionCell alloc] initTextCell:@""],
        view = [[CPView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];

    [cell setControlView:view];

    [self assertNoThrow:function()
    {
        [cell setStringValue:@"value"];
        [cell setEnabled:NO];
        [cell stringValue];
    }];
}

// MARK: - Performing a click

- (void)testPerformClickSendsTheActionThroughTheControlView
{
    var cell = [[CPActionCell alloc] init],
        view = [[_CPActionCellTestControlView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)],
        target = [_CPActionCellTestTarget new];

    [cell setTarget:target];
    [cell setAction:@selector(cellAction:)];
    [cell setControlView:view];

    [cell performClick:nil];

    [self assert:@selector(cellAction:) equals:[view sentAction]];
    [self assert:target same:[view sentTarget]];
    [self assert:CPOnState equals:[cell state]];
    [self assertTrue:[cell isHighlighted]];
}

- (void)testPerformClickWithoutAControlViewUsesTheSender
{
    var cell = [[CPActionCell alloc] init],
        target = [_CPActionCellTestTarget new],
        sender = [CPObject new];

    [cell setTarget:target];
    [cell setAction:@selector(cellAction:)];

    [cell performClick:sender];

    [self assert:1 equals:[target actionCount]];
    [self assert:sender same:[target lastSender]];
}

- (void)testPerformClickUsesTheControlViewAsTheSender
{
    var cell = [[CPActionCell alloc] init],
        view = [[CPView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)],
        target = [_CPActionCellTestTarget new];

    [cell setTarget:target];
    [cell setAction:@selector(cellAction:)];
    [cell setControlView:view];

    [cell performClick:[CPObject new]];

    [self assert:view same:[target lastSender]];
}

- (void)testPerformClickDoesNothingWhenDisabled
{
    var cell = [[CPActionCell alloc] init],
        target = [_CPActionCellTestTarget new];

    [cell setTarget:target];
    [cell setAction:@selector(cellAction:)];
    [cell setEnabled:NO];

    [cell performClick:nil];

    [self assert:0 equals:[target actionCount]];
    [self assert:CPOffState equals:[cell state]];
}

- (void)testPerformClickRaisesWhenTheActionCannotBeSent
{
    var cell = [[CPActionCell alloc] init],
        raised = nil;

    [cell setAction:@selector(actionThatNoObjectImplements:)];

    try
    {
        [cell performClick:nil];
    }
    catch (anException)
    {
        raised = anException;
    }

    [self assertNotNull:raised];
    [self assert:CPInternalInconsistencyException equals:[raised name]];
}

// MARK: - Copying and coding

- (void)testACopyKeepsTheTargetActionTagAndControlView
{
    var cell = [[CPActionCell alloc] initTextCell:@"Copied"],
        target = [_CPActionCellTestTarget new],
        view = [[CPView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];

    [cell setTarget:target];
    [cell setAction:@selector(cellAction:)];
    [cell setTag:3];
    [cell setControlView:view];
    [cell setRepresentedObject:target];

    var copy = [cell copy];

    [self assert:[CPActionCell class] equals:[copy class]];
    [self assert:target same:[copy target]];
    [self assert:@selector(cellAction:) equals:[copy action]];
    [self assert:3 equals:[copy tag]];
    [self assert:view same:[copy controlView]];
    [self assert:@"Copied" equals:[copy stringValue]];
    [self assertNull:[copy representedObject]];
}

- (void)testCodingKeepsTheActionAndTag
{
    var cell = [[CPActionCell alloc] initTextCell:@"Archived"];

    [cell setAction:@selector(cellAction:)];
    [cell setTag:11];

    var decoded = [self roundTrip:cell];

    [self assert:@selector(cellAction:) equals:[decoded action]];
    [self assert:11 equals:[decoded tag]];
    [self assert:@"Archived" equals:[decoded stringValue]];
}

- (void)testCodingDropsATargetAndControlViewThatNothingElseArchives
{
    var cell = [[CPActionCell alloc] init];

    [cell setTarget:[_CPActionCellTestTarget new]];
    [cell setControlView:[[CPView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)]];

    var decoded = [self roundTrip:cell];

    [self assertNull:[decoded target]];
    [self assertNull:[decoded controlView]];
}

- (void)testCodingKeepsATargetAndControlViewThatTheArchiveHolds
{
    var cell = [[CPActionCell alloc] init],
        target = [_CPActionCellTestTarget new],
        view = [[CPView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];

    [cell setTarget:target];
    [cell setControlView:view];

    var decoded = [self roundTrip:@[cell, target, view]],
        decodedCell = decoded[0];

    [self assert:decoded[1] same:[decodedCell target]];
    [self assert:decoded[2] same:[decodedCell controlView]];
}

- (void)testCodingKeepsTheDefaultTag
{
    var decoded = [self roundTrip:[[CPActionCell alloc] init]];

    [self assert:0 equals:[decoded tag]];
}

@end

/*
    A target that records the actions it receives. It can be archived.
*/
@implementation _CPActionCellTestTarget : CPObject
{
    int _actionCount;
    id  _lastSender;
}

- (int)actionCount
{
    return _actionCount || 0;
}

- (id)lastSender
{
    return _lastSender;
}

- (void)cellAction:(id)sender
{
    _actionCount = (_actionCount || 0) + 1;
    _lastSender = sender;
}

- (id)initWithCoder:(CPCoder)aCoder
{
    return [self init];
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
}

@end

/*
    A control view that records -updateCell:, -validateEditing and
    -sendAction:to:.
*/
@implementation _CPActionCellTestControlView : CPView
{
    int     _updateCount;
    int     _validateCount;
    CPCell  _lastUpdatedCell;
    SEL     _sentAction;
    id      _sentTarget;
}

- (int)updateCount
{
    return _updateCount || 0;
}

- (int)validateCount
{
    return _validateCount || 0;
}

- (CPCell)lastUpdatedCell
{
    return _lastUpdatedCell;
}

- (SEL)sentAction
{
    return _sentAction;
}

- (id)sentTarget
{
    return _sentTarget;
}

- (void)updateCell:(CPCell)aCell
{
    _updateCount = (_updateCount || 0) + 1;
    _lastUpdatedCell = aCell;
}

- (void)validateEditing
{
    _validateCount = (_validateCount || 0) + 1;
}

- (BOOL)sendAction:(SEL)anAction to:(id)aTarget
{
    _sentAction = anAction;
    _sentTarget = aTarget;

    return YES;
}

@end
