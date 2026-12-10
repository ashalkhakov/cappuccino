/*
 *  CPSegmentedCell+Coding.j
 *  AppKit
 *
 *  Created by David Richardson on 2026-12-09.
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

@import "CPSegmentedCellCore.j"

@implementation CPSegmentedCell (CPCopying)

/*!
    Returns a copy of the cell. The copy has segments of its own, so a
    change to the segments of one cell does not reach the other. The
    segments of the copy share the images and menus of the original.
*/
- (id)copy
{
    var copy = [super copy];

    copy._segments = _segments.map(function(aSegment)
    {
        return [aSegment copy];
    });

    copy._trackedSegment = -1;
    copy._isAwaitingSegmentMenu = NO;
    copy._doubleValueForSelectedSegment = 0.0;

    return copy;
}

@end

var CPSegmentedCellSegmentsKey                  = @"CPSegmentedCellSegmentsKey",
    CPSegmentedCellSelectedSegmentKey           = @"CPSegmentedCellSelectedSegmentKey",
    CPSegmentedCellTrackingModeKey              = @"CPSegmentedCellTrackingModeKey",
    CPSegmentedCellSegmentStyleKey              = @"CPSegmentedCellSegmentStyleKey",
    CPSegmentedCellSegmentDistributionKey       = @"CPSegmentedCellSegmentDistributionKey",
    CPSegmentedCellIsSpringLoadedKey            = @"CPSegmentedCellIsSpringLoadedKey",
    CPSegmentedCellSelectedSegmentBezelColorKey = @"CPSegmentedCellSelectedSegmentBezelColorKey",
    CPSegmentedCellRoleKey                      = @"CPSegmentedCellRoleKey",
    CPSegmentedCellBorderShapeKey               = @"CPSegmentedCellBorderShapeKey";

/*
    2026-12-09: The double value of the selected segment is not archived: it
    describes a press in momentary accelerator mode, not the cell.
*/
@implementation CPSegmentedCell (CPCoding)

- (id)initWithCoder:(CPCoder)aCoder
{
    self = [super initWithCoder:aCoder];

    if (self)
    {
        if ([aCoder containsValueForKey:CPSegmentedCellSegmentsKey])
            _segments = [[aCoder decodeObjectForKey:CPSegmentedCellSegmentsKey] mutableCopy];

        if ([aCoder containsValueForKey:CPSegmentedCellSelectedSegmentKey])
            _selectedSegment = [aCoder decodeIntForKey:CPSegmentedCellSelectedSegmentKey];

        if ([aCoder containsValueForKey:CPSegmentedCellTrackingModeKey])
            _trackingMode = [aCoder decodeIntForKey:CPSegmentedCellTrackingModeKey];

        if ([aCoder containsValueForKey:CPSegmentedCellSegmentStyleKey])
            _segmentStyle = [aCoder decodeIntForKey:CPSegmentedCellSegmentStyleKey];

        if ([aCoder containsValueForKey:CPSegmentedCellSegmentDistributionKey])
            _segmentDistribution = [aCoder decodeIntForKey:CPSegmentedCellSegmentDistributionKey];

        if ([aCoder containsValueForKey:CPSegmentedCellIsSpringLoadedKey])
            _isSpringLoaded = [aCoder decodeBoolForKey:CPSegmentedCellIsSpringLoadedKey];

        if ([aCoder containsValueForKey:CPSegmentedCellSelectedSegmentBezelColorKey])
            _selectedSegmentBezelColor = [aCoder decodeObjectForKey:CPSegmentedCellSelectedSegmentBezelColorKey];

        if ([aCoder containsValueForKey:CPSegmentedCellRoleKey])
            _role = [aCoder decodeIntForKey:CPSegmentedCellRoleKey];

        if ([aCoder containsValueForKey:CPSegmentedCellBorderShapeKey])
            _borderShape = [aCoder decodeIntForKey:CPSegmentedCellBorderShapeKey];
    }

    return self;
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    [super encodeWithCoder:aCoder];

    [aCoder encodeObject:_segments forKey:CPSegmentedCellSegmentsKey];
    [aCoder encodeInt:_selectedSegment forKey:CPSegmentedCellSelectedSegmentKey];
    [aCoder encodeInt:_trackingMode forKey:CPSegmentedCellTrackingModeKey];
    [aCoder encodeInt:_segmentStyle forKey:CPSegmentedCellSegmentStyleKey];
    [aCoder encodeInt:_segmentDistribution forKey:CPSegmentedCellSegmentDistributionKey];
    [aCoder encodeBool:_isSpringLoaded forKey:CPSegmentedCellIsSpringLoadedKey];

    if (_selectedSegmentBezelColor)
        [aCoder encodeObject:_selectedSegmentBezelColor forKey:CPSegmentedCellSelectedSegmentBezelColorKey];

    [aCoder encodeInt:_role forKey:CPSegmentedCellRoleKey];
    [aCoder encodeInt:_borderShape forKey:CPSegmentedCellBorderShapeKey];
}

