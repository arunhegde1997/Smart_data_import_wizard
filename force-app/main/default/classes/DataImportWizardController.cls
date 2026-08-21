public with sharing class DataImportWizardController {

    @AuraEnabled
    public static List<Id> importLeads(Id contentDocumentId) {

        ContentVersion fileVersion = [
            SELECT VersionData
            FROM ContentVersion
            WHERE ContentDocumentId = :contentDocumentId
            ORDER BY VersionNumber DESC
            LIMIT 1
        ];

        String csvData = fileVersion.VersionData.toString();

        // Handle Windows, Mac, and Linux line endings
        csvData = csvData.replace('\r\n', '\n');
        csvData = csvData.replace('\r', '\n');

        List<String> lines = csvData.split('\n');

        List<Lead> leadsToInsert = new List<Lead>();

        for (Integer i = 1; i < lines.size(); i++) {

            String line = lines[i].trim();

            if (String.isBlank(line)) {
                continue;
            }

            List<String> columns = line.split(',');

            // Make sure the row contains all 5 expected columns
            if (columns.size() < 5) {
                continue;
            }

            Lead newLead = new Lead();

            newLead.FirstName = columns[0].trim();
            newLead.LastName  = columns[1].trim();
            newLead.Company   = columns[2].trim();
            newLead.Email     = columns[3].trim();
            newLead.Phone     = columns[4].trim();

            leadsToInsert.add(newLead);
        }

        if (leadsToInsert.isEmpty()) {
            throw new AuraHandledException(
                'No valid data rows were found in the CSV file.'
            );
        }

        insert leadsToInsert;

        List<Id> leadIds = new List<Id>();

        for (Lead leadRecord : leadsToInsert) {
            leadIds.add(leadRecord.Id);
        }

        return leadIds;
    }
}