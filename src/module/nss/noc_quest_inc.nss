// misc functions to manage scripted quests

// for each party member, make sure they have specified token, set var to
// specified value and reward them if it was not already that value or greater
void ForeachPartyMember(object pc, string tokenResref, string tokenTag,
    string var, int value, int goldReward=0, int xpReward=0, string floatMessage="");


void ForeachPartyMember(object pc, string tokenResref, string tokenTag,
    string var, int value, int goldReward=0, int xpReward=0, string floatMessage="")
{
    int doReward = goldReward > 0 || xpReward > 0;
    object mem = GetFirstFactionMember(pc, TRUE);

    while( GetIsObjectValid(mem) )
    {
        object token = GetItemPossessedBy(mem, tokenTag);
        if ( !GetIsObjectValid(token) && tokenResref != "" )
            token = CreateItemOnObject(tokenResref, mem, 1, tokenTag);
        if ( GetIsObjectValid(token) )
        {
            int curValue = GetLocalInt(token, var);
            if (curValue >= value)
            {
                if (doReward)
                    FloatingTextStringOnCreature("You have already received this reward", mem, FALSE);
            }
            else
            {
                SetLocalInt(token, var, value);
                if (goldReward > 0)
                    GiveGoldToCreature(mem, goldReward);
                if (xpReward > 0)
                    GiveXPToCreature(mem, xpReward);
                if (floatMessage != "")
                    FloatingTextStringOnCreature(floatMessage, mem, FALSE);
            }
        }
        mem = GetNextFactionMember(pc, TRUE);
    }
}

//void main() { }