@end

var CPSegmentedCellSegmentWidthKey              = @"CPSegmentedCellSegmentWidthKey",
    CPSegmentedCellSegmentImageKey              = @"CPSegmentedCellSegmentImageKey",
    CPSegmentedCellSegmentImageScalingKey       = @"CPSegmentedCellSegmentImageScalingKey",
    CPSegmentedCellSegmentLabelKey              = @"CPSegmentedCellSegmentLabelKey",
    CPSegmentedCellSegmentIsSelectedKey         = @"CPSegmentedCellSegmentIsSelectedKey",
    CPSegmentedCellSegmentIsEnabledKey          = @"CPSegmentedCellSegmentIsEnabledKey",
    CPSegmentedCellSegmentMenuKey               = @"CPSegmentedCellSegmentMenuKey",
    CPSegmentedCellSegmentToolTipKey            = @"CPSegmentedCellSegmentToolTipKey",
    CPSegmentedCellSegmentTagKey                = @"CPSegmentedCellSegmentTagKey",
    CPSegmentedCellSegmentAlignmentKey          = @"CPSegmentedCellSegmentAlignmentKey",
    CPSegmentedCellSegmentShowsMenuIndicatorKey = @"CPSegmentedCellSegmentShowsMenuIndicatorKey";

@implementation _CPSegmentedCellSegment (CPCoding)

- (id)initWithCoder:(CPCoder)aCoder
{
    self = [self init];

    if (self)
    {
        _width = [aCoder decodeFloatForKey:CPSegmentedCellSegmentWidthKey];
        _image = [aCoder decodeObjectForKey:CPSegmentedCellSegmentImageKey];
        _label = [aCoder decodeObjectForKey:CPSegmentedCellSegmentLabelKey];
        _isSelected = [aCoder decodeBoolForKey:CPSegmentedCellSegmentIsSelectedKey];
        _menu = [aCoder decodeObjectForKey:CPSegmentedCellSegmentMenuKey];
        _toolTip = [aCoder decodeObjectForKey:CPSegmentedCellSegmentToolTipKey];
        _tag = [aCoder decodeIntForKey:CPSegmentedCellSegmentTagKey];
        _showsMenuIndicator = [aCoder decodeBoolForKey:CPSegmentedCellSegmentShowsMenuIndicatorKey];

        if ([aCoder containsValueForKey:CPSegmentedCellSegmentImageScalingKey])
            _imageScaling = [aCoder decodeIntForKey:CPSegmentedCellSegmentImageScalingKey];

        if ([aCoder containsValueForKey:CPSegmentedCellSegmentIsEnabledKey])
            _isEnabled = [aCoder decodeBoolForKey:CPSegmentedCellSegmentIsEnabledKey];

        if ([aCoder containsValueForKey:CPSegmentedCellSegmentAlignmentKey])
            _alignment = [aCoder decodeIntForKey:CPSegmentedCellSegmentAlignmentKey];
    }

    return self;
}

- (void)encodeWithCoder:(CPCoder)aCoder
{
    [aCoder encodeFloat:_width forKey:CPSegmentedCellSegmentWidthKey];
    [aCoder encodeInt:_imageScaling forKey:CPSegmentedCellSegmentImageScalingKey];
    [aCoder encodeBool:_isSelected forKey:CPSegmentedCellSegmentIsSelectedKey];
    [aCoder encodeBool:_isEnabled forKey:CPSegmentedCellSegmentIsEnabledKey];
    [aCoder encodeInt:_tag forKey:CPSegmentedCellSegmentTagKey];
    [aCoder encodeInt:_alignment forKey:CPSegmentedCellSegmentAlignmentKey];
    [aCoder encodeBool:_showsMenuIndicator forKey:CPSegmentedCellSegmentShowsMenuIndicatorKey];

    if (_image)
        [aCoder encodeObject:_image forKey:CPSegmentedCellSegmentImageKey];

    if (_label !== nil && _label !== undefined)
        [aCoder encodeObject:_label forKey:CPSegmentedCellSegmentLabelKey];

    if (_menu)
        [aCoder encodeObject:_menu forKey:CPSegmentedCellSegmentMenuKey];

    if (_toolTip !== nil && _toolTip !== undefined)
        [aCoder encodeObject:_toolTip forKey:CPSegmentedCellSegmentToolTipKey];
}

@end
