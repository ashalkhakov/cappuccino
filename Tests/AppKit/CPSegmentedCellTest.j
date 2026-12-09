/*
 * CPSegmentedCellTest.j
 * AppKit Tests
 *
 * Tests of CPSegmentedCell against the NSSegmentedCell and
 * NSSegmentedControl contract in canonical AppKit's headers.
 */

@import <AppKit/AppKit.j>

@class _CPSegmentedCellTestView

@implementation CPSegmentedCellTest : OJTestCase
{
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];
}

- (void)assertRaises:(CPString)aName in:(Function)aFunction
{
    var raised = nil;

    try
    {
        aFunction();
    }
    catch (anException)
    {
        raised = anException;
    }

    [self assertNotNull:raised message:@"expected " + aName];
    [self assert:aName equals:[raised name]];
}

/*
    Returns a cell with aCount segments in aMode.
*/
- (CPSegmentedCell)cellWithMode:(CPSegmentSwitchTracking)aMode count:(CPInteger)aCount
{
    var cell = [[CPSegmentedCell alloc] init];

    [cell setSegmentCount:aCount];
    [cell setTrackingMode:aMode];

    return cell;
}

/*
    Returns the selection flags of aCell as a string, "0" or "1" per
    segment.
*/
- (CPString)flagsOf:(CPSegmentedCell)aCell
{
    var flags = @"";

    for (var i = 0, count = [aCell segmentCount]; i < count; i++)
        flags += [aCell isSelectedForSegment:i] ? @"1" : @"0";

    return flags;
}

- (id)roundTrip:(id)anObject
{
    return [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:anObject]];
}

// MARK: - Constants

- (void)testTheTrackingModesHaveTheValuesOfAppKit
{
    [self assert:0 equals:CPSegmentSwitchTrackingSelectOne];
    [self assert:1 equals:CPSegmentSwitchTrackingSelectAny];
    [self assert:2 equals:CPSegmentSwitchTrackingMomentary];
    [self assert:3 equals:CPSegmentSwitchTrackingMomentaryAccelerator];
}

- (void)testTheSegmentStylesHaveTheValuesOfAppKit
{
    [self assert:0 equals:CPSegmentStyleAutomatic];
    [self assert:1 equals:CPSegmentStyleRounded];
    [self assert:2 equals:CPSegmentStyleTexturedRounded];
    [self assert:3 equals:CPSegmentStyleRoundRect];
    [self assert:4 equals:CPSegmentStyleTexturedSquare];
    [self assert:5 equals:CPSegmentStyleCapsule];
    [self assert:6 equals:CPSegmentStyleSmallSquare];
    [self assert:8 equals:CPSegmentStyleSeparated];
}

- (void)testTheDistributionsHaveTheValuesOfAppKit
{
    [self assert:0 equals:CPSegmentDistributionFit];
    [self assert:1 equals:CPSegmentDistributionFill];
    [self assert:2 equals:CPSegmentDistributionFillEqually];
    [self assert:3 equals:CPSegmentDistributionFillProportionally];
}

- (void)testTheRolesHaveTheValuesOfAppKit
{
    [self assert:0 equals:CPSegmentedControlRoleAutomatic];
    [self assert:1 equals:CPSegmentedControlRoleTabs];
    [self assert:2 equals:CPSegmentedControlRoleValueSelection];
}

- (void)testTheBorderShapesHaveTheValuesOfAppKit
{
    [self assert:0 equals:CPControlBorderShapeAutomatic];
    [self assert:1 equals:CPControlBorderShapeCapsule];
    [self assert:2 equals:CPControlBorderShapeRoundedRectangle];
    [self assert:3 equals:CPControlBorderShapeCircle];
}

// MARK: - Class and defaults

- (void)testASegmentedCellIsAnActionCell
{
    [self assertTrue:[[[CPSegmentedCell alloc] init] isKindOfClass:[CPActionCell class]]];
}

- (void)testANewCellHasNoSegmentsAndNoSelection
{
    var cell = [[CPSegmentedCell alloc] init];

    [self assert:0 equals:[cell segmentCount]];
    [self assert:-1 equals:[cell selectedSegment]];
}

- (void)testANewCellSelectsOneSegmentInTheAutomaticStyle
{
    var cell = [[CPSegmentedCell alloc] init];

    [self assert:CPSegmentSwitchTrackingSelectOne equals:[cell trackingMode]];
    [self assert:CPSegmentStyleAutomatic equals:[cell segmentStyle]];
}

