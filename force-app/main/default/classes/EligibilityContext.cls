public class EligibilityContext {
    private Application__c application;
    private Contact applicant;
    private Programme__c programme;
    private Placement_Drive__c drive;
    private Set<Id> allowedProgrammeIds;

    public EligibilityContext(Application__c app, Contact applicant, Programme__c prog) {
        this.application = app;
        this.applicant = applicant;
        this.programme = prog;
    }

    public EligibilityContext(Contact student, Placement_Drive__c drive, Set<Id> allowedProgrammeIds) {
        this.applicant = student;
        this.drive = drive;
        this.allowedProgrammeIds = allowedProgrammeIds;
    }

    public Application__c getApplication() { return application; }
    public Contact getApplicant() { return applicant; }
    public Programme__c getProgramme() { return programme; }
    public Placement_Drive__c getDrive() { return drive; }
    public Set<Id> getAllowedProgrammeIds() { return allowedProgrammeIds; }
}