@isTest
private class LeadServiceTest {

    @isTest
    static void testCreateNewLead() {
        String requestBody = JSON.serialize(new Map<String, Object>{
            'firstName' => 'Pepe',
            'lastName' => 'Perez',
            'email' => 'pperez@example.com',
            'phone' => '1234567890',
            'clientLocation' => 'Alabama',
            'leadSource' => 'iMigrate Landing Page',
            'channel' => 'Registered'
        });

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.httpMethod = 'POST';

        Test.startTest();
        String response = LeadService.handleRequest();
        Test.stopTest();

        System.assertNotEquals(null, response, 'Response should not be null');
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        System.assertEquals('Created', responseMap.get('status'), 'Status should be Created');
        System.assertNotEquals(null, responseMap.get('leadId'), 'Lead ID should not be null');
    }

    @isTest
    static void testExistingLead() {
        Lead existingLead = new Lead(
            FirstName = 'Juan',
            LastName = 'Juarez',
            Phone = '9876543210',
            Email = 'jjuarez@example.com'
        );
        insert existingLead;

        String requestBody = JSON.serialize(new Map<String, Object>{
            'phone' => '9876543210'
        });

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.httpMethod = 'POST';

        Test.startTest();
        String response = LeadService.handleRequest();
        Test.stopTest();

        System.assertNotEquals(null, response, 'Response should not be null');
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        System.assertEquals('Duplicate', responseMap.get('status'), 'Status should be Duplicate');
        System.assertEquals(existingLead.Id, responseMap.get('leadId'), 'Lead ID should match existing Lead');
    }

    @isTest
    static void testConvertLead() {
        // Crear un Lead con estado inicial válido
        Lead leadToConvert = new Lead(
            FirstName = 'Maria',
            LastName = 'Monaco',
            Phone = '5555555555',
            Email = 'mmonaco@example.com',
            LeadSource = 'iMigrate Landing Page',
            Status = 'New'
        );
        insert leadToConvert;

        String requestBody = JSON.serialize(new Map<String, Object>{
            'leadId' => leadToConvert.Id,
            'status' => 'Converted'
        });

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.httpMethod = 'POST';

        Test.startTest();
        String response = LeadService.handleRequest();
        Test.stopTest();

        System.assertNotEquals(null, response, 'Response should not be null');
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);

        System.assertEquals('Converted', responseMap.get('status'), 'Status should be Converted');

        System.assertNotEquals(null, responseMap.get('accountId'), 'Account ID should not be null');
        System.assertNotEquals(null, responseMap.get('contactId'), 'Contact ID should not be null');
        System.assertNotEquals(null, responseMap.get('opportunityId'), 'Opportunity ID should not be null');

        Lead convertedLead = [SELECT Status, IsConverted FROM Lead WHERE Id = :leadToConvert.Id];
        System.assertEquals('Converted', convertedLead.Status, 'Lead Status should be Converted');
        System.assertEquals(true, convertedLead.IsConverted, 'Lead should be marked as Converted');
    }

    @isTest
    static void testMissingPhoneError() {
        String requestBody = JSON.serialize(new Map<String, Object>{
            'firstName' => 'Ana',
            'lastName' => 'Armas'
        });

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.httpMethod = 'POST';

        Test.startTest();
        String response = LeadService.handleRequest();
        Test.stopTest();

        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        System.assertEquals('Error', responseMap.get('status'), 'Status should be Error');
        System.assertEquals('The Phone field is required.', responseMap.get('message'), 'Error message should match');
    }

    @isTest
    static void testUpdateLead() {
        Lead leadToUpdate = new Lead(
            FirstName = 'Laura',
            LastName = 'Lopez',
            Phone = '2223334444',
            Email = 'llopez@example.com'
        );
        insert leadToUpdate;

        String requestBody = JSON.serialize(new Map<String, Object>{
            'leadId' => leadToUpdate.Id,
            'firstName' => 'Laura Updated',
            'lastName' => 'Lopez Updated'
        });

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.httpMethod = 'POST';

        Test.startTest();
        String response = LeadService.handleRequest();
        Test.stopTest();

        Lead updatedLead = [SELECT FirstName, LastName FROM Lead WHERE Id = :leadToUpdate.Id];
        System.assertEquals('Laura Updated', updatedLead.FirstName, 'FirstName should be updated');
        System.assertEquals('Lopez Updated', updatedLead.LastName, 'LastName should be updated');
    }
}