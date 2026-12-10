/*
 * CPPathCellDrawingTest.j
 * AppKit Tests
 *
 * Tests of the path cell's geometry and drawing. The truncation follows
 * canonical AppKit's (macOS 27.3, by probe): five components of natural
 * widths 101, 51, 58, 85 and 60 give the rectangles the probe measured at
 * each width. The test environment has no DOM and measures text as zero,
 * so a test cell gives the components those widths.
 */

@import <AppKit/AppKit.j>

@class _CPPathCellFixedWidthsTestCell

@implementation CPPathCellDrawingTest : OJTestCase
{
    CPPathControl   control;
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];

    control = [[CPPathControl alloc] initWithFrame:CGRectMake(0.0, 0.0, 400.0, 22.0)];

    [control setValue:CGInsetMake(0.0, 4.0, 0.0, 4.0) forThemeAttribute:@"component-inset"];
    [control setValue:7.0 forThemeAttribute:@"separator-width"];
    [control setValue:31.0 forThemeAttribute:@"minimum-component-width"];
    [control setValue:CGSizeMake(16.0, 16.0) forThemeAttribute:@"image-size"];
    [control setValue:4.0 forThemeAttribute:@"image-title-spacing"];
    [control setValue:CGSizeMake(-1.0, 22.0) forThemeAttribute:@"min-size"];
}

- (_CPPathCellFixedWidthsTestCell)fiveComponentCell
{
    var cell = [[_CPPathCellFixedWidthsTestCell alloc] init];

    [cell setObjectValue:@"Macintosh HD/Users/Shared/Documents/Projects"];
    [cell setFixedWidths:[101.0, 51.0, 58.0, 85.0, 60.0]];
    [control setCell:cell];

    return cell;
}

- (CPArray)rectsOf:(CPPathCell)aCell inWidth:(float)aWidth
{
    var frame = CGRectMake(0.0, 0.0, aWidth, 22.0);

    return [aCell pathComponentCells].map(function(aComponent)
    {
        return [aCell rectOfPathComponentCell:aComponent withFrame:frame inView:control];
    });
}

- (void)assertWidths:(CPArray)someWidths of:(CPArray)someRects
{
    [self assert:someWidths equals:someRects.map(function(aRect) { return CGRectGetWidth(aRect); })];
}

// MARK: - Truncation, as canonical AppKit's

- (void)testEveryComponentKeepsItsWidthWhenThereIsRoom
{
    var rects = [self rectsOf:[self fiveComponentCell] inWidth:800.0];

    [self assertWidths:[101, 51, 58, 85, 60] of:rects];
    [self assert:[0, 101, 152, 210, 295] equals:rects.map(function(aRect) { return CGRectGetMinX(aRect); })];
}

- (void)testTheMiddleComponentsShrinkFirstThenTheFirst
{
    [self assertWidths:[93, 31, 31, 85, 60] of:[self rectsOf:[self fiveComponentCell] inWidth:300.0]];
}

- (void)testTheComponentBeforeTheLastShrinksAfterTheFirst
{
    [self assertWidths:[31, 31, 31, 47, 60] of:[self rectsOf:[self fiveComponentCell] inWidth:200.0]];
}

- (void)testTheLastComponentIsDroppedWhenNothingElseFits
{
    var rects = [self rectsOf:[self fiveComponentCell] inWidth:120.0];

    [self assertWidths:[31, 31, 31, 27, 0] of:rects];
    [self assertTrue:CGRectIsEmpty(rects[4])];
}

- (void)testHitTestingFollowsTheShrunkenComponents
{
    var cell = [self fiveComponentCell],
        frame = CGRectMake(0.0, 0.0, 120.0, 22.0),
        components = [cell pathComponentCells];

    [self assert:components[0] same:[cell pathComponentCellAtPoint:CGPointMake(5.0, 10.0) withFrame:frame inView:control]];
    [self assert:components[3] same:[cell pathComponentCellAtPoint:CGPointMake(115.0, 10.0) withFrame:frame inView:control]];
    [self assertNull:[cell pathComponentCellAtPoint:CGPointMake(5.0, 40.0) withFrame:frame inView:control]];
}

- (void)testAnUnknownCellHasNoRectangle
{
    var cell = [self fiveComponentCell];

    [self assertTrue:CGRectIsEmpty([cell rectOfPathComponentCell:[[CPPathComponentCell alloc] init] withFrame:CGRectMake(0.0, 0.0, 800.0, 22.0) inView:control])];
}

- (void)testThePopUpStyleLaysOutTheLastComponentOnly
{
    var cell = [self fiveComponentCell];

    [cell setPathStyle:CPPathStylePopUp];

    var rects = [self rectsOf:cell inWidth:300.0];

    [self assertWidths:[0, 0, 0, 0, 60] of:rects];
    [self assert:0 equals:CGRectGetMinX(rects[4])];
}

// MARK: - Natural widths and size

- (void)testANaturalWidthHoldsTheInsetTheImageAndTheSeparator
{
    var cell = [control cell],
        image = [[CPImage alloc] initWithContentsOfFile:@"cell.png" size:CGSizeMake(16.0, 16.0)],
        withImage = [[CPPathComponentCell alloc] initTextCell:@""],
        plain = [[CPPathComponentCell alloc] initTextCell:@""];

    [withImage setImage:image];

    /* Text measures zero here: the inset is 8, the image 16, the separator 7. */
    [self assert:15 equals:[cell _naturalWidthOfComponentCell:plain isLast:NO inView:control]];
    [self assert:8 equals:[cell _naturalWidthOfComponentCell:plain isLast:YES inView:control]];
    [self assert:24 equals:[cell _naturalWidthOfComponentCell:withImage isLast:YES inView:control]];
}

