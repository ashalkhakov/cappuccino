@import <Foundation/Foundation.j>
@import <Foundation/CPDecimalNumber.j>

@implementation CPPredicateTest : OJTestCase
{
    CPDictionary dict;
    CPArray simpleArray;
}

- (id)init
{
    self = [super init];

    if (self != nil)
    {
        var d,
            objects;

        dict = [[CPDictionary alloc] init];
        [dict setObject: @"Title" forKey:@"title"];

        var keys = [CPArray arrayWithObjects:@"Name",@"Age",@"Children"];
        objects = [CPArray arrayWithObjects:@"John",[CPNumber numberWithInt:34],[CPArray arrayWithObjects:@"Kid1", @"Kid2"]];

        d = [CPDictionary dictionaryWithObjects:objects forKeys:keys];
        [dict setObject:d forKey:@"Record1"];

        objects = [CPArray arrayWithObjects:@"Mary",[CPNumber numberWithInt:30],[CPArray arrayWithObjects:@"Kid1", @"Girl1"]];

        d = [CPDictionary dictionaryWithObjects:objects forKeys:keys];
        [dict setObject:d forKey:@"Record2"];

        simpleArray = [CPArray arrayWithObjects:@"a", @"b", @"ac", @"bc"];

    }
    return self;
}

- (void)testExpressionsInit
{
    var expression_keypath = [CPExpression expressionForKeyPath:@"name"];
    [self assertNotNull:expression_keypath message:"KeyPath Expression should not be nil"];
    [self assertTrue:[expression_keypath keyPath] == @"name" message:"-keyPath should not be \"name\""];

    var expression_str = [CPExpression expressionForConstantValue:@"j[a-z]an"];
    [self assertNotNull:expression_str message:"ConstantValue Expression should not be nil"];

    var expression_num = [CPExpression expressionForConstantValue:[CPNumber numberWithInt:1]];
    [self assertNotNull:expression_num message:"ConstantValue Expression should not be nil"];

    var expression_collection = [CPExpression expressionForConstantValue:[CPArray arrayWithObjects:@"a",@"b",@"d"]];
    [self assertNotNull:expression_collection message:"ConstantValue Expression should not be nil"];

    var expression_var = [CPExpression expressionForVariable:@"variable"];
    [self assertNotNull:expression_var message:"Variable Expression should not be nil"];

    var expression_function = [CPExpression expressionForFunction:@"sum:" arguments:[CPArray arrayWithObjects:expression_num,expression_num]];
    [self assertNotNull:expression_function message:"Function Expression should not be nil"];

    expression_function = [CPExpression expressionForFunction:expression_num selectorName:@"isEqual:" arguments:[CPArray arrayWithObjects:expression_num]];
    [self assertNotNull:expression_function message:"Function Expression with target and selector  should not be nil"];

    var expression_self = [CPExpression expressionForEvaluatedObject];
    [self assertNotNull:expression_self message:"Self Expression should not be nil"];

    var expression_aggregate = [CPExpression expressionForAggregate:[CPArray arrayWithObjects:expression_str,expression_num]];
    [self assertNotNull:expression_aggregate message:"Aggregate Expression should not be nil"];

    var expression_subquery = [CPExpression expressionForSubquery:expression_collection usingIteratorVariable:@"self" predicate:[CPPredicate predicateWithValue:YES]];
    [self assertNotNull:expression_subquery message:"Subquery Expression should not be nil"];

    var set = [CPExpression expressionForConstantValue:[CPSet setWithObjects:@"a",@"b",@"c"]],
        array = [CPExpression expressionForConstantValue:[CPArray arrayWithObjects:@"a",@"b",@"d"]],
        expression_intersect = [CPExpression expressionForIntersectSet:set with:array];

    [self assertNotNull:expression_intersect message:"IntersectSet Expression should not be nil"];

    var expression_unionset = [CPExpression expressionForUnionSet:set with:array];
    [self assertNotNull:expression_unionset message:"UnionSet Expression should not be nil"];

    var expression_minusset = [CPExpression expressionForMinusSet:set with:array];
    [self assertNotNull:expression_minusset message:"MinusSet Expression should not be nil"];

    var expression_block = [CPExpression expressionForBlock:function(obj, args, bindings)
    {
        return obj;
    } arguments:nil];

    [self assertNotNull:expression_block message:"Block Expression should not be nil"];

    var expression_conditional = [CPExpression expressionForConditional:[CPPredicate predicateWithValue:YES] trueExpression:expression_minusset falseExpression:expression_block];

    [self assertNotNull:expression_conditional message:"Conditional Expression should not be nil"];
}

- (void)testSetExpressionEvaluation
{
    var left = [CPExpression expressionForConstantValue:[CPSet setWithObjects:@"a", @"b", @"c"]],
        right = [CPExpression expressionForConstantValue:[CPArray arrayWithObjects:@"a", @"b", @"d"]];

    var expression = [CPExpression expressionForIntersectSet:left with:right],
        eval = [expression expressionValueWithObject:nil context:nil];
    [self assertTrue:[eval isEqualToSet:[CPSet setWithObjects:@"a", @"b"]] message:"Result should be {(a, b)}, is " + eval];

    expression = [CPExpression expressionForUnionSet:left with:right];
    eval = [expression expressionValueWithObject:nil context:nil];
    [self assertTrue:[eval isEqualToSet:[CPSet setWithObjects:@"a", @"b", @"c", @"d"]] message:"Result should be {(a, b, c, d)}, is " + eval];

    expression = [CPExpression expressionForMinusSet:left with:right];
    eval = [expression expressionValueWithObject:nil context:nil];
    [self assertTrue:[eval isEqualToSet:[CPSet setWithObjects:@"c"]] message:"Result should be {(c)}, is " + eval];
}

- (void)testFunctionExpressionEvaluation
{
    // Built-in function
    var args = [[CPExpression expressionForConstantValue:1], [CPExpression expressionForConstantValue:2], [CPExpression expressionForConstantValue:3]],
        function_exp = [CPExpression expressionForFunction:"sum:" arguments:args],
        pred = [[CPComparisonPredicate alloc] initWithLeftExpression:function_exp rightExpression:[CPExpression expressionForConstantValue:6] modifier:CPDirectPredicateModifier type:CPEqualToPredicateOperatorType options:0];

    [self assertTrue:[pred evaluateWithObject:nil] message:[pred description] + " should be true"];

    // Custom function
    var operand = [CPExpression expressionForConstantValue:@"text"],
        arg = [CPExpression expressionForConstantValue:2];
    function_exp = [CPExpression expressionForFunction:operand selectorName:@"substringFromIndex:" arguments:[arg]];
    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:function_exp rightExpression:[CPExpression expressionForConstantValue:@"xt"] modifier:CPDirectPredicateModifier type:CPEqualToPredicateOperatorType options:0];
    [self assertTrue:[pred evaluateWithObject:nil] message:[pred description] + " should be true"];
}

- (void)testFunctionExpressionDescription
{
    var source = [CPExpression expressionForVariable:@"source"],
        expression = [CPExpression expressionForFunction:source selectorName:@"valueForKey:" arguments:[[CPExpression expressionForConstantValue:@"location.latitude"]]];

    [self assert:@"FUNCTION($source, \"valueForKey:\" , \"location.latitude\")" equals:[expression description]];

    expression = [CPExpression expressionForFunction:[CPExpression expressionForKeyPath:@"name"] selectorName:@"compare:options:" arguments:[[CPExpression expressionForConstantValue:@"x"], [CPExpression expressionForConstantValue:1]]];
    [self assert:@"FUNCTION(name, \"compare:options:\" , \"x\", 1)" equals:[expression description]];

    expression = [CPExpression expressionForFunction:[CPExpression expressionForKeyPath:@"name"] selectorName:@"description" arguments:[]];
    [self assert:@"FUNCTION(name, \"description\")" equals:[expression description]];

    expression = [CPExpression expressionForFunction:@"sum:" arguments:[[CPExpression expressionForConstantValue:1], [CPExpression expressionForConstantValue:2]]];
    [self assert:@"sum:(1, 2)" equals:[expression description]];

    var formats = [
            @"FUNCTION(name, 'valueForKey:', 'length') > 2",
            @"FUNCTION(name, 'uppercaseString') == 'ANN'",
            @"FUNCTION(name, 'compare:options:', 'ann', 1) == 0"
        ];

    for (var i = 0; i < formats.length; i++)
    {
        var predicate = [CPPredicate predicateWithFormat:formats[i]],
            again = [CPPredicate predicateWithFormat:[predicate predicateFormat]];

        [self assert:predicate equals:again message:[predicate predicateFormat]];
        [self assert:[predicate predicateFormat] equals:[again predicateFormat]];
        [self assertTrue:[again evaluateWithObject:@{ @"name": @"Ann" }] message:[again predicateFormat]];
        [self assertFalse:[again evaluateWithObject:@{ @"name": @"Bo" }] message:[again predicateFormat]];
    }
}