- (void)testTheControlSettingsHaveTheDefaultsOfAppKit
{
    var cell = [[CPSegmentedCell alloc] init];

    [self assert:CPSegmentDistributionFill equals:[cell _segmentDistribution]];
    [self assertFalse:[cell _isSpringLoaded]];
    [self assertNull:[cell _selectedSegmentBezelColor]];
    [self assert:CPSegmentedControlRoleAutomatic equals:[cell _role]];
    [self assert:CPControlBorderShapeAutomatic equals:[cell _borderShape]];
}

- (void)testANewCellIsATextCellWithAnEmptyString
{
    var cell = [[CPSegmentedCell alloc] init];

    [self assert:CPTextCellType equals:[cell type]];
    [self assert:@"" equals:[cell stringValue]];
}

- (void)testANewSegmentHasTheDefaultsOfAppKit
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:1];

    [self assertNull:[cell labelForSegment:0]];
    [self assert:0 equals:[cell widthForSegment:0]];
    [self assertNull:[cell imageForSegment:0]];
    [self assert:CPImageScaleNone equals:[cell imageScalingForSegment:0]];
    [self assertFalse:[cell isSelectedForSegment:0]];
    [self assertTrue:[cell isEnabledForSegment:0]];
    [self assertNull:[cell menuForSegment:0]];
    [self assertNull:[cell toolTipForSegment:0]];
    [self assert:0 equals:[cell tagForSegment:0]];
    [self assert:CPCenterTextAlignment equals:[cell _alignmentForSegment:0]];
    [self assertFalse:[cell _showsMenuIndicatorForSegment:0]];
}

// MARK: - Segment count

- (void)testTheSegmentCountRunsFromZeroTo2048
{
    var cell = [[CPSegmentedCell alloc] init];

    [cell setSegmentCount:2048];
    [self assert:2048 equals:[cell segmentCount]];

    [self assertRaises:CPRangeException in:function() { [cell setSegmentCount:2049]; }];
    [self assertRaises:CPRangeException in:function() { [cell setSegmentCount:-1]; }];
    [self assert:2048 equals:[cell segmentCount]];
}

- (void)testRemovingTheSelectedSegmentDeselectsEverySegment
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectAny count:4];

    [cell setSelected:YES forSegment:1];
    [cell setSelected:YES forSegment:3];
    [cell setSegmentCount:3];

    [self assert:@"000" equals:[self flagsOf:cell]];
    [self assert:-1 equals:[cell selectedSegment]];
}

- (void)testRemovingAnotherSegmentKeepsTheSelection
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectAny count:4];

    [cell setSelected:YES forSegment:3];
    [cell setSelected:YES forSegment:0];
    [cell setSegmentCount:3];

    [self assert:@"100" equals:[self flagsOf:cell]];
    [self assert:0 equals:[cell selectedSegment]];
}

- (void)testAddingSegmentsKeepsTheSelection
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:2];

    [cell setSelectedSegment:1];
    [cell setSegmentCount:4];

    [self assert:@"0100" equals:[self flagsOf:cell]];
    [self assert:1 equals:[cell selectedSegment]];
}

// MARK: - Selection

- (void)testSelectOneDeselectsEveryOtherSegment
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectAny count:4];

    [cell setSelected:YES forSegment:1];
    [cell setSelected:YES forSegment:3];
    [cell setTrackingMode:CPSegmentSwitchTrackingSelectOne];

    [self assert:@"0100" equals:[self flagsOf:cell]];
    [self assert:3 equals:[cell selectedSegment]];

    [cell setSelected:YES forSegment:0];

    [self assert:@"1000" equals:[self flagsOf:cell]];
    [self assert:0 equals:[cell selectedSegment]];
}

- (void)testDeselectingKeepsTheSelectedSegment
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:3];

    [cell setSelected:YES forSegment:1];
    [cell setSelected:NO forSegment:1];

    [self assert:@"000" equals:[self flagsOf:cell]];
    [self assert:1 equals:[cell selectedSegment]];

    [cell setSelectedSegment:1];
    [self assert:@"010" equals:[self flagsOf:cell]];
}

- (void)testSelectAnyAddsToTheSelection
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectAny count:3];

    [cell setSelected:YES forSegment:0];
    [cell setSelectedSegment:2];

    [self assert:@"101" equals:[self flagsOf:cell]];
    [self assert:2 equals:[cell selectedSegment]];

    [cell setSelectedSegment:-1];

    [self assert:@"000" equals:[self flagsOf:cell]];
    [self assert:-1 equals:[cell selectedSegment]];
}

