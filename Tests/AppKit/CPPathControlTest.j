/*
 * CPPathControlTest.j
 * AppKit Tests
 *
 * Tests of the path control family: CPPathControl, CPPathCell,
 * CPPathComponentCell and CPPathControlItem. The defaults follow
 * canonical AppKit's (macOS 27.3, by probe).
 */

@import <AppKit/AppKit.j>

@implementation CPPathControlTest : OJTestCase

- (void)setUp
{
    /* Sets the global CPApp, which AppKit uses. */
    [[CPApplication alloc] init];
}

// MARK: - Constants and classes

- (void)testThePathStylesHaveCanonicalValues
{
    [self assert:0 equals:CPPathStyleStandard];
    [self assert:1 equals:CPPathStyleNavigationBar];
    [self assert:2 equals:CPPathStylePopUp];
}

- (void)testTheClassesDescendAsInCanonicalAppKit
{
    [self assert:[CPControl class] equals:[CPPathControl superclass]];
    [self assert:[CPActionCell class] equals:[CPPathCell superclass]];
    [self assert:[CPTextFieldCell class] equals:[CPPathComponentCell superclass]];
    [self assert:[CPObject class] equals:[CPPathControlItem superclass]];
}

- (void)testTheCellClasses
{
    [self assert:[CPPathCell class] equals:[CPPathControl cellClass]];
    [self assert:[CPPathComponentCell class] equals:[CPPathCell pathComponentCellClass]];
}

// MARK: - Defaults

- (void)testANewControlHasCanonicalDefaults
{
    var control = [[CPPathControl alloc] initWithFrame:CGRectMake(0.0, 0.0, 400.0, 22.0)];

    [self assert:CPPathStyleStandard equals:[control pathStyle]];
    [self assertTrue:[control isEditable]];
    [self assertNull:[control allowedTypes]];
    [self assertNull:[control placeholderString]];
    [self assertNull:[control placeholderAttributedString]];
    [self assertNull:[control backgroundColor]];
    [self assertNull:[control URL]];
    [self assertNull:[control menu]];
    [self assertNull:[control clickedPathItem]];
    [self assertNull:[control doubleAction]];
    [self assertNull:[control delegate]];
    [self assert:[] equals:[control pathItems]];
}

- (void)testANewPathCellHasCanonicalDefaults
{
    var cell = [[CPPathCell alloc] init];

    [self assert:CPPathStyleStandard equals:[cell pathStyle]];
    [self assertNull:[cell URL]];
    [self assertNull:[cell allowedTypes]];
    [self assertNull:[cell backgroundColor]];
    [self assertNull:[cell placeholderString]];
    [self assertNull:[cell clickedPathComponentCell]];
    [self assertNull:[cell doubleAction]];
    [self assert:[] equals:[cell pathComponentCells]];
    [self assert:CPLeftMouseUpMask equals:[cell sendActionOn:CPLeftMouseUpMask]];
}

- (void)testAPathCellFindsNoComponentWithoutAPath
{
    var cell = [[CPPathCell alloc] init],
        view = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 200.0, 22.0)];

    [self assertNull:[cell pathComponentCellAtPoint:CGPointMake(10.0, 10.0) withFrame:[view bounds] inView:view]];
    [self assertTrue:CGRectIsEmpty([cell rectOfPathComponentCell:[[CPPathComponentCell alloc] init] withFrame:[view bounds] inView:view])];
}

- (void)testANewComponentCellIsATextFieldCell
{
    var cell = [[CPPathComponentCell alloc] init];

    [self assert:CPTextCellType equals:[cell type]];
    [self assertNull:[cell image]];
    [self assertNull:[cell URL]];
}

- (void)testANewItemHasNoURL
{
    [self assertNull:[[[CPPathControlItem alloc] init] URL]];
}

@end
