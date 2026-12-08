/*
 * CPViewCursorRectsTest.j
 * AppKit Tests
 *
 * Tests of the cursor rectangles of CPView and CPWindow against the NSView
 * and NSWindow contract, and of -[CPCell resetCursorRect:inView:].
 */

@import <AppKit/AppKit.j>

@class _CursorRectsTestView

@implementation CPViewCursorRectsTest : OJTestCase
{
    CPWindow                window;
    _CursorRectsTestView    view;
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];

    /*
        A titled window, because only a titled window can become key. It cannot be resized, so
        the window view sets no cursor outside the tracking areas.
    */
    window = [[CPWindow alloc] initWithContentRect:CGRectMake(0.0, 0.0, 400.0, 400.0) styleMask:CPTitledWindowMask];
    view = [[_CursorRectsTestView alloc] initWithFrame:CGRectMake(10.0, 10.0, 100.0, 100.0)];

    [[CPCursor arrowCursor] set];
}

- (void)moveMouseToPoint:(CGPoint)aPoint
{
    var anEvent = [CPEvent mouseEventWithType:CPMouseMoved
                                     location:aPoint
                                modifierFlags:0
                                    timestamp:0
                                 windowNumber:[window windowNumber]
                                      context:nil
                                  eventNumber:-1
                                   clickCount:0
                                     pressure:0];

    [CPApp sendEvent:anEvent];
}

/*
    A point in the left half of the view, which the cursor rectangle covers,
    and one in the right half, outside it.
*/
- (CGPoint)pointInRect
{
    return [[view superview] convertPoint:CGPointMake(30.0, 60.0) toView:nil];
}

- (CGPoint)pointOutsideRect
{
    return [[view superview] convertPoint:CGPointMake(90.0, 60.0) toView:nil];
}

- (void)showLeftHalfCursor
{
    [view setCursor:[CPCursor IBeamCursor] inRect:CGRectMake(0.0, 0.0, 50.0, 100.0)];
    [[window contentView] addSubview:view];
    [window makeKeyWindow];
}

// MARK: - Resetting

- (void)testAViewResetsItsCursorRectsWhenItMovesToAWindow
{
    [view setCursor:[CPCursor IBeamCursor] inRect:nil];
    [[window contentView] addSubview:view];

    [self assertTrue:[view resetCount] > 0];
    [self assert:1 equals:[view _cursorRectTrackingAreas].length];
    [self assertTrue:CGRectEqualToRect([view bounds], [[view _cursorRectTrackingAreas][0] rect])];
}

- (void)testAGeometryChangeResetsTheCursorRects
{
    [view setCursor:[CPCursor IBeamCursor] inRect:nil];
    [[window contentView] addSubview:view];
    [view setFrameSize:CGSizeMake(150.0, 120.0)];

    var cursorRects = [view _cursorRectTrackingAreas];

    [self assert:1 equals:cursorRects.length];
    [self assertTrue:CGRectEqualToRect(CGRectMake(0.0, 0.0, 150.0, 120.0), [cursorRects[0] rect])];
}

- (void)testBecomingKeyResetsTheCursorRects
{
    [[window contentView] addSubview:view];

    var count = [view resetCount];

    [window makeKeyWindow];

    [self assertTrue:[view resetCount] > count];
}

- (void)testInvalidatingIgnoresAViewOutsideTheWindow
{
    [window invalidateCursorRectsForView:view];

    [self assert:0 equals:[view resetCount]];
}

- (void)testWindowResetAndDiscardReachEveryView
{
    var subview = [[_CursorRectsTestView alloc] initWithFrame:CGRectMake(5.0, 5.0, 20.0, 20.0)];

    [subview setCursor:[CPCursor crosshairCursor] inRect:nil];
    [view setCursor:[CPCursor IBeamCursor] inRect:nil];
    [view addSubview:subview];
    [[window contentView] addSubview:view];

    [window discardCursorRects];

    [self assert:0 equals:[view _cursorRectTrackingAreas].length];
    [self assert:0 equals:[subview _cursorRectTrackingAreas].length];

    [window resetCursorRects];

    [self assert:1 equals:[view _cursorRectTrackingAreas].length];
    [self assert:1 equals:[subview _cursorRectTrackingAreas].length];
}

// MARK: - Adding and removing

- (void)testRemovingACursorRect
{
    var rect = CGRectMake(0.0, 0.0, 10.0, 10.0),
        cursor = [CPCursor IBeamCursor];

    [view addCursorRect:rect cursor:cursor];
    [view addCursorRect:CGRectMake(20.0, 0.0, 10.0, 10.0) cursor:cursor];

    [view removeCursorRect:rect cursor:[CPCursor crosshairCursor]];
    [self assert:2 equals:[view _cursorRectTrackingAreas].length];

    [view removeCursorRect:rect cursor:cursor];
    [self assert:1 equals:[view _cursorRectTrackingAreas].length];
}

- (void)testDiscardingKeepsTheOtherTrackingAreas
{
    var ownArea = [[CPTrackingArea alloc] initWithRect:CGRectMake(0.0, 0.0, 10.0, 10.0)
                                               options:CPTrackingMouseEnteredAndExited | CPTrackingActiveAlways
                                                 owner:view
                                              userInfo:nil];

    [view addTrackingArea:ownArea];
    [view addCursorRect:CGRectMake(0.0, 0.0, 10.0, 10.0) cursor:[CPCursor IBeamCursor]];
    [view discardCursorRects];

    [self assert:[ownArea] equals:[view trackingAreas]];
}

- (void)testANilCursorAddsNothing
{
    [view addCursorRect:CGRectMake(0.0, 0.0, 10.0, 10.0) cursor:nil];

    [self assert:0 equals:[view trackingAreas].length];
}

