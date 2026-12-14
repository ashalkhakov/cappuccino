@import <Foundation/Foundation.j>

@implementation FoundationTest : OJTestCase

- (void)testFoundationImportsItsCollections
{
    // Looked up by name: a class nothing imported is not known to the compiler either.
    var names = [@"CPArray", @"CPMutableArray", @"CPDictionary", @"CPMutableDictionary", @"CPSet", @"CPMutableSet", @"CPCountedSet", @"CPIndexSet", @"CPCharacterSet"];

    for (var i = 0; i < names.length; i++)
        [self assertTrue:CPClassFromString(names[i]) != nil message:@"Foundation.j imports " + names[i]];
}

- (void)testCountedSetWithFoundationOnly
{
    var set = [CPClassFromString(@"CPCountedSet") new];

    [set addObject:@"a"];
    [set addObject:@"a"];

    [self assert:2 equals:[set countForObject:@"a"]];
}

@end
