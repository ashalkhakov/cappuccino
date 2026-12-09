/*
 * CPSegmentedCellTest.j
 * AppKit Tests
 *
 * Tests of CPSegmentedCell against the NSSegmentedCell and
 * NSSegmentedControl contract in canonical AppKit's headers.
 */

@import <AppKit/AppKit.j>

@implementation CPSegmentedCellTest : OJTestCase
{
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];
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

@end
