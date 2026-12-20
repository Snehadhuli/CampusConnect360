public class ProgrammeAllowedRule implements IEligibilityRule {
    public EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold) {
        EligibilityResult res = new EligibilityResult();
        Contact student = ctx.getApplicant();
        Set<Id> allowed = ctx.getAllowedProgrammeIds();
        if (allowed != null && !allowed.isEmpty() && !allowed.contains(student.Programme__c)) {
            res.addFailure('Student programme is not eligible for this placement drive.');
        }
        return res;
    }
}