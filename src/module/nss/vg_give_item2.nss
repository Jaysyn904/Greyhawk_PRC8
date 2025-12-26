// vg_give_item - Give the PC an item.
//
// The item will have the ResRef specified on the NPC local
// string variable "GiveItemResRef2". Optionally, the NPC local
// string variable "GiveItemNewTag" can contain a new tag to
// give to the item (potentially useful for checking if the PC
// has the item later. Also, optionally, the NPC local int
// variable "GiveItemStackSize" can contain the stack size, if
// stacks of more than 1 item are to be given to the recipient
// (e.g. give a stack of 5 Cure Critical Wounds potions). If
// "GiveItemStackSize" isn't specified, it is assumed to be 1.

void main()
{
    object oPC = GetPCSpeaker();
    object oNPC = OBJECT_SELF;
    string szPlotID = GetLocalString(oNPC,"Quest");
    object oItem;
    string sItemRR = GetLocalString(oNPC,"GiveItemResRef2");
    string sItemNewTag = GetLocalString(oNPC,"GiveItemNewTag");
    int iItemStackSize = GetLocalInt(oNPC,"GiveItemStackSize");
    if ( iItemStackSize == 0 )
        iItemStackSize = 1;
    if ( sItemRR != "" )
    {
        oItem = CreateItemOnObject(sItemRR, oPC, iItemStackSize, sItemNewTag);
        if ( !GetIsObjectValid(oItem) )
            PrintString ("vg_give_item2: for quest " + szPlotID + ", unable to create item with ResRef '" + sItemRR + "' on PC " + GetName(oPC));
    }
    else
    {
        PrintString ("vg_give_item2: Called for quest " + szPlotID + ", but string variable 'GiveItemResRef2' not set on NPC speaker " + GetName(oNPC));
    }
}

