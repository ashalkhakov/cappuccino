/*
 * CPURLResponse.j
 * Foundation
 *
 * Created by Francisco Tolmasky.
 * Copyright 2008, 280 North, Inc.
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

@import "CPObject.j"
@import "CPURL.j"

/*
    CPURL       _URL;
    CPString    _MIMEType;
    unsigned    _expectedContentLength;
    CPString    _textEncodingName;
*/
/*!
    @class CPURLResponse
    @ingroup foundation
    @brief Protocol agnostic information about a request to a specific URL.

    Contains protocol agnostic information about a request to a specific URL.
*/
@implementation CPURLResponse : CPObject
{
    CPURL   _URL;
}

- (id)initWithURL:(CPURL)aURL
{
    self = [super init];

    if (self)
        _URL = aURL;

    return self;
}

- (CPURL)URL
{
    return _URL;
}
/*
Creating a Response
initWithURL:MIMEType:expectedContentLength:textEncodingName:
Getting the Response Properties
expectedContentLength
suggestedFilename
MIMEType
textEncodingName
URL
*/
@end

// The strings Foundation has for HTTP status codes.
var CPHTTPURLResponseStatusStrings = {
        100: @"continue",
        101: @"switching protocols",
        200: @"no error",
        201: @"created",
        202: @"accepted",
        203: @"non-authoritative information",
        204: @"no content",
        205: @"reset content",
        206: @"partial content",
        300: @"multiple choices",
        301: @"moved permanently",
        302: @"found",
        303: @"see other",
        304: @"not modified",
        305: @"needs proxy",
        307: @"temporarily redirected",
        400: @"bad request",
        401: @"unauthorized",
        402: @"payment required",
        403: @"forbidden",
        404: @"not found",
        405: @"method not allowed",
        406: @"unacceptable",
        407: @"proxy authentication required",
        408: @"request timed out",
        409: @"conflict",
        410: @"no longer exists",
        411: @"length required",
        412: @"precondition failed",
        413: @"request too large",
        414: @"requested URL too long",
        415: @"unsupported media type",
        416: @"requested range not satisfiable",
        417: @"expectation failed",
        500: @"internal server error",
        501: @"unimplemented",
        502: @"bad gateway",
        503: @"service unavailable",
        504: @"gateway timed out",
        505: @"unsupported version"
    };

/*!
    Represents the response to an http request.
*/
@implementation CPHTTPURLResponse : CPURLResponse
{
    int             _statusCode;
    CPString        _allResponseHeaders;
    CPDictionary    _responseHeaders;
}

+ (CPDictionary)parseHTTPHeaders:(CPString)headersString
{
    var r = [CPMutableDictionary dictionary];

    if (headersString)
    {
        var headerLines = headersString.split('\r\n'),
            count = headerLines.length;

        while (count--)
        {
            var headerLine = headerLines[count],
                index = headerLine.indexOf(': ');
            if (index !== CPNotFound)
                [r setValue:headerLine.substring(index + 2) forKey:headerLine.substring(0, index)];
        }
    }

    return r;
}

/*!
    Returns a string for an HTTP status code: the status's own ("not found" for 404) or,
    for a status that has none, its class's ("client error" for 418).
    @param aStatusCode the HTTP status code
    @return the string for the status code
*/
+ (CPString)localizedStringForStatusCode:(int)aStatusCode
{
    var string = CPHTTPURLResponseStatusStrings[aStatusCode];

    if (string !== undefined)
        return string;

    if (aStatusCode >= 100 && aStatusCode < 200)
        return @"informational";

    if (aStatusCode >= 200 && aStatusCode < 300)
        return @"success";

    if (aStatusCode >= 300 && aStatusCode < 400)
        return @"redirected";

    if (aStatusCode >= 400 && aStatusCode < 500)
        return @"client error";

    return @"server error";
}

/* @ignore */
- (void)_setStatusCode:(int)aStatusCode
{
    _statusCode = aStatusCode;
}

/*!
    Returns the HTTP status code.
*/
- (int)statusCode
{
    return _statusCode;
}

- (void)_setAllResponseHeaders:(CPString)responseHeadersString
{
    _allResponseHeaders = responseHeadersString;
}

/*!
    Return the HTTP response headers.
*/
- (CPDictionary)allHeaderFields
{
    // Lazily parse the headers.
    if (!_responseHeaders)
        _responseHeaders = [[self class] parseHTTPHeaders:_allResponseHeaders];

    return _responseHeaders;
}

@end
