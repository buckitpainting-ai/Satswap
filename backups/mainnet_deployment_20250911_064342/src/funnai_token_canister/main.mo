// Placeholder FunnAI Token Canister
persistent actor {
    public query func getName() : async Text {
        return "FunnAI Token";
    };
    
    public query func getSymbol() : async Text {
        return "FUNNAI";
    };
}
