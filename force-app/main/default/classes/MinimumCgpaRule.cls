public class MinimumCgpaRule extends ThresholdRule {
    public override EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold) {
        Contact student = ctx.getApplicant();
        return checkMinimum(student.CGPA__c, threshold, 'CGPA');
    }
}