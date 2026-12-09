/*
 * CPCellTrackingTest.j
 * AppKit Tests
 *
 * Tests of asynchronous tracking in CPCell against the NSCell tracking
 * contract.
 */

@import <AppKit/AppKit.j>

@class _CPCellTrackingTestCell
@class _CPCellTrackingTestView
@class _CPCellTrackingTestTarget
@class _CPCellTrackingTestSendingView

@implementation CPCellTrackingTest : OJTestCase
{
    _CPCellTrackingTestCell     cell;
    _CPCellTrackingTestView     view;
    _CPCellTrackingTestTarget   target;
    CGRect                      cellFrame;
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];

    cell = [[_CPCellTrackingTestCell alloc] initTextCell:@"Cell"];
    view = [[_CPCellTrackingTestView alloc] initWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0)];
    target = [_CPCellTrackingTestTarget new];
    cellFrame = CGRectMake(10.0, 0.0, 30.0, 20.0);

    [cell setTarget:target];
    [cell setAction:@selector(cellAction:)];
}

- (void)tearDown
{
    [cell _cancelTracking];
    [CPEvent stopPeriodicEvents];
}

- (CPEvent)event:(CPEventType)aType at:(CGPoint)aPoint
{
    return [self event:aType at:aPoint flags:0];
}

- (CPEvent)event:(CPEventType)aType at:(CGPoint)aPoint flags:(unsigned)theFlags
{
    return [CPEvent mouseEventWithType:aType
                              location:aPoint
                         modifierFlags:theFlags
                             timestamp:0
                          windowNumber:0
                               context:nil
                           eventNumber:0
                            clickCount:1
                              pressure:0];
}

- (BOOL)press:(CGPoint)aPoint untilMouseUp:(BOOL)untilMouseUp
{
    return [cell trackMouse:[self event:CPLeftMouseDown at:aPoint] inRect:cellFrame ofView:view untilMouseUp:untilMouseUp];
}

- (void)send:(CPEventType)aType at:(CGPoint)aPoint
{
    [CPApp sendEvent:[self event:aType at:aPoint]];
}

- (void)sendPeriodicEvent
{
    [CPApp sendEvent:[CPEvent otherEventWithType:CPPeriodic location:CGPointMakeZero() modifierFlags:0 timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0]];
}

// MARK: - Sequence

- (void)testTrackingReturnsAtOnceAndCallsTheTrackingMethodsInOrder
{
    [cell setStartResult:YES];

    [self assertFalse:[self press:CGPointMake(15.0, 5.0) untilMouseUp:NO]];
    [self assertTrue:[cell _isTracking]];

    [self send:CPLeftMouseDragged at:CGPointMake(20.0, 5.0)];
    [self send:CPLeftMouseUp at:CGPointMake(25.0, 5.0)];

    [self assert:@[@"start 15,5", @"continue 15,5 20,5", @"stop 20,5 25,5 up"] equals:[cell calls]];
    [self assertFalse:[cell _isTracking]];
    [self assert:@[@"YES up"] equals:[view results]];
}

- (void)testTheTrackingViewBecomesTheControlView
{
    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];

    [self assert:view same:[cell controlView]];

    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];
}

- (void)testTheModifierFlagsOfThePressAreKept
{
    [cell trackMouse:[self event:CPLeftMouseDown at:CGPointMake(15.0, 5.0) flags:CPShiftKeyMask] inRect:cellFrame ofView:view untilMouseUp:NO];

    [self assert:CPShiftKeyMask equals:[cell mouseDownFlags]];

    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];
}

- (void)testContinueTrackingIsNotCalledWhenStartTrackingReturnsNo
{
    [cell setStartResult:NO];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self send:CPLeftMouseDragged at:CGPointMake(20.0, 5.0)];
    [self send:CPLeftMouseUp at:CGPointMake(20.0, 5.0)];

    [self assert:@[@"start 15,5", @"stop 20,5 20,5 up"] equals:[cell calls]];
    [self assert:@[@"YES up"] equals:[view results]];
}

