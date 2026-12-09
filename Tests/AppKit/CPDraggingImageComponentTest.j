/*
 * CPDraggingImageComponentTest.j
 * AppKit Tests
 *
 * Tests of CPDraggingImageComponent against the NSDraggingImageComponent
 * contract in Apple's header.
 */

@import <AppKit/AppKit.j>

@class _CPDraggingImageComponentTestSubclass

@implementation CPDraggingImageComponentTest : OJTestCase
{
}

- (void)assertRect:(CGRect)aRect equals:(CGRect)anotherRect
{
    [self assertTrue:CGRectEqualToRect(aRect, anotherRect) message:@"expected " + CPStringFromRect(aRect) + " but got " + CPStringFromRect(anotherRect)];
}

// MARK: - Keys

- (void)testTheKeysHaveTheValuesOfAppKit
{
    [self assert:@"icon" equals:CPDraggingImageComponentIconKey];
    [self assert:@"label" equals:CPDraggingImageComponentLabelKey];
}

// MARK: - Initialization

- (void)testInitWithKeyGivesTheKeyNoContentsAndAZeroFrame
{
    var component = [[CPDraggingImageComponent alloc] initWithKey:CPDraggingImageComponentIconKey];

    [self assert:CPDraggingImageComponentIconKey equals:[component key]];
    [self assertNull:[component contents]];
    [self assertRect:CGRectMakeZero() equals:[component frame]];
}

- (void)testDraggingImageComponentWithKeyGivesAnInitializedComponent
{
    var component = [CPDraggingImageComponent draggingImageComponentWithKey:CPDraggingImageComponentLabelKey];

    [self assertTrue:[component isKindOfClass:[CPDraggingImageComponent class]]];
    [self assert:CPDraggingImageComponentLabelKey equals:[component key]];
    [self assertNull:[component contents]];
    [self assertRect:CGRectMakeZero() equals:[component frame]];
}

- (void)testTheFactoryMethodMakesAnInstanceOfASubclass
{
    var component = [_CPDraggingImageComponentTestSubclass draggingImageComponentWithKey:@"custom"];

    [self assertTrue:[component isKindOfClass:[_CPDraggingImageComponentTestSubclass class]]];
    [self assert:@"custom" equals:[component key]];
}

- (void)testANilKeyIsAccepted
{
    var component = [CPDraggingImageComponent draggingImageComponentWithKey:nil];

    [self assertNull:[component key]];
}

- (void)testInitIsUnavailable
{
    var raised = nil;

    try
    {
        [[CPDraggingImageComponent alloc] init];
    }
    catch (anException)
    {
        raised = anException;
    }

    [self assertNotNull:raised message:@"expected CPInvalidArgumentException"];
    [self assert:CPInvalidArgumentException equals:[raised name]];
}

// MARK: - Properties

- (void)testSettingTheKey
{
    var component = [CPDraggingImageComponent draggingImageComponentWithKey:CPDraggingImageComponentIconKey];

    [component setKey:@"badge"];
    [self assert:@"badge" equals:[component key]];

    [component setKey:nil];
    [self assertNull:[component key]];
}

- (void)testTheContentsAreKeptNotCopied
{
    var component = [CPDraggingImageComponent draggingImageComponentWithKey:CPDraggingImageComponentIconKey],
        image = [[CPImage alloc] initWithContentsOfFile:@"icon.png" size:CGSizeMake(16.0, 16.0)],
        view = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 16.0, 16.0)];

    [component setContents:image];
    [self assert:image same:[component contents]];

    [component setContents:view];
    [self assert:view same:[component contents]];

    [component setContents:nil];
    [self assertNull:[component contents]];
}

- (void)testTheFrameIsAValue
{
    var component = [CPDraggingImageComponent draggingImageComponentWithKey:CPDraggingImageComponentIconKey],
        frame = CGRectMake(2.0, 3.0, 16.0, 16.0);

    [component setFrame:frame];
    [self assertRect:CGRectMake(2.0, 3.0, 16.0, 16.0) equals:[component frame]];

    frame.origin.x = 50.0;
    [self assertRect:CGRectMake(2.0, 3.0, 16.0, 16.0) equals:[component frame]];

    var returned = [component frame];

    returned.size.width = 99.0;
    [self assertRect:CGRectMake(2.0, 3.0, 16.0, 16.0) equals:[component frame]];
}

// MARK: - Description

- (void)testTheDescriptionGivesTheKeyFrameAndContents
{
    var component = [CPDraggingImageComponent draggingImageComponentWithKey:CPDraggingImageComponentLabelKey];

    [component setFrame:CGRectMake(1.0, 2.0, 3.0, 4.0)];

    var description = [component description];

    [self assertTrue:description.indexOf("<CPDraggingImageComponent 0x") === 0 message:description];
    [self assertTrue:description.indexOf(" key:label frame:{{1, 2}, {3, 4}} contents:nil") > 0 message:description];
}

- (void)testTheDescriptionOfANilKey
{
    var component = [CPDraggingImageComponent draggingImageComponentWithKey:nil];

    [self assertTrue:[component description].indexOf(" key:nil ") > 0 message:[component description]];
}

@end

/*
    A subclass, to check that the factory method uses the receiver.
*/
@implementation _CPDraggingImageComponentTestSubclass : CPDraggingImageComponent
{
}

@end
