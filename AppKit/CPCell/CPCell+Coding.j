/*
 *  CPCell+Coding.j
 *  AppKit
 *
 *  Created by David Richardson on 2026-12-08.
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

@import "CPCellCore.j"

@implementation CPCell (CPCopying)

/*!
    Returns a copy of the cell. Like AppKit's cell copy, it copies each
    instance variable of each class, so a subclass is copied without an
    override of its own. The copy shares the objects that the original
    refers to, has no represented object, is not tracking or editing and
    is in no drawing call. It keeps only the values set on the original: an unset
    font, alignment or line break mode stays unset, so the copy reads the
    theme of its own view.
*/
- (id)copy
{
    var copy = class_createInstance([self class]),
        theClass = [self class];

    while (theClass)
    {
        var ivars = class_copyIvarList(theClass),
            count = ivars.length;

        while (count--)
        {
            var name = ivars[count].name;

            if (name !== "isa")
                copy[name] = self[name];
        }

        theClass = class_getSuperclass(theClass);
    }

    copy._representedObject = nil;
    copy._trackingSession = nil;
    copy._hasPendingTrackingEvent = NO;
    copy._activeView = nil;
    copy._fieldEditor = nil;
    copy._editingView = nil;

    return copy;
}

@end

/*
    Each archived instance variable of CPCell: its key, its name and how it
    is coded. An object, or an optional integer, that is nil is not
    encoded: nil means not set, so that the theme value applies. On decoding, a missing
    key leaves the default of -_initCellDefaults. The represented object and
    the modifier flags of the last press, the tracking state and the
    editing state are not archived.

    2026-12-08: Reasons. The represented object is an arbitrary object that
    can be impossible to archive, and Apple drops it from a copy too. The
    flags and the tracking state describe one gesture, not the cell. The
    table keeps the keys of encoding and decoding in step.
*/
var CPCellCodedIvars = [
        ["CPCellTypeKey",                           "_type",                            "int"],
        ["CPCellObjectValueKey",                    "_objectValue",                     "object"],
        ["CPCellContentsKey",                       "_contents",                        "object"],
        ["CPCellHasValidObjectValueKey",            "_hasValidObjectValue",             "bool"],
        ["CPCellFormatterKey",                      "_formatter",                       "object"],
        ["CPCellStateKey",                          "_state",                           "int"],
        ["CPCellAllowsMixedStateKey",               "_allowsMixedState",                "bool"],
        ["CPCellSendActionMaskKey",                 "_sendActionMask",                  "int"],
        ["CPCellSendsActionOnEndEditingKey",        "_sendsActionOnEndEditing",         "bool"],
        ["CPCellIsEnabledKey",                      "_isEnabled",                       "bool"],
        ["CPCellIsEditableKey",                     "_isEditable",                      "bool"],
        ["CPCellIsSelectableKey",                   "_isSelectable",                    "bool"],
        ["CPCellWasSelectableBeforeEditableKey",    "_wasSelectableBeforeEditable",     "bool"],
        ["CPCellIsScrollableKey",                   "_isScrollable",                    "bool"],
        ["CPCellIsBorderedKey",                     "_isBordered",                      "bool"],
        ["CPCellIsBezeledKey",                      "_isBezeled",                       "bool"],
        ["CPCellIsHighlightedKey",                  "_isHighlighted",                   "bool"],
        ["CPCellAllowsUndoKey",                     "_allowsUndo",                      "bool"],
        ["CPCellImageKey",                          "_image",                           "object"],
        ["CPCellControlSizeKey",                    "_controlSize",                     "int"],
        ["CPCellBackgroundStyleKey",                "_backgroundStyle",                 "int"],
        ["CPCellIdentifierKey",                     "_identifier",                      "object"],
        ["CPCellAlignmentKey",                      "_alignment",                       "optional-int"],
        ["CPCellFontKey",                           "_font",                            "object"],
        ["CPCellLineBreakModeKey",                  "_lineBreakMode",                   "optional-int"],
        ["CPCellTruncatesLastVisibleLineKey",       "_truncatesLastVisibleLine",        "bool"],
        ["CPCellUsesSingleLineModeKey",             "_usesSingleLineMode",              "bool"],
        ["CPCellBaseWritingDirectionKey",           "_baseWritingDirection",            "int"],
        ["CPCellUserInterfaceLayoutDirectionKey",   "_userInterfaceLayoutDirection",    "int"],
        ["CPCellAllowsEditingTextAttributesKey",    "_allowsEditingTextAttributes",     "bool"],
        ["CPCellImportsGraphicsKey",                "_importsGraphics",                 "bool"],
        ["CPCellMenuKey",                           "_menu",                            "object"],
        ["CPCellRefusesFirstResponderKey",          "_refusesFirstResponder",           "bool"],
        ["CPCellShowsFirstResponderKey",            "_showsFirstResponder",             "bool"],
        ["CPCellFocusRingTypeKey",                  "_focusRingType",                   "int"]
    ];

@implementation CPCell (CPCoding)

- (id)initWithCoder:(CPCoder)aCoder
{
    self = [super init];

    if (self)
    {
        [self _initCellDefaults];

        for (var i = 0, count = CPCellCodedIvars.length; i < count; i++)
        {
            var entry = CPCellCodedIvars[i],
                key = entry[0];

            if (![aCoder containsValueForKey:key])
                continue;

            switch (entry[2])
            {
                case "int":
                case "optional-int":
                    self[entry[1]] = [aCoder decodeIntForKey:key];
                    break;

                case "bool":
                    self[entry[1]] = [aCoder decodeBoolForKey:key];
                    break;

                default:
                    self[entry[1]] = [aCoder decodeObjectForKey:key];
            }
        }
    }

    return self;
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    for (var i = 0, count = CPCellCodedIvars.length; i < count; i++)
    {
        var entry = CPCellCodedIvars[i],
            key = entry[0],
            value = self[entry[1]];

        switch (entry[2])
        {
            case "int":
                [aCoder encodeInt:value forKey:key];
                break;

            case "optional-int":
                if (value !== nil && value !== undefined)
                    [aCoder encodeInt:value forKey:key];
                break;

            case "bool":
                [aCoder encodeBool:value forKey:key];
                break;

            default:
                if (value !== nil && value !== undefined)
                    [aCoder encodeObject:value forKey:key];
        }
    }
}

@end