- (void)testSelectingAnInvalidSegmentRaises
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:2];

    [self assertRaises:CPRangeException in:function() { [cell setSelectedSegment:7]; }];
    [self assertRaises:CPRangeException in:function() { [cell setSelectedSegment:-2]; }];
    [self assertRaises:CPRangeException in:function() { [cell setSelected:YES forSegment:7]; }];
    [self assertRaises:CPRangeException in:function() { [cell isSelectedForSegment:7]; }];
}

- (void)testTheMomentaryModesHideTheSelection
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectAny count:3];

    [cell setSelected:YES forSegment:0];
    [cell setSelected:YES forSegment:2];
    [cell setTrackingMode:CPSegmentSwitchTrackingMomentaryAccelerator];

    [self assert:@"000" equals:[self flagsOf:cell]];
    [self assert:-1 equals:[cell selectedSegment]];

    [cell setSelected:YES forSegment:1];
    [self assert:@"000" equals:[self flagsOf:cell]];
    [self assert:-1 equals:[cell selectedSegment]];

    [cell setTrackingMode:CPSegmentSwitchTrackingSelectAny];
    [self assert:@"000" equals:[self flagsOf:cell]];
    [self assert:1 equals:[cell selectedSegment]];
}

- (void)testADisabledSegmentCanBeSelectedFromCode
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:3];

    [cell setEnabled:NO forSegment:1];
    [cell setSelectedSegment:1];

    [self assertTrue:[cell isSelectedForSegment:1]];
}

- (void)testSelectingByTagTakesTheFirstMatch
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:3];

    [cell setTag:7 forSegment:0];
    [cell setTag:7 forSegment:2];
    [cell setSelectedSegment:1];

    [self assertTrue:[cell selectSegmentWithTag:7]];
    [self assert:0 equals:[cell selectedSegment]];

    [self assertFalse:[cell selectSegmentWithTag:9]];
    [self assert:0 equals:[cell selectedSegment]];
}

- (void)testTheTrackingModeKeepsThreeBits
{
    var cell = [[CPSegmentedCell alloc] init];

    [cell setTrackingMode:9];
    [self assert:1 equals:[cell trackingMode]];

    [cell setTrackingMode:-1];
    [self assert:7 equals:[cell trackingMode]];

    [cell setTrackingMode:100];
    [self assert:4 equals:[cell trackingMode]];
}

- (void)testSelectingInAnUnknownTrackingModeRaises
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:2];

    [cell setTrackingMode:4];

    [self assertRaises:CPInternalInconsistencyException in:function() { [cell isSelectedForSegment:0]; }];
    [self assertRaises:CPInternalInconsistencyException in:function() { [cell setSelectedSegment:1]; }];
    [self assertRaises:CPInternalInconsistencyException in:function() { [cell setSelected:YES forSegment:1]; }];
    [self assertRaises:CPInternalInconsistencyException in:function() { [cell selectSegmentWithTag:0]; }];
    [self assertRaises:CPInternalInconsistencyException in:function() { [cell setObjectValue:1]; }];

    [self assertNoThrow:function()
    {
        [cell setSelected:NO forSegment:0];
        [cell setSelectedSegment:-1];
        [cell selectedSegment];
        [cell setSegmentCount:1];
    }];
}

- (void)testUnusedSegmentStylesMapAsInAppKit
{
    var cell = [[CPSegmentedCell alloc] init];

    [cell setSegmentStyle:7];
    [self assert:CPSegmentStyleRounded equals:[cell segmentStyle]];

    [cell setSegmentStyle:9];
    [self assert:CPSegmentStyleSeparated equals:[cell segmentStyle]];

    [cell setSegmentStyle:10];
    [self assert:CPSegmentStyleSeparated equals:[cell segmentStyle]];

    [self assertRaises:CPInternalInconsistencyException in:function() { [cell setSegmentStyle:-1]; }];
}

// MARK: - Value

- (void)testTheValueIsTheSelectedSegment
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:3];

    [self assert:-1 equals:[cell objectValue]];

    [cell setSelectedSegment:1];

    [self assert:1 equals:[cell objectValue]];
    [self assert:1 equals:[cell intValue]];
    [self assert:1 equals:[cell doubleValue]];
    [self assert:@"" equals:[cell stringValue]];
}

