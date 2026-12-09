@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

@implementation CPTabView (TEST)

- (CPSegmentedControl)tabs
{
    return _tabs;
}

- (CPBox)box
{
    return _box;
}

@end


@implementation CPTabViewTest : OJTestCase
{
    CPTabView       _tabView;
    CPTabViewItem   _tabItem1;
    CPTabViewItem   _tabItem2;
}

- (void)setUp
{
    // This will init the global var CPApp which are used internally in the AppKit
    [[CPApplication alloc] init];

    _tabView = [[CPTabView alloc] initWithFrame:CGRectMake(0, 0, 800, 600)];

    _tabItem1 = [[CPTabViewItem alloc] initWithIdentifier:@"id1"];
    [_tabItem1 setLabel:@"Item A"];
    [_tabItem1 setView:[[CPView alloc] initWithFrame:CGRectMake(0, 0, 100, 100)]]

    _tabItem2 = [[CPTabViewItem alloc] initWithIdentifier:@"id2"];
    [_tabItem2 setLabel:@"Item B"];
    [_tabItem2 setView:[[CPView alloc] initWithFrame:CGRectMake(0, 0, 100, 100)]]

    [_tabView addTabViewItem:_tabItem1];
    [_tabView addTabViewItem:_tabItem2];

    [[CPRunLoop currentRunLoop] performSelectors];
}

- (void)testCreate
{
    [self assertNotNull:_tabView];

}

- (void)testMiddle
{
    var tabs = [_tabView tabs];
    [self assert:([_tabView frameSize].width / 2)  equals:CGRectGetMidX([tabs frame])];
}

- (void)testMiddleAfterMoveFrame
{
    var tabs = [_tabView tabs];
    [_tabView setFrame:CGRectMake(10, 100, 1000, 200)];
    // Perform this manually for the sake of the unit test.
    [_tabView layoutIfNeeded];
    [self assert:([_tabView frameSize].width / 2)  equals:CGRectGetMidX([tabs frame])];
}

- (void)testMiddleAfterMoveBound
{
    var tabs = [_tabView tabs];
    [_tabView setBounds:CGRectMake(100, 100, 20, 300)];
    // Perform this manually for the sake of the unit test.
    [_tabView layoutIfNeeded];
    [self assert:([tabs boundsSize].width / 2)  equals:CGRectGetMidX([tabs bounds])];
}

- (void)testBoxHeight
{
    var box = [_tabView box],
        tabs = [_tabView tabs];

    [_tabView setFrame:CGRectMake(0, 0, 800, 800)];
    // Perform this manually for the sake of the unit test.
    [_tabView layoutIfNeeded];
    [self assert:[box frameSize].height  equals:800 - [tabs frameSize].height / 2];
}

- (void)testTabViewGetsSetOnViewItem
{
    [self assert:[_tabItem1 tabView] equals:_tabView];
}

- (void)testTabViewGetsRemoveOnViewItem
{
    [_tabView removeTabViewItem:_tabItem1];
    [self assertNull:[_tabItem1 tabView]];
}

- (void)testInsertTabViewItem
{
    [_tabView selectTabViewItem:_tabItem2];

    [self assert:[_tabView numberOfTabViewItems] equals:2];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem2];

    var tabItem3 = [[CPTabViewItem alloc] initWithIdentifier:@"insert"];
    [tabItem3 setLabel:@"insert"];
    [_tabView insertTabViewItem:tabItem3 atIndex:0];

    [self assert:[_tabView numberOfTabViewItems] equals:3];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem2];
    [self assert:[_tabView indexOfTabViewItem:tabItem3] equals:0];
}

- (void)testRemoveSelectedTabViewItem
{
    [_tabView selectTabViewItem:_tabItem2];

    [self assert:[_tabView numberOfTabViewItems] equals:2];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem2];

    [_tabView removeTabViewItem:_tabItem2];

    [self assert:[_tabView numberOfTabViewItems] equals:1];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem1];
}

- (void)testRemoveSelectedFirstTabViewItem
{
    [_tabView selectTabViewItem:_tabItem1];

    [self assert:[_tabView numberOfTabViewItems] equals:2];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem1];

    [_tabView removeTabViewItem:_tabItem1];

    [self assert:[_tabView numberOfTabViewItems] equals:1];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem2];
}

- (void)testTabViewItemSelectionNotEmpty
{
    // after insertion from empty and no explicit selection.
    [self assert:[_tabView numberOfTabViewItems] equals:2];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem1];

    // Removes selected Item.
    [_tabView removeTabViewItem:_tabItem1];
    [self assert:[_tabView numberOfTabViewItems] equals:1];
    [self assert:[_tabView selectedTabViewItem] equals:_tabItem2];
}

/*
    2026-12-07: selectTabViewItemWithIdentifier: was missing.
*/
- (void)testSelectingAnItemByIdentifier
{
    [_tabView selectTabViewItemWithIdentifier:@"id2"];
    [self assert:_tabItem2 same:[_tabView selectedTabViewItem]];

    [_tabView selectTabViewItemWithIdentifier:@"id1"];
    [self assert:_tabItem1 same:[_tabView selectedTabViewItem]];
}

// MARK: - Tabs

- (void)testTheTabsShowTheItemsWithoutHoldingThem
{
    var tabs = [_tabView tabs];

    [self assert:[_tabItem1, _tabItem2] equals:[_tabView tabViewItems]];
    [self assert:2 equals:[tabs segmentCount]];
    [self assert:@"Item A" equals:[tabs labelForSegment:0]];
    [self assert:@"Item B" equals:[tabs labelForSegment:1]];
}

- (void)testChangingALabelChangesItsTab
{
    [_tabItem2 setLabel:@"Renamed"];

    [self assert:@"Renamed" equals:[[_tabView tabs] labelForSegment:1]];
}

- (void)testInsertingBeforeTheSelectedItemKeepsItsTabSelected
{
    var item = [[CPTabViewItem alloc] initWithIdentifier:@"id3"];

    [item setLabel:@"Item C"];
    [_tabView selectTabViewItem:_tabItem2];
    [_tabView insertTabViewItem:item atIndex:0];

    var tabs = [_tabView tabs];

    [self assert:@"Item C" equals:[tabs labelForSegment:0]];
    [self assert:2 equals:[tabs selectedSegment]];
    [self assertTrue:[_tabItem2 selected]];
    [self assertFalse:[_tabItem1 selected]];
    [self assertFalse:[item selected]];
}

- (void)testRemovingAnItemRemovesItsTab
{
    [_tabView removeTabViewItem:_tabItem1];

    var tabs = [_tabView tabs];

    [self assert:1 equals:[tabs segmentCount]];
    [self assert:@"Item B" equals:[tabs labelForSegment:0]];
    [self assert:0 equals:[tabs selectedSegment]];
    [self assertFalse:[_tabItem1 selected]];
}

@end