- (void)testContinueTrackingStopsWhenItReturnsNo
{
    [cell setStartResult:YES];
    [cell setContinueResult:NO];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self send:CPLeftMouseDragged at:CGPointMake(20.0, 5.0)];
    [self send:CPLeftMouseDragged at:CGPointMake(25.0, 5.0)];
    [self send:CPLeftMouseUp at:CGPointMake(25.0, 5.0)];

    [self assert:@[@"start 15,5", @"continue 15,5 20,5", @"stop 25,5 25,5 up"] equals:[cell calls]];
}

// MARK: - Result

- (void)testAReleaseInTheCellGoesToTheNextStateAndSendsTheAction
{
    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];

    [self assert:CPOnState equals:[cell state]];
    [self assert:1 equals:[target actionCount]];
    [self assert:view same:[target lastSender]];
}

- (void)testLeavingTheCellStopsTrackingWithoutTheAction
{
    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self send:CPLeftMouseDragged at:CGPointMake(60.0, 5.0)];

    [self assert:@[@"start 15,5", @"stop 15,5 60,5 not up"] equals:[cell calls]];
    [self assert:@[@"NO not up"] equals:[view results]];
    [self assertFalse:[cell _isTracking]];

    [self send:CPLeftMouseUp at:CGPointMake(60.0, 5.0)];

    [self assert:CPOffState equals:[cell state]];
    [self assert:0 equals:[target actionCount]];
    [self assert:2 equals:[[cell calls] count]];
}

- (void)testAReleaseOutsideTheCellWithoutADragIsNotAClick
{
    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self send:CPLeftMouseUp at:CGPointMake(60.0, 5.0)];

    [self assert:@[@"start 15,5", @"stop 15,5 60,5 not up"] equals:[cell calls]];
    [self assert:@[@"NO up"] equals:[view results]];
    [self assert:CPOffState equals:[cell state]];
    [self assert:0 equals:[target actionCount]];
}

- (void)testTrackingUntilMouseUpContinuesOutsideTheCell
{
    [cell setStartResult:YES];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:YES];
    [self send:CPLeftMouseDragged at:CGPointMake(60.0, 5.0)];
    [self send:CPLeftMouseUp at:CGPointMake(70.0, 5.0)];

    [self assert:@[@"start 15,5", @"continue 15,5 60,5", @"stop 60,5 70,5 up"] equals:[cell calls]];
    [self assert:@[@"YES up"] equals:[view results]];
    [self assert:1 equals:[target actionCount]];
}

- (void)testAPressOutsideTheCellDoesNotTrack
{
    [self assertFalse:[self press:CGPointMake(60.0, 5.0) untilMouseUp:NO]];

    [self assertFalse:[cell _isTracking]];
    [self assert:0 equals:[[cell calls] count]];
    [self assert:@[@"NO not up"] equals:[view results]];
}

- (void)testADisabledCellDoesNotTrack
{
    [cell setEnabled:NO];

    [self assertFalse:[self press:CGPointMake(15.0, 5.0) untilMouseUp:NO]];

    [self assertFalse:[cell _isTracking]];
    [self assert:0 equals:[[cell calls] count]];
    [self assert:@[@"NO not up"] equals:[view results]];
}

// MARK: - Sending the action

- (void)testTheActionIsSentOnThePress
{
    [cell sendActionOn:CPLeftMouseDownMask];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self assert:1 equals:[target actionCount]];

    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];
    [self assert:1 equals:[target actionCount]];
}

- (void)testTheActionIsSentOnEachDrag
{
    [cell sendActionOn:CPLeftMouseDraggedMask];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self send:CPLeftMouseDragged at:CGPointMake(20.0, 5.0)];
    [self send:CPLeftMouseDragged at:CGPointMake(25.0, 5.0)];
    [self send:CPLeftMouseUp at:CGPointMake(25.0, 5.0)];

    [self assert:2 equals:[target actionCount]];
}

