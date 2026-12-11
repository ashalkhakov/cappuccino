@import <OJUnit/OJTestCase.j>


var exampleURL = "http://www.cappuccino-project.org";

@implementation CPURLRequestTest : OJTestCase
{
}

- (void)testClassMethods
{
    var url = [CPURL URLWithString:exampleURL],
        req = [CPURLRequest requestWithURL:url];

    [self assert:[req HTTPMethod] equals:@"GET"];
    [self assert:[req URL] equals:url];
}

- (void)testWithCredentials
{
    var url = [CPURL URLWithString:exampleURL],
        req = [CPURLRequest requestWithURL:url];

    [self assertFalse:[req withCredentials]];

    [req setWithCredentials:YES];
    [self assertTrue:[req withCredentials]];
}

- (void)testCopyHasItsOwnHeaderFields
{
    var req = [CPURLRequest requestWithURL:[CPURL URLWithString:exampleURL]];

    [req setValue:@"2" forHTTPHeaderField:@"B"];

    var copy = [req copy];

    [self assert:@"2" equals:[copy valueForHTTPHeaderField:@"B"]];

    [copy setValue:@"3" forHTTPHeaderField:@"C"];
    [req setValue:@"4" forHTTPHeaderField:@"D"];

    [self assert:nil equals:[req valueForHTTPHeaderField:@"C"] message:@"a header set on the copy is not set on the original"];
    [self assert:nil equals:[copy valueForHTTPHeaderField:@"D"] message:@"a header set on the original is not set on the copy"];
}

- (void)testCopyKeepsTimeoutIntervalAndCachePolicy
{
    var req = [CPURLRequest requestWithURL:[CPURL URLWithString:exampleURL] cachePolicy:CPURLRequestReturnCacheDataElseLoad timeoutInterval:7],
        copy = [req copy];

    [self assert:7 equals:[copy timeoutInterval]];
    [self assert:CPURLRequestReturnCacheDataElseLoad equals:[copy cachePolicy]];
    [self assert:[req valueForHTTPHeaderField:@"Cache-Control"] equals:[copy valueForHTTPHeaderField:@"Cache-Control"]];
}

- (void)testSetTimeoutInterval
{
    var req = [CPURLRequest requestWithURL:[CPURL URLWithString:exampleURL]];

    [self assert:60 equals:[req timeoutInterval]];

    [req setTimeoutInterval:9];
    [self assert:9 equals:[req timeoutInterval]];

    var copy = [req copy];

    [copy setTimeoutInterval:11];
    [self assert:9 equals:[req timeoutInterval]];
    [self assert:11 equals:[copy timeoutInterval]];
}

- (void)testSetNilValueRemovesHeaderField
{
    var req = [CPURLRequest requestWithURL:[CPURL URLWithString:exampleURL]];

    [req setValue:@"1" forHTTPHeaderField:@"A"];
    [req setValue:@"2" forHTTPHeaderField:@"B"];
    [req setValue:nil forHTTPHeaderField:@"A"];

    [self assert:nil equals:[req valueForHTTPHeaderField:@"A"]];
    [self assertFalse:[[[req allHTTPHeaderFields] allKeys] containsObject:@"A"] message:@"the header field is removed"];
    [self assert:@"2" equals:[req valueForHTTPHeaderField:@"B"]];
}

@end
