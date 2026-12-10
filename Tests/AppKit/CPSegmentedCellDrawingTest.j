/*
 * CPSegmentedCellDrawingTest.j
 * AppKit Tests
 *
 * Tests of CPSegmentedCell geometry and drawing. The test environment has
 * no DOM: the drawing elements are plain objects with the same style
 * properties, and text measures as zero, so a label adds one point to a
 * segment's fitting width.
 */

@import <AppKit/AppKit.j>

@class _CPSegmentedCellDrawingTestView

@implementation CPSegmentedCellDrawingTest : OJTestCase
{
    _CPSegmentedCellDrawingTestView view;
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];

    view = [[_CPSegmentedCellDrawingTestView alloc] initWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0)];

    [view setValue:CGInsetMake(0.0, 11.0, 0.0, 12.0) forThemeAttribute:@"content-inset"];
    [view setValue:CGInsetMakeZero() forThemeAttribute:@"bezel-inset"];
    [view setValue:1.0 forThemeAttribute:@"divider-thickness"];
    [view setValue:CGSizeMake(-1.0, 22.0) forThemeAttribute:@"min-size"];
    [view setValue:[CPColor blackColor] forThemeAttribute:@"text-color"];
    [view setValue:[CPColor whiteColor] forThemeAttribute:@"text-color" inState:CPThemeStateSelected];
    [view setValue:[CPColor redColor] forThemeAttribute:@"left-segment-bezel-color"];
    [view setValue:[CPColor greenColor] forThemeAttribute:@"center-segment-bezel-color"];
    [view setValue:[CPColor blueColor] forThemeAttribute:@"right-segment-bezel-color"];
    [view setValue:[CPColor yellowColor] forThemeAttribute:@"center-segment-bezel-color" inState:CPThemeStateSelected];
    [view setValue:[CPColor grayColor] forThemeAttribute:@"center-segment-bezel-color" inState:CPThemeStateDisabled];
}

- (CPImage)image
{
    return [[CPImage alloc] initWithContentsOfFile:@"cell.png" size:CGSizeMake(16.0, 16.0)];
}

- (CPSegmentedCell)cellWithWidths:(CPArray)someWidths
{
    var cell = [[CPSegmentedCell alloc] init];

    [cell setSegmentCount:someWidths.length];

    for (var i = 0; i < someWidths.length; i++)
        [cell setWidth:someWidths[i] forSegment:i];

    return cell;
}

- (JSObject)bezel:(CPInteger)anIndex of:(CPSegmentedCell)aCell
{
    return [view _cellDrawingElement:@"segment-bezel-" + anIndex forCell:aCell];
}

- (void)assertElement:(JSObject)anElement frame:(CGRect)aFrame
{
    [self assert:Math.round(CGRectGetMinX(aFrame)) + "px" equals:anElement.style.left];
    [self assert:Math.round(CGRectGetMinY(aFrame)) + "px" equals:anElement.style.top];
    [self assert:Math.round(CGRectGetWidth(aFrame)) + "px" equals:anElement.style.width];
    [self assert:Math.round(CGRectGetHeight(aFrame)) + "px" equals:anElement.style.height];
}

// MARK: - Geometry

- (void)testFixedWidthsOverlapByTheDividerThickness
{
    var cell = [self cellWithWidths:[40.0, 60.0, 35.0]];

    [cell _setSegmentDistribution:CPSegmentDistributionFit];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(0.0, 0.0, 40.0, 22.0)];
    [self assertElement:[self bezel:1 of:cell] frame:CGRectMake(39.0, 0.0, 60.0, 22.0)];
    [self assertElement:[self bezel:2 of:cell] frame:CGRectMake(98.0, 0.0, 35.0, 22.0)];
}

- (void)testAFittingWidthHoldsTheContentAndTheInset
{
    var cell = [self cellWithWidths:[0.0, 0.0, 0.0]];

    [cell setLabel:@"Label" forSegment:1];
    [cell setImage:[self image] forSegment:2];
    [cell _setSegmentDistribution:CPSegmentDistributionFit];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    /* No label: 4 points; a label that measures 0: 1 point; an image: 4 + 16. Each adds the inset, 23. */
    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(0.0, 0.0, 27.0, 22.0)];
    [self assertElement:[self bezel:1 of:cell] frame:CGRectMake(26.0, 0.0, 24.0, 22.0)];
    [self assertElement:[self bezel:2 of:cell] frame:CGRectMake(49.0, 0.0, 43.0, 22.0)];
}

