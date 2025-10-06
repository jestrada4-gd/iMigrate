@RestResource(urlMapping='/leadservice/*')
global class LeadService {

    @HttpPost
    global static String handleRequest() {
        RestResponse res = RestContext.response;
        Map<String, Object> response = new Map<String, Object>();

        try {
            String requestBody = RestContext.request.requestBody.toString();
            RestRequestPayload payload = (RestRequestPayload) JSON.deserialize(requestBody, RestRequestPayload.class);

            if (payload.leadId == null || String.isEmpty(payload.leadId)) {
                if (payload.phone == null || String.isBlank(payload.phone)) {
                    throw new MissingFieldException('The Phone field is required.');
                }

                String phone = payload.phone;

                List<Lead> existingLeads = [
                    SELECT Id, ConvertedAccountId, ConvertedOpportunityId, ConvertedContactId 
                    FROM Lead 
                    WHERE Phone = :phone 
                    LIMIT 1
                ];

                if (!existingLeads.isEmpty()) {
                    Lead existingLead = existingLeads[0];
                    response.put('status', 'Duplicate');
                    response.put('leadId', existingLead.Id);
                    response.put('accountId', existingLead.ConvertedAccountId);
                    response.put('opportunityId', existingLead.ConvertedOpportunityId);
                    response.put('contactId', existingLead.ConvertedContactId);
                } else {
                    Lead newLead = new Lead();
					for (String fieldName : payload.getFields()) {
    					if (Schema.sObjectType.Lead.fields.getMap().containsKey(fieldName)) {
        				Object value = payload.getFieldValue(fieldName);
        				System.debug('Assigning field ' + fieldName + ' with value: ' + value);
        				newLead.put(fieldName, value);
    				}
				}
				insert newLead;

                    response.put('status', 'Created');
                    response.put('leadId', newLead.Id);
                }
            } else {
                if (payload.status == 'Converted') {
                    // Obtener el Lead
                    Lead leadToConvert = [SELECT Id, Status FROM Lead WHERE Id = :payload.leadId LIMIT 1];

                    // Verificar si el estado actual permite la conversión
                    if (leadToConvert.Status == 'Converted') {
                        throw new CustomException('Lead is already converted');
                    }

                    // Ejecutar la conversión
                    List<Id> leadIds = new List<Id>{payload.leadId};
                    LeadConversionHandler.LeadConversionResult result = LeadConversionHandler.convertLead(leadIds).get(0);

                    if (result.errorMessage != null) {
                        throw new CustomException(result.errorMessage);
                    }

                    response.put('status', 'Converted');
                    response.put('leadId', payload.leadId);
                    response.put('accountId', result.accountId);
                    response.put('contactId', result.contactId);
                    response.put('opportunityId', result.opportunityId);

                } else {
                    Lead leadToUpdate = new Lead(Id = payload.leadId);

                    if (payload.firstName != null) leadToUpdate.FirstName = payload.firstName;
                    if (payload.lastName != null) leadToUpdate.LastName = payload.lastName;
                    if (payload.email != null) leadToUpdate.Email = payload.email;
                    if (payload.phone != null) leadToUpdate.Phone = payload.phone;
                    if (payload.clientLocation != null) leadToUpdate.Client_Location__c = payload.clientLocation;
                    if (payload.leadSource != null) leadToUpdate.LeadSource = payload.leadSource;
                    if (payload.channel != null) leadToUpdate.Channel__c = payload.channel;
                    if (payload.status != null) leadToUpdate.Status = payload.status;
                    
                    update leadToUpdate;

                    response.put('status', 'Updated');
                    response.put('leadId', leadToUpdate.Id);
                }
            }

        } catch (MissingFieldException mfe) {
            res.statusCode = 400;
            response.put('status', 'Error');
            response.put('message', mfe.getMessage());
        } catch (Exception e) {
            res.statusCode = 500;
            response.put('status', 'Error');
            response.put('message', 'An error occurred: ' + e.getMessage());
        }

        res.addHeader('Content-Type', 'application/json');
        return JSON.serialize(response);
    }

    global class RestRequestPayload {
        public Id leadId;
        public String status;
        public String firstName;
        public String lastName;
        public String email;
        public String phone;
        public String clientLocation;
        public String leadSource;
        public String channel;

        public List<String> getFields() {
            return new List<String>{
                'status', 'firstName', 'lastName', 'email', 'phone',
        		'clientLocation', 'leadSource', 'channel', 'Client_Location__c', 'Channel__c'
            };
        }

        public Object getFieldValue(String fieldName) {
            if (fieldName == 'leadId') return this.leadId;
            if (fieldName == 'status') return this.status;
            if (fieldName == 'firstName') return this.firstName;
            if (fieldName == 'lastName') return this.lastName;
            if (fieldName == 'email') return this.email;
            if (fieldName == 'phone') return this.phone;
            if (fieldName == 'clientLocation' || fieldName == 'Client_Location__c') return this.clientLocation;
            if (fieldName == 'leadSource') return this.leadSource;
            if (fieldName == 'channel' || fieldName == 'Channel__c') return this.channel;
            return null;
        }
    }

    global class MissingFieldException extends Exception {}
    global class CustomException extends Exception {}
}