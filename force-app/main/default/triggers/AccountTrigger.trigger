trigger AccountTrigger on Account (before insert,before update,before delete) {
    for(Account acc:Trigger.New){
        if(acc.Industry==NULL){
           acc.Industry='Banking';
               }
    }
    if(Trigger.ISBefore && Trigger.ISDelete){
        for(Account ac:Trigger.old){
            if(ac.Rating=='cold'){
                ac.addError('You cannot delete Cold rating Account Records');
            }
        }
    }
}