- (void)testVariableExpressionEvaluation
{
    // Replace with constant
    var expression = [CPExpression expressionForVariable:@"variable"],
        bindings = [CPDictionary dictionaryWithObject:20 forKey:@"variable"],
        eval = [expression expressionValueWithObject:@"variable" context:bindings];
    [self assertTrue:(eval == 20) message:"'" + eval  + "' should be 20"];

    // Replace with constant expression
    bindings = [CPDictionary dictionaryWithObject:[CPExpression expressionForConstantValue:10] forKey:@"variable"];
    eval = [expression expressionValueWithObject:nil context:bindings];
    [self assertTrue:(eval == 10) message:"'" + eval  + "' should be 10"];

    // Replace with keypath expression
    bindings = [CPDictionary dictionaryWithObject:[CPExpression expressionForKeyPath:@"Record1.Age"] forKey:@"variable"];
    eval = [expression expressionValueWithObject:dict context:bindings];
    [self assertTrue:(eval == 34) message:"'" + eval  + "' should be 34"];
}

- (void)testSubqueryExpressionEvaluation
{
    var collection = [CPExpression expressionForKeyPath:@"Record1.Children"],
        iteratorVariable = @"x",
        predicate = [CPPredicate predicateWithFormat:@"$x BEGINSWITH $KidVariable"];

    var expression = [CPExpression expressionForSubquery:collection usingIteratorVariable:iteratorVariable predicate:predicate],
        eval = [expression expressionValueWithObject:dict context:@{"KidVariable":[CPExpression expressionForConstantValue:"Kid"]}],
        expected = [CPArray arrayWithObjects:"Kid1", "Kid2"];
    [self assertTrue:([eval isEqual:expected]) message:"'" + [expression predicateFormat]  + "' result is "+ eval + "but should be " + expected];
}

- (void)testSubqueryOverNilIsNil
{
    var subquery = [CPExpression expressionForSubquery:[CPExpression expressionForKeyPath:@"tags"] usingIteratorVariable:@"t" predicate:[CPPredicate predicateWithFormat:@"$t != 'a'"]],
        count = [CPExpression expressionForFunction:subquery selectorName:@"valueForKeyPath:" arguments:[[CPExpression expressionForConstantValue:@"@count"]]],
        absent = @{},
        empty = @{ @"tags": [] },
        some = @{ @"tags": [@"a", @"b"] },
        compare = function(anExpression, aType, aValue)
        {
            return [CPComparisonPredicate predicateWithLeftExpression:anExpression rightExpression:[CPExpression expressionForConstantValue:aValue] modifier:CPDirectPredicateModifier type:aType options:0];
        };

    [self assert:nil equals:[subquery expressionValueWithObject:absent context:nil]];
    [self assert:[] equals:[subquery expressionValueWithObject:empty context:nil]];
    [self assert:[@"b"] equals:[subquery expressionValueWithObject:some context:nil]];

    [self assertTrue:[compare(subquery, CPEqualToPredicateOperatorType, nil) evaluateWithObject:absent]];
    [self assertFalse:[compare(subquery, CPEqualToPredicateOperatorType, nil) evaluateWithObject:empty]];

    [self assertTrue:[compare(count, CPNotEqualToPredicateOperatorType, 0) evaluateWithObject:absent]];
    [self assertFalse:[compare(count, CPEqualToPredicateOperatorType, 0) evaluateWithObject:absent]];
    [self assertFalse:[compare(count, CPLessThanPredicateOperatorType, 1) evaluateWithObject:absent]];
    [self assertFalse:[compare(count, CPGreaterThanPredicateOperatorType, 0) evaluateWithObject:absent]];
    [self assertTrue:[compare(count, CPEqualToPredicateOperatorType, nil) evaluateWithObject:absent]];

    [self assertTrue:[compare(count, CPEqualToPredicateOperatorType, 0) evaluateWithObject:empty]];
    [self assertTrue:[compare(count, CPLessThanPredicateOperatorType, 1) evaluateWithObject:empty]];
    [self assertFalse:[compare(count, CPEqualToPredicateOperatorType, nil) evaluateWithObject:empty]];
    [self assertTrue:[compare(count, CPEqualToPredicateOperatorType, 1) evaluateWithObject:some]];
}

- (void)testBlockExpressionEvaluation
{
    var block = function(obj, args, bindings)
    {
        return [obj stringByAppendingString:[args componentsJoinedByString:"-"]];
    };

    var expression = [CPExpression expressionForBlock:block arguments:[[CPExpression expressionForConstantValue:"A"], [CPExpression expressionForConstantValue:"B"]]];

    var eval = [expression expressionValueWithObject:"OBJ" context:@{}];
    [self assertTrue:([eval isEqual:"OBJA-B"]) message:"'" + [expression description]  + "' result is "+ eval + "but should be " + "OBJA-B"];
}

- (void)testConditionalExpressionEvaluation
{
    var expression = [CPExpression expressionForConditional:[CPPredicate predicateWithFormat:"SELF = $variable"] trueExpression:[CPExpression expressionForConstantValue:"TRUE_EXP"] falseExpression:[CPExpression expressionForConstantValue:"FALSE_EXP"]];

    var eval = [expression expressionValueWithObject:"OBJ" context:@{"variable":"OBJ"}];
    [self assertTrue:([eval isEqual:"TRUE_EXP"]) message:"'" + [expression description]  + "' result is "+ eval + "but should be " + "TRUE_EXP"];
}

- (void)testOptions
{
    var pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"àa"] rightExpression:[CPExpression expressionForConstantValue:@"aà"] modifier:CPDirectPredicateModifier type:CPLikePredicateOperatorType options:3];
    [self assertTrue:[pred evaluateWithObject:nil] message:"/" + [pred description]  + "/ should be true"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"aB"] rightExpression:[CPExpression expressionForConstantValue:@"Ab"] modifier:CPDirectPredicateModifier type:CPLikePredicateOperatorType options:1];
    [self assertTrue:[pred evaluateWithObject:nil] message:"/" + [pred description]  + "/ should be true"];
}

- (void)testModifier
{
    var pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForKeyPath:@"Record2.Children"] rightExpression:[CPExpression expressionForConstantValue:@"Gi"] modifier:CPAnyPredicateModifier type:CPBeginsWithPredicateOperatorType options:0];
    [self assertTrue:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be true"];

        pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForKeyPath:@"Record1.Children"] rightExpression:[CPExpression expressionForConstantValue:@"Kid"] modifier:CPAllPredicateModifier type:CPBeginsWithPredicateOperatorType options:0];
    [self assertTrue:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be true"];
}

- (void)testModifierOverNil
{
    var absent = @{},
        nullTags = @{ @"tags": [CPNull null] },
        empty = @{ @"tags": [] };

    [self assertFalse:[[CPPredicate predicateWithFormat:@"ANY tags == 'a'"] evaluateWithObject:absent]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"ALL tags == 'a'"] evaluateWithObject:absent]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"NONE tags == 'a'"] evaluateWithObject:absent]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"ANY tags != 'a'"] evaluateWithObject:absent]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"ALL tags != 'a'"] evaluateWithObject:absent]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"ANY tags == nil"] evaluateWithObject:absent]];

    [self assertFalse:[[CPPredicate predicateWithFormat:@"ANY tags == 'a'"] evaluateWithObject:nullTags]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"ALL tags == 'a'"] evaluateWithObject:nullTags]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"NONE tags == 'a'"] evaluateWithObject:nullTags]];

    [self assertFalse:[[CPPredicate predicateWithFormat:@"ANY tags == 'a'"] evaluateWithObject:empty]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"ALL tags == 'a'"] evaluateWithObject:empty]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"NONE tags == 'a'"] evaluateWithObject:empty]];

    [self assertThrows:function() { [[CPPredicate predicateWithFormat:@"ANY tags == 'a'"] evaluateWithObject:@{ @"tags": @"a" }]; }];
    [self assertThrows:function() { [[CPPredicate predicateWithFormat:@"ALL tags == 5"] evaluateWithObject:@{ @"tags": 5 }]; }];
}

- (void)testOperators
{
    var pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:"Farenight 451"] rightExpression:[CPExpression expressionForConstantValue:"(F|g)\\w+\\s\\d{3}"] modifier:CPDirectPredicateModifier type:CPMatchesPredicateOperatorType options:2];
   [self assertTrue:[pred evaluateWithObject:nil] message:"'" + [pred description]  + "' should be true"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"b"] rightExpression:[CPExpression expressionForConstantValue:@"[a-c]"] modifier:CPDirectPredicateModifier type:CPLikePredicateOperatorType options:1];
   // LIKE has * and ? only: brackets are brackets, as in Cocoa, where this is false.
   [self assertFalse:[pred evaluateWithObject:nil] message:"'" + [pred description]  + "' should be false"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"B?"] rightExpression:[CPExpression expressionForConstantValue:@"b\\?"] modifier:CPDirectPredicateModifier type:CPLikePredicateOperatorType options:1];
   [self assertTrue:[pred evaluateWithObject:nil] message:"'" + [pred description]  + "' should be true"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"Aa"] rightExpression:[CPExpression expressionForConstantValue:@"ab"] modifier:CPDirectPredicateModifier type:CPLessThanPredicateOperatorType options:0];
   [self assertTrue:[pred evaluateWithObject:nil] message:"'" + [pred description]  + "' should be true"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"Ac"] rightExpression:[CPExpression expressionForConstantValue:@"ab"] modifier:CPDirectPredicateModifier type:CPLessThanPredicateOperatorType options:2];
   [self assertTrue:[pred evaluateWithObject:nil] message:"'" + [pred description]  + "' should be true"];

}