- (void)testSettingTheObjectValueSelectsASegment
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:3];

    [cell setObjectValue:2];
    [self assert:2 equals:[cell selectedSegment]];

    [cell setObjectValue:1.7];
    [self assert:1 equals:[cell selectedSegment]];

    [cell setStringValue:@"x"];
    [self assert:0 equals:[cell selectedSegment]];

    [cell setObjectValue:@"2"];
    [self assert:2 equals:[cell selectedSegment]];

    [cell setObjectValue:nil];
    [cell setObjectValue:-1];
    [cell setObjectValue:9];
    [self assert:2 equals:[cell selectedSegment]];
    [self assert:@"001" equals:[self flagsOf:cell]];
}

- (void)testTheNumericSettersSelectASegment
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:3];

    [cell setDoubleValue:1.6];
    [self assert:2 equals:[cell selectedSegment]];

    [cell setFloatValue:0.6];
    [self assert:1 equals:[cell selectedSegment]];

    [cell setIntValue:2];
    [self assert:2 equals:[cell selectedSegment]];

    [cell setIntegerValue:-1];
    [self assert:-1 equals:[cell selectedSegment]];
    [self assert:@"000" equals:[self flagsOf:cell]];

    [self assertRaises:CPRangeException in:function() { [cell setDoubleValue:2.9]; }];
    [self assertRaises:CPRangeException in:function() { [cell setFloatValue:2.7]; }];
    [self assertRaises:CPRangeException in:function() { [cell setIntegerValue:9]; }];
}

// MARK: - Segment settings

- (void)testAnInvalidIndexIsIgnoredBySegmentSettings
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:1];

    [cell setLabel:@"A" forSegment:0];
    [cell setLabel:@"B" forSegment:5];
    [cell setWidth:10 forSegment:-1];

    [self assert:@"A" equals:[cell labelForSegment:0]];
    [self assertNull:[cell labelForSegment:5]];
    [self assert:0 equals:[cell widthForSegment:-1]];
    [self assertFalse:[cell isEnabledForSegment:5]];
    [self assert:-1 equals:[cell tagForSegment:5]];
    [self assert:CPImageScaleNone equals:[cell imageScalingForSegment:5]];
    [self assertNull:[cell imageForSegment:5]];
    [self assertNull:[cell menuForSegment:5]];
    [self assertNull:[cell toolTipForSegment:5]];
    [self assert:1 equals:[cell segmentCount]];
}

- (void)testSegmentSettingsAreStoredAsGiven
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:2],
        menu = [[CPMenu alloc] initWithTitle:@"Menu"];

    [cell setWidth:-5 forSegment:0];
    [cell setImageScaling:99 forSegment:0];
    [cell setLabel:@"Label" forSegment:1];
    [cell setLabel:nil forSegment:0];
    [cell setMenu:menu forSegment:1];
    [cell setToolTip:@"Tip" forSegment:1];
    [cell setTag:42 forSegment:1];
    [cell setEnabled:NO forSegment:1];

    [self assert:-5 equals:[cell widthForSegment:0]];
    [self assert:99 equals:[cell imageScalingForSegment:0]];
    [self assertNull:[cell labelForSegment:0]];
    [self assert:@"Label" equals:[cell labelForSegment:1]];
    [self assert:menu same:[cell menuForSegment:1]];
    [self assert:@"Tip" equals:[cell toolTipForSegment:1]];
    [self assert:42 equals:[cell tagForSegment:1]];
    [self assertFalse:[cell isEnabledForSegment:1]];
}

- (void)testTheControlSettingsAreStored
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:1],
        color = [CPColor redColor];

    [cell _setAlignment:CPRightTextAlignment forSegment:0];
    [cell _setShowsMenuIndicator:YES forSegment:0];
    [cell _setSegmentDistribution:CPSegmentDistributionFillEqually];
    [cell _setSpringLoaded:YES];
    [cell _setSelectedSegmentBezelColor:color];
    [cell _setRole:CPSegmentedControlRoleTabs];
    [cell _setBorderShape:CPControlBorderShapeCapsule];

    [self assert:CPRightTextAlignment equals:[cell _alignmentForSegment:0]];
    [self assertTrue:[cell _showsMenuIndicatorForSegment:0]];
    [self assert:CPSegmentDistributionFillEqually equals:[cell _segmentDistribution]];
    [self assertTrue:[cell _isSpringLoaded]];
    [self assert:color same:[cell _selectedSegmentBezelColor]];
    [self assert:CPSegmentedControlRoleTabs equals:[cell _role]];
    [self assert:CPControlBorderShapeCapsule equals:[cell _borderShape]];
}

