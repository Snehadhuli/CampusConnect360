public class MinimumQualifyingRule extends ThresholdRule {
    public override EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold) {
        Application__c app = ctx.getApplication();
        return checkMinimum(app.Qualifying_Exam_Percentage__c, threshold, 'Qualifying Exam %');
    }
}