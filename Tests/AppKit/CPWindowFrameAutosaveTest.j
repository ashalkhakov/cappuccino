/*
 *  CPWindowFrameAutosaveTest.j
 *  AppKit
 *
 *  Created by David Richardson on 2026-12-07.
 *  Copyright David Richardson 2026.
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Lesser General Public
 * License as published by the Free Software Foundation; either
 * version 2.1 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
 * Lesser General Public License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public
 * License along with this library; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
 */

@import <AppKit/AppKit.j>

/*
    2026-12-07: CPWindow could not save and restore its frame; AppKit's frame autosave API was
    missing. These tests check the API: a window saves its frame under its autosave name when
    the name is set and on each move or resize, takes a saved frame when given the name, and
    holds a name only while no other window holds it. A window controller gives its name to
    each window it controls.
*/
@implementation CPWindowFrameAutosaveTest : OJTestCase
{
    CPArray     _windows;
}

- (void)setUp
{
    // This will init the global var CPApp which are used internally in the AppKit
    [[CPApplication alloc] init];

    [[CPUserDefaults standardUserDefaults] setPersistentStoreClass:_CPWindowFrameAutosaveTestStore forDomain:CPApplicationDomain reloadData:YES];

    _windows = [];
}

/*
    The autosave names are global to the application, so each test gives up the names its
    windows hold.
*/
- (void)tearDown
{
    for (var i = 0; i < _windows.length; i++)
        [_windows[i] setFrameAutosaveName:@""];
}

- (CPWindow)newWindowWithStyleMask:(unsigned)aStyleMask
{
    var window = [[CPWindow alloc] initWithContentRect:CGRectMake(10.0, 20.0, 300.0, 200.0) styleMask:aStyleMask];

    _windows.push(window);

    return window;
}

- (CPWindow)newResizableWindow
{
    return [self newWindowWithStyleMask:CPTitledWindowMask | CPResizableWindowMask];
}

- (CPString)savedFrameForName:(CPString)aName
{
    return [[CPUserDefaults standardUserDefaults] objectForKey:@"CPWindow Frame " + aName];
}

- (void)testSettingANameSavesTheFrame
{
    var window = [self newResizableWindow];

    [self assertTrue:[window setFrameAutosaveName:@"FrameAutosaveSave"]];
    [self assert:@"FrameAutosaveSave" equals:[window frameAutosaveName]];
    [self assert:[window stringWithSavedFrame] equals:[self savedFrameForName:@"FrameAutosaveSave"]];
}

- (void)testAWindowGivenANameTakesTheSavedFrame
{
    var first = [self newResizableWindow],
        second = [self newResizableWindow],
        savedFrame = CGRectMake(40.0, 50.0, 320.0, 240.0);

    [first setFrameAutosaveName:@"FrameAutosaveRestore"];
    [first setFrame:savedFrame];
    [first setFrameAutosaveName:@""];

    [second setFrameAutosaveName:@"FrameAutosaveRestore"];

    [self assertTrue:CGRectEqualToRect(savedFrame, [second frame]) message:@"the second window takes the frame the first saved"];
}

- (void)testMovingAndResizingAWindowSavesItsFrame
{
    var window = [self newResizableWindow];

    [window setFrameAutosaveName:@"FrameAutosaveMove"];

    [window setFrameOrigin:CGPointMake(70.0, 80.0)];
    [self assert:[window stringWithSavedFrame] equals:[self savedFrameForName:@"FrameAutosaveMove"] message:@"after a move"];

    [window setFrame:CGRectMake(70.0, 80.0, 360.0, 260.0)];
    [self assert:[window stringWithSavedFrame] equals:[self savedFrameForName:@"FrameAutosaveMove"] message:@"after a resize"];
}

- (void)testANameBelongsToOneWindowAtATime
{
    var first = [self newResizableWindow],
        second = [self newResizableWindow];

    [self assertTrue:[first setFrameAutosaveName:@"FrameAutosaveOwner"]];
    [self assertFalse:[second setFrameAutosaveName:@"FrameAutosaveOwner"] message:@"another window holds the name"];
    [self assert:@"" equals:[second frameAutosaveName]];

    [first setFrameAutosaveName:@""];

    [self assertTrue:[second setFrameAutosaveName:@"FrameAutosaveOwner"] message:@"the name is free again"];
}

- (void)testTheSavedFrameStringRoundTrips
{
    var first = [self newResizableWindow],
        second = [self newResizableWindow];

    [first setFrame:CGRectMake(15.0, 25.0, 410.0, 310.0)];
    [second setFrameFromString:[first stringWithSavedFrame]];

    [self assertTrue:CGRectEqualToRect([first frame], [second frame])];
}

- (void)testAWindowThatIsNotResizableTakesOnlyTheSavedOrigin
{
    var resizable = [self newResizableWindow],
        fixed = [self newWindowWithStyleMask:CPTitledWindowMask],
        fixedSize = CGSizeMakeCopy([fixed frame].size);

    [resizable setFrameAutosaveName:@"FrameAutosaveFixed"];
    [resizable setFrame:CGRectMake(5.0, 6.0, 500.0, 400.0)];
    [resizable setFrameAutosaveName:@""];

    [self assertTrue:[fixed setFrameUsingName:@"FrameAutosaveFixed"]];
    [self assertTrue:CGPointEqualToPoint(CGPointMake(5.0, 6.0), [fixed frame].origin) message:@"the origin"];
    [self assertTrue:CGSizeEqualToSize(fixedSize, [fixed frame].size) message:@"the size is kept"];
}

- (void)testAWindowControllerMovesTheNameToItsNewWindow
{
    var first = [self newResizableWindow],
        second = [self newResizableWindow],
        controller = [[CPWindowController alloc] initWithWindow:first];

    [controller setWindowFrameAutosaveName:@"FrameAutosaveController"];
    [self assert:@"FrameAutosaveController" equals:[first frameAutosaveName]];

    [controller setWindow:second];

    [self assert:@"" equals:[first frameAutosaveName] message:@"the old window gives up the name"];
    [self assert:@"FrameAutosaveController" equals:[second frameAutosaveName] message:@"the new window takes it"];
}

@end

/*
    A user defaults store in memory, so the tests save nothing outside the test run.
*/
@implementation _CPWindowFrameAutosaveTestStore : CPUserDefaultsStore
{
    CPData  _data;
}

- (CPData)data
{
    return _data;
}

- (void)setData:(CPData)aData
{
    _data = aData;
}

@end
