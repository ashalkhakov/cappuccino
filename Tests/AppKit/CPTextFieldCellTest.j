/*
 * CPTextFieldCellTest.j
 * AppKit Tests
 *
 * Tests of CPTextFieldCell: its defaults, which follow canonical AppKit's
 * NSTextFieldCell (macOS 27.3), its placeholder, colours, drawing, field
 * editor set-up, copying and coding. The test environment has no DOM: the
 * drawing elements are plain objects with the same style properties.
 */

@import <AppKit/AppKit.j>

@class _CPTextFieldCellTestEditor

@implementation CPTextFieldCellTest : OJTestCase
{
    CPView  view;
}

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];

    view = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 200.0, 40.0)];
}

- (JSObject)element:(CPString)aName of:(CPCell)aCell
{
    return [view _cellDrawingElement:aName forCell:aCell];
}

// MARK: - Initializing

- (void)testInitMakesATextCellWithTheValueField
{
    var cell = [[CPTextFieldCell alloc] init];

    [self assert:CPTextCellType equals:[cell type]];
    [self assert:@"Field" equals:[cell stringValue]];
}

- (void)testInitTextCellKeepsItsString
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [self assert:CPTextCellType equals:[cell type]];
    [self assert:@"Text" equals:[cell stringValue]];
}

- (void)testInitImageCellStillMakesATextCell
{
    var cell = [[CPTextFieldCell alloc] initImageCell:[[CPImage alloc] init]];

    [self assert:CPTextCellType equals:[cell type]];
    [self assertNull:[cell image]];
}

- (void)testTheDefaultsAreCanonicalAppKits
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [self assert:[CPColor controlTextColor] equals:[cell textColor]];
    [self assert:[CPColor textBackgroundColor] equals:[cell backgroundColor]];
    [self assertFalse:[cell drawsBackground]];
    [self assert:CPTextFieldSquareBezel equals:[cell bezelStyle]];
    [self assertFalse:[cell isBezeled]];
    [self assertFalse:[cell isEditable]];
    [self assertFalse:[cell isSelectable]];
    [self assertNull:[cell placeholderString]];
    [self assertNull:[cell placeholderAttributedString]];
    [self assertNull:[cell allowedInputSourceLocales]];
    [self assertFalse:[cell isOpaque]];
}

// MARK: - Attributes

- (void)testTheCellIsNeverOpaque
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [cell setBackgroundColor:[CPColor redColor]];
    [cell setDrawsBackground:YES];

    [self assertFalse:[cell isOpaque]];
}

- (void)testABezelStyleDoesNotMakeTheCellBezeled
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [cell setBezelStyle:CPTextFieldRoundedBezel];

    [self assert:CPTextFieldRoundedBezel equals:[cell bezelStyle]];
    [self assertFalse:[cell isBezeled]];
}

- (void)testTheTextColourCanBeCleared
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [cell setTextColor:nil];

    [self assertNull:[cell textColor]];
}

- (void)testEachPlaceholderClearsTheOther
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@""];

    [cell setPlaceholderString:@"Plain"];
    [cell setPlaceholderAttributedString:[[CPAttributedString alloc] initWithString:@"Attributed"]];

    [self assertNull:[cell placeholderString]];
    [self assert:@"Attributed" equals:[[cell placeholderAttributedString] string]];

    [cell setPlaceholderString:@"Plain again"];

    [self assert:@"Plain again" equals:[cell placeholderString]];
    [self assertNull:[cell placeholderAttributedString]];
}

- (void)testTheInputSourceLocalesAreCopied
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"],
        locales = [@"en"];

    [cell setAllowedInputSourceLocales:locales];
    locales.push(@"fr");

    [self assert:[@"en"] equals:[cell allowedInputSourceLocales]];
}

// MARK: - Drawing

- (void)testAnEmptyCellDrawsItsPlaceholderInThePlaceholderColour
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@""];

    [cell setPlaceholderString:@"Search"];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0) inView:view];

    var title = [self element:@"title" of:cell];

    [self assert:@"Search" equals:title.textContent];
    [self assert:[[CPColor placeholderTextColor] cssString] equals:title.style.color];
}

- (void)testAValueReplacesThePlaceholder
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@""];

    [cell setPlaceholderString:@"Search"];
    [cell setStringValue:@"Found"];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0) inView:view];

    var title = [self element:@"title" of:cell];

    [self assert:@"Found" equals:title.textContent];
    [self assert:[[CPColor controlTextColor] cssString] equals:title.style.color];
}

