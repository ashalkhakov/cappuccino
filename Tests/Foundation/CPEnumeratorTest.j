@import <Foundation/CPArray.j>
@import <Foundation/CPDictionary.j>
@import <Foundation/CPEnumerator.j>

@implementation CountingEnumerator : CPEnumerator
{
    int _next;
    int _count;
}

- (id)initWithCount:(int)aCount
{
    if (self = [super init])
    {
        _next = 0;
        _count = aCount;
    }

    return self;
}

- (id)nextObject
{
    return _next < _count ? _next++ : nil;
}

@end

@implementation CPEnumeratorTest : OJTestCase

- (void)testAllObjectsOfAnEnumeratorWithNextObjectOnly
{
    [self assert:[0, 1, 2, 3] equals:[[[CountingEnumerator alloc] initWithCount:4] allObjects]];
    [self assert:[] equals:[[[CountingEnumerator alloc] initWithCount:0] allObjects]];
}

- (void)testAllObjectsAreTheRemainingOnes
{
    var enumerator = [[CountingEnumerator alloc] initWithCount:4];

    [enumerator nextObject];

    [self assert:[1, 2, 3] equals:[enumerator allObjects]];
}

- (void)testAllObjectsExhaustTheEnumerator
{
    var enumerator = [[CountingEnumerator alloc] initWithCount:4];

    [enumerator allObjects];

    [self assert:[] equals:[enumerator allObjects]];
    [self assert:nil equals:[enumerator nextObject]];
}

- (void)testAllObjectsOfACollectionsEnumerators
{
    var array = [@"a", @"b", @"c"],
        enumerator = [array objectEnumerator];

    [self assert:[@"a", @"b", @"c"] equals:[enumerator allObjects]];
    [self assert:[@"c", @"b", @"a"] equals:[[array reverseObjectEnumerator] allObjects]];

    enumerator = [array objectEnumerator];
    [enumerator nextObject];
    [self assert:[@"b", @"c"] equals:[enumerator allObjects]];

    var dictionary = @{ @"one": 1 };

    [self assert:[@"one"] equals:[[dictionary keyEnumerator] allObjects]];
    [self assert:[1] equals:[[dictionary objectEnumerator] allObjects]];
}

@end