- (void)testFillSharesTheExtraSpaceEqually
{
    var cell = [self cellWithWidths:[0.0, 0.0]];

    [cell _setSegmentDistribution:CPSegmentDistributionFill];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 200.0, 22.0) inView:view];

    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(0.0, 0.0, 101.0, 22.0)];
    [self assertElement:[self bezel:1 of:cell] frame:CGRectMake(100.0, 0.0, 100.0, 22.0)];
}

- (void)testFillEquallyGivesTheSegmentsWithoutAWidthOneWidth
{
    var cell = [self cellWithWidths:[50.0, 0.0, 0.0]];

    [cell setImage:[self image] forSegment:2];
    [cell _setSegmentDistribution:CPSegmentDistributionFillEqually];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 200.0, 22.0) inView:view];

    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(0.0, 0.0, 50.0, 22.0)];
    [self assertElement:[self bezel:1 of:cell] frame:CGRectMake(49.0, 0.0, 76.0, 22.0)];
    [self assertElement:[self bezel:2 of:cell] frame:CGRectMake(124.0, 0.0, 76.0, 22.0)];
}

- (void)testFillProportionallySharesTheExtraSpaceByFittingWidth
{
    var cell = [self cellWithWidths:[0.0, 0.0]];

    [cell setImage:[self image] forSegment:1];
    [cell _setSegmentDistribution:CPSegmentDistributionFillProportionally];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 200.0, 22.0) inView:view];

    /* Fitting widths 27 and 43 share 131 points in proportion: 27 + 50.5 and 43 + 80.5. */
    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(0.0, 0.0, 78.0, 22.0)];
    [self assertElement:[self bezel:1 of:cell] frame:CGRectMake(77.0, 0.0, 123.0, 22.0)];
}

- (void)testANarrowRowKeepsTheFittingWidths
{
    var cell = [self cellWithWidths:[0.0, 0.0]];

    [cell _setSegmentDistribution:CPSegmentDistributionFill];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 30.0, 22.0) inView:view];

    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(0.0, 0.0, 27.0, 22.0)];
    [self assertElement:[self bezel:1 of:cell] frame:CGRectMake(26.0, 0.0, 27.0, 22.0)];
}

- (void)testTheBezelInsetInsetsTheRow
{
    var cell = [self cellWithWidths:[40.0]];

    [view setValue:CGInsetMake(2.0, 0.0, 3.0, 5.0) forThemeAttribute:@"bezel-inset"];
    [cell drawWithFrame:CGRectMake(10.0, 0.0, 100.0, 22.0) inView:view];

    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(15.0, 2.0, 40.0, 17.0)];
}

- (void)testTheCellSizeHoldsEverySegment
{
    var cell = [self cellWithWidths:[40.0, 0.0, 35.0]];

    [cell setControlView:view];

    var size = [cell cellSize];

    /* 40 + 27 + 35, less two overlaps of 1 point. */
    [self assert:100 equals:size.width];
    [self assert:22 equals:size.height];
    [self assertTrue:CGSizeEqualToSize(size, [cell cellSizeForBounds:CGRectMake(0.0, 0.0, 10.0, 10.0)])];
}

// MARK: - Bezels

- (void)testEachPositionTakesItsBezelColour
{
    var cell = [self cellWithWidths:[40.0, 40.0, 40.0]];

    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:[[CPColor redColor] cssString] equals:[self bezel:0 of:cell].style.background];
    [self assert:[[CPColor greenColor] cssString] equals:[self bezel:1 of:cell].style.background];
    [self assert:[[CPColor blueColor] cssString] equals:[self bezel:2 of:cell].style.background];
}

- (void)testASingleSegmentTakesTheLeftBezelColour
{
    var cell = [self cellWithWidths:[40.0]];

    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:[[CPColor redColor] cssString] equals:[self bezel:0 of:cell].style.background];
}

- (void)testASelectedSegmentTakesItsOwnBezelAndGoesAbove
{
    var cell = [self cellWithWidths:[40.0, 40.0, 40.0]];

    [cell setSelectedSegment:1];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:[[CPColor yellowColor] cssString] equals:[self bezel:1 of:cell].style.background];
    [self assert:@"1" equals:[self bezel:1 of:cell].style.zIndex];
    [self assert:@"0" equals:[self bezel:0 of:cell].style.zIndex];
}

- (void)testADisabledSegmentTakesTheDisabledBezel
{
    var cell = [self cellWithWidths:[40.0, 40.0, 40.0]];

    [cell setEnabled:NO forSegment:1];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:[[CPColor grayColor] cssString] equals:[self bezel:1 of:cell].style.background];
}

