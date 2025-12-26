//::///////////////////////////////////////////////
//:: FileName guildkeycheck2
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 3/3/2007 5:05:26 PM
//:://////////////////////////////////////////////

int GetNumItems(object oTarget,string sItem)
{
int nNumItems = 0;
object oItem = GetFirstItemInInventory(oTarget);
while (GetIsObjectValid(oItem) == TRUE)
{
if (GetTag(oItem) == sItem)
{
nNumItems = nNumItems + GetNumStackedItems(oItem);
}
oItem = GetNextItemInInventory(oTarget);
}
return nNumItems;
}
int StartingConditional()
{
object oPC = GetPCSpeaker();

if (GetNumItems(oPC, "TGKey") != 0) return FALSE;

return TRUE;
}

