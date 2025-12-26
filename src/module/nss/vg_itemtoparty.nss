// vg_itemtoparty - Give each member of the PC's party an item.
//
// The item will have the ResRef specified on the NPC local
// string variable "GiveItemResRef". Optionally, the NPC local
// string variable "GiveItemNewTag" can contain a new tag to
// give to the item (potentially useful for checking if the PC
// has the item later. Also, optionally, the NPC local int
// variable "GiveItemStackSize" can contain the stack size, if
// stacks of more than 1 item are to be given to the recipient
// (e.g. give a stack of 5 Cure Critical Wounds potions). If
// "GiveItemStackSize" isn't specified, it is assumed to be 1.

// Given an item with ResRef to each member of the PC's party.
// Returns the number of PCs successfully given the item.
int GiveItemToParty(string sResRef, object oPC, int iStackSize=1, string sNewTag="");

void main()
{
    object oPC = GetPCSpeaker();
    object oNPC = OBJECT_SELF;
    string szPlotID = GetLocalString(oNPC,"Quest");
    int nNumGiven;
    string sItemRR = GetLocalString(oNPC,"GiveItemResRef");
    string sItemNewTag = GetLocalString(oNPC,"GiveItemNewTag");
    int iItemStackSize = GetLocalInt(oNPC,"GiveItemStackSize");
    if ( iItemStackSize == 0 )
        iItemStackSize = 1;
    if ( sItemRR != "" )
    {
        nNumGiven = GiveItemToParty(sItemRR, oPC, iItemStackSize, sItemNewTag);
        if ( nNumGiven < 1 )
            PrintString ("vg_itemtoparty: for quest " + szPlotID + ", unable to create item with ResRef '" + sItemRR + "' on party members.");
    }
    else
    {
        PrintString ("vg_itemtoparty: Called for quest " + szPlotID + ", but string variable 'GiveItemResRef' not set on NPC speaker " + GetName(oNPC));
    }
}

// Given an item with ResRef to each member of the PC's party.
// Returns the number of PCs successfully given the item.
int GiveItemToParty(string sResRef, object oPC, int iStackSize=1, string sNewTag="")
{
    int nGiven = 0;
    object oPartyMem = GetFirstFactionMember(oPC, TRUE);
    object oItem;
    while (GetIsObjectValid(oPartyMem))
    {
        oItem = CreateItemOnObject(sResRef, oPartyMem, iStackSize, sNewTag);
        if ( !GetIsObjectValid(oItem) )
            nGiven++;
        oPartyMem = GetNextFactionMember(oPC, TRUE);
    }
    return nGiven;
}


