/*
 * CPSegmentedCellTrackingTest.j
 * AppKit Tests
 *
 * Tests of CPSegmentedCell tracking and hit testing. Three segments, 40
 * points wide, overlap by 1 point: 0 to 40, 39 to 79 and 78 to 118.
 */

@import <AppKit/AppKit.j>

@class _CPSegmentedCellTrackingTestView
@class _CPSegmentedCellTrackingTestTarget

@implementation CPSegmentedCellTrackingTest : OJTestCase
{
    CPSegmentedCell                         cell;
    _CPSegmentedCellTrackingTestView        view;
    _CPSegmentedCellTrackingTestTarget      target;
    CGRect                                  cellFrame;
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];

    view = [[_CPSegmentedCellTrackingTestView alloc] initWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0)];
    [view setValue:CGInsetMakeZero() forThemeAttribute:@"bezel-inset"];
    [view setValue:1.0 forThemeAttribute:@"divider-thickness"];

    target = [_CPSegmentedCellTrackingTestTarget new];
    cellFrame = CGRectMake(0.0, 0.0, 300.0, 22.0);

    cell = [[CPSegmentedCell alloc] init];
    [cell setSegmentCount:3];
    [cell _setSegmentDistribution:CPSegmentDistributionFit];

    for (var i = 0; i < 3; i++)
        [cell setWidth:40.0 forSegment:i];

    [cell setTarget:target];
    [cell setAction:@selector(segmentAction:)];
    [target setCell:cell];
}

- (void)tearDown
{
    [cell _cancelTracking];
    [CPEvent stopPeriodicEvents];
}

- (void)sendPeriodicEvent
{
    [CPApp sendEvent:[CPEvent otherEventWithType:CPPeriodic location:CGPointMakeZero() modifierFlags:0 timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0]];
}

- (CPMenu)menu
{
    var menu = [[CPMenu alloc] initWithTitle:@"Menu"];

    [menu addItemWithTitle:@"Item" action:nil keyEquivalent:@""];

    return menu;
}

- (CPEvent)event:(CPEventType)aType at:(CGPoint)aPoint
{
    return [CPEvent mouseEventWithType:aType location:aPoint modifierFlags:0 timestamp:0 windowNumber:0 context:nil eventNumber:0 clickCount:1 pressure:0];
}

- (void)press:(float)x
{
    [cell trackMouse:[self event:CPLeftMouseDown at:CGPointMake(x, 10.0)] inRect:cellFrame ofView:view untilMouseUp:[CPSegmentedCell prefersTrackingUntilMouseUp]];
}

- (void)drag:(float)x
{
    [CPApp sendEvent:[self event:CPLeftMouseDragged at:CGPointMake(x, 10.0)]];
}

- (void)releaseAt:(float)x
{
    [CPApp sendEvent:[self event:CPLeftMouseUp at:CGPointMake(x, 10.0)]];
}

- (void)click:(float)x
{
    [self press:x];
    [self releaseAt:x];
}

- (CPString)flags
{
    var flags = @"";

    for (var i = 0, count = [cell segmentCount]; i < count; i++)
        flags += [cell isSelectedForSegment:i] ? @"1" : @"0";

    return flags;
}

// MARK: - Contract

- (void)testTheCellTracksUntilTheReleaseAndActsOnIt
{
    [self assertTrue:[CPSegmentedCell prefersTrackingUntilMouseUp]];
    [self assert:CPLeftMouseUpMask equals:[cell sendActionOn:CPLeftMouseUpMask]];
    [self assertFalse:[cell isContinuous]];
}

// MARK: - Select one

- (void)testAClickSelectsTheSegmentAndSendsTheAction
{
    [self click:50.0];

    [self assert:@"010" equals:[self flags]];
    [self assert:[@"1 010"] equals:[target actions]];
}

- (void)testAReleaseOverAnotherSegmentChoosesThatSegment
{
    [self press:10.0];
    [self drag:50.0];
    [self drag:100.0];
    [self releaseAt:100.0];

    [self assert:@"001" equals:[self flags]];
    [self assert:[@"2 001"] equals:[target actions]];
}

- (void)testAReleaseOutsideTheSegmentsChoosesNothing
{
    [cell setSelectedSegment:0];

    [self press:50.0];
    [self drag:200.0];
    [self releaseAt:200.0];

    [self assert:@"100" equals:[self flags]];
    [self assert:[] equals:[target actions]];
}