- (void)testAnAttributedPlaceholderDrawsItsCharacters
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@""];

    [cell setPlaceholderAttributedString:[[CPAttributedString alloc] initWithString:@"Attributed"]];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0) inView:view];

    [self assert:@"Attributed" equals:[self element:@"title" of:cell].textContent];
}

- (void)testAnEnabledCellDrawsItsTextColour
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [cell setTextColor:[CPColor blueColor]];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0) inView:view];

    [self assert:[[CPColor blueColor] cssString] equals:[self element:@"title" of:cell].style.color];
}

- (void)testADisabledCellDrawsTheDisabledColour
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [cell setTextColor:[CPColor blueColor]];
    [cell setEnabled:NO];
    [cell drawWithFrame:CGRectMake(0.0, 0.0, 100.0, 20.0) inView:view];

    [self assert:[[CPColor disabledControlTextColor] cssString] equals:[self element:@"title" of:cell].style.color];
}

- (void)testTheBackgroundIsDrawnOnlyWhenAsked
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"],
        frame = CGRectMake(10.0, 5.0, 100.0, 20.0);

    [cell setBackgroundColor:[CPColor redColor]];
    [cell drawWithFrame:frame inView:view];

    var background = [self element:@"background" of:cell];

    [self assert:@"none" equals:background.style.display];

    [cell setDrawsBackground:YES];
    [cell drawWithFrame:frame inView:view];

    [self assert:@"" equals:background.style.display];
    [self assert:@"10px" equals:background.style.left];
    [self assert:@"100px" equals:background.style.width];
    [self assert:[[CPColor redColor] cssString] equals:background.style.background];
}

// MARK: - Field editor

- (void)testTheFieldEditorGetsTheTextColourAndNoBackground
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"],
        editor = [[_CPTextFieldCellTestEditor alloc] initWithFrame:CGRectMakeZero()];

    [cell setTextColor:[CPColor blueColor]];
    [cell setBackgroundColor:[CPColor yellowColor]];
    [cell setDrawsBackground:YES];
    [cell setEnabled:NO];

    [self assert:editor same:[cell setUpFieldEditorAttributes:editor]];
    [self assert:[CPColor blueColor] equals:[editor textColor]];
    [self assertFalse:[editor drawsBackground]];
}

// MARK: - Copying and coding

- (void)testACopyKeepsTheSettings
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@""];

    [cell setPlaceholderString:@"Placeholder"];
    [cell setBezelStyle:CPTextFieldRoundedBezel];
    [cell setDrawsBackground:YES];
    [cell setAllowedInputSourceLocales:[@"en"]];

    var copy = [cell copy];

    [self assert:@"Placeholder" equals:[copy placeholderString]];
    [self assert:CPTextFieldRoundedBezel equals:[copy bezelStyle]];
    [self assertTrue:[copy drawsBackground]];
    [self assert:[@"en"] equals:[copy allowedInputSourceLocales]];
}

- (void)testCodingKeepsTheSettings
{
    var cell = [[CPTextFieldCell alloc] initTextCell:@"Text"];

    [cell setTextColor:[CPColor blueColor]];
    [cell setBackgroundColor:[CPColor yellowColor]];
    [cell setDrawsBackground:YES];
    [cell setBezelStyle:CPTextFieldRoundedBezel];
    [cell setPlaceholderString:@"Placeholder"];

    var decoded = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:cell]];

    [self assert:@"Text" equals:[decoded stringValue]];
    [self assert:[[CPColor blueColor] cssString] equals:[[decoded textColor] cssString]];
    [self assert:[[CPColor yellowColor] cssString] equals:[[decoded backgroundColor] cssString]];
    [self assertTrue:[decoded drawsBackground]];
    [self assert:CPTextFieldRoundedBezel equals:[decoded bezelStyle]];
    [self assert:@"Placeholder" equals:[decoded placeholderString]];
}

@end

/*
    A field editor that records the attributes the cell sets.
*/
@implementation _CPTextFieldCellTestEditor : CPText
{
    CPColor _editorTextColor        @accessors(property=textColor);
    CPColor _editorBackgroundColor  @accessors(property=backgroundColor);
    BOOL    _editorDrawsBackground  @accessors(property=drawsBackground);
}

/* CPText is abstract; the cell sends these to every field editor. */
- (void)setFont:(CPFont)aFont
{
}

- (void)setEditable:(BOOL)flag
{
}

- (void)setSelectable:(BOOL)flag
{
}

@end