- (void)testCompoundPredicate
{
    var predOne = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForKeyPath:@"Record1.Name"] rightExpression:[CPExpression expressionForConstantValue:@"J"] modifier:CPDirectPredicateModifier type:CPBeginsWithPredicateOperatorType options:0],
        predTwo = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForKeyPath:@"Record1.Age"] rightExpression:[CPExpression expressionForConstantValue:[CPNumber numberWithInt:40]] modifier:CPDirectPredicateModifier type:CPLessThanPredicateOperatorType options:0],
        pred = [[CPCompoundPredicate alloc] initWithType:CPAndPredicateType subpredicates:[CPArray arrayWithObjects:predOne,predTwo]];

    [self assertTrue:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be true"];
}

- (void)testBeginsWithEndsWithPredicate
{
    // This always worked
    var data = ["To", "Tom", "Tomb", "Tomboy"],
        pred = [CPPredicate predicateWithFormat:@"SELF beginsWith 'To'"],
        result = [data filteredArrayUsingPredicate:pred];

    [self assertTrue:result.length === 4 message:"'" + [pred description] + "' should return [\"To\", \"Tom\", \"Tomb\", \"Tomboy\"]"];

    // Make sure beginsWith comparison string longer than source strings works
    pred = [CPPredicate predicateWithFormat:@"SELF beginsWith 'Tomb'"];
    result = [data filteredArrayUsingPredicate:pred];

    [self assertTrue:[result isEqual:["Tomb", "Tomboy"]] message:"'" + [pred description] + "' should return [\"Tomb\", \"Tomboy\"]"];

    // Make sure endsWith comparison string longer than source strings works
    pred = [CPPredicate predicateWithFormat:@"SELF endsWith 'boy'"];
    result = [data filteredArrayUsingPredicate:pred];

    [self assertTrue:[result isEqual:["Tomboy"]] message:"'" + [pred description] + "' should return [\"Tomboy\"]"];
}

