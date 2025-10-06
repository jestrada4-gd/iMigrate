/**
 * @description       : 
 * @author            : Juan Noguera M
 * @group             : 
 * @last modified on  : 07-03-2025
 * @last modified by  : Juan Noguera M
**/
@RestResource(urlMapping='/caseservice/*')
global class CaseService {

    @HttpPost
    global static String handleRequest() {
        RestRequest  req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type','application/json');

        ResponseWrapper resp = new ResponseWrapper();
        Id OppId;
        String BodyResponse;

        try {
            OpportunityPayload payload = (OpportunityPayload)
                JSON.deserializeStrict(req.requestBody.toString(), OpportunityPayload.class);
            	OppId = payload.opportunityId;

          
            if (payload.opportunityId == null) {
                throw new BadRequestException('The Opportunity ID field is required.');
            }
			Opportunity opp = new Opportunity (Id = payload.opportunityId, StageName = 'Closed Won');
            update opp;
          
            Id CaseId = [SELECT Case__c FROM Opportunity WHERE Id = :payload.opportunityId LIMIT 1].Case__c;
            // Ok
            res.statusCode = 200;
            resp.status = 'Success';
            resp.message = 'true';
            resp.caseId = CaseId;
            BodyResponse = CaseId;
            
        } catch (BadRequestException ex) {
            res.statusCode = 400;
            resp.status  = 'Error';
            resp.message = ex.getMessage();
            BodyResponse = resp.message;

        } catch (NotFoundException ex) {
            res.statusCode = 404;
            resp.status  = 'Error';
            resp.message = ex.getMessage();
            BodyResponse = resp.message;

        } catch (Exception ex) {
            
            res.statusCode = 500;
            resp.status  = 'Error';
            resp.message = 'Unexpected error: ' + ex.getMessage();
            BodyResponse = resp.message;
        } 
		
        
        API_Callout__c Calloutlog = new API_Callout__c(
         Success__c      		 = resp.status == 'Error'? false:true,
         HTTP_Method__c  		 = req.httpMethod,
         Response_Status_Code__c = res.statusCode,
         Response_Message__c     = 'Case: '+BodyResponse, 
         Endpoint_URL__c         = req.requestURI,
         Request_Body__c         = req.requestBody.toString(),
         Salesforce_Object__c    = 'Opportunity',
         SFRecordId__c           = URL.getOrgDomainUrl().toExternalForm()+'/'+OppId,
         Environment__c          = URL.getOrgDomainUrl().toExternalForm()
     	);
    	insert Calloutlog;
        
        return JSON.serialize(resp);
    }
   
    global class OpportunityPayload {
        public Id opportunityId;
        public String StageName;
    }

   
    global class ResponseWrapper {
        public String status;
        public String caseId;
        public String message;
    }

    public class BadRequestException    extends Exception {}
    public class NotFoundException      extends Exception {}
	
}