trigger LovePromiseCertTrigger on Love_Promise_Certificate__c (before insert) {
    LoveCertService.addCertNumber(Trigger.New);
}