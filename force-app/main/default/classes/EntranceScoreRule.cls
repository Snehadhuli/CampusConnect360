public class EntranceScoreRule extends ThresholdRule {
    public override EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold) {
        Application__c app = ctx.getApplication();
        return checkMinimum(app.Entrance_Score__c, threshold, 'Entrance Score');
    }
}