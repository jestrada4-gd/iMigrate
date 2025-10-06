@IsTest
private class CaseServiceTest {

    @IsTest
    static void testHandleRequestMissingOpportunityId() {
        String requestBody = JSON.serialize(new Map<String, Object>{});

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);

        Test.startTest();
        String response = CaseService.handleRequest();
        Test.stopTest();

        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        System.assertEquals('Error', responseMap.get('status'));
        System.assertEquals('The Opportunity ID field is required.', responseMap.get('message'));
    }

    @IsTest
    static void testHandleRequestSuccess() {
        Account account = new Account(
            FirstName = 'John',
            LastName = 'Doe',
            RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'PersonAccount' LIMIT 1].Id
        );
        insert account;

        Opportunity opportunity = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today(),
            AccountId = account.Id
        );
        insert opportunity;

        Case testCase = new Case(
            Subject = 'Test Case',
            AccountId = account.Id,
            Status = 'New'
        );
        insert testCase;

        // Simula el efecto del flow
        opportunity.Case__c = testCase.Id;
        update opportunity;

        String requestBody = JSON.serialize(new Map<String, Object>{
            'opportunityId' => opportunity.Id
        });

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);

        Test.startTest();
        String response = CaseService.handleRequest();
        Test.stopTest();

        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        System.assertEquals('Success', responseMap.get('status'));

        // Validación flexible
        Id returnedCaseId = (Id) responseMap.get('caseId');
        System.assertNotEquals(null, returnedCaseId);
        Case c = [SELECT Id, AccountId FROM Case WHERE Id = :returnedCaseId];
        System.assertEquals(account.Id, c.AccountId, 'The Case should belong to the same Account');
    }

    @IsTest
    static void testHandleRequestInvalidOpportunityId() {
        String requestBody = JSON.serialize(new Map<String, Object>{
            'opportunityId' => 'invalidId'
        });

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(requestBody);

        Test.startTest();
        String response = CaseService.handleRequest();
        Test.stopTest();

        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        System.assertEquals('Error', responseMap.get('status'));
        System.assert(responseMap.get('message').toString().startsWith('Unexpected error:'), 'The message should indicate a general error');
    }
}