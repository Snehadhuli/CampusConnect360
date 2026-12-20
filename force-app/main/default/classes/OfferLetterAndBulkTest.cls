@isTest
private class OfferLetterAndBulkTest {
    @testSetup
    static void setupData() {
        Campus__c c = TestDataFactory.createCampus('Tamil Nadu Campus', 'TN');
        Programme__c p = TestDataFactory.createProgramme('B.Tech CSE', c.Id, 250, 50, 20);
        Contact ct = TestDataFactory.createApplicant('Sharma');
        List<Application__c> apps = TestDataFactory.createApplications(ct.Id, p.Id, 'Merit', 'Offered', 1);
        insert apps;
    }

    @isTest
    static void testOfferLetterExtensionPositiveAndNegative() {
        Application__c app = [SELECT Id, Status__c FROM Application__c LIMIT 1];
        Test.startTest();
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(app);
        OfferLetterExtension ext = new OfferLetterExtension(stdCtrl);
        Assert.areEqual(true, ext.isOffered, 'Application with Status Offered should have isOffered = true.');
        Id cvId = OfferLetterExtension.generateAndSaveOfferPdf(app.Id);
        Assert.isNotNull(cvId, 'ContentVersion ID should be returned when PDF is saved.');

        // Negative test: non-Offered status throws error
        app.Status__c = 'Submitted';
        update app;
        Boolean threwError = false;
        try {
            OfferLetterExtension.generateAndSaveOfferPdf(app.Id);
        } catch (AuraHandledException e) {
            threwError = true;
        }
        Test.stopTest();
        Assert.areEqual(true, threwError, 'Generating PDF for non-Offered application should throw an error.');
    }

    @isTest
    static void testBulk200Applications() {
        Programme__c p = [SELECT Id FROM Programme__c LIMIT 1];
        Contact ct = [SELECT Id FROM Contact LIMIT 1];
        List<Application__c> bulkApps = TestDataFactory.createApplications(ct.Id, p.Id, 'Merit', 'Submitted', 200);
        Test.startTest();
        insert bulkApps;
        Test.stopTest();
        Integer total = [SELECT COUNT() FROM Application__c];
        Assert.areEqual(201, total, 'All 200 bulk applications plus setup record should be inserted.');
    }

    @isTest
    static void testMeritListActionAndRunAs() {
        Programme__c p = [SELECT Id FROM Programme__c LIMIT 1];
        User interviewer = TestDataFactory.createPlatformUser('intv');
        Test.startTest();
        MeritListAction.Request req = new MeritListAction.Request();
        req.programmeId = p.Id;
        MeritListAction.runMeritList(new List<MeritListAction.Request>{ req });
        System.runAs(interviewer) {
            Integer visible = 0;
            try {
                visible = [SELECT COUNT() FROM Application__c];
            } catch (System.SecurityException e) {
                visible = 0;
            }
            Assert.areEqual(0, visible, 'Platform interviewer with no assigned share should see 0 applications.');
        }
        Test.stopTest();
    }
}