- (void)testAChangeToTheLookTellsTheControlView
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:2],
        view = [[_CPSegmentedCellTestView alloc] initWithFrame:CGRectMake(0.0, 0.0, 100.0, 24.0)];

    [cell setControlView:view];

    [cell setSelectedSegment:1];
    [self assert:1 equals:[view updates]];

    [cell setLabel:@"Label" forSegment:0];
    [self assert:2 equals:[view updates]];

    [cell setTag:3 forSegment:0];
    [cell setToolTip:@"Tip" forSegment:0];
    [self assert:2 equals:[view updates]];
}

// MARK: - Copying and coding

- (void)testACopyHasSegmentsOfItsOwn
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectOne count:2];

    [cell setLabel:@"A" forSegment:0];
    [cell setSelectedSegment:0];

    var copy = [cell copy];

    [copy setLabel:@"B" forSegment:0];
    [copy setSelectedSegment:1];
    [copy setSegmentCount:3];

    [self assert:@"A" equals:[cell labelForSegment:0]];
    [self assert:0 equals:[cell selectedSegment]];
    [self assert:2 equals:[cell segmentCount]];
    [self assert:@"B" equals:[copy labelForSegment:0]];
    [self assert:CPSegmentSwitchTrackingSelectOne equals:[copy trackingMode]];
}

- (void)testAnArchiveKeepsTheSegmentsAndSettings
{
    var cell = [self cellWithMode:CPSegmentSwitchTrackingSelectAny count:3];

    [cell setLabel:@"One" forSegment:0];
    [cell setWidth:40 forSegment:1];
    [cell setTag:5 forSegment:2];
    [cell setEnabled:NO forSegment:2];
    [cell setToolTip:@"Tip" forSegment:1];
    [cell setImageScaling:CPImageScaleProportionallyDown forSegment:1];
    [cell setSelected:YES forSegment:0];
    [cell setSelected:YES forSegment:2];
    [cell setSegmentStyle:CPSegmentStyleCapsule];
    [cell _setAlignment:CPLeftTextAlignment forSegment:1];
    [cell _setShowsMenuIndicator:YES forSegment:1];
    [cell _setSegmentDistribution:CPSegmentDistributionFit];
    [cell _setSpringLoaded:YES];
    [cell _setRole:CPSegmentedControlRoleValueSelection];
    [cell _setBorderShape:CPControlBorderShapeRoundedRectangle];

    var decoded = [self roundTrip:cell];

    [self assert:3 equals:[decoded segmentCount]];
    [self assert:@"One" equals:[decoded labelForSegment:0]];
    [self assertNull:[decoded labelForSegment:1]];
    [self assert:40 equals:[decoded widthForSegment:1]];
    [self assert:5 equals:[decoded tagForSegment:2]];
    [self assertFalse:[decoded isEnabledForSegment:2]];
    [self assertTrue:[decoded isEnabledForSegment:0]];
    [self assert:@"Tip" equals:[decoded toolTipForSegment:1]];
    [self assert:CPImageScaleProportionallyDown equals:[decoded imageScalingForSegment:1]];
    [self assert:CPImageScaleNone equals:[decoded imageScalingForSegment:0]];
    [self assert:@"101" equals:[self flagsOf:decoded]];
    [self assert:2 equals:[decoded selectedSegment]];
    [self assert:CPSegmentSwitchTrackingSelectAny equals:[decoded trackingMode]];
    [self assert:CPSegmentStyleCapsule equals:[decoded segmentStyle]];
    [self assert:CPLeftTextAlignment equals:[decoded _alignmentForSegment:1]];
    [self assert:CPCenterTextAlignment equals:[decoded _alignmentForSegment:0]];
    [self assertTrue:[decoded _showsMenuIndicatorForSegment:1]];
    [self assert:CPSegmentDistributionFit equals:[decoded _segmentDistribution]];
    [self assertTrue:[decoded _isSpringLoaded]];
    [self assert:CPSegmentedControlRoleValueSelection equals:[decoded _role]];
    [self assert:CPControlBorderShapeRoundedRectangle equals:[decoded _borderShape]];
}

@end

/*
    A view that counts the -updateCell: messages it receives.
*/
@implementation _CPSegmentedCellTestView : CPView
{
    int _updates;
}

- (int)updates
{
    return _updates;
}

- (void)updateCell:(CPCell)aCell
{
    _updates++;
}

@end
