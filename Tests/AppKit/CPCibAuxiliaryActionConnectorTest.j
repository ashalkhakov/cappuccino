@import <AppKit/CPCibAuxiliaryActionConnector.j>
@import <AppKit/CPTableView.j>
@import <AppKit/CPButton.j>

@implementation CPCibAuxiliaryActionConnectorTest : OJTestCase
{
    BOOL _edited;
}

- (void)edit:(id)sender
{
    _edited = YES;
}

- (CPCibAuxiliaryActionConnector)connectorFrom:(id)aSource trigger:(CPString)aTrigger
{
    var connector = [[CPCibAuxiliaryActionConnector alloc] init];

    [connector setSource:aSource];
    [connector setDestination:self];
    [connector setLabel:@"edit:"];
    [connector setTrigger:aTrigger];

    return connector;
}

- (void)testConnectsATableViewsDoubleAction
{
    var tableView = [[CPTableView alloc] initWithFrame:CGRectMake(0, 0, 100, 100)];

    [[self connectorFrom:tableView trigger:@"doubleAction"] establishConnection];

    [self assert:@selector(edit:) equals:[tableView doubleAction]];
    [self assert:self equals:[tableView target]];
    [self assert:nil equals:[tableView action] message:@"the action is not the double action"];
}

- (void)testConnectsAfterArchiving
{
    var tableView = [[CPTableView alloc] initWithFrame:CGRectMake(0, 0, 100, 100)],
        connector = [self connectorFrom:tableView trigger:@"doubleAction"];

    [connector setDestination:nil];
    connector = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:connector]];

    [self assert:@"doubleAction" equals:[connector trigger]];
    [self assert:@"edit:" equals:[connector label]];

    [connector establishConnection];

    [self assert:@selector(edit:) equals:[[connector source] doubleAction]];
}

- (void)testASourceWithoutTheActionIsLeftAlone
{
    var button = [[CPButton alloc] initWithFrame:CGRectMake(0, 0, 100, 24)];

    [button setTarget:nil];
    [button setAction:nil];

    // Nothing to connect, and no reason to stop loading a cib.
    [[self connectorFrom:button trigger:@"doubleAction"] establishConnection];

    [self assert:nil equals:[button action]];
    [self assert:nil equals:[button target]];
}

@end
