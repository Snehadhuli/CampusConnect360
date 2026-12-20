public class EligibilityEngine {
    public static EligibilityResult evaluate(EligibilityContext ctx, String category) {
        EligibilityResult finalResult = new EligibilityResult();
        List<Eligibility_Rule__mdt> configs = [
            SELECT Rule_Class_Name__c, Threshold__c, Sequence__c
            FROM Eligibility_Rule__mdt
            WHERE Active__c = true AND Category__c = :category
            ORDER BY Sequence__c ASC
        ];

        for (Eligibility_Rule__mdt cfg : configs) {
            Type t = Type.forName(cfg.Rule_Class_Name__c);
            if (t == null) continue;
            IEligibilityRule rule = (IEligibilityRule) t.newInstance();
            EligibilityResult r = rule.evaluate(ctx, cfg.Threshold__c);
            finalResult.mergeResult(r);
        }
        return finalResult;
    }
}