@isTest
public class TestDataFactory {
    public static Campus__c createCampus(String name, String code) {
        Campus__c c = new Campus__c(Name = name);
        insert c;
        return c;
    }

    public static Programme__c createProgramme(String name, Id campusId, Integer meritSeats, Integer mgmtSeats, Integer intlSeats) {
        Programme__c p = new Programme__c(
            Name = name,
            Campus__c = campusId,
            Merit_Seats__c = meritSeats,
            Management_Seats__c = mgmtSeats,
            International_Seats__c = intlSeats
        );
        insert p;
        return p;
    }

    public static Contact createApplicant(String lastName) {
        Contact ct = new Contact(LastName = lastName, Email = lastName.toLowerCase() + '@example.com');
        insert ct;
        return ct;
    }

    public static List<Application__c> createApplications(Id applicantId, Id programmeId, String quota, String status, Integer count) {
        List<Application__c> apps = new List<Application__c>();
        for (Integer i = 0; i < count; i++) {
            apps.add(new Application__c(
                Applicant__c = applicantId,
                Programme__c = programmeId,
                Quota__c = quota,
                Status__c = status
            ));
        }
        return apps;
    }

    public static User createPlatformUser(String alias) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard Platform User' LIMIT 1];
        User u = new User(
            FirstName = 'Test',
            LastName = 'Interviewer',
            Email = alias + '@campusconnect.test',
            Username = alias + '.' + DateTime.now().getTime() + '@campusconnect.test',
            Alias = alias.left(8),
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_IN',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert u;
        return u;
    }
}