({
    handleDownload: function (component, event, helper) {
        component.set("v.isLoading", true);
        let recordId = component.get("v.recordId");

        if (!recordId) {
            component.set("v.isLoading", false);
            alert("Record ID is missing!");
            return;
        }

        let action = component.get("c.downloadDocument");
        action.setParams({ caseId: recordId });

        action.setCallback(this, function (response) {
            component.set("v.isLoading", false);
            let state = response.getState();
            if (state === "SUCCESS") {
                let base64Content = response.getReturnValue();
                if (base64Content) {
                    helper.downloadFile(base64Content, recordId + ".zip");
                } else {
                    alert("No content received from the server.");
                }
            } else {
                let errors = response.getError();
                let message = errors && errors[0] && errors[0].message ? errors[0].message : "Unknown error.";
                alert("Error: " + message);
            }
        });

        $A.enqueueAction(action);
    }
});