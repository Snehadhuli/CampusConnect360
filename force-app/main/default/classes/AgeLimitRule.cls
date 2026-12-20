public class AgeLimitRule implements IEligibilityRule {
    public EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold) {
        EligibilityResult res = new EligibilityResult();
        Contact c = ctx.getApplicant();
        if (c == null || c.Birthdate == null) {
            res.addFailure('Applicant Date of Birth is missing.');
            return res;
        }
        Date cutoff = Date.newInstance(Date.today().year(), 7, 1);
        Integer age = cutoff.year() - c.Birthdate.year();
        if (c.Birthdate.addYears(age) > cutoff) {
            age--;
        }
        if (age < 17 || age > 25) {
            res.addFailure('Applicant age on July 1 (' + age + ') must be between 17 and 25.');
        }
        return res;
    }
}