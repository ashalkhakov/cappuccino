@import <AppKit/AppKit.j>

// TODO: Maybe create one test file for each tracking mode so they can be tested separately without confusion.
@class _CPSegmentedControlTestModel

@implementation CPSegmentedControlTest : OJTestCase
{
    CPSegmentedControl _segmentedControl;
}

- (void)setUp
{
    // This will init the global var CPApp which are used internally in the AppKit
    [[CPApplication alloc] init];

    _segmentedControl = [[CPSegmentedControl alloc] initWithFrame:CGRectMakeZero()];
    [_segmentedControl setSegmentCount:3];
}

- (void)testMakeCPSegmentedControlInstance
{
    [self assertNotNull:_segmentedControl];
}

- (void)testDefaultsToSelectOneTrackingMode
{
    [self assert:[_segmentedControl trackingMode] equals:CPSegmentSwitchTrackingSelectOne];
}

- (void)testSelectsOneSegmentStartingAtBlankState
{
    [self assert:[_segmentedControl selectedSegment] equals:-1];
    [_segmentedControl setSelectedSegment:1];
    [self assert:[_segmentedControl selectedSegment] equals:1];
}

- (void)testSegmentWidthAfterLabelChange
{
    [_segmentedControl setWidth:0 forSegment:0]; // This is the default.
    [_segmentedControl setLabel:@"Label 1" forSegment:0];

    [self assert:[_segmentedControl widthForSegment:0] equals:0]; // The width property is still 0 : means sizeToFit content.

    [_segmentedControl setWidth:100 forSegment:0];
    [self assert:[_segmentedControl widthForSegment:0] equals:100];

    //Unfortunatly it is not possible to test frameForSegment: or anything related to the layout.
    // -sizeWithFont: uses the DOM and will always return (0,0) in the terminal.
}

- (void)testRemoveSelection
{
    [_segmentedControl setSelectedSegment:2];
    [_segmentedControl setSegmentCount:2];

    [self assert:[_segmentedControl selectedSegment] equals:-1]; // Removed a selected segment. No selection.
}

- (void)testEmpty
{
    [self assertNoThrow:function()
    {
        [_segmentedControl setSegmentCount:0];
    }];

    [self assert:[_segmentedControl selectedSegment] equals:-1];
}

- (void)testDeselectAll
{
    [_segmentedControl setTrackingMode:CPSegmentSwitchTrackingSelectAny];
    [_segmentedControl setSegmentCount:2];
    [_segmentedControl setSelected:YES forSegment:0];
    [_segmentedControl setSelected:YES forSegment:1];
    [self assert:[_segmentedControl selectedSegment] equals:1];

    [self assertNoThrow:function()
    {
        [_segmentedControl setSelectedSegment:-1];
    }];

    [self assert:[_segmentedControl selectedSegment] equals:-1];
    [self assertFalse:[_segmentedControl isSelectedForSegment:0]];
    [self assertFalse:[_segmentedControl isSelectedForSegment:1]];
}

- (void)testSetSelectedSegmentDoesNotDeselect
{
    [_segmentedControl setTrackingMode:CPSegmentSwitchTrackingSelectAny];
    [_segmentedControl setSelected:YES forSegment:0];
    [_segmentedControl setSelected:YES forSegment:1];
    [self assert:[_segmentedControl selectedSegment] equals:1];

    [_segmentedControl setSelectedSegment:1];

    [self assertTrue:[_segmentedControl isSelectedForSegment:0]];
    [self assertTrue:[_segmentedControl isSelectedForSegment:1]];
}

- (void)testSizeToFitSizesTheControlToItsSegments
{
    var control = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(0.0, 0.0, 300.0, 40.0)];

    [control setSegmentCount:2];
    [control setWidth:40.0 forSegment:0];
    [control setWidth:60.0 forSegment:1];
    [control sizeToFit];

    var themeHeight = [control currentValueForThemeAttribute:@"min-size"].height;

    [self assert:CGRectGetMaxX([control frameForSegment:1]) equals:CGRectGetWidth([control frame])];
    [self assert:(themeHeight > 0 ? themeHeight : 40.0) equals:CGRectGetHeight([control frame])];
}

// MARK: - The control as a facade over its cell

