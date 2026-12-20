public class BacklogRule extends ThresholdRule {
    public override EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold) {
        Contact student = ctx.getApplicant();
        return checkMaximum(student.Active_Backlogs__c, threshold, 'Active Backlogs');
    }
}