- (void)testAContinuousCellSendsTheActionOnEachPeriodicEvent
{
    [cell setContinuous:YES];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self sendPeriodicEvent];
    [self sendPeriodicEvent];

    [self assert:2 equals:[target actionCount]];

    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];

    [self assert:3 equals:[target actionCount]];
}

- (void)testPeriodicEventsDoNotSendTheActionOfACellThatIsNotContinuous
{
    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self sendPeriodicEvent];

    [self assert:0 equals:[target actionCount]];
    [self assertTrue:[cell _isTracking]];

    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];
}

- (void)testTheActionGoesThroughAControlViewThatSendsActions
{
    var controlView = [[_CPCellTrackingTestControlView alloc] initWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0)];

    [cell trackMouse:[self event:CPLeftMouseDown at:CGPointMake(15.0, 5.0)] inRect:cellFrame ofView:controlView untilMouseUp:NO];
    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];

    [self assert:@selector(cellAction:) equals:[controlView sentAction]];
    [self assert:target same:[controlView sentTarget]];
    [self assert:0 equals:[target actionCount]];
}

// MARK: - Cancelling

- (void)testCancellingStopsTrackingAndIgnoresTheNextEvent
{
    [cell setStartResult:YES];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [cell _cancelTracking];

    [self assert:@[@"start 15,5", @"stop 15,5 15,5 not up"] equals:[cell calls]];
    [self assert:@[@"NO not up"] equals:[view results]];

    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];

    [self assert:2 equals:[[cell calls] count]];
    [self assert:1 equals:[[view results] count]];
    [self assert:0 equals:[target actionCount]];
    [self assertFalse:cell._hasPendingTrackingEvent];
}

- (void)testANewPressCancelsTheCurrentSession
{
    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self press:CGPointMake(20.0, 5.0) untilMouseUp:NO];

    [self assert:@[@"start 15,5", @"stop 15,5 15,5 not up", @"start 20,5"] equals:[cell calls]];

    [self send:CPLeftMouseUp at:CGPointMake(20.0, 5.0)];

    [self assert:@[@"start 15,5", @"stop 15,5 15,5 not up", @"start 20,5", @"stop 20,5 20,5 up"] equals:[cell calls]];
    [self assert:@[@"NO not up", @"YES up"] equals:[view results]];
    [self assert:1 equals:[target actionCount]];
}

- (void)testAWindowChangeCancelsTracking
{
    var theWindow = [[CPWindow alloc] initWithContentRect:CGRectMake(0.0, 0.0, 200.0, 100.0) styleMask:CPBorderlessWindowMask];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [[theWindow contentView] addSubview:view];
    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];

    [self assert:@[@"start 15,5", @"stop 15,5 15,5 not up"] equals:[cell calls]];
    [self assert:@[@"NO not up"] equals:[view results]];
    [self assert:0 equals:[target actionCount]];
}

- (void)testAnActionThatCancelsTrackingEndsTheSession
{
    [cell sendActionOn:CPLeftMouseDraggedMask];
    [target setCellToCancel:cell];

    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];
    [self send:CPLeftMouseDragged at:CGPointMake(20.0, 5.0)];

    [self assertFalse:[cell _isTracking]];
    [self assertFalse:cell._hasPendingTrackingEvent];
    [self assert:@[@"NO not up"] equals:[view results]];
}

- (void)testACopyIsNotTracking
{
    [self press:CGPointMake(15.0, 5.0) untilMouseUp:NO];

    var copy = [cell copy];

    [self assertFalse:[copy _isTracking]];
    [self assertFalse:copy._hasPendingTrackingEvent];

    [self send:CPLeftMouseUp at:CGPointMake(15.0, 5.0)];
}

// MARK: - Sending through the control view

