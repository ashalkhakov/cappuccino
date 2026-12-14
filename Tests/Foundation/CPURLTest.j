@import <Foundation/CPURL.j>

var exampleProtocol = "http",
    exampleUser = "foo",
    examplePassword = "bar",
    exampleHost = "cappuccino-project.org",
    examplePort = 80,
    exampleAuthority = exampleUser + ":" + examplePassword + "@" + exampleHost + ":" + examplePort,
    examplePathBase = "/contribute/",
    examplePathRelative = "coding-style.php",
    exampleFullPath = examplePathBase + examplePathRelative,
    exampleQuery = "foo=bar",
    exampleAnchor = "baz",
    exampleURL = exampleProtocol + "://" + exampleAuthority + exampleFullPath + "?" + exampleQuery + "#" + exampleAnchor;

@implementation CPURLTest : OJTestCase
{
}

- (void)testAbsolute
{
    var pathString = exampleFullPath,
        urlString = exampleURL,
        url = [CPURL URLWithString:urlString];

    [self assert:[url baseURL] equals:nil];

    [self assert:[url relativeString] equals:urlString];
    [self assert:[url absoluteString] equals:urlString];

    [self assert:[url relativePath] equals:pathString];
    [self assert:[url path] equals:pathString];

    [self assert:[url absoluteURL] same:url];

    [self assert:[url scheme] equals:exampleProtocol];
    [self assert:[url user] equals:exampleUser];
    [self assert:[url password] equals:examplePassword];
    [self assert:[url host] equals:exampleHost];
    [self assert:[url port] equals:examplePort];
    [self assert:[url parameterString] equals:exampleQuery];
    [self assert:[url fragment] equals:exampleAnchor];

    [self assert:[url pathExtension] equals:"php"];
    [self assert:[url lastPathComponent] equals:examplePathRelative];
}

- (void)testRelative
{
    var baseString = exampleProtocol + "://" + exampleAuthority + examplePathBase,
        pathString = examplePathRelative,
        urlString = examplePathRelative + "?" + exampleQuery + "#" + exampleAnchor,
        baseURL = [CPURL URLWithString:baseString],
        url = [CPURL URLWithString:urlString relativeToURL:baseURL];

    [self assert:[url baseURL] equals:baseURL];

    [self assert:[url relativeString] equals:urlString];
    [self assert:[url absoluteString] equals:exampleURL];

    [self assert:[url relativePath] equals:pathString];
    [self assert:[url path] equals:exampleFullPath];

    [self assert:[url absoluteURL] notSame:url];

    [self assert:[url scheme] equals:exampleProtocol];
    [self assert:[url user] equals:exampleUser];
    [self assert:[url password] equals:examplePassword];
    [self assert:[url host] equals:exampleHost];
    [self assert:[url port] equals:examplePort];
    [self assert:[url parameterString] equals:exampleQuery];
    [self assert:[url fragment] equals:exampleAnchor];

    [self assert:[url pathExtension] equals:"php"];
    [self assert:[url lastPathComponent] equals:examplePathRelative];
}

- (void)testRelativeNoBase
{
    var pathString = examplePathRelative,
        urlString = examplePathRelative + "?" + exampleQuery + "#" + exampleAnchor,
        url = [CPURL URLWithString:urlString];

    [self assert:[url baseURL] equals:nil];

    [self assert:[url relativeString] equals:urlString];
    [self assert:[url absoluteString] equals:urlString];

    [self assert:[url relativePath] equals:pathString];
    [self assert:[url path] equals:pathString];

    [self assert:[url absoluteURL] same:url];

    [self assert:[url scheme] equals:nil];
    [self assert:[url user] equals:nil];
    [self assert:[url password] equals:nil];
    [self assert:[url host] equals:nil];
    [self assert:[url port] equals:nil];
    [self assert:[url parameterString] equals:exampleQuery];
    [self assert:[url fragment] equals:exampleAnchor];

    [self assert:[url pathExtension] equals:"php"];
    [self assert:[url lastPathComponent] equals:examplePathRelative];
}

- (void)testUrlWithDoubleSlashRelativeToHttpUrl
{
    [self assert:"http://example2.com/b/a.html" equals:[[CPURL URLWithString:@"//example2.com/b/a.html" relativeToURL:[CPURL URLWithString:@"http://www.example.com/test/"]] absoluteString]];
}

- (void)testUrlWithDoubleSlashRelativeToHttpsUrl
{
    [self assert:"https://example2.com/b/a.html" equals:[[CPURL URLWithString:@"//example2.com/b/a.html" relativeToURL:[CPURL URLWithString:@"https://www.example.com/test/"]] absoluteString]];
}

