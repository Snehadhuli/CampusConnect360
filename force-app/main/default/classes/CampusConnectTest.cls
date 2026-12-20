@isTest
private class CampusConnectTest {
    @testSetup
    static void setupData() {
        // Create Campus & Programme
        Campus__c campus = new Campus__c(Name = 'Tamil Nadu Campus');
        insert campus;

        Programme__c prog = new Programme__c(
            Name = 'B.Tech CSE',
            Campus__c = campus.Id,
            Merit_Seats__c = 2,
            Management_Seats__c = 1,
            International_Seats__c = 1
        );
        insert prog;

        // Create Applicant Contact
        Contact applicant = new Contact(
            FirstName = 'Test',
            LastName = 'Applicant',
            Birthdate = Date.today().addYears(-19),
            MailingCountryCode = 'IN',
            CGPA__c = 8.5,
            Active_Backlogs__c = 0,
            Programme__c = prog.Id
        );
        insert applicant;
    }

    @isTest
    static void testEligibilityEngineAndAction() {
        Programme__c prog = [SELECT Id FROM Programme__c LIMIT 1];
        Contact c = [SELECT Id, Birthdate, MailingCountryCode, CGPA__c, Active_Backlogs__c, Programme__c FROM Contact LIMIT 1];

        Application__c app = new Application__c(
            Applicant__c = c.Id,
            Programme__c = prog.Id,
            Qualifying_Exam_Percentage__c = 85,
            Entrance_Score__c = 75,
            Quota__c = 'Merit',
            Status__c = 'Submitted'
        );
        insert app;

        Test.startTest();
        EligibilityContext ctx = new EligibilityContext(app, c, prog);
        EligibilityResult res = EligibilityEngine.evaluate(ctx, 'Admission');
        System.assertNotEquals(null, res.getSummary(), 'Summary should not be null');

        EligibilityEngineAction.Request req = new EligibilityEngineAction.Request();
        req.applicationId = app.Id;
        EligibilityEngineAction.evaluateApplications(new List<EligibilityEngineAction.Request>{ req });

        // Test Placement context as well
        EligibilityContext pCtx = new EligibilityContext(c, null, new Set<Id>{ prog.Id });
        EligibilityResult pRes = EligibilityEngine.evaluate(pCtx, 'Placement');
        System.assertNotEquals(null, pRes, 'Placement result should not be null');
        Test.stopTest();
    }

    @isTest
    static void testSeatIntakeGuard() {
        Programme__c prog = [SELECT Id FROM Programme__c LIMIT 1];
        Contact c = [SELECT Id FROM Contact LIMIT 1];

        List<Application__c> offeredApps = new List<Application__c>();
        for (Integer i = 0; i < 2; i++) {
            offeredApps.add(new Application__c(
                Applicant__c = c.Id,
                Programme__c = prog.Id,
                Quota__c = 'Merit',
                Status__c = 'Offered'
            ));
        }
        insert offeredApps;

        Application__c overflowApp = new Application__c(
            Applicant__c = c.Id,
            Programme__c = prog.Id,
            Quota__c = 'Merit',
            Status__c = 'Offered'
        );

        Test.startTest();
        Database.SaveResult sr = Database.insert(overflowApp, false);
        Test.stopTest();

        System.assert(!sr.isSuccess(), 'Third Merit seat should be blocked when limit is 2.');
    }

    @isTest
    static void testMeritListJobAndSharing() {
        Programme__c prog = [SELECT Id FROM Programme__c LIMIT 1];
        Contact c = [SELECT Id FROM Contact LIMIT 1];

        Application__c app = new Application__c(
            Applicant__c = c.Id,
            Programme__c = prog.Id,
            Quota__c = 'Merit',
            Status__c = 'Offered',
            Qualifying_Exam_Percentage__c = 85,
            Entrance_Score__c = 75
        );
        insert app;

        Test.startTest();
        System.enqueueJob(new MeritListJob(prog.Id));
        InterviewShareService.shareWithInterviewer(new List<Application__c>{ app }, UserInfo.getUserId());
        Test.stopTest();

        Application__c updated = [SELECT Merit_Rank__c FROM Application__c WHERE Id = :app.Id];
        System.assertEquals(1, updated.Merit_Rank__c, 'Top eligible applicant should be ranked 1.');
    }
}