- (void)testNilComparisons
{
    // Custom Selector Predicate
    var pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForKeyPath:@"Record1.Name"] rightExpression:[CPExpression expressionForConstantValue:nil] customSelector:@selector(yes:)];

    [self assertTrue:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be true"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:nil] rightExpression:[CPExpression expressionForConstantValue:nil] customSelector:@selector(yes:)];

    [self assertFalse:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be false"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForKeyPath:@"Record1.Name"] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPBeginsWithPredicateOperatorType options:0];

    [self assertFalse:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be false"];

    // Predicates with operators
    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForKeyPath:@"Record1.Age"] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPGreaterThanPredicateOperatorType options:0];

    [self assertFalse:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be false"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:nil] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPGreaterThanOrEqualToPredicateOperatorType options:0];

    [self assertTrue:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be true"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:nil] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPBeginsWithPredicateOperatorType options:0];

    [self assertFalse:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be false"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:nil] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPEqualToPredicateOperatorType options:0];

    [self assertTrue:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be true"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:nil] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPNotEqualToPredicateOperatorType options:0];

    [self assertFalse:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be false"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"Something"] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPEqualToPredicateOperatorType options:0];

    [self assertFalse:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be false"];

    pred = [[CPComparisonPredicate alloc] initWithLeftExpression:[CPExpression expressionForConstantValue:@"Something"] rightExpression:[CPExpression expressionForConstantValue:nil] modifier:CPDirectPredicateModifier type:CPNotEqualToPredicateOperatorType options:0];

    [self assertTrue:[pred evaluateWithObject:dict] message:"'" + [pred description]  + "' should be true"];
}

- (void)testPredicateParsing
{
    var predicate;
    // TEST String
    predicate = [CPPredicate predicateWithFormat: @"%K == %@", @"Record1.Name", @"John"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"%K MATCHES[c] %@", @"Record1.Name", @"john"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"%K BEGINSWITH %@", @"Record1.Name", @"Jo"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"(%K == %@) AND (%K == %@)", @"Record1.Name", @"John", @"Record2.Name", @"Mary"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    // TEST integer
    predicate = [CPPredicate predicateWithFormat: @"%K == %d", @"Record1.Age", 34];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"%K < %d", @"Record1.Age", 40];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"%K BETWEEN %@", @"Record1.Age", @[20, 40]];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"Record1.Age BETWEEN {%f,%f}", 20, 40];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"(%K == %d) OR (%K == %d)", @"Record1.Age", 34, @"Record2.Age", 34];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    // TEST float
    predicate = [CPPredicate predicateWithFormat: @"%K < %f", @"Record1.Age", 40.5];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"%f > %K", 40.5, @"Record1.Age"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    // TEST KeyPath
    predicate = [CPPredicate predicateWithFormat: @"%@ IN %K", @"Kid1", @"Record1.Children"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"%K CONTAINS %@", @"Record1.Children", @"Kid1"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat: @"ANY %K == %@", @"Record2.Children", @"Girl1"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    // Test Aggregate
    predicate = [CPPredicate predicateWithFormat:@"{Record1.Name, Record1.Age} = {'John',34}"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    // Test Symbolic token
    predicate = [CPPredicate predicateWithFormat:@"Record1.Children[  FIRST ] = 'Kid1'"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat:@"Record1.Children[1] = 'Kid2'"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat:@"Record1.Children[count:(Record1.Children) - 1] = 'Kid2'"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:[predicate description] + " should be true"];

    // Test arithm
    var n = 2;
    predicate = [CPPredicate predicateWithFormat:@"SELF +1 = 3"];
    [self assertTrue:[predicate evaluateWithObject:n] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat:@"SELF- 1 = 1"];
    [self assertTrue:[predicate evaluateWithObject:n] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat:@"SELF / 2 = 1"];
    [self assertTrue:[predicate evaluateWithObject:n] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat:@"SELF / 2 = 1"];
    [self assertTrue:[predicate evaluateWithObject:n] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat:@"SELF* 2 = 4"];
    [self assertTrue:[predicate evaluateWithObject:n] message:[predicate description] + " should be true"];

    predicate = [CPPredicate predicateWithFormat:@"SELF** 3 = 8"];
    [self assertTrue:[predicate evaluateWithObject:n] message:[predicate description] + " should be true"];

    // TEST Operator type
    predicate = [CPPredicate predicateWithFormat: @"a CONTAINS[c] \"b\""];
    [self assertTrue:([predicate predicateOperatorType] == CPContainsPredicateOperatorType) message:[predicate description] + " operator should be a CPContainsPredicateOperatorType"];

    predicate = [CPPredicate predicateWithFormat: @"a BETWEEN {%f,%f}", 20, 40];
    [self assertTrue:([predicate predicateOperatorType] == CPBetweenPredicateOperatorType) message:[predicate description] + " operator should be a CPBetweenPredicateOperatorType"];

    // TEST Empty string
    predicate = [CPPredicate predicateWithFormat: @"a CONTAINS \"\""];
    [self assertNotNull:predicate message:[predicate description] + " should not be nil"];

    // TEST variable
    predicate = [CPPredicate predicateWithFormat: @"$x CONTAINS \"\""];
    [self assertTrue:[[predicate leftExpression] expressionType] == CPVariableExpressionType message:"Left Expression should be a CPVariableExpressionType"];

    // TEST variable inside keypath
    predicate = [CPPredicate predicateWithFormat: @"Record1.$age = 34"];
    var bindings = [CPDictionary dictionaryWithObject:@"Age" forKey:@"age"];
    [self assertTrue:[predicate evaluateWithObject:dict substitutionVariables:bindings] message:"Predicate " + predicate + " should evaluate to TRUE"];

    predicate = [CPPredicate predicateWithFormat: @"$record.Age = 34"];
    [bindings setObject:[CPExpression expressionForKeyPath:@"Record1"] forKey:@"record"];
    [self assertTrue:[predicate evaluateWithObject:dict substitutionVariables:bindings] message:"Predicate " + predicate + " should evaluate to TRUE"];

    predicate = [CPPredicate predicateWithFormat: @"$record.$age = 34"];
    [self assertTrue:[predicate evaluateWithObject:dict substitutionVariables:bindings] message:"Predicate " + predicate + " should evaluate to TRUE"];

    // TEST built-in functions
    predicate = [CPPredicate predicateWithFormat: @"sum:(1,1) = 2"];
    [self assertTrue:[predicate evaluateWithObject:nil] message:"Predicate " + predicate + " should evaluate to TRUE"];

    predicate = [CPPredicate predicateWithFormat: @"multiply:by:(5,3) = 15"];
    [self assertTrue:[predicate evaluateWithObject:nil] message:"Predicate " + predicate + " should evaluate to TRUE"];

    // TEST custom functions
    predicate = [CPPredicate predicateWithFormat:@"FUNCTION('a/path', 'lastPathComponent') = 'path'"];
    [self assertTrue:[predicate evaluateWithObject:nil] message:"Predicate " + predicate + " should evaluate to TRUE"];

    predicate = [CPPredicate predicateWithFormat:@"FUNCTION('a/path', 'substringFromIndex:', 2) = 'path'"];
    [self assertTrue:[predicate evaluateWithObject:nil] message:"Predicate " + predicate + " should evaluate to TRUE"];

    predicate = [CPPredicate predicateWithFormat:@"FUNCTION('toto', 'stringByReplacingOccurrencesOfString:withString:', 'o', 'a') == 'tata'"];
    [self assertTrue:[predicate evaluateWithObject:nil] message:"Predicate " + predicate + " should be TRUE"];

    // TEST Subquery -- This means: search people who have 2 boys.
    predicate = [CPPredicate predicateWithFormat: @"SUBQUERY(Record1.Children, $x, $x BEGINSWITH $Begining)[SIZE] = 2"];
    [self assertTrue:[predicate evaluateWithObject:dict substitutionVariables:@{"Begining":"Kid"}] message:"Predicate " + predicate + " should evaluate to TRUE"];

    // Test Set expressions
    // Parsing is ok but the evaluation of this predicate will return NO because:
    // - lhs will evaluate to a CPSet and rhs to a CPArray (aggregate exp). Comparing sets against arrays will always fail in CPComparisonPredicate. This is also cocoa behavior but i guess it's for historical reasons (set expressions are 10.5+) and should be changed in capp in my opinion.
    var object = [CPDictionary dictionaryWithObject:[CPSet setWithObjects:@"a"] forKey:"a"],
        result = [CPSet setWithObjects:@"a",@"b"];

    predicate = [CPPredicate predicateWithFormat:@"a UNION {'b'} = {'a','b'}"];
    var left = [[predicate leftExpression] expressionValueWithObject:object context:nil];
    [self assertTrue:[left isEqualToSet:result] message:"Expression eval " + left + " should be " + result];

    predicate = [CPPredicate predicateWithFormat:@"TERNARY(Record1.Children[SIZE] = 1, 'Single', Record1.Name) = 'John'"];
    [self assertTrue:[predicate evaluateWithObject:dict] message:"Predicate " + predicate + " should evaluate to TRUE"];
}

- (void)testVariableInFormatIsItsName
{
    var predicate = [CPPredicate predicateWithFormat:@"$s == 1"],
        variable = [[predicate leftExpression] variable];

    [self assert:CPVariableExpressionType equals:[[predicate leftExpression] expressionType]];
    [self assertTrue:variable === @"s" message:@"-variable should be the string \"s\", was " + variable + @" (" + typeof variable + @")"];
    [self assert:[CPExpression expressionForVariable:@"s"] equals:[predicate leftExpression]];
    [self assert:@"$s == 1" equals:[predicate predicateFormat]];

    [self assertTrue:[predicate evaluateWithObject:nil substitutionVariables:@{ @"s": 1 }]];
    [self assertFalse:[predicate evaluateWithObject:nil substitutionVariables:@{ @"s": 2 }]];

    predicate = [CPPredicate predicateWithFormat:@"$first_Name2 == name"];
    variable = [[predicate leftExpression] variable];
    [self assertTrue:variable === @"first_Name2" message:@"-variable should be the string \"first_Name2\", was " + variable];
    [self assertTrue:[predicate evaluateWithObject:@{ @"name": @"John" } substitutionVariables:@{ @"first_Name2": @"John" }]];

    // A variable in a key path.
    predicate = [CPPredicate predicateWithFormat:@"$person.Name == 'John'"];
    [self assertTrue:[predicate evaluateWithObject:nil substitutionVariables:@{ @"person": [dict objectForKey:@"Record1"] }]];
    [self assertFalse:[predicate evaluateWithObject:nil substitutionVariables:@{ @"person": [dict objectForKey:@"Record2"] }]];

    predicate = [[CPPredicate predicateWithFormat:@"Record1.Name == $name"] predicateWithSubstitutionVariables:@{ @"name": @"John" }];
    [self assertTrue:[predicate evaluateWithObject:dict]];

    [self assertNull:[CPPredicate predicateWithFormat:@"$ == 1"] message:@"a $ without a name is not a variable"];
}

- (void)testCompoundPredicateWithSubstitutionVariables
{
    var predicate = [CPPredicate predicateWithFormat:@"SELF > $min AND SELF < $max"],
        substituted = [predicate predicateWithSubstitutionVariables:@{ @"min": 1, @"max": 4 }];

    [self assert:CPAndPredicateType equals:[substituted compoundPredicateType]];
    [self assert:2 equals:[[substituted subpredicates] count]];
    [self assert:@"SELF > 1 AND SELF < 4" equals:[substituted predicateFormat]];
    [self assert:[2, 3] equals:[[1, 2, 3, 4] filteredArrayUsingPredicate:substituted]];

    substituted = [[CPPredicate predicateWithFormat:@"NOT (SELF == $one OR SELF == $other)"] predicateWithSubstitutionVariables:@{ @"one": 1, @"other": 4 }];

    [self assert:[2, 3] equals:[[1, 2, 3, 4] filteredArrayUsingPredicate:substituted]];
}

- (void)testSubqueryVariableInFormatIsItsName
{
    var predicate = [CPPredicate predicateWithFormat:@"SUBQUERY(Record1.Children, $x, $x BEGINSWITH 'Kid')[SIZE] = 2"],
        subquery = [[[predicate leftExpression] arguments] objectAtIndex:0],
        variable = [subquery variable];

    [self assert:CPSubqueryExpressionType equals:[subquery expressionType]];
    [self assertTrue:variable === @"x" message:@"-variable should be the string \"x\", was " + variable + @" (" + typeof variable + @")"];
    [self assert:@"SUBQUERY(Record1.Children, $x, $x BEGINSWITH \"Kid\")" equals:[subquery predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:dict]];

    var made = [CPExpression expressionForSubquery:[subquery collection] usingIteratorVariable:@"x" predicate:[CPPredicate predicateWithFormat:@"$x BEGINSWITH 'Kid'"]];

    [self assertTrue:[made variable] === @"x"];
    [self assert:made equals:subquery];
    [self assert:[@"Kid1", @"Kid2"] equals:[made expressionValueWithObject:dict context:nil]];

    var archived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:subquery]];

    [self assert:subquery equals:archived];
    [self assertTrue:[archived variable] === @"x"];
    [self assert:[@"Kid1", @"Kid2"] equals:[archived expressionValueWithObject:dict context:nil]];
}

- (void)testMatchesTheWholeString
{
    // Each as [[NSPredicate predicateWithFormat:@"SELF MATCHES %@", pattern] evaluateWithObject:string] answers,
    // and with MATCHES[c].
    var cases = [
            [@"hello world", @"hello", NO, NO],
            [@"hello world", @"hello.*", YES, YES],
            [@"hello world", @".*world", YES, YES],
            [@"hello", @"hello", YES, YES],
            [@"hello", @"hell", NO, NO],
            [@"hello", @"ello", NO, NO],
            [@"hello", @"h.*o", YES, YES],
            [@"hello", @"a|hello", YES, YES],
            [@"hello", @"hel|lo", NO, NO],
            [@"HELLO", @"hello", NO, YES],
            [@"abc", @"", NO, NO],
            [@"abc", @"^abc$", YES, YES],
            [@"abc", @"^ab", NO, NO],
            [@"a\nb", @"a.b", YES, YES]
        ];

    for (var i = 0; i < cases.length; i++)
    {
        var message = @"'" + cases[i][0] + @"' MATCHES '" + cases[i][1] + @"'";

        [self assert:cases[i][2] equals:[[CPPredicate predicateWithFormat:@"SELF MATCHES %@", cases[i][1]] evaluateWithObject:cases[i][0]] message:message];
        [self assert:cases[i][3] equals:[[CPPredicate predicateWithFormat:@"SELF MATCHES[c] %@", cases[i][1]] evaluateWithObject:cases[i][0]] message:message + @" [c]"];
    }

    // The same predicate evaluated again answers the same.
    var predicate = [CPPredicate predicateWithFormat:@"SELF MATCHES 'a+'"];

    [self assertTrue:[predicate evaluateWithObject:@"aaa"]];
    [self assertTrue:[predicate evaluateWithObject:@"aaa"]];
    [self assert:[@"a", @"aa"] equals:[[@"a", @"ab", @"aa", @"ba"] filteredArrayUsingPredicate:predicate]];
}

- (void)testSubtractFunction
{
    var five = [CPExpression expressionForConstantValue:5],
        three = [CPExpression expressionForConstantValue:3],
        expression = [CPExpression expressionForFunction:@"from:subtract:" arguments:[five, three]];

    [self assert:@"from:subtract:" equals:[expression function]];
    [self assert:2 equals:[expression expressionValueWithObject:nil context:nil]];

    // What a format's a - b is.
    var predicate = [CPPredicate predicateWithFormat:@"a - b > 0"];

    [self assert:CPFunctionExpressionType equals:[[predicate leftExpression] expressionType]];
    [self assert:@"from:subtract:" equals:[[predicate leftExpression] function]];
    [self assertTrue:[predicate evaluateWithObject:@{ @"a": 5, @"b": 3 }]];
    [self assertFalse:[predicate evaluateWithObject:@{ @"a": 3, @"b": 5 }]];
    [self assert:[CPExpression expressionForFunction:@"from:subtract:" arguments:[[CPExpression expressionForKeyPath:@"a"], [CPExpression expressionForKeyPath:@"b"]]] equals:[predicate leftExpression]];

    // The name the function had here, misspelt, still makes it.
    var misspelt = [CPExpression expressionForFunction:@"from:substract:" arguments:[five, three]];

    [self assert:2 equals:[misspelt expressionValueWithObject:nil context:nil]];
    [self assert:@"from:subtract:" equals:[misspelt function]];
    [self assert:expression equals:misspelt];
    [self assert:2 equals:[CPPredicateUtilities from:5 substract:3]];
}

- (void)testCustomSelectorPredicateParsing
{
    var predicate = [CPPredicate predicateWithFormat:@"SELF isKindOfClass: %@", [CPArray class]];

    [self assert:CPCustomSelectorPredicateOperatorType equals:[predicate predicateOperatorType]];
    [self assert:@selector(isKindOfClass:) equals:[predicate customSelector]];
    [self assertTrue:[predicate evaluateWithObject:[CPArray array]]];
    [self assertFalse:[predicate evaluateWithObject:@{}]];

    var negated = [CPPredicate predicateWithFormat:@"NOT SELF isKindOfClass: %@", [CPArray class]];

    [self assertFalse:[negated evaluateWithObject:[CPArray array]]];
    [self assertTrue:[negated evaluateWithObject:@{}]];

    // A parse failure is reported through CPLogConsole, which is captured here.
    var logConsole = CPLogConsole,
        messages = [];

    CPLogConsole = function(aString)
    {
        messages.push(aString);
    };

    try
    {
        [self assertNull:[CPPredicate predicateWithFormat:@"ANY SELF isKindOfClass: %@", [CPArray class]]];
    }
    finally
    {
        CPLogConsole = logConsole;
    }

    [self assertTrue:messages.length > 0];
}

- (void)testDottedKeyPathInFormatIsOneKeyPath
{
    var object = @{ @"category": @{ @"name": @"x", @"owner": @{ @"city": @"Oslo" } } },
        predicate = [CPPredicate predicateWithFormat:@"category.name == 'x'"],
        left = [predicate leftExpression];

    [self assert:CPKeyPathExpressionType equals:[left expressionType]];
    [self assert:@"category.name" equals:[left keyPath]];
    [self assert:CPEvaluatedObjectExpressionType equals:[[left operand] expressionType]];
    [self assert:[CPExpression expressionForKeyPath:@"category.name"] equals:left];
    [self assert:@"category.name == \"x\"" equals:[predicate predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:object]];

    predicate = [CPPredicate predicateWithFormat:@"category.owner.city == 'Oslo'"];
    left = [predicate leftExpression];

    [self assert:@"category.owner.city" equals:[left keyPath]];
    [self assert:CPEvaluatedObjectExpressionType equals:[[left operand] expressionType]];
    [self assert:@"category.owner.city == \"Oslo\"" equals:[predicate predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:object]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"category.owner.city == 'Rome'"] evaluateWithObject:object]];

    // SELF is where a key path starts anyway.
    left = [[CPPredicate predicateWithFormat:@"SELF.category.name == 'x'"] leftExpression];

    [self assert:@"category.name" equals:[left keyPath]];
    [self assert:CPEvaluatedObjectExpressionType equals:[[left operand] expressionType]];

    left = [[CPPredicate predicateWithFormat:@"%K.city == 'Oslo'", @"category.owner"] leftExpression];

    [self assert:@"category.owner.city" equals:[left keyPath]];
    [self assert:@"Oslo" equals:[left expressionValueWithObject:object context:nil]];
}

- (void)testKeyPathOfAnotherExpressionInFormat
{
    var object = @{ @"items": [@{ @"price": 2 }, @{ @"price": 5 }] },
        person = @{ @"address": @{ @"city": @"Oslo" } },
        predicate = [CPPredicate predicateWithFormat:@"$s.address.city == 'Oslo'"],
        left = [predicate leftExpression];

    // The whole path from the variable, and not a key path of a key path of it.
    [self assert:CPVariableExpressionType equals:[[left operand] expressionType]];
    [self assert:@"address.city" equals:[left keyPath]];
    [self assert:@"$s.address.city == \"Oslo\"" equals:[predicate predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:nil substitutionVariables:@{ @"s": person }]];

    predicate = [CPPredicate predicateWithFormat:@"SUBQUERY(items, $i, $i.price > 3).@count > 0"];
    left = [predicate leftExpression];

    [self assert:CPSubqueryExpressionType equals:[[left operand] expressionType]];
    [self assert:@"@count" equals:[left keyPath]];
    [self assert:@"SUBQUERY(items, $i, $i.price > 3).@count > 0" equals:[predicate predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:object]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"SUBQUERY(items, $i, $i.price > 5).@count > 0"] evaluateWithObject:object]];
}

