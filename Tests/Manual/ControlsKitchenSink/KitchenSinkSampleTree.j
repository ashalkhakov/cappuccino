/*
 * KitchenSinkSampleTree.j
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

/*
    A small file-system tree, the sample data of the Outline and Browser tabs. Each node is a
    dictionary with a "name" and an array of "children"; a node without children is a leaf.
    Each call returns a new tree, so the tabs share no state.

    The tree is four levels deep below its root, so a browser shows several columns.
*/

@import <Foundation/Foundation.j>

var KitchenSinkTreeNode = function(aName, children)
{
    return [CPDictionary dictionaryWithObjectsAndKeys:aName, @"name", children || [], @"children"];
};

/*
    Returns an array that holds the root node.
*/
function KitchenSinkSampleTree()
{
    var node = KitchenSinkTreeNode;

    return [
        node(@"Filesystem Root", [
            node(@"Applications", [
                node(@"Calculator"),
                node(@"Mail"),
                node(@"TextEdit")
            ]),
            node(@"Library", [
                node(@"Fonts"),
                node(@"Frameworks")
            ]),
            node(@"Users", [
                node(@"Guest"),
                node(@"Admin", [
                    node(@"Documents", [
                        node(@"Notes.txt"),
                        node(@"Report.pdf")
                    ]),
                    node(@"Pictures", [
                        node(@"Holiday.jpg")
                    ])
                ])
            ])
        ])
    ];
}