- (void)testADisabledSegmentIsNeverChosen
{
    [cell setEnabled:NO forSegment:1];

    [self click:50.0];

    [self assert:@"000" equals:[self flags]];
    [self assert:[] equals:[target actions]];

    [self press:100.0];
    [self drag:50.0];
    [self releaseAt:10.0];

    [self assert:@"100" equals:[self flags]];
}

- (void)testTheTrackedSegmentIsHighlighted
{
    [self press:10.0];
    [self drag:50.0];

    [self assertTrue:[cell _themeStateForSegment:1 inView:view].hasThemeState(CPThemeStateHighlighted)];
    [self assertFalse:[cell _themeStateForSegment:0 inView:view].hasThemeState(CPThemeStateHighlighted)];
    [self assert:2 equals:[view updates]];

    [self releaseAt:50.0];

    [self assertFalse:[cell _themeStateForSegment:1 inView:view].hasThemeState(CPThemeStateHighlighted)];
}

// MARK: - Select any

- (void)testSelectAnyTogglesTheChosenSegment
{
    [cell setTrackingMode:CPSegmentSwitchTrackingSelectAny];

    [self click:10.0];
    [self click:100.0];
    [self assert:@"101" equals:[self flags]];

    [self click:10.0];
    [self assert:@"001" equals:[self flags]];
    /* Deselecting leaves the last selected segment as the selected segment. */
    [self assert:[@"0 100", @"2 101", @"2 001"] equals:[target actions]];
}

// MARK: - Momentary

- (void)testAMomentarySegmentIsSelectedOnlyWhilePressed
{
    [cell setTrackingMode:CPSegmentSwitchTrackingMomentary];

    [self press:50.0];
    [self assert:1 equals:[cell selectedSegment]];
    [self assert:@"010" equals:[self flags]];

    [self releaseAt:50.0];

    [self assert:[@"1 010"] equals:[target actions]];
    [self assert:-1 equals:[cell selectedSegment]];
    [self assert:@"000" equals:[self flags]];
}

- (void)testTheAcceleratorModeBehavesAsMomentary
{
    [cell setTrackingMode:CPSegmentSwitchTrackingMomentaryAccelerator];
    [target setRecordsDoubleValue:YES];

    [self press:100.0];
    [self assert:1.0 equals:[cell _doubleValueForSelectedSegment]];

    [self releaseAt:100.0];

    [self assert:[@"2 001 1"] equals:[target actions]];
    [self assert:0.0 equals:[cell _doubleValueForSelectedSegment]];
    [self assert:-1 equals:[cell selectedSegment]];
}

- (void)testCancellingEndsTheTrackedSegment
{
    [cell setTrackingMode:CPSegmentSwitchTrackingMomentary];

    [self press:50.0];
    [cell _cancelTracking];

    [self assert:-1 equals:[cell selectedSegment]];
    [self assert:[] equals:[target actions]];
}

// MARK: - Segment menus

- (void)testAClickOnASegmentWithAMenuChoosesTheSegment
{
    [cell setMenu:[self menu] forSegment:1];

    [self click:50.0];

    [self assert:@"010" equals:[self flags]];
    [self assert:[@"1 010"] equals:[target actions]];
    [self assertFalse:cell._isAwaitingSegmentMenu];
}

- (void)testAHeldPressOnASegmentWithAMenuEndsThePressWithoutChoosing
{
    [cell setSelectedSegment:0];
    [cell setMenu:[self menu] forSegment:1];

    [self press:50.0];
    [self assertTrue:cell._isAwaitingSegmentMenu];

    [self sendPeriodicEvent];

    [self assertFalse:[cell _isTracking]];
    [self assertFalse:cell._isAwaitingSegmentMenu];

    [self releaseAt:50.0];

    [self assert:@"100" equals:[self flags]];
    [self assert:[] equals:[target actions]];
}

- (void)testAHeldPressWithoutAMenuKeepsTracking
{
    [cell setMenu:[self menu] forSegment:1];

    [self press:10.0];
    [self assertFalse:cell._isAwaitingSegmentMenu];

    [self sendPeriodicEvent];
    [self releaseAt:10.0];

    [self assert:@"100" equals:[self flags]];
    [self assert:[@"0 100"] equals:[target actions]];
}