- (void)testTheCellSizeAddsTheNaturalWidthsAtTheThemesHeight
{
    [control setObjectValue:@"a/b/c"];

    var size = [[control cell] cellSize];

    /* Each title measures zero here and gets its one extra point. */
    [self assert:16 + 16 + 9 equals:size.width];
    [self assert:22 equals:size.height];
}

- (void)testSizeToFitTakesTheCellSize
{
    [control setObjectValue:@"a/b/c"];
    [control sizeToFit];

    [self assert:41 equals:CGRectGetWidth([control frame])];
    [self assert:22 equals:CGRectGetHeight([control frame])];
}

// MARK: - Drawing

- (void)testSeparatorsFollowEveryComponentButTheLast
{
    var cell = [control cell];

    [control setValue:[CPImage imageWithCSSDictionary:@{ @"background-color": @"gray" } size:CGSizeMake(12.0, 12.0)] forThemeAttribute:@"separator-image"];
    [control setObjectValue:@"a/b/c"];
    [cell drawWithFrame:[control bounds] inView:control];

    [self assert:@"" equals:[control _cellDrawingElement:@"separator-0-css" forCell:cell].style.display];
    [self assert:@"" equals:[control _cellDrawingElement:@"separator-1-css" forCell:cell].style.display];
    [self assertNull:[control _cellDrawingElement:@"separator-2-css" forCell:cell]];
}

- (void)testFewerComponentsHideTheExtraSeparators
{
    var cell = [control cell];

    [control setValue:[CPImage imageWithCSSDictionary:@{ @"background-color": @"gray" } size:CGSizeMake(12.0, 12.0)] forThemeAttribute:@"separator-image"];
    [control setObjectValue:@"a/b/c"];
    [cell drawWithFrame:[control bounds] inView:control];
    [control setObjectValue:@"a"];
    [cell drawWithFrame:[control bounds] inView:control];

    [self assert:@"none" equals:[control _cellDrawingElement:@"separator-0-css" forCell:cell].style.display];
    [self assert:@"none" equals:[control _cellDrawingElement:@"separator-1-css" forCell:cell].style.display];
}

- (CPPathCell)twoWideComponentCell
{
    var cell = [[_CPPathCellFixedWidthsTestCell alloc] init];

    [cell setObjectValue:@"a/b"];
    [cell setFixedWidths:[60.0, 60.0]];
    [control setCell:cell];

    return cell;
}

- (void)testEachComponentDrawsItsTitle
{
    var cell = [self twoWideComponentCell];

    [cell drawWithFrame:[control bounds] inView:control];

    var components = [cell pathComponentCells];

    [self assert:@"a" equals:[control _cellDrawingElement:@"title" forCell:components[0]].textContent];
    [self assert:@"b" equals:[control _cellDrawingElement:@"title" forCell:components[1]].textContent];
}

- (void)testAnEmptyPathDrawsThePlaceholderInThePlaceholderColour
{
    var cell = [control cell];

    [control setPlaceholderString:@"No path"];
    [cell drawWithFrame:[control bounds] inView:control];

    var title = [control _cellDrawingElement:@"title" forCell:cell];

    [self assert:@"No path" equals:title.textContent];
    [self assert:[[CPColor placeholderTextColor] cssString] equals:title.style.color];
}

- (void)testABackgroundColourFillsTheFrame
{
    var cell = [control cell];

    [control setBackgroundColor:[CPColor redColor]];
    [cell drawWithFrame:[control bounds] inView:control];

    var background = [control _cellDrawingElement:@"background" forCell:cell];

    [self assert:@"400px" equals:background.style.width];
    [self assert:[[CPColor redColor] cssString] equals:background.style.background];
}

- (void)testAReplacedComponentTakesItsDrawingAway
{
    var cell = [self twoWideComponentCell];

    [cell drawWithFrame:[control bounds] inView:control];

    var old = [cell pathComponentCells][0];

    [self assertNotNull:[control _cellDrawingElement:@"title" forCell:old]];

    [cell setObjectValue:@"c"];

    [self assertNull:[control _cellDrawingElement:@"title" forCell:old]];
}

// MARK: - State passed to the components

- (void)testTheComponentsTakeTheEnabledState
{
    [control setObjectValue:@"a/b"];
    [control setEnabled:NO];

    [self assertFalse:[[control pathComponentCells][0] isEnabled]];

    [control setObjectValue:@"c"];

    [self assertFalse:[[control pathComponentCells][0] isEnabled]];
}

- (void)testAComponentTruncatesItsTitleOnOneLine
{
    var component = [[CPPathComponentCell alloc] init];

    [self assert:CPLineBreakByTruncatingTail equals:[component lineBreakMode]];
    [self assertTrue:[component usesSingleLineMode]];
}

@end

/*
    A path cell whose components have fixed natural widths, the probe's.
*/
@implementation _CPPathCellFixedWidthsTestCell : CPPathCell
{
    CPArray _fixedWidths @accessors(property=fixedWidths);
}

- (float)_naturalWidthOfComponentCell:(CPPathComponentCell)aCell isLast:(BOOL)isLast inView:(CPView)aView
{
    var index = [[self pathComponentCells] indexOfObjectIdenticalTo:aCell];

    return (_fixedWidths && index !== CPNotFound) ? _fixedWidths[index] : [super _naturalWidthOfComponentCell:aCell isLast:isLast inView:aView];
}

@end