// MARK: - Setting the cursor

- (void)testTheCursorChangesInTheRectAndTheArrowReturnsOutside
{
    [self showLeftHalfCursor];

    [self moveMouseToPoint:[self pointInRect]];
    [self assert:[CPCursor IBeamCursor] same:[CPCursor currentCursor]];

    [self moveMouseToPoint:[self pointOutsideRect]];
    [self assert:[CPCursor arrowCursor] same:[CPCursor currentCursor]];
}

- (void)testCursorRectsActOnlyInTheKeyWindow
{
    [view setCursor:[CPCursor IBeamCursor] inRect:CGRectMake(0.0, 0.0, 50.0, 100.0)];
    [[window contentView] addSubview:view];

    [self moveMouseToPoint:[self pointInRect]];

    [self assert:[CPCursor arrowCursor] same:[CPCursor currentCursor]];
}

- (void)testDisabledCursorRectsDoNotSetTheCursor
{
    [self showLeftHalfCursor];
    [window disableCursorRects];

    [self assertFalse:[window areCursorRectsEnabled]];

    [self moveMouseToPoint:[self pointInRect]];
    [self assert:[CPCursor arrowCursor] same:[CPCursor currentCursor]];

    [self moveMouseToPoint:[self pointOutsideRect]];
    [window enableCursorRects];
    [self moveMouseToPoint:[self pointInRect]];

    [self assertTrue:[window areCursorRectsEnabled]];
    [self assert:[CPCursor IBeamCursor] same:[CPCursor currentCursor]];
}

// MARK: - Archiving

- (void)testCursorRectsAreNotArchived
{
    var ownArea = [[CPTrackingArea alloc] initWithRect:CGRectMake(0.0, 0.0, 10.0, 10.0)
                                               options:CPTrackingMouseEnteredAndExited | CPTrackingActiveAlways
                                                 owner:view
                                              userInfo:nil];

    [view addTrackingArea:ownArea];
    [view addCursorRect:CGRectMake(0.0, 0.0, 10.0, 10.0) cursor:[CPCursor IBeamCursor]];

    var decoded = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:view]];

    [self assert:1 equals:[decoded trackingAreas].length];
    [self assert:0 equals:[decoded _cursorRectTrackingAreas].length];
}

// MARK: - Cells

- (void)testAnEnabledSelectableTextCellShowsTheIBeam
{
    var cell = [[CPCell alloc] initTextCell:@"Text"],
        frame = CGRectMake(5.0, 5.0, 60.0, 20.0);

    [cell setSelectable:YES];
    [cell resetCursorRect:frame inView:view];

    var cursorRects = [view _cursorRectTrackingAreas];

    [self assert:1 equals:cursorRects.length];
    [self assertTrue:CGRectEqualToRect(frame, [cursorRects[0] rect])];
    [self assert:[CPCursor IBeamCursor] same:[[cursorRects[0] userInfo] objectForKey:@"cursor"]];
}

- (void)testAnEditableTextCellShowsTheIBeam
{
    var cell = [[CPCell alloc] initTextCell:@"Text"];

    [cell setEditable:YES];
    [cell resetCursorRect:CGRectMake(5.0, 5.0, 60.0, 20.0) inView:view];

    [self assert:1 equals:[view _cursorRectTrackingAreas].length];
}

- (void)testACellShowsTheIBeamOnlyOverItsVisiblePart
{
    var clipView = [[CPClipView alloc] initWithFrame:CGRectMake(0.0, 0.0, 50.0, 50.0)],
        cell = [[CPCell alloc] initTextCell:@"Text"];

    [view setFrameOrigin:CGPointMakeZero()];
    [clipView setDocumentView:view];
    [cell setSelectable:YES];

    [cell resetCursorRect:CGRectMake(30.0, 10.0, 60.0, 20.0) inView:view];

    var cursorRects = [view _cursorRectTrackingAreas];

    [self assert:1 equals:cursorRects.length];
    [self assertTrue:CGRectEqualToRect(CGRectMake(30.0, 10.0, 20.0, 20.0), [cursorRects[0] rect])];

    [cell resetCursorRect:CGRectMake(60.0, 10.0, 20.0, 20.0) inView:view];

    [self assert:1 equals:[view _cursorRectTrackingAreas].length];
}

- (void)testOtherCellsShowNoCursor
{
    var textCell = [[CPCell alloc] initTextCell:@"Text"],
        disabledCell = [[CPCell alloc] initTextCell:@"Text"],
        imageCell = [[CPCell alloc] initImageCell:nil],
        frame = CGRectMake(5.0, 5.0, 60.0, 20.0);

    [disabledCell setSelectable:YES];
    [disabledCell setEnabled:NO];
    [imageCell setSelectable:YES];

    [textCell resetCursorRect:frame inView:view];
    [disabledCell resetCursorRect:frame inView:view];
    [imageCell resetCursorRect:frame inView:view];

    [self assert:0 equals:[view _cursorRectTrackingAreas].length];
}

@end

/*
    A view that adds one cursor rectangle in -resetCursorRects, and counts
    the calls.
*/
@implementation _CursorRectsTestView : CPView
{
    int         _resetCount;
    CPCursor    _cursor;
    CGRect      _cursorRect;
}

- (int)resetCount
{
    return _resetCount || 0;
}

/*
    A nil rectangle stands for the bounds, computed at each reset.
*/
- (void)setCursor:(CPCursor)aCursor inRect:(CGRect)aRect
{
    _cursor = aCursor;
    _cursorRect = aRect;
}

- (void)resetCursorRects
{
    _resetCount = (_resetCount || 0) + 1;

    if (_cursor)
        [self addCursorRect:(_cursorRect || [self bounds]) cursor:_cursor];
}

@end