- (void)testDeleteComponent
{
    var url = [CPURL URLWithString:exampleFullPath];

    url = [url URLByDeletingLastPathComponent];
    [self assert:[url absoluteString] equals:examplePathBase.substring(0, examplePathBase.length - 1)];

    url = [url URLByDeletingLastPathComponent];
    [self assert:[url absoluteString] equals:@"/"];

    url = [url URLByDeletingLastPathComponent];
    [self assert:[url absoluteString] equals:@"/"];

    url = [CPURL URLWithString:@"foo"];
    url = [url URLByDeletingLastPathComponent];
    [self assert:[url absoluteString] equals:@""];
}

- (void)testURLToString
{
    [self assert:String([CPURL URLWithString:exampleURL]) equals:exampleURL];
}

- (void)testIsEqual
{
    var url = [CPURL URLWithString:@"http://www.cappuccino-project.org"],
        url2 = [CPURL URLWithString:@"http://www.cappuccino-project.org"],
        url3 = [CPURL URLWithString:@"http://www.cappuccino-project.org/index.html"],
        url4 = [CPURL URLWithString:@"http://www.cappuccino-project.org//index.html"];

    [self assert:url equals:url];
    [self assert:url equals:url2];
    [self assert:url notEqual:url3];
    [self assert:url notEqual:[CPNull null]];
    [self assert:url3 equals:url4];
}

- (void)testIsEqualToURL
{
    var url = [CPURL URLWithString:@"http://www.cappuccino-project.org"],
        url2 = [CPURL URLWithString:@"http://www.cappuccino-project.org"],
        url3 = [CPURL URLWithString:@"http://www.cappuccino-project.org/index.html"];

    [self assertTrue:[url isEqualToURL:url]];
    [self assertTrue:[url isEqualToURL:url2]];
    [self assertFalse:[url isEqualToURL:url3]];
}

- (void)testQuery
{
    // Each as -[NSURL query] answers.
    [self assert:@"x=1&y=2" equals:[[CPURL URLWithString:@"http://x.org/a/b?x=1&y=2#frag"] query]];
    [self assert:nil equals:[[CPURL URLWithString:@"http://x.org/a/b"] query]];
    [self assert:nil equals:[[CPURL URLWithString:@"http://x.org/a/b#frag"] query]];
    [self assert:@"" equals:[[CPURL URLWithString:@"http://x.org/a/b?"] query]];
    [self assert:@"q=a%20b&z=%C3%A9" equals:[[CPURL URLWithString:@"http://x.org/a?q=a%20b&z=%C3%A9"] query] message:@"percent escapes are kept"];
    [self assert:@"k=v" equals:[[CPURL URLWithString:@"/rel/path?k=v"] query]];
    [self assert:@"a=b?c" equals:[[CPURL URLWithString:@"http://x.org?a=b?c"] query]];

    var base = [CPURL URLWithString:@"http://x.org/a/b?x=1"];

    [self assert:@"z=1" equals:[[CPURL URLWithString:@"c?z=1" relativeToURL:base] query]];
    [self assert:nil equals:[[CPURL URLWithString:@"c" relativeToURL:base] query] message:@"the base URL's query is not the URL's"];
}

- (void)testAtSignInThePathIsNotTheEndOfUserInfo
{
    var url = [CPURL URLWithString:@"https://shop.test/odata/Products/$filter(@f)/$each?@f=1"];

    [self assert:@"/odata/Products/$filter(@f)/$each" equals:[url path]];
    [self assert:@"shop.test" equals:[url host]];
    [self assert:nil equals:[url user]];
    [self assert:nil equals:[url password]];

    url = [CPURL URLWithString:@"https://shop.test/a:b@c/d"];

    [self assert:@"/a:b@c/d" equals:[url path]];
    [self assert:@"shop.test" equals:[url host]];
    [self assert:nil equals:[url user]];

    url = [CPURL URLWithString:@"https://shop.test:8080/a@b"];

    [self assert:@"/a@b" equals:[url path]];
    [self assert:@"shop.test" equals:[url host]];
    [self assert:8080 equals:[url port]];

    // In the query and the fragment too.
    url = [CPURL URLWithString:@"https://shop.test?x=a@b#c@d"];

    [self assert:@"shop.test" equals:[url host]];
    [self assert:nil equals:[url user]];
    [self assert:@"c@d" equals:[url fragment]];

    // Without an authority.
    [self assert:@"/odata/$filter(@f)/x" equals:[[CPURL URLWithString:@"/odata/$filter(@f)/x"] path]];
}

- (void)testUserInfoBeforeAPathWithAnAtSign
{
    var url = [CPURL URLWithString:@"https://user:pw@shop.test/a@b/c"];

    [self assert:@"user" equals:[url user]];
    [self assert:@"pw" equals:[url password]];
    [self assert:@"shop.test" equals:[url host]];
    [self assert:@"/a@b/c" equals:[url path]];

    url = [CPURL URLWithString:@"https://user@shop.test:8080/p?q=a@b"];

    [self assert:@"user" equals:[url user]];
    [self assert:@"shop.test" equals:[url host]];
    [self assert:@"/p" equals:[url path]];
}

@end