- (void)testCollectionOperatorWithAKeyPathInFormat
{
    var object = @{ @"products": [@{ @"unitPrice": 30, @"size": @{ @"width": 2 } }, @{ @"unitPrice": 15, @"size": @{ @"width": 7 } }] },
        predicate = [CPPredicate predicateWithFormat:@"products.@sum.unitPrice > 40"],
        left = [predicate leftExpression];

    [self assert:CPKeyPathExpressionType equals:[left expressionType]];
    [self assert:@"products.@sum.unitPrice" equals:[left keyPath]];
    [self assert:CPEvaluatedObjectExpressionType equals:[[left operand] expressionType]];
    [self assert:@"products.@sum.unitPrice > 40" equals:[predicate predicateFormat]];
    [self assert:45 equals:[left expressionValueWithObject:object context:nil]];
    [self assertTrue:[predicate evaluateWithObject:object]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"products.@sum.unitPrice > 45"] evaluateWithObject:object]];

    left = [[CPPredicate predicateWithFormat:@"products.@max.size.width > 2"] leftExpression];

    [self assert:@"products.@max.size.width" equals:[left keyPath]];
    [self assert:7 equals:[left expressionValueWithObject:object context:nil]];

    // An operator a key path starts with, and one it ends with.
    left = [[CPPredicate predicateWithFormat:@"@min.unitPrice == 15"] leftExpression];

    [self assert:@"@min.unitPrice" equals:[left keyPath]];
    [self assert:15 equals:[left expressionValueWithObject:[object objectForKey:@"products"] context:nil]];

    left = [[CPPredicate predicateWithFormat:@"@count > 1"] leftExpression];

    [self assert:@"@count" equals:[left keyPath]];
    [self assert:@"products.@count" equals:[[[CPPredicate predicateWithFormat:@"products.@count > 1"] leftExpression] keyPath]];

    // What follows the operator's name is not the operator's.
    predicate = [CPPredicate predicateWithFormat:@"products.@count + 1 == 3"];

    [self assertTrue:[predicate evaluateWithObject:object] message:"Predicate " + predicate + " should evaluate to TRUE"];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"products.@count == 2 AND products.@sum.unitPrice == 45"] evaluateWithObject:object]];

    [self assertNull:[CPPredicate predicateWithFormat:@"products.@ > 1"] message:@"an @ without a name is not an operator"];
}

- (void)testExpressionAndPredicateIsEqual
{
    var cexp1 = [CPExpression expressionForConstantValue:2],
        cexp2 = [CPExpression expressionForConstantValue:2];
    [self assert:cexp1 equals:cexp2];

    var exp1 = [CPExpression expressionForKeyPath:"path"],
        exp2 = [CPExpression expressionForKeyPath:"path"];
    [self assert:exp1 equals:exp2];

    exp1 = [CPExpression expressionForEvaluatedObject];
    exp2 = [CPExpression expressionForEvaluatedObject];
    [self assert:exp1 equals:exp2];

    exp1 = [CPExpression expressionForVariable:"toto"];
    exp2 = [CPExpression expressionForVariable:"toto"];
    [self assert:exp1 equals:exp2];

    var left = [CPExpression expressionForConstantValue:[CPSet setWithObjects:@"a", @"b", @"c"]],
        right = [CPExpression expressionForConstantValue:[CPArray arrayWithObjects:@"a", @"b", @"d"]];

    exp1 = [CPExpression expressionForIntersectSet:left with:right];
    exp2 = [CPExpression expressionForIntersectSet:[left copy] with:[right copy]];
    [self assert:exp1 equals:exp2];

    exp1 = [CPExpression expressionForFunction:cexp1 selectorName:@"isEqual:" arguments:[CPArray arrayWithObjects:cexp2]];
    exp2 = [CPExpression expressionForFunction:cexp1 selectorName:@"isEqual:" arguments:[CPArray arrayWithObjects:cexp2]];
    [self assert:exp1 equals:exp2];

    var aexp1 = [CPExpression expressionForAggregate:[CPArray arrayWithObjects:cexp1,cexp2]],
        aexp2 = [CPExpression expressionForAggregate:[CPArray arrayWithObjects:cexp1,cexp2]];
    [self assert:aexp1 equals:aexp2];

    exp1 = [CPExpression expressionForSubquery:right usingIteratorVariable:@"self" predicate:[CPPredicate predicateWithValue:YES]];
    exp2 = [CPExpression expressionForSubquery:right usingIteratorVariable:@"self" predicate:[CPPredicate predicateWithValue:YES]];
    [self assert:exp1 equals:exp2];

    var pred1 = [CPPredicate predicateWithFormat:@"FUNCTION('toto', 'stringByReplacingOccurrencesOfString:withString:', 'o', 'a') == 'tata'"],
        pred2 = [CPPredicate predicateWithFormat:@"FUNCTION('toto', 'stringByReplacingOccurrencesOfString:withString:', 'o', 'a') == 'tata'"];
    [self assert:pred1 equals:pred2];

    pred1 = [CPPredicate predicateWithFormat:@"$record.$age = 34"];
    pred2 = [CPPredicate predicateWithFormat:@"$record.$age = 34"];
    [self assert:pred1 equals:pred2];

    pred1 = [CPPredicate predicateWithFormat:@"SUBQUERY(Record1.Children, $x, $x BEGINSWITH 'Kid')[SIZE] = 2"];
    pred2 = [CPPredicate predicateWithFormat:@"SUBQUERY(Record1.Children, $x, $x BEGINSWITH 'Kid')[SIZE] = 2"];
    [self assert:pred1 equals:pred2];

    pred1 = [CPPredicate predicateWithFormat:@"$x CONTAINS 'a'"];
    pred2 = [CPPredicate predicateWithFormat:@"$x CONTAINS 'a'"];
    [self assert:pred1 equals:pred2];

    pred1 = [CPPredicate predicateWithFormat:@"a = 'a' AND b = 'b'"];
    pred2 = [CPPredicate predicateWithFormat:@"a = 'a' AND b = 'b'"];
    [self assert:pred1 equals:pred2];

    pred1 = [CPPredicate predicateWithFormat:@"TERNARY(Record1.Children[FIRST] BEGINSWITH Record1.Name, 'SAME', 'DIFFERENT') = 'DIFFERENT'"];
    pred2 = [CPPredicate predicateWithFormat:@"TERNARY(Record1.Children[FIRST] BEGINSWITH Record1.Name, 'SAME', 'DIFFERENT') = 'DIFFERENT'"];
    [self assert:pred1 equals:pred2];
}

