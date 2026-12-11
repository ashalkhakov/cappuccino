@import <Foundation/CPURLResponse.j>

@implementation CPURLResponseTest : OJTestCase
{
}

- (void)testLocalizedStringForStatusCode
{
    // Each as +[NSHTTPURLResponse localizedStringForStatusCode:] answers.
    var strings = {
            100: @"continue", 101: @"switching protocols",
            200: @"no error", 201: @"created", 202: @"accepted", 203: @"non-authoritative information",
            204: @"no content", 205: @"reset content", 206: @"partial content",
            300: @"multiple choices", 301: @"moved permanently", 302: @"found", 303: @"see other",
            304: @"not modified", 305: @"needs proxy", 307: @"temporarily redirected",
            400: @"bad request", 401: @"unauthorized", 402: @"payment required", 403: @"forbidden",
            404: @"not found", 405: @"method not allowed", 406: @"unacceptable",
            407: @"proxy authentication required", 408: @"request timed out", 409: @"conflict",
            410: @"no longer exists", 411: @"length required", 412: @"precondition failed",
            413: @"request too large", 414: @"requested URL too long", 415: @"unsupported media type",
            416: @"requested range not satisfiable", 417: @"expectation failed",
            500: @"internal server error", 501: @"unimplemented", 502: @"bad gateway",
            503: @"service unavailable", 504: @"gateway timed out", 505: @"unsupported version",

            // A status without a string of its own has its class's.
            102: @"informational", 199: @"informational",
            207: @"success", 226: @"success", 299: @"success",
            306: @"redirected", 308: @"redirected", 399: @"redirected",
            418: @"client error", 422: @"client error", 429: @"client error", 499: @"client error",
            506: @"server error", 511: @"server error", 599: @"server error",

            // And one that is no HTTP status the last class's.
            0: @"server error", 99: @"server error", 601: @"server error", 1000: @"server error"
        };

    for (var status in strings)
        if (strings.hasOwnProperty(status))
            [self assert:strings[status] equals:[CPHTTPURLResponse localizedStringForStatusCode:parseInt(status, 10)] message:@"status " + status];

    [self assert:@"server error" equals:[CPHTTPURLResponse localizedStringForStatusCode:-1]];
}

@end