- (void)testTheControlHasASegmentedCell
{
    var cell = [_segmentedControl cell];

    [self assertTrue:[cell isKindOfClass:[CPSegmentedCell class]]];
    [self assert:[CPSegmentedCell class] equals:[CPSegmentedControl cellClass]];
    [self assert:_segmentedControl same:[cell controlView]];
    [self assert:3 equals:[cell segmentCount]];
}

- (void)testTheCellTakesTheTargetActionAndEnabledState
{
    var target = [CPObject new];

    [_segmentedControl setTarget:target];
    [_segmentedControl setAction:@selector(description)];
    [_segmentedControl setEnabled:NO];

    var cell = [_segmentedControl cell];

    [self assert:target same:[cell target]];
    [self assert:@selector(description) equals:[cell action]];
    [self assertFalse:[cell isEnabled]];
}

- (void)testSelectOneLeavesOneSegmentSelected
{
    /* Changing from select any to select one with two segments selected left both selected. */
    var control = [[CPSegmentedControl alloc] initWithFrame:CGRectMakeZero()];

    [control setSegmentCount:4];
    [control setTrackingMode:CPSegmentSwitchTrackingSelectAny];
    [control setSelected:YES forSegment:1];
    [control setSelected:YES forSegment:3];
    [control setTrackingMode:CPSegmentSwitchTrackingSelectOne];

    [self assertTrue:[control isSelectedForSegment:1]];
    [self assertFalse:[control isSelectedForSegment:3]];

    [control setSelected:YES forSegment:2];

    for (var i = 0; i < 4; i++)
        [self assert:(i === 2) equals:[control isSelectedForSegment:i]];
}

- (void)testTheControlDoesNotResizeItself
{
    var control = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(0.0, 0.0, 0.0, 22.0)];

    [control setSegmentCount:2];
    [control setWidth:40.0 forSegment:0];
    [control setWidth:60.0 forSegment:1];

    [self assert:0 equals:CGRectGetWidth([control frame])];

    [control sizeToFit];

    [self assert:[[control cell] cellSize].width equals:CGRectGetWidth([control frame])];
}

- (void)testTheControlSettingsHaveTheDefaultsOfAppKit
{
    [self assert:CPSegmentDistributionFill equals:[_segmentedControl segmentDistribution]];
    [self assertFalse:[_segmentedControl isSpringLoaded]];
    [self assertNull:[_segmentedControl selectedSegmentBezelColor]];
    [self assert:CPSegmentedControlRoleAutomatic equals:[_segmentedControl role]];
    [self assert:CPControlBorderShapeAutomatic equals:[_segmentedControl borderShape]];
    [self assert:CPCenterTextAlignment equals:[_segmentedControl alignmentForSegment:0]];
    [self assertFalse:[_segmentedControl showsMenuIndicatorForSegment:0]];
    [self assert:CPSegmentStyleAutomatic equals:[_segmentedControl segmentStyle]];
    [self assert:-1 equals:[_segmentedControl indexOfSelectedItem]];
}

- (void)testTheDoubleValueIsValidOnlyForTheAcceleratorMode
{
    var raised = nil;

    try
    {
        [_segmentedControl doubleValueForSelectedSegment];
    }
    catch (anException)
    {
        raised = anException;
    }

    [self assert:CPGenericException equals:[raised name]];

    [_segmentedControl setTrackingMode:CPSegmentSwitchTrackingMomentaryAccelerator];
    [self assert:0.0 equals:[_segmentedControl doubleValueForSelectedSegment]];
}

- (void)testTheConvenienceConstructorsMakeSizedControls
{
    var control = [CPSegmentedControl segmentedControlWithLabels:[@"One", @"Two"] trackingMode:CPSegmentSwitchTrackingSelectAny target:nil action:nil];

    [self assert:2 equals:[control segmentCount]];
    [self assert:@"Two" equals:[control labelForSegment:1]];
    [self assert:CPSegmentSwitchTrackingSelectAny equals:[control trackingMode]];
    [self assert:[[control cell] cellSize].width equals:CGRectGetWidth([control frame])];
}