- (void)testExpressionAndPredicateIsNotEqualToNil
{
    var cexp1 = [CPExpression expressionForConstantValue:2],
        cexp2 = [CPExpression expressionForConstantValue:2];
    [self assert:cexp1 notEqual:nil];

    var exp1 = [CPExpression expressionForKeyPath:"path"];

    [self assert:exp1 notEqual:nil];

    exp1 = [CPExpression expressionForEvaluatedObject];

    [self assert:exp1 notEqual:nil];

    exp1 = [CPExpression expressionForVariable:"toto"];

    [self assert:exp1 notEqual:nil];

    var left = [CPExpression expressionForConstantValue:[CPSet setWithObjects:@"a",@"b",@"c"]],
        right = [CPExpression expressionForConstantValue:[CPArray arrayWithObjects:@"a",@"b",@"d"]];

    exp1 = [CPExpression expressionForIntersectSet:left with:right];

    [self assert:exp1 notEqual:nil];

    exp1 = [CPExpression expressionForFunction:cexp1 selectorName:@"isEqual:" arguments:[CPArray arrayWithObjects:cexp2]];

    [self assert:exp1 notEqual:nil];

    var aexp1 = [CPExpression expressionForAggregate:[CPArray arrayWithObjects:cexp1,cexp2]];

    [self assert:aexp1 notEqual:nil];

    exp1 = [CPExpression expressionForSubquery:right usingIteratorVariable:@"self" predicate:[CPPredicate predicateWithValue:YES]];

    [self assert:exp1 notEqual:nil];

    var pred1 = [CPPredicate predicateWithFormat:@"FUNCTION('toto', 'stringByReplacingOccurrencesOfString:withString:', 'o', 'a') == 'tata'"];

    [self assert:pred1 notEqual:nil];

    pred1 = [CPPredicate predicateWithFormat:@"$record.$age = 34"];

    [self assert:pred1 notEqual:nil];

    pred1 = [CPPredicate predicateWithFormat:@"SUBQUERY(Record1.Children, $x, $x BEGINSWITH 'Kid')[SIZE] = 2"];

    [self assert:pred1 notEqual:nil];

    pred1 = [CPPredicate predicateWithFormat:@"TERNARY(Record1.Children[FIRST] BEGINSWITH Record1.Name, 'SAME', 'DIFFERENT') = 'DIFFERENT'"];

    [self assert:pred1 notEqual:nil];

    pred1 = [CPPredicate predicateWithFormat:@"$x CONTAINS 'a'"];

    [self assert:pred1 notEqual:nil];

    pred1 = [CPPredicate predicateWithFormat:@"a = 'a' AND b = 'b'"];

    [self assert:pred1 notEqual:nil];
}

- (void)testProxyArrayFiltering
{
    var proxyArray = [self mutableArrayValueForKey:@"simpleArray"],
        predicate = [CPPredicate predicateWithFormat:@"SELF CONTAINS 'a'"];

    var filtered = [proxyArray filteredArrayUsingPredicate:predicate];

    [self assertTrue:([filtered count] == 2) message:@"Count should be 2 and is " + [filtered count]];
}

- (void)testCollectionOperatorInAKeyPath
{
    var object = @{ @"children": [@"a", @"b"], @"ages": [3, 4] },
        predicate = [CPPredicate predicateWithFormat:@"children.@count == 2"];

    [self assert:@"children.@count == 2" equals:[predicate predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:object] message:"Predicate " + predicate + " should evaluate to TRUE"];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"children.@count > 1"] evaluateWithObject:object]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"SUBQUERY(ages, $x, $x > 3).@count == 1"] evaluateWithObject:object]];
}

- (void)testBetweenIncludesItsBounds
{
    var predicate = [CPPredicate predicateWithFormat:@"SELF BETWEEN {18, 30}"];

    [self assert:@"SELF BETWEEN {18,30}" equals:[predicate predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:18]];
    [self assertTrue:[predicate evaluateWithObject:30]];
    [self assertTrue:[predicate evaluateWithObject:20]];
    [self assertFalse:[predicate evaluateWithObject:17]];
    [self assertFalse:[predicate evaluateWithObject:31]];
}

- (void)testEqualityWithStringOptions
{
    var predicate = [CPPredicate predicateWithFormat:@"SELF ==[c] 'ANN'"];

    [self assert:@"SELF ==[c] \"ANN\"" equals:[predicate predicateFormat]];
    [self assertTrue:[predicate evaluateWithObject:@"Ann"]];
    [self assertFalse:[predicate evaluateWithObject:@"Bob"]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"SELF == 'ANN'"] evaluateWithObject:@"Ann"]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"SELF !=[c] 'ANN'"] evaluateWithObject:@"Ann"]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"SELF !=[c] 'ANN'"] evaluateWithObject:@"Bob"]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"SELF ==[c] 5"] evaluateWithObject:@"5"]];
}

- (void)testExpressionWithFormat
{
    var object = @{ @"name": @"Ann", @"ages": [3, 4] };

    [self assert:@"Ann" equals:[[CPExpression expressionWithFormat:@"name"] expressionValueWithObject:object context:nil]];
    [self assert:5 equals:[[CPExpression expressionWithFormat:@"2 + 3"] expressionValueWithObject:nil context:nil]];
    [self assert:7 equals:[[CPExpression expressionWithFormat:@"sum:(%K)", @"ages"] expressionValueWithObject:object context:nil]];
    [self assert:@"x" equals:[[CPExpression expressionWithFormat:@"%@" argumentArray:[@"x"]] expressionValueWithObject:nil context:nil]];
    [self assertThrows:function() { [CPExpression expressionWithFormat:@"name ==" ]; }];
}

- (void)testPredicateWithBlock
{
    var seen = [],
        block = function(anObject, bindings)
        {
            seen.push(bindings);

            return anObject > (bindings ? [bindings objectForKey:@"min"] : 2);
        },
        predicate = [CPPredicate predicateWithBlock:block];

    [self assertTrue:[predicate isKindOfClass:[CPPredicate class]]];
    [self assertTrue:[predicate evaluateWithObject:3]];
    [self assertFalse:[predicate evaluateWithObject:2]];
    [self assertTrue:seen[0] === nil message:@"no bindings without substitution variables"];

    var variables = @{ @"min": 4 };

    [self assertFalse:[predicate evaluateWithObject:3 substitutionVariables:variables]];
    [self assertTrue:[predicate evaluateWithObject:5 substitutionVariables:variables]];
    [self assertTrue:seen[seen.length - 1] === variables message:@"the substitution variables are the block's bindings"];

    [self assert:[3, 4] equals:[[1, 2, 3, 4] filteredArrayUsingPredicate:predicate]];

    // With its variables substituted the block has them for bindings.
    var substituted = [predicate predicateWithSubstitutionVariables:@{ @"min": 3 }];

    [self assert:[4] equals:[[1, 2, 3, 4] filteredArrayUsingPredicate:substituted]];

    // Among other predicates.
    var compound = [CPCompoundPredicate andPredicateWithSubpredicates:[predicate, [CPPredicate predicateWithFormat:@"SELF < 4"]]];

    [self assert:[3] equals:[[1, 2, 3, 4] filteredArrayUsingPredicate:compound]];
    [self assert:[1, 2] equals:[[1, 2, 3, 4] filteredArrayUsingPredicate:[CPCompoundPredicate notPredicateWithSubpredicate:predicate]]];

    var both = [CPCompoundPredicate andPredicateWithSubpredicates:[predicate, [CPPredicate predicateWithFormat:@"SELF < $max"]]],
        bindings = @{ @"min": 0, @"max": 3 };

    [self assertTrue:[both evaluateWithObject:2 substitutionVariables:bindings]];
    [self assertFalse:[both evaluateWithObject:3 substitutionVariables:bindings]];
    [self assertFalse:[both evaluateWithObject:0 substitutionVariables:bindings]];

    [self assertTrue:[[predicate predicateFormat] hasPrefix:@"BLOCKPREDICATE("] message:[predicate predicateFormat]];
    [self assert:predicate equals:[CPPredicate predicateWithBlock:block]];
    [self assertFalse:[predicate isEqual:[CPPredicate predicateWithBlock:function() { return YES; }]]];
    [self assertThrows:function() { [CPPredicate predicateWithBlock:nil]; }];
}

