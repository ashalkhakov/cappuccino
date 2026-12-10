/*
 *  CPCell+Geometry.j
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
@import "CPPlatformString.j"

/*
    2026-12-08: Geometry. The drawing, the sizes and the hit testing all use
    these rectangles, so the visible bounds and the hit areas cannot
    differ. Apple documents only that the rectangles are "slightly inset"
    for the border. The insets follow GNUstep: 1 point for a border and 2
    points for a bezel, plus 3 points across and 1 point down between a
    border or bezel and the title or image. A theme can replace the border
    inset with the "content-inset" of the view.

    Text measures through CPPlatformString, which needs a DOM. Without a
    DOM, text measures as zero.
*/

var CPCellBorderInset = 1.0,
    CPCellBezelInset = 2.0,
    CPCellContentSpacingX = 3.0,
    CPCellContentSpacingY = 1.0,
    CPCellNullCellSize = 10000.0;

@implementation CPCell (Geometry)

/*!
    Returns the minimum size that shows the contents of the cell. A cell
    that is not a text or image cell returns 10000 by 10000. An image cell
    without an image returns a zero size.
*/
- (CGSize)cellSize
{
    return [self cellSizeForBounds:CGRectMake(0.0, 0.0, CPCellNullCellSize, CPCellNullCellSize)];
}

/*!
    Returns the minimum size that shows the contents of the cell within
    aRect. Wrapping text is measured at the width of the title rectangle of
    aRect. A cell that is not a text or image cell returns the size of
    aRect.
*/
- (CGSize)cellSizeForBounds:(CGRect)aRect
{
    switch ([self type])
    {
        case CPTextCellType:
            var titleRect = [self titleRectForBounds:aRect],
                width = ([self wraps] && ![self usesSingleLineMode]) ? CGRectGetWidth(titleRect) : 0.0,
                textSize = [CPPlatformString sizeOfString:[self _titleString] withFont:[self font] forWidth:width];

            return CGSizeMake(textSize.width + CGRectGetWidth(aRect) - CGRectGetWidth(titleRect),
                              textSize.height + CGRectGetHeight(aRect) - CGRectGetHeight(titleRect));

        case CPImageCellType:
            var image = [self image];

            if (!image)
                return CGSizeMakeZero();

            var imageRect = [self imageRectForBounds:aRect],
                imageSize = [image size] || CGSizeMakeZero();

            return CGSizeMake(imageSize.width + CGRectGetWidth(aRect) - CGRectGetWidth(imageRect),
                              imageSize.height + CGRectGetHeight(aRect) - CGRectGetHeight(imageRect));
    }

    return CGSizeMakeCopy(aRect.size);
}

/*!
    Returns the rectangle in which the cell draws: aRect inset by the
    border or bezel, or by the "content-inset" of the view's theme.
*/
- (CGRect)drawingRectForBounds:(CGRect)aRect
{
    var contentInset = [self _themeValueForAttribute:@"content-inset" inView:[self _themeView]];

    if (contentInset)
        return CGRectInsetByInset(aRect, contentInset);

    var inset = [self isBezeled] ? CPCellBezelInset : ([self isBordered] ? CPCellBorderInset : 0.0);

    return CGRectInset(aRect, inset, inset);
}

/*!
    Returns the rectangle in which a text cell draws its title: the drawing
    rectangle, with space between it and a border or bezel. A cell that is
    not a text cell returns aRect.
*/
- (CGRect)titleRectForBounds:(CGRect)aRect
{
    if ([self type] !== CPTextCellType)
        return CGRectMakeCopy(aRect);

    return [self _contentRectForBounds:aRect];
}

/*!
    Returns the rectangle in which an image cell draws its image: the
    drawing rectangle, with space between it and a border or bezel. The
    image is centred in it. A cell that is not an image cell returns aRect.
*/
- (CGRect)imageRectForBounds:(CGRect)aRect
{
    if ([self type] !== CPImageCellType)
        return CGRectMakeCopy(aRect);

    return [self _contentRectForBounds:aRect];
}

/*
    Returns the drawing rectangle, with the spacing between a border or
    bezel and the contents.
*/
- (CGRect)_contentRectForBounds:(CGRect)aRect
{
    var rect = [self drawingRectForBounds:aRect];

    if ([self isBordered] || [self isBezeled])
        rect = CGRectInset(rect, CPCellContentSpacingX, CPCellContentSpacingY);

    return rect;
}

/*!
    Returns the frame in which the full contents of the cell show when the
    frame of the cell is too small. CPCell returns an empty rectangle, so no
    expansion tool tip shows.
*/
- (CGRect)expansionFrameWithFrame:(CGRect)aFrame inView:(CPView)aView
{
    return CGRectMakeZero();
}

@end
