public class InternationalDocumentRule implements IEligibilityRule {
    public EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold) {
        EligibilityResult res = new EligibilityResult();
        Contact c = ctx.getApplicant();
        Application__c app = ctx.getApplication();
        if (c != null && c.MailingCountryCode != 'IN') {
            if (String.isBlank(app.Passport_Number__c)) {
                res.addFailure('International applicants must provide a Passport Number.');
            }
        }
        return res;
    }
}