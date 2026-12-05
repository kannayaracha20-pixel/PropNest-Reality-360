@IsTest
private class PricingEngineTest {
    @TestSetup
    static void setupData() {
        Project__c preLaunch = TestDataFactory.createProject('PreLaunch Towers', 'RERA-PE-01', 'Pre-Launch', false);
        Project__c underConst = TestDataFactory.createProject('UnderConst Towers', 'RERA-PE-02', 'Under Construction', false);
        Project__c readyMove = TestDataFactory.createProject('ReadyMove Towers', 'RERA-PE-03', 'Ready to Move', false);
        insert new List<Project__c>{ preLaunch, underConst, readyMove };

        Unit__c uLake = TestDataFactory.createUnit(preLaunch.Id, 'PE-L101', 'Lake', 1000, false);
        Unit__c uGarden = TestDataFactory.createUnit(underConst.Id, 'PE-G101', 'Garden', 1000, false);
        Unit__c uRoad = TestDataFactory.createUnit(readyMove.Id, 'PE-R101', 'Road', 1000, false);
        insert new List<Unit__c>{ uLake, uGarden, uRoad };
    }

    @IsTest
    static void testLakePreLaunchWithApprovedDiscount() {
        Unit__c u = [SELECT Id, List_Price__c, Facing__c, Project__c, Project__r.Status__c FROM Unit__c WHERE Unit_Code__c = 'PE-L101' LIMIT 1];
        Opportunity opp = new Opportunity(Name = 'PE Lake Opp', StageName = 'Qualification', CloseDate = Date.today().addDays(15), Discount__c = 10, Discount_Approved__c = true);

        Test.startTest();
        PricingContext ctx = new PricingContext(u, u.Project__r, opp);
        PricingEngine.PricingBreakdown bd = PricingEngine.calculate(ctx);
        Test.stopTest();

        Assert.areEqual(6000000.00, bd.baseListPrice, 'Base list price should match formula price');
        Assert.areEqual(5339520.00, bd.finalPrice, 'Final price must reflect Lake +3%, Pre-Launch -4%, and approved 10% discount');
        Assert.isNotNull(ctx.getRuleMetadata(), 'PricingContext should expose active rule metadata');
        Assert.isTrue(bd.lines.size() >= 4, 'Breakdown must include one line per active rule');
    }

    @IsTest
    static void testGardenUnderConstructionUnapprovedDiscountAndReadyToMove() {
        Unit__c uGarden = [SELECT Id, List_Price__c, Facing__c, Project__c, Project__r.Status__c FROM Unit__c WHERE Unit_Code__c = 'PE-G101' LIMIT 1];
        Unit__c uReady = [SELECT Id, List_Price__c, Facing__c, Project__c, Project__r.Status__c FROM Unit__c WHERE Unit_Code__c = 'PE-R101' LIMIT 1];
        Opportunity unapprovedOpp = new Opportunity(Name = 'PE Unapproved', StageName = 'Qualification', CloseDate = Date.today().addDays(15), Discount__c = 10, Discount_Approved__c = false);

        Test.startTest();
        PricingEngine.PricingBreakdown bdGarden = PricingEngine.calculate(new PricingContext(uGarden, uGarden.Project__r, unapprovedOpp));
        PricingEngine.PricingBreakdown bdReady = PricingEngine.calculate(new PricingContext(uReady, uReady.Project__r, null));
        PricingEngine.PricingBreakdown bdNull = PricingEngine.calculate(null);
        Test.stopTest();

        Assert.areEqual(6394500.00, bdGarden.finalPrice, 'Garden +1.5% and GST +5% must apply while unapproved discount is ignored');
        Assert.areEqual(6000000.00, bdReady.finalPrice, 'Ready to Move Road-facing unit without discount must stay at list price');
        Assert.areEqual(0, bdNull.finalPrice, 'Null PricingContext should safely return 0');
    }
}