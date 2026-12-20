public with sharing class DriveBoardController {
    public class StudentWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String programme;
        @AuraEnabled public Decimal cgpa;
        @AuraEnabled public Integer backlogs;
        @AuraEnabled public Boolean isShortlisted;
    }

    @AuraEnabled(cacheable=true)
    public static List<StudentWrapper> getEligibleStudents(Id driveId) {
        if (driveId == null) {
            return new List<StudentWrapper>();
        }

        // Load existing applications for this drive to mark already-shortlisted students
        Map<Id, String> statusByStudent = new Map<Id, String>();
        for (Drive_Application__c da : [
            SELECT Student_Record__c, Status__c
            FROM Drive_Application__c
            WHERE Placement_Drive__c = :driveId
            WITH USER_MODE
        ]) {
            statusByStudent.put(da.Student_Record__c, da.Status__c);
        }

        // Query students in USER_MODE (Programme__c is a Text field)
        List<Student__c> students = [
            SELECT Id, Name, Programme__c, CGPA__c, Backlogs__c
            FROM Student__c
            WITH USER_MODE
            ORDER BY CGPA__c DESC NULLS LAST, Name ASC
            LIMIT 200
        ];

        List<StudentWrapper> results = new List<StudentWrapper>();
        for (Student__c s : students) {
            Decimal cgpaVal = s.CGPA__c != null ? s.CGPA__c : 0;
            Integer backlogVal = s.Backlogs__c != null ? Integer.valueOf(s.Backlogs__c) : 0;

            StudentWrapper w = new StudentWrapper();
            w.id = s.Id;
            w.name = s.Name;
            w.programme = String.isNotBlank(s.Programme__c) ? s.Programme__c : 'Unassigned';
            w.cgpa = cgpaVal;
            w.backlogs = backlogVal;
            w.isShortlisted = (statusByStudent.get(s.Id) == 'Shortlisted');
            results.add(w);
        }
        return results;
    }

    @AuraEnabled
    public static Integer shortlistStudents(Id driveId, List<Id> studentIds) {
        if (driveId == null || studentIds == null || studentIds.isEmpty()) {
            return 0;
        }

        Map<Id, Drive_Application__c> existingByStudent = new Map<Id, Drive_Application__c>();
        for (Drive_Application__c da : [
            SELECT Id, Student_Record__c, Status__c
            FROM Drive_Application__c
            WHERE Placement_Drive__c = :driveId
              AND Student_Record__c IN :studentIds
            WITH USER_MODE
        ]) {
            existingByStudent.put(da.Student_Record__c, da);
        }

        List<Drive_Application__c> toUpsert = new List<Drive_Application__c>();
        for (Id sId : studentIds) {
            if (existingByStudent.containsKey(sId)) {
                Drive_Application__c existing = existingByStudent.get(sId);
                existing.Status__c = 'Shortlisted';
                toUpsert.add(existing);
            } else {
                toUpsert.add(new Drive_Application__c(
                    Placement_Drive__c = driveId,
                    Student_Record__c = sId,
                    Status__c = 'Shortlisted'
                ));
            }
        }

        Database.upsert(toUpsert, AccessLevel.USER_MODE);
        return toUpsert.size();
    }
}