- (void)testRemovedSegmentsAreHidden
{
    var cell = [self cellWithWidths:[40.0, 40.0, 40.0]];

    [cell setImage:[self image] forSegment:2];
    [cell setLabel:@"Two" forSegment:2];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [cell setSegmentCount:1];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:@"none" equals:[self bezel:1 of:cell].style.display];
    [self assert:@"none" equals:[self bezel:2 of:cell].style.display];
    [self assert:@"none" equals:[view _cellDrawingElement:@"segment-label-2" forCell:cell].style.display];
    [self assert:@"none" equals:[view _cellDrawingElement:@"segment-image-2" forCell:cell].style.display];
    [self assert:@"" equals:[self bezel:0 of:cell].style.display];
}

// MARK: - Content

- (void)testALabelTakesTheTextColourOfItsSegment
{
    var cell = [self cellWithWidths:[60.0, 60.0]];

    [cell setLabel:@"One" forSegment:0];
    [cell setLabel:@"Two" forSegment:1];
    [cell setSelectedSegment:1];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    var first = [view _cellDrawingElement:@"segment-label-0" forCell:cell],
        second = [view _cellDrawingElement:@"segment-label-1" forCell:cell];

    [self assert:@"One" equals:first.textContent];
    [self assert:[[CPColor blackColor] cssString] equals:first.style.color];
    [self assert:[[CPColor whiteColor] cssString] equals:second.style.color];
    [self assert:@"2" equals:first.style.zIndex];
}

