/*
 * OutlineTabViewController.j
 * ControlsKitchenSink
 *
 * Copyright (c) 2026 Daniel Böhringer, David Richardson
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

@import <Foundation/Foundation.j>
@import <AppKit/AppKit.j>

@import "KitchenSinkTabViewController.j"

@implementation OutlineTabViewController : KitchenSinkTabViewController
{
    CPArray _outlineData;
}

- (id)init
{
    self = [super init];

    if (self)
    {
        _outlineData = [
            [CPDictionary dictionaryWithObjectsAndKeys:
                @"Filesystem Root", @"name",
                [
                    [CPDictionary dictionaryWithObjectsAndKeys:@"Applications", @"name", [], @"children"],
                    [CPDictionary dictionaryWithObjectsAndKeys:@"Library", @"name",
                        [
                            [CPDictionary dictionaryWithObjectsAndKeys:@"Fonts", @"name", [], @"children"],
                            [CPDictionary dictionaryWithObjectsAndKeys:@"Frameworks", @"name", [], @"children"]
                        ], @"children"],
                    [CPDictionary dictionaryWithObjectsAndKeys:@"Users", @"name",
                        [
                            [CPDictionary dictionaryWithObjectsAndKeys:@"Guest", @"name", [], @"children"],
                            [CPDictionary dictionaryWithObjectsAndKeys:@"Admin", @"name",
                                [
                                    [CPDictionary dictionaryWithObjectsAndKeys:@"Documents", @"name", [], @"children"],
                                    [CPDictionary dictionaryWithObjectsAndKeys:@"Pictures", @"name", [], @"children"]
                                ], @"children"]
                        ], @"children"]
                ], @"children"
            ]
        ];
    }

    return self;
}

- (CPString)tabIdentifier
{
    return @"Outline";
}

- (CPString)tabLabel
{
    return @"Outline";
}

- (void)loadView
{
    var containerView = [[CPView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        bounds = [containerView bounds],
        scrollView = [[CPScrollView alloc] initWithFrame:bounds];

    [scrollView setAutoresizingMask:CPViewWidthSizable | CPViewHeightSizable];
    [scrollView setAutohidesScrollers:YES];

    var outlineView = [[CPOutlineView alloc] initWithFrame:[scrollView bounds]];
    [outlineView setSelectionHighlightStyle:CPTableViewSelectionHighlightStyleRegular];
    [outlineView setUsesAlternatingRowBackgroundColors:YES];
    [outlineView setCornerView:nil];

    var col = [[CPTableColumn alloc] initWithIdentifier:@"name"];
    [[col headerView] setStringValue:@"File Structure"];
    [col setWidth:CGRectGetWidth(bounds) - 5.0];
    [col setEditable:NO];
    [outlineView addTableColumn:col];
    [outlineView setOutlineTableColumn:col];

    [outlineView setDataSource:self];
    [outlineView setDelegate:self];

    [scrollView setDocumentView:outlineView];
    [containerView addSubview:scrollView];

    var rootItem = [_outlineData objectAtIndex:0];
    [outlineView expandItem:rootItem];

    [self setView:containerView];
}

// --------------------------------------------------------------------------------
// CPOutlineViewDataSource
// --------------------------------------------------------------------------------

- (int)outlineView:(CPOutlineView)outlineView numberOfChildrenOfItem:(id)item
{
    if (item === nil)
        return [_outlineData count];

    return [[item objectForKey:@"children"] count];
}

- (id)outlineView:(CPOutlineView)outlineView child:(int)index ofItem:(id)item
{
    if (item === nil)
        return [_outlineData objectAtIndex:index];

    return [[item objectForKey:@"children"] objectAtIndex:index];
}

- (BOOL)outlineView:(CPOutlineView)outlineView isItemExpandable:(id)item
{
    if (item === nil)
        return YES;

    return [[item objectForKey:@"children"] count] > 0;
}

- (id)outlineView:(CPOutlineView)outlineView objectValueForTableColumn:(CPTableColumn)tableColumn byItem:(id)item
{
    return [item objectForKey:@"name"];
}

@end
