/*
 *  CPSegmentedCell+Drawing.j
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

@implementation CPSegmentedCell (Drawing)

/*!
    Draws the content of a segment: its image and its label. The bezel of
    the segment is not drawn here. A subclass overrides this method to draw
    a segment's content itself.
    @param aSegment the index of the segment
    @param aFrame the content area of the segment, in the coordinates of
    aView
    @param aView the view in which to draw
*/
- (void)drawSegment:(CPInteger)aSegment inFrame:(CGRect)aFrame withView:(CPView)aView
{
}

/*!
    Returns the kind of surface on which -drawSegment:inFrame:withView:
    draws the content of a segment. A subclass that draws its own bezel
    overrides this method to describe it; a subclass that draws its own
    content can use the result to choose an image that suits the surface.
    @param aSegment the index of the segment
*/
- (CPBackgroundStyle)interiorBackgroundStyleForSegment:(CPInteger)aSegment
{
    return CPBackgroundStyleNormal;
}

@end