- (void)testAnImageOnlySegmentCentresItsImage
{
    var cell = [self cellWithWidths:[60.0]],
        image = [self image];

    [cell setImage:image forSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    var element = [view _cellDrawingElement:@"segment-image-0" forCell:cell];

    /* Content frame: 12 to 49 across (left inset 12, right 11), 0 to 22 down; the image is 16 by 16. */
    [self assert:@"IMG" equals:element.tagName];
    [self assert:[image filename] equals:element.src];
    [self assertElement:element frame:CGRectMake(22.5, 3.0, 16.0, 16.0)];
    [self assertNull:[view _cellDrawingElement:@"segment-label-0" forCell:cell]];
}

- (void)testTheAlignmentPlacesTheContent
{
    var cell = [self cellWithWidths:[60.0]];

    [cell setImage:[self image] forSegment:0];
    [cell _setAlignment:CPLeftTextAlignment forSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:@"12px" equals:[view _cellDrawingElement:@"segment-image-0" forCell:cell].style.left];

    [cell _setAlignment:CPRightTextAlignment forSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:@"33px" equals:[view _cellDrawingElement:@"segment-image-0" forCell:cell].style.left];
}

- (void)testAnImageBesideALabelComesFirst
{
    var cell = [self cellWithWidths:[80.0]];

    [cell setImage:[self image] forSegment:0];
    [cell setLabel:@"Label" forSegment:0];
    [cell _setAlignment:CPLeftTextAlignment forSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    var image = [view _cellDrawingElement:@"segment-image-0" forCell:cell],
        label = [view _cellDrawingElement:@"segment-label-0" forCell:cell];

    /* Image at the content's left edge, 12; then 16 points of image and 3 of space; then the label. */
    [self assert:@"12px" equals:image.style.left];
    [self assert:@"31px" equals:label.style.left];
}

- (void)testACSSBasedImageIsDrawn
{
    var cell = [self cellWithWidths:[60.0]],
        image = [CPImage imageWithCSSDictionary:@{ @"background-color": @"red" } size:CGSizeMake(16.0, 16.0)];

    [cell setImage:image forSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    var element = [view _cellDrawingElement:@"segment-image-0-css" forCell:cell];

    [self assert:@"DIV" equals:element.tagName];
    [self assert:@"red" equals:element.style["background-color"]];
    [self assertNull:[view _cellDrawingElement:@"segment-image-0" forCell:cell]];
}

// MARK: - Menu indicator

- (CPImage)indicatorImage:(CPString)aColor
{
    return [CPImage imageWithCSSDictionary:@{ @"background-color": aColor } size:CGSizeMake(9.0, 6.0)];
}

- (void)testTheMenuIndicatorWidensItsSegmentWithOrWithoutAMenu
{
    var cell = [self cellWithWidths:[0.0, 0.0]];

    [view setValue:13.0 forThemeAttribute:@"menu-indicator-width"];
    [cell _setSegmentDistribution:CPSegmentDistributionFit];
    [cell _setShowsMenuIndicator:YES forSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    /* No label: 4 points, the inset 23 and the indicator 13; the second segment has no indicator. */
    [self assertElement:[self bezel:0 of:cell] frame:CGRectMake(0.0, 0.0, 40.0, 22.0)];
    [self assertElement:[self bezel:1 of:cell] frame:CGRectMake(39.0, 0.0, 27.0, 22.0)];
    [cell setControlView:view];
    [self assert:66 equals:[cell cellSize].width];
}

- (void)testTheMenuIndicatorIsDrawnAtTheRightOfTheContent
{
    var cell = [self cellWithWidths:[80.0]];

    [view setValue:13.0 forThemeAttribute:@"menu-indicator-width"];
    [view setValue:[self indicatorImage:@"red"] forThemeAttribute:@"menu-indicator-image"];
    [cell setLabel:@"Label" forSegment:0];
    [cell _setAlignment:CPRightTextAlignment forSegment:0];
    [cell _setShowsMenuIndicator:YES forSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    var indicator = [view _cellDrawingElement:@"segment-menu-indicator-0-css" forCell:cell],
        label = [view _cellDrawingElement:@"segment-label-0" forCell:cell];

    /* Content 12 to 69 across; the indicator takes 56 to 69 and centres its 9 by 6 image there. */
    [self assert:@"DIV" equals:indicator.tagName];
    [self assert:@"red" equals:indicator.style["background-color"]];
    [self assertElement:indicator frame:CGRectMake(58.0, 8.0, 9.0, 6.0)];

    /* A right-aligned label ends where the indicator begins. */
    [self assert:56 equals:parseFloat(label.style.left) + parseFloat(label.style.width)];
}

- (void)testTheMenuIndicatorTakesTheStateOfItsSegment
{
    var cell = [self cellWithWidths:[80.0]];

    [view setValue:13.0 forThemeAttribute:@"menu-indicator-width"];
    [view setValue:[self indicatorImage:@"red"] forThemeAttribute:@"menu-indicator-image"];
    [view setValue:[self indicatorImage:@"blue"] forThemeAttribute:@"menu-indicator-image" inState:CPThemeStateSelected];
    [cell _setShowsMenuIndicator:YES forSegment:0];
    [cell setSelectedSegment:0];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:@"blue" equals:[view _cellDrawingElement:@"segment-menu-indicator-0-css" forCell:cell].style["background-color"]];
}

- (void)testATurnedOffMenuIndicatorIsHidden
{
    var cell = [self cellWithWidths:[80.0, 80.0]];

    [view setValue:13.0 forThemeAttribute:@"menu-indicator-width"];
    [view setValue:[self indicatorImage:@"red"] forThemeAttribute:@"menu-indicator-image"];
    [cell _setShowsMenuIndicator:YES forSegment:0];
    [cell _setShowsMenuIndicator:YES forSegment:1];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [cell _setShowsMenuIndicator:NO forSegment:0];
    [cell setSegmentCount:1];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 300.0, 22.0) inView:view];

    [self assert:@"none" equals:[view _cellDrawingElement:@"segment-menu-indicator-0-css" forCell:cell].style.display];
    [self assert:@"none" equals:[view _cellDrawingElement:@"segment-menu-indicator-1-css" forCell:cell].style.display];
}

// MARK: - Interior background style

- (void)testASelectedSegmentInTheKeyWindowIsEmphasized
{
    var cell = [self cellWithWidths:[40.0, 40.0]];

    [cell setControlView:view];
    [cell setSelectedSegment:0];

    [self assert:CPBackgroundStyleNormal equals:[cell interiorBackgroundStyleForSegment:0]];

    [view setThemeState:CPThemeStateKeyWindow];

    [self assert:CPBackgroundStyleEmphasized equals:[cell interiorBackgroundStyleForSegment:0]];
    [self assert:CPBackgroundStyleNormal equals:[cell interiorBackgroundStyleForSegment:1]];

    [cell setEnabled:NO forSegment:0];
    [self assert:CPBackgroundStyleNormal equals:[cell interiorBackgroundStyleForSegment:0]];
}

@end

/*
    A view with the theme attributes of CPSegmentedControl that the cell
    reads.
*/
@implementation _CPSegmentedCellDrawingTestView : CPView
{
}

+ (CPString)defaultThemeClass
{
    return @"segmented-cell-drawing-test-view";
}

+ (CPDictionary)themeAttributes
{
    return @{
        @"font": [CPNull null],
        @"text-color": [CPNull null],
        @"text-shadow-color": [CPNull null],
        @"text-shadow-offset": [CPNull null],
        @"line-break-mode": [CPNull null],
        @"vertical-alignment": [CPNull null],
        @"image-position": CPImageLeft,
        @"bezel-inset": [CPNull null],
        @"content-inset": [CPNull null],
        @"min-size": [CPNull null],
        @"left-segment-bezel-color": [CPNull null],
        @"right-segment-bezel-color": [CPNull null],
        @"center-segment-bezel-color": [CPNull null],
        @"divider-thickness": [CPNull null],
        @"menu-indicator-image": [CPNull null],
        @"menu-indicator-width": [CPNull null]
    };
}

@end