- (void)testAnEmptyMenuIsNotAwaited
{
    [cell setMenu:[[CPMenu alloc] initWithTitle:@"Empty"] forSegment:1];

    [self press:50.0];

    [self assertFalse:cell._isAwaitingSegmentMenu];
}

- (void)testThePressAwaitsTheMenuOfTheSegmentUnderIt
{
    [cell setMenu:[self menu] forSegment:1];

    [self press:10.0];
    [self drag:50.0];
    [self assertTrue:cell._isAwaitingSegmentMenu];

    [self drag:100.0];
    [self assertFalse:cell._isAwaitingSegmentMenu];

    [self sendPeriodicEvent];
    [self releaseAt:100.0];

    [self assert:@"001" equals:[self flags]];
    [self assert:[@"2 001"] equals:[target actions]];
}

- (void)testADisabledSegmentDoesNotOpenItsMenu
{
    [cell setMenu:[self menu] forSegment:1];
    [cell setEnabled:NO forSegment:1];

    [self press:50.0];

    [self assertFalse:cell._isAwaitingSegmentMenu];
}

- (void)testCancellingEndsTheWaitForAMenu
{
    [cell setMenu:[self menu] forSegment:1];

    [self press:50.0];
    [cell _cancelTracking];

    [self assertFalse:cell._isAwaitingSegmentMenu];
}

- (void)testTheCellDoesNotReturnASegmentMenuForAnEvent
{
    [cell setMenu:[self menu] forSegment:1];

    [self assertNull:[cell menuForEvent:[self event:CPRightMouseDown at:CGPointMake(50.0, 10.0)] inRect:cellFrame ofView:view]];
}

// MARK: - Hit testing

- (void)testHitTestingFindsTrackableSegments
{
    [cell setEnabled:NO forSegment:1];

    [self assert:(CPCellHitContentArea | CPCellHitTrackableArea) equals:[cell hitTestForEvent:[self event:CPLeftMouseDown at:CGPointMake(10.0, 10.0)] inRect:cellFrame ofView:view]];
    [self assert:CPCellHitContentArea equals:[cell hitTestForEvent:[self event:CPLeftMouseDown at:CGPointMake(50.0, 10.0)] inRect:cellFrame ofView:view]];
    [self assert:CPCellHitNone equals:[cell hitTestForEvent:[self event:CPLeftMouseDown at:CGPointMake(200.0, 10.0)] inRect:cellFrame ofView:view]];

    [cell setEnabled:NO];
    [self assert:CPCellHitContentArea equals:[cell hitTestForEvent:[self event:CPLeftMouseDown at:CGPointMake(10.0, 10.0)] inRect:cellFrame ofView:view]];
}

@end

/*
    A view with the geometry attributes of CPSegmentedControl, which counts
    the -updateCell: messages it receives.
*/
@implementation _CPSegmentedCellTrackingTestView : CPView
{
    int _updates;
}

+ (CPString)defaultThemeClass
{
    return @"segmented-cell-tracking-test-view";
}

+ (CPDictionary)themeAttributes
{
    return @{
        @"bezel-inset": [CPNull null],
        @"content-inset": [CPNull null],
        @"divider-thickness": [CPNull null]
    };
}

- (int)updates
{
    return _updates || 0;
}

- (void)updateCell:(CPCell)aCell
{
    _updates = (_updates || 0) + 1;
}

@end

/*
    A target that records, for each action, the selected segment of the
    cell under test and its selection flags, and optionally the double
    value of the selected segment. The sender of the action is the control
    view, so the target keeps the cell.
*/
@implementation _CPSegmentedCellTrackingTestTarget : CPObject
{
    CPSegmentedCell _cell               @accessors(setter=setCell:);
    CPArray         _actions;
    BOOL            _recordsDoubleValue @accessors(setter=setRecordsDoubleValue:);
}

- (CPArray)actions
{
    return _actions || [];
}

- (void)segmentAction:(id)aSender
{
    if (!_actions)
        _actions = [];

    var flags = @"";

    for (var i = 0, count = [_cell segmentCount]; i < count; i++)
        flags += [_cell isSelectedForSegment:i] ? @"1" : @"0";

    var record = [_cell selectedSegment] + @" " + flags;

    if (_recordsDoubleValue)
        record += @" " + [_cell _doubleValueForSelectedSegment];

    _actions.push(record);
}

@end