- (void)testAPressWritesTheSelectionToABoundModelWithoutAnAction
{
    /* A control bound by its selected index, with no action, changed itself on a press and not the model. */
    var control = [[CPSegmentedControl alloc] initWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0)],
        model = [_CPSegmentedControlTestModel new],
        location = CGPointMake(50.0, 10.0);

    [control setSegmentCount:3];

    for (var i = 0; i < 3; i++)
        [control setWidth:40.0 forSegment:i];

    [control bind:CPSelectedIndexBinding toObject:model withKeyPath:@"selection" options:nil];
    [self assert:0 equals:[control selectedSegment]];

    [control mouseDown:[CPEvent mouseEventWithType:CPLeftMouseDown location:location modifierFlags:0 timestamp:0 windowNumber:0 context:nil eventNumber:0 clickCount:1 pressure:0]];
    [CPApp sendEvent:[CPEvent mouseEventWithType:CPLeftMouseUp location:location modifierFlags:0 timestamp:0 windowNumber:0 context:nil eventNumber:0 clickCount:1 pressure:0]];

    [self assert:1 equals:[control selectedSegment]];
    [self assert:1 equals:[model selection]];
}

// MARK: - Methods kept for compatibility

- (void)testInsertingSegmentsMovesTheSelection
{
    var item = [[_CPSegmentItem alloc] init];

    [item setLabel:@"New"];
    [item setTag:9];
    [_segmentedControl setSelectedSegment:1];
    [_segmentedControl insertSegments:[item] atIndexes:[CPIndexSet indexSetWithIndex:0]];

    [self assert:4 equals:[_segmentedControl segmentCount]];
    [self assert:@"New" equals:[_segmentedControl labelForSegment:0]];
    [self assert:9 equals:[_segmentedControl tagForSegment:0]];
    [self assert:2 equals:[_segmentedControl selectedSegment]];
    [self assert:9 equals:[[[_segmentedControl segments] objectAtIndex:0] tag]];
}

- (void)testRemovingSegmentsMovesTheSelection
{
    [_segmentedControl setSelectedSegment:2];
    [_segmentedControl removeSegmentsAtIndexes:[CPIndexSet indexSetWithIndex:0]];

    [self assert:2 equals:[_segmentedControl segmentCount]];
    [self assert:1 equals:[_segmentedControl selectedSegment]];

    [_segmentedControl removeSegmentsAtIndexes:[CPIndexSet indexSetWithIndex:1]];
    [self assert:-1 equals:[_segmentedControl selectedSegment]];
}

- (void)testTheSelectedTagIsMinusOneWithoutASelection
{
    [_segmentedControl setTag:7 forSegment:1];

    [self assert:-1 equals:[_segmentedControl selectedTag]];

    [_segmentedControl setSelectedSegment:1];
    [self assert:7 equals:[_segmentedControl selectedTag]];
}

- (void)testDrawingABezelHighlightedHighlightsItsSegment
{
    var cell = [_segmentedControl cell];

    [_segmentedControl drawSegmentBezel:1 highlight:YES];
    [self assertTrue:[cell _themeStateForSegment:1 inView:_segmentedControl].hasThemeState(CPThemeStateHighlighted)];

    [_segmentedControl drawSegmentBezel:1 highlight:NO];
    [self assertFalse:[cell _themeStateForSegment:1 inView:_segmentedControl].hasThemeState(CPThemeStateHighlighted)];
}

- (void)testTheControlArchivesItsCell
{
    [_segmentedControl setLabel:@"Two" forSegment:1];
    [_segmentedControl setSelectedSegment:1];
    [_segmentedControl setSegmentDistribution:CPSegmentDistributionFit];

    var decoded = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:_segmentedControl]];

    [self assert:3 equals:[decoded segmentCount]];
    [self assert:@"Two" equals:[decoded labelForSegment:1]];
    [self assert:1 equals:[decoded selectedSegment]];
    [self assert:CPSegmentDistributionFit equals:[decoded segmentDistribution]];
    [self assert:decoded same:[[decoded cell] controlView]];
}

@end

/*
    A model with one key-value observable property, for the bindings tests.
*/
@implementation _CPSegmentedControlTestModel : CPObject
{
    int _selection @accessors(property=selection);
}

- (id)init
{
    self = [super init];

    if (self)
        _selection = 0;

    return self;
}

@end