- (void)testTheControlViewSendsEvenWithoutAnAction
{
    /* A bound control without an action updates its bindings in -sendAction:to:, so it must get the call. */
    var controlView = [[_CPCellTrackingTestSendingView alloc] initWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0)];

    [cell setAction:nil];

    [self assertFalse:[cell _sendActionFromView:controlView sender:controlView]];
    [self assert:[@"nil"] equals:[controlView sentActions]];
}

@end


/*
    An action cell that records its tracking calls.
*/
@implementation _CPCellTrackingTestCell : CPActionCell
{
    CPArray _calls;
    BOOL    _startResult;
    BOOL    _continueResult;
    BOOL    _hasContinueResult;
}

- (CPArray)calls
{
    return _calls || [];
}

- (void)setStartResult:(BOOL)aResult
{
    _startResult = aResult;
}

- (void)setContinueResult:(BOOL)aResult
{
    _continueResult = aResult;
    _hasContinueResult = YES;
}

- (void)_record:(CPString)aCall
{
    if (!_calls)
        _calls = [];

    _calls.push(aCall);
}

- (BOOL)startTrackingAt:(CGPoint)startPoint inView:(CPView)aView
{
    [self _record:@"start " + startPoint.x + "," + startPoint.y];

    return !!_startResult;
}

- (BOOL)continueTracking:(CGPoint)lastPoint at:(CGPoint)currentPoint inView:(CPView)aView
{
    [self _record:@"continue " + lastPoint.x + "," + lastPoint.y + " " + currentPoint.x + "," + currentPoint.y];

    return _hasContinueResult ? _continueResult : YES;
}

- (void)stopTracking:(CGPoint)lastPoint at:(CGPoint)stopPoint inView:(CPView)aView mouseIsUp:(BOOL)mouseIsUp
{
    [self _record:@"stop " + lastPoint.x + "," + lastPoint.y + " " + stopPoint.x + "," + stopPoint.y + (mouseIsUp ? " up" : " not up")];
}

@end

/*
    A view that records the tracking results it gets.
*/
@implementation _CPCellTrackingTestView : CPView
{
    CPArray _results;
}

- (CPArray)results
{
    return _results || [];
}

- (void)_cell:(CPCell)aCell didStopTrackingWithResult:(BOOL)aResult mouseIsUp:(BOOL)mouseIsUp
{
    if (!_results)
        _results = [];

    _results.push((aResult ? @"YES" : @"NO") + (mouseIsUp ? @" up" : @" not up"));
}

@end

/*
    A view that sends actions, as a control does.
*/
@implementation _CPCellTrackingTestControlView : CPView
{
    SEL _sentAction;
    id  _sentTarget;
}

- (SEL)sentAction
{
    return _sentAction;
}

- (id)sentTarget
{
    return _sentTarget;
}

- (BOOL)sendAction:(SEL)anAction to:(id)aTarget
{
    _sentAction = anAction;
    _sentTarget = aTarget;

    return YES;
}

@end

/*
    A target that records the actions it gets, and can cancel tracking.
*/
@implementation _CPCellTrackingTestTarget : CPObject
{
    int     _actionCount;
    id      _lastSender;
    CPCell  _cellToCancel;
}

- (int)actionCount
{
    return _actionCount || 0;
}

- (id)lastSender
{
    return _lastSender;
}

- (void)setCellToCancel:(CPCell)aCell
{
    _cellToCancel = aCell;
}

- (void)cellAction:(id)sender
{
    _actionCount = (_actionCount || 0) + 1;
    _lastSender = sender;

    [_cellToCancel _cancelTracking];
}

@end

/*
    A view that, like a control, sends actions itself, and records the
    action of each call.
*/
@implementation _CPCellTrackingTestSendingView : CPView
{
    CPArray _sentActions;
}

- (CPArray)sentActions
{
    return _sentActions || [];
}

- (BOOL)sendAction:(SEL)anAction to:(id)aTarget
{
    if (!_sentActions)
        _sentActions = [];

    _sentActions.push(anAction ? CPStringFromSelector(anAction) : @"nil");

    return !!anAction;
}

@end
