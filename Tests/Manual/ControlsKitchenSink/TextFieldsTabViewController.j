/*
 * TextFieldsTabViewController.j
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
@import "KitchenSinkColumnsView.j"

/*
    The Text Fields tab shows the text field family: editable text fields with and without a
    placeholder, a search field, a token field and a combo box (CPSearchField, CPTokenField and
    CPComboBox are text fields). Every field is editable, so the tab checks typing, selection,
    tokenizing and completion.
*/

@implementation TextFieldsTabViewController : KitchenSinkTabViewController
{
}

- (CPString)tabIdentifier
{
    return @"TextFields";
}

- (CPString)tabLabel
{
    return @"Text Fields";
}

- (void)loadView
{
    var containerView = [[KitchenSinkColumnsView alloc] initWithFrame:CGRectMake(0.0, 0.0, 560.0, 460.0)],
        margin = 15.0,
        availableWidth = CGRectGetWidth([containerView bounds]),
        boxWidth = (availableWidth - (margin * 3.0)) / 2.0,
        innerX = 15.0,
        startY = 15.0,
        gapY = 32.0,
        controlWidth = boxWidth - (innerX * 2.0),
        fieldHeight = 25.0,
        boxTopY = 20.0;

    // --- Text fields ---
    var textBox = [[CPBox alloc] initWithFrame:CGRectMake(margin, boxTopY, boxWidth, 100.0)];
    [textBox setTitle:@"Text Fields"];

    var textContent = [textBox contentView],
        currentY = startY;

    var placeholderField = [[CPTextField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [placeholderField setEditable:YES];
    [placeholderField setBezeled:YES];
    [placeholderField setPlaceholderString:@"Placeholder"];
    [placeholderField setToolTip:@"Type something here. It has a placeholder."];
    [placeholderField setAutoresizingMask:CPViewWidthSizable];
    [textContent addSubview:placeholderField];
    currentY += gapY;

    var textField = [[CPTextField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [textField setEditable:YES];
    [textField setBezeled:YES];
    [textField setStringValue:@"Text Field"];
    [textField setToolTip:@"A standard editable text field."];
    [textField setAutoresizingMask:CPViewWidthSizable];
    [textContent addSubview:textField];
    currentY += gapY;

    var textBoxHeight = currentY + 15.0;

    // --- Search, token and combo box fields ---
    var specialBox = [[CPBox alloc] initWithFrame:CGRectMake(margin + boxWidth + margin, boxTopY, boxWidth, 100.0)];
    [specialBox setTitle:@"Search, Token and Combo Box"];

    var specialContent = [specialBox contentView];
    currentY = startY;

    var searchField = [[CPSearchField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [searchField setPlaceholderString:@"Search..."];
    [searchField setToolTip:@"CPSearchField includes a search icon and clear button."];
    [searchField setAutoresizingMask:CPViewWidthSizable];
    [specialContent addSubview:searchField];
    currentY += gapY;

    var tokenField = [[CPTokenField alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [tokenField setObjectValue:["Token", "Field"]];
    [tokenField setEditable:YES];
    [tokenField setToolTip:@"CPTokenField tokenizes inputs separated by commas."];
    [tokenField setAutoresizingMask:CPViewWidthSizable];
    [specialContent addSubview:tokenField];
    currentY += gapY;

    var comboBox = [[CPComboBox alloc] initWithFrame:CGRectMake(innerX, currentY, controlWidth, fieldHeight)];
    [comboBox setPlaceholderString:@"Combo Box"];
    [comboBox addItemsWithObjectValues:["Alpha", "Beta", "Gamma"]];
    [comboBox setToolTip:@"Type a new value or select one from the dropdown."];
    [comboBox setAutoresizingMask:CPViewWidthSizable];
    [specialContent addSubview:comboBox];
    currentY += gapY;

    var boxHeight = MAX(textBoxHeight, currentY + 15.0);
    [textBox setFrameSize:CGSizeMake(boxWidth, boxHeight)];
    [specialBox setFrameSize:CGSizeMake(boxWidth, boxHeight)];

    [containerView setLeftColumn:textBox rightColumn:specialBox margin:margin];
    [self setView:containerView];
}

@end