- (void)testTruepredicate
{
    var data = [1, 2, 3],
        result;

    var tpred = [CPPredicate predicateWithFormat:@"TRUEPREDICATE"],
        ctpred = [CPCompoundPredicate andPredicateWithSubpredicates:[tpred]];

    // fails if evaluateWithObject: isn't implemented in CPPredicate_BOOL
    result = [tpred evaluateWithObject:"gazonk"];
    [self assertTrue:result message:"'" + [tpred description] + "' should evaluate to true"];

    // fails if evaluateWithObject:substitutionVariables: isn't implemented in CPPredicate_BOOL
    result = [data filteredArrayUsingPredicate:ctpred];
    [self assertTrue:[result isEqual:data] message:"[1, 2, 3] filtered with '" + [ctpred description] + "' should return [1, 2, 3]"];
}

- (void)testSubqueryReadsTheObjectItIsEvaluatedWith
{
    var object = @{ @"name": @"outer", @"kids": [@{ @"name": @"outer", @"n": 1 }, @{ @"name": @"other", @"n": 2 }] };

    // A key path that does not start with the variable is the outer object's.
    [self assertTrue:[[CPPredicate predicateWithFormat:@"SUBQUERY(kids, $k, $k.name == name)[SIZE] == 1"] evaluateWithObject:object]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"SUBQUERY(kids, $k, n == 1)[SIZE] == 0"] evaluateWithObject:object]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"SUBQUERY(kids, $k, SELF.name == 'outer')[SIZE] == 2"] evaluateWithObject:object]];

    // A variable the caller gave is still there, and the caller's dictionary is left as it was.
    var variables = @{ @"MIN": 1 };

    [self assertTrue:[[CPPredicate predicateWithFormat:@"SUBQUERY(kids, $k, $k.n > $MIN)[SIZE] == 1"] evaluateWithObject:object substitutionVariables:variables]];
    [self assert:1 equals:[variables count]];
}

- (void)testConstantValueExpressionWithBooleanValueIsBoolean
{
    var right = [[CPPredicate predicateWithFormat:@"k = YES"] rightExpression];

    [self assert:CPConstantValueExpressionType equals:[right expressionType]];
    [self assert:YES equals:[right constantValue]];
    [self assert:'boolean' equals:typeof [right constantValue]];

    right = [[CPPredicate predicateWithFormat:@"k = NO"] rightExpression];

    [self assert:CPConstantValueExpressionType equals:[right expressionType]];
    [self assert:NO equals:[right constantValue]];
    [self assert:'boolean' equals:typeof [right constantValue]];
}

- (void)testEvaluateBooleanConstantValueExpressionWithDifferentObjects
{
    var yesPredicate = [CPPredicate predicateWithFormat:@"self = YES"],
        noPredicate = [CPPredicate predicateWithFormat:@"self = NO"];

    var evalYesPredicate = function(object) { return [yesPredicate evaluateWithObject:object]; },
        evalNoPredicate = function(object) { return [noPredicate evaluateWithObject:object]; };

    var fixtures = [
        {
            message:@"booleans",
            values:       [YES,  NO],
            expected_yes: [YES,  NO],
            expected_no:  [ NO, YES]
        },
        {
            message:@"numbers",
            values:       [  0,   1,  2],
            expected_yes: [ NO, YES, NO],
            expected_no:  [YES,  NO, NO]
        },
        {
            message:@"strings",
            values:       [@"1", @"2", @"true", @"false", @"", @"YES", @"NO"],
            expected_yes: [ NO ,  NO ,     NO ,      NO ,  NO,    NO ,   NO ],
            expected_no:  [ NO ,  NO ,     NO ,      NO ,  NO,    NO ,   NO ]
        }];

    for (var i = 0; i < [fixtures count]; i++)
    {
        var fixture = fixtures[i];
        [self assert:fixture.expected_yes equals:fixture.values.map(evalYesPredicate) message:fixture.message + " with YES-predicate"];
        [self assert:fixture.expected_no equals:fixture.values.map(evalNoPredicate) message:fixture.message + " with NO-predicate"];
    }
}

- (void)testModifierOverBooleans
{
    var object = @{ @"flags": [YES, NO], @"ones": [1, 0], @"set": [YES], @"clear": [NO] },
        expected = [
            @"ANY flags == YES", YES,
            @"ANY flags != YES", YES,
            @"ANY flags == NO", YES,
            @"ANY flags == 1", YES,
            @"ALL flags == YES", NO,
            @"ALL flags != YES", NO,
            @"NONE flags == YES", NO,
            @"ANY ones == YES", YES,
            @"ALL set == YES", YES,
            @"ALL set == 1", YES,
            @"ALL clear == NO", YES,
            @"ALL clear == 0", YES,
            @"ANY clear == YES", NO,
            @"NONE clear == YES", YES,
            @"ANY flags > NO", YES,
            @"ANY clear < YES", YES
        ];

    for (var i = 0; i < expected.length; i += 2)
        [self assert:expected[i + 1] equals:[[CPPredicate predicateWithFormat:expected[i]] evaluateWithObject:object] message:expected[i]];
}

- (void)testInAndContainsOverBooleans
{
    var object = @{ @"flag": YES, @"clear": NO, @"one": 1, @"flags": [YES, NO], @"set": [YES], @"ones": [1, 0] },
        expected = [
            @"flag IN {NO, YES}", YES,
            @"clear IN {NO, YES}", YES,
            @"flag IN {YES}", YES,
            @"clear IN {YES}", NO,
            @"flag IN {1}", YES,
            @"one IN {YES}", YES,
            @"flag IN {0}", NO,
            @"flags CONTAINS YES", YES,
            @"flags CONTAINS NO", YES,
            @"set CONTAINS NO", NO,
            @"set CONTAINS 1", YES,
            @"ones CONTAINS YES", YES,
            @"ANY flags IN {NO, YES}", YES,
            @"ALL flags IN {NO, YES}", YES,
            @"ALL flags IN {YES}", NO
        ];

    for (var i = 0; i < expected.length; i += 2)
        [self assert:expected[i + 1] equals:[[CPPredicate predicateWithFormat:expected[i]] evaluateWithObject:object] message:expected[i]];
}

- (void)testPredicateFormatWithNullGeneratesCorrectString
{
    var predicate1 = [CPPredicate predicateWithFormat:@"value == %@", [CPNull null]],
        predicate2 = [CPPredicate predicateWithFormat:@"value == null"],
        predicate3 = [CPPredicate predicateWithFormat:@"value == nil"];

    [self assert:[predicate1 predicateFormat] equals:@"value == nil"];
    [self assert:[predicate2 predicateFormat] equals:@"value == nil"];
    [self assert:[predicate3 predicateFormat] equals:@"value == nil"];
}

- (void)testArchivingBuiltInFunctionExpression
{
    var expression = [CPExpression expressionForFunction:@"abs:" arguments:[[CPExpression expressionForKeyPath:@"balance"]]],
        unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:expression]];

    [self assert:expression equals:unarchived];
    [self assert:@"abs:" equals:[unarchived function]];
    [self assert:5 equals:[unarchived expressionValueWithObject:@{ @"balance": -5 } context:nil]];
    [self assert:[expression description] equals:[unarchived description]];

    expression = [CPExpression expressionForFunction:@"sum:" arguments:[[CPExpression expressionForConstantValue:1], [CPExpression expressionForConstantValue:2]]];
    unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:expression]];

    [self assert:3 equals:[unarchived expressionValueWithObject:nil context:nil]];
}

- (void)testArchivingPredicateWithBuiltInFunction
{
    var predicate = [CPPredicate predicateWithFormat:@"price * quantity > 10"],
        unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:predicate]];

    [self assert:[predicate predicateFormat] equals:[unarchived predicateFormat]];
    [self assertTrue:[unarchived evaluateWithObject:@{ @"price": 3, @"quantity": 4 }]];
    [self assertFalse:[unarchived evaluateWithObject:@{ @"price": 3, @"quantity": 3 }]];
}

- (void)testArchivingConstantValueExpressionOfAClass
{
    var expression = [CPExpression expressionForConstantValue:[CPString class]],
        unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:expression]];

    [self assertTrue:[unarchived constantValue] === [CPString class]];

    // A function of a class of one's own, as FUNCTION(CAST("MyClass", "Class"), "selector:", ...) would be.
    expression = [CPExpression expressionForFunction:[CPExpression expressionForConstantValue:[PredicateTestingFunctions class]]
                                        selectorName:@"twice:"
                                           arguments:[[CPExpression expressionForConstantValue:21]]];
    unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:expression]];

    [self assert:42 equals:[unarchived expressionValueWithObject:nil context:nil]];

    // Other constants are archived as they were.
    expression = [CPExpression expressionForConstantValue:@"CPString"];
    unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:expression]];

    [self assert:@"CPString" equals:[unarchived constantValue]];
}

