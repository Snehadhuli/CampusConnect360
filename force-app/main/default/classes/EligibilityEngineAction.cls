public class EligibilityEngineAction {
    public class Request {
        @InvocableVariable(required=true label='Application ID')
        public Id applicationId;
    }

    @InvocableMethod(label='Evaluate Application Eligibility' description='Runs OOP eligibility rules on an Application.')
    public static void evaluateApplications(List<Request> requests) {
        Set<Id> appIds = new Set<Id>();
        for (Request req : requests) {
            appIds.add(req.applicationId);
        }

        List<Application__c> apps = [
            SELECT Id, Qualifying_Exam_Percentage__c, Entrance_Score__c, Passport_Number__c, Status__c, Eligibility_Result__c,
                   Applicant__c, Applicant__r.Birthdate, Applicant__r.MailingCountryCode,
                   Programme__c, Programme__r.Id, Programme__r.Name
            FROM Application__c
            WHERE Id IN :appIds
        ];

        List<Application__c> toUpdate = new List<Application__c>();
        for (Application__c app : apps) {
            EligibilityContext ctx = new EligibilityContext(app, app.Applicant__r, app.Programme__r);
            EligibilityResult res = EligibilityEngine.evaluate(ctx, 'Admission');
            app.Eligibility_Result__c = res.getSummary();
            if (!res.passed) {
                app.Status__c = 'Rejected';
            }
            toUpdate.add(app);
        }
        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }
}