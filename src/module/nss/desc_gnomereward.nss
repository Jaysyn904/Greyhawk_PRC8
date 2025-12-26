// reward each PC in the party for completing the shroom quest
#include "X0_I0_PARTYWIDE"
const string KEY_TAG = "desc_droppiKey";
const string KEY_RESREF ="desc_droppiKey";
const string SHROOM_TAG = "desc_mushrooms";

void main()
{
    object pc = GetPCSpeaker();
    object shroom = GetItemPossessedByParty(pc, SHROOM_TAG);

    if (GetIsObjectValid(shroom))
    {
        DestroyObject(shroom);

        // mark quest completed for each party member, giving
        // a quest token if necessary
        object pm = GetFirstFactionMember(pc, TRUE);
        while (GetIsObjectValid(pm))
        {
            DeleteLocalInt(pm, "DROPPI_QUEST"); // end quest
            object key = GetItemPossessedBy(pm, KEY_TAG);
            int rude = GetLocalInt(pc, "RUDE_TO_DROPPI");

            if ( !GetIsObjectValid(key) )
            {
                if (rude)
                    FloatingTextStringOnCreature(GetName(pm) + " was rude to Droppi: no key!",
                    pm, TRUE);
                else
                    CreateItemOnObject(KEY_RESREF, pm);
            }
            pm = GetNextFactionMember(pc, TRUE);
        }
    }

}