- (void)testUppercaseAndLowercaseFunctions
{
    var name = [CPExpression expressionForKeyPath:@"name"],
        object = @{ @"name": @"Café au Lait" };

    [self assert:@"CAFÉ AU LAIT" equals:[[CPExpression expressionForFunction:@"uppercase:" arguments:[name]] expressionValueWithObject:object context:nil]];
    [self assert:@"café au lait" equals:[[CPExpression expressionForFunction:@"lowercase:" arguments:[name]] expressionValueWithObject:object context:nil]];

    [self assert:@"uppercase:(name)" equals:[[CPExpression expressionForFunction:@"uppercase:" arguments:[name]] description]];

    var predicate = [CPPredicate predicateWithFormat:@"lowercase:(name) == 'ross'"];

    [self assertTrue:[predicate evaluateWithObject:@{ @"name": @"ROSS" }]];
    [self assertFalse:[predicate evaluateWithObject:@{ @"name": @"Tom" }]];

    predicate = [CPPredicate predicateWithFormat:@"uppercase:(name) BEGINSWITH 'RO'"];

    [self assertTrue:[predicate evaluateWithObject:@{ @"name": @"Ross" }]];
}

- (void)testUppercaseAndLowercaseOfWhatIsNotAString
{
    [self assertThrows:function()
    {
        [[CPExpression expressionForFunction:@"uppercase:" arguments:[[CPExpression expressionForConstantValue:5]]] expressionValueWithObject:nil context:nil];
    }];

    [self assertThrows:function()
    {
        [[CPExpression expressionForFunction:@"lowercase:" arguments:[[CPExpression expressionForConstantValue:[CPNull null]]]] expressionValueWithObject:nil context:nil];
    }];
}

- (id)valueOfFunction:(CPString)aName with:(CPArray)values
{
    var args = [];

    for (var i = 0; i < values.length; i++)
        args.push([CPExpression expressionForConstantValue:values[i]]);

    return [[CPExpression expressionForFunction:aName arguments:args] expressionValueWithObject:nil context:nil];
}

- (void)testArithmeticFunctionsWithDecimalNumbers
{
    var eighteen = [CPDecimalNumber decimalNumberWithString:@"18"],
        tenth = [CPDecimalNumber decimalNumberWithString:@"0.1"],
        minus = [CPDecimalNumber decimalNumberWithString:@"-18.5"];

    // 18 + 1 was "181", the texts of the two joined.
    [self assert:19 same:[self valueOfFunction:@"add:to:" with:[eighteen, 1]]];
    [self assert:19 same:[self valueOfFunction:@"add:to:" with:[1, eighteen]]];
    [self assert:36 same:[self valueOfFunction:@"add:to:" with:[eighteen, eighteen]]];
    [self assert:17 same:[self valueOfFunction:@"from:substract:" with:[eighteen, 1]]];
    [self assert:36 same:[self valueOfFunction:@"multiply:by:" with:[eighteen, 2]]];
    [self assert:4.5 same:[self valueOfFunction:@"divide:by:" with:[eighteen, 4]]];
    [self assert:3 same:[self valueOfFunction:@"modulus:by:" with:[eighteen, 5]]];
    [self assert:19.1 same:[self valueOfFunction:@"sum:" with:[eighteen, 1, tenth]]];
    [self assert:9.5 same:[self valueOfFunction:@"average:" with:[eighteen, 1]]];
    [self assert:18.5 same:[self valueOfFunction:@"abs:" with:[minus]]];
    [self assert:-18 same:[self valueOfFunction:@"chs:" with:[eighteen]]];
    [self assert:324 same:[self valueOfFunction:@"raise:to:" with:[eighteen, 2]]];
    [self assert:1 same:[self valueOfFunction:@"ceiling:" with:[tenth]]];
    [self assert:SQRT(18) same:[self valueOfFunction:@"sqrt:" with:[eighteen]]];

    [self assertTrue:[[CPPredicate predicateWithFormat:@"%@ + 1 == 19", eighteen] evaluateWithObject:nil]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"price * 2 > 36.5", eighteen] evaluateWithObject:@{ @"price": [CPDecimalNumber decimalNumberWithString:@"18.5"] }]];
}

- (void)testMinAndMaxFunctionsCompareNumbers
{
    // As texts "10" is before "9", and 10 was the least of the two.
    [self assert:9 same:[self valueOfFunction:@"min:" with:[10, 9]]];
    [self assert:10 same:[self valueOfFunction:@"max:" with:[10, 9]]];
    [self assert:-20 same:[self valueOfFunction:@"min:" with:[3, -20, 100, -3]]];
    [self assert:100 same:[self valueOfFunction:@"max:" with:[3, -20, 100, -3]]];
    // One argument that is a collection, as Cocoa's functions take them.
    [self assert:9 same:[self valueOfFunction:@"min:" with:[[10, 9, 100]]]];
    [self assert:100 same:[self valueOfFunction:@"max:" with:[[10, 9, 100]]]];

    var eighteen = [CPDecimalNumber decimalNumberWithString:@"18"];

    [self assert:1 same:[self valueOfFunction:@"min:" with:[eighteen, 1]]];
    [self assert:18 same:[self valueOfFunction:@"max:" with:[eighteen, 1]]];
    [self assert:18 same:[self valueOfFunction:@"max:" with:[1, eighteen, 2]]];

    // The arguments are left in their order.
    var values = [10, 9, 100];

    [CPPredicateUtilities min:values];
    [self assert:[10, 9, 100] equals:values];

    [self assert:@"apple" equals:[self valueOfFunction:@"min:" with:[@"pear", @"apple"]]];
}

- (void)assert:(id)expected same:(id)actual
{
    [self assertTrue:expected === actual message:@"expected the number " + expected + @" but was " + actual + @" (" + typeof actual + @")"];
}

- (BOOL)string:(CPString)aString isLike:(CPString)aPattern
{
    return [[CPPredicate predicateWithFormat:@"SELF LIKE %@", aPattern] evaluateWithObject:aString];
}

- (void)testLikeQuestionMarkIsOneCharacter
{
    [self assertTrue:[self string:@"a" isLike:@"?"]];
    [self assertFalse:[self string:@"" isLike:@"?"] message:@"? is a character, not one or none"];
    [self assertFalse:[self string:@"ab" isLike:@"?"]];
    [self assertTrue:[self string:@"ab" isLike:@"a?"]];
    [self assertFalse:[self string:@"a" isLike:@"a?"]];
}

- (void)testLikeWildcardsMatchLineBreaks
{
    [self assertTrue:[self string:@"a\nb" isLike:@"a*b"]];
    [self assertTrue:[self string:@"a\nb" isLike:@"a?b"]];
    [self assertTrue:[self string:@"abc" isLike:@"*b*"]];
    [self assertFalse:[self string:@"abc" isLike:@"ab"]];
    [self assertFalse:[self string:@"abc" isLike:@"bc"]];
}

- (void)testLikeOtherCharactersStandForThemselves
{
    [self assertTrue:[self string:@"a[b]" isLike:@"a[b]"]];
    [self assertFalse:[self string:@"ab" isLike:@"a[b]"]];
    [self assertFalse:[self string:@"b" isLike:@"[abc]"]];
    [self assertTrue:[self string:@"a.b" isLike:@"a.b"]];
    [self assertFalse:[self string:@"axb" isLike:@"a.b"]];
    [self assertTrue:[self string:@"a+b" isLike:@"a+b"]];
    [self assertFalse:[self string:@"aab" isLike:@"a+b"]];
    [self assertTrue:[self string:@"a(b)" isLike:@"a(b)"]];
    [self assertTrue:[self string:@"a|b" isLike:@"a|b"]];
    [self assertFalse:[self string:@"a" isLike:@"a|b"]];
    [self assertTrue:[self string:@"a^$b" isLike:@"a^$b"]];
    [self assertTrue:[self string:@"a{2}" isLike:@"a{2}"]];
    [self assertTrue:[self string:@"a-b/c" isLike:@"a-b/c"]];
}

- (void)testLikeBackslashEscapes
{
    [self assertTrue:[self string:@"a*b" isLike:@"a\\*b"]];
    [self assertFalse:[self string:@"axb" isLike:@"a\\*b"]];
    [self assertTrue:[self string:@"a?b" isLike:@"a\\?b"]];
    [self assertFalse:[self string:@"axb" isLike:@"a\\?b"]];
    [self assertTrue:[self string:@"a\\b" isLike:@"a\\\\b"]];
    [self assertTrue:[self string:@"ab" isLike:@"a\\b"] message:@"an escaped character is that character"];
    [self assertFalse:[self string:@"a\\b" isLike:@"a\\b"]];

    [self assertThrows:function()
    {
        [self string:@"a\\" isLike:@"a\\"];
    }];
}

- (void)testLikeOptions
{
    [self assertTrue:[[CPPredicate predicateWithFormat:@"SELF LIKE[c] %@", @"A?C*"] evaluateWithObject:@"abcdef"]];
    [self assertFalse:[[CPPredicate predicateWithFormat:@"SELF LIKE %@", @"A?C*"] evaluateWithObject:@"abcdef"]];
    [self assertTrue:[[CPPredicate predicateWithFormat:@"SELF LIKE[cd] %@", @"CAF?"] evaluateWithObject:@"caf\u00e9"]];
}

@end

@implementation PredicateTestingFunctions : CPObject

+ (int)twice:(int)aNumber
{
    return 2 * aNumber;
}

@end

@implementation CPObject (PredicateTesting)

- (BOOL)yes:(id)object
{
    return YES;
}

@end
