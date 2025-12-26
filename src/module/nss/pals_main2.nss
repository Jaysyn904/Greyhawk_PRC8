//::///////////////////////////////////////////////
//:: Name: pals_main2
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
     This script automatically divides loot for
     the party.  Gold is evenly split and given
     to the players. Regular items are randomly
     distributed. Plot items go to the person who
     picked them up.
*/
//:://////////////////////////////////////////////
//:: Created By: Tom 'Magi' Smallwood (tomsmallwood@yahoo.com)
//:: Created On: August 2002
//:: Version 1.0
//:: Modified By: Bohuntin
//:://////////////////////////////////////////////

void MarkInv(object oContainer, int iStatus);
string GetUnidentifedDescription(object oItem);
int GetPartySize(object oPC, int sameArea=FALSE);
object GetRandomPartyMember(object oPC, int sameArea=FALSE);
void SendMessageToPartyMembers(object oPC, string message, int sameArea=FALSE);
void AutoSplitItem(object oItem, object oPC);
void GiveGoldToPartyMembers(object oPC, int amount, int sameArea=FALSE);
void AutoSplitGold(object oContainer, object oPC);
void DoPALSAcquired(object oItem, object oPC);
void DoPALSUnAcquired(object oItem);

//

string GetUnidentifiedDescriptin(object oItem)
//return the base type of an item
//this is used if the item is unidentified
{
  string sType;
  int iItemType = GetBaseItemType(oItem);
  switch(iItemType)
  {
    case BASE_ITEM_AMULET        : sType = "Amulet"; break;
    case BASE_ITEM_ARMOR         : sType = "Armor";  break;
    case BASE_ITEM_ARROW         : sType = "Arrows"; break;
    case BASE_ITEM_BASTARDSWORD  : sType = "Bastard Sword"; break;
    case BASE_ITEM_BATTLEAXE     : sType = "Battleaxe"; break;
    case BASE_ITEM_BELT          : sType = "Belt"; break;
    case BASE_ITEM_BOLT          : sType = "Bolts"; break;
    case BASE_ITEM_BOOK          : sType = "Book"; break;
    case BASE_ITEM_BOOTS         : sType = "Boots"; break;
    case BASE_ITEM_BRACER        : sType = "Bracer"; break;
    case BASE_ITEM_BULLET        : sType = "Bullets"; break;
    case BASE_ITEM_CBLUDGWEAPON  : sType = "Bludgeoning weapon"; break;
    case BASE_ITEM_CLOAK         : sType = "Cloak"; break;
    case BASE_ITEM_CLUB          : sType = "Club"; break;
    case BASE_ITEM_CPIERCWEAPON  : sType = "Creature Piercing Weapon"; break;
    case BASE_ITEM_CSLASHWEAPON  : sType = "Creature Slashing Weapon"; break;
    case BASE_ITEM_CSLSHPRCWEAP  : sType = "Creature Slashing and Piercing Weapon"; break;
    case BASE_ITEM_DAGGER        : sType = "Dagger"; break;
    case BASE_ITEM_DART          : sType = "Dart"; break;
    case BASE_ITEM_DIREMACE      : sType = "Dire Mace"; break;
    case BASE_ITEM_DOUBLEAXE     : sType = "Double Axe"; break;
    case BASE_ITEM_GEM           : sType = "Gem"; break;
    case BASE_ITEM_GLOVES        : sType = "Gloves"; break;
    case BASE_ITEM_GOLD          : sType = "Gold"; break;
    case BASE_ITEM_GREATAXE      : sType = "Greataxe"; break;
    case BASE_ITEM_GREATSWORD    : sType = "Greatsword"; break;
    case BASE_ITEM_HALBERD       : sType = "Halberd"; break;
    case BASE_ITEM_HANDAXE       : sType = "Handaxe"; break;
    case BASE_ITEM_HEALERSKIT    : sType = "Healer's Kit"; break;
    case BASE_ITEM_HEAVYCROSSBOW : sType = "Heavy Crossbow"; break;
    case BASE_ITEM_HEAVYFLAIL    : sType = "Heavy Flail"; break;
    case BASE_ITEM_HELMET        : sType = "Helmet"; break;
    case BASE_ITEM_INVALID       : sType = "Invalid Object"; break;
    case BASE_ITEM_KAMA          : sType = "Kama"; break;
    case BASE_ITEM_KATANA        : sType = "Katana"; break;
    case BASE_ITEM_KEY           : sType = "Key"; break;
    case BASE_ITEM_KUKRI         : sType = "Kukri"; break;
    case BASE_ITEM_LARGEBOX      : sType = "Large Box"; break;
    case BASE_ITEM_LARGESHIELD   : sType = "Large Shield"; break;
    case BASE_ITEM_LIGHTCROSSBOW : sType = "Light Crossbow"; break;
    case BASE_ITEM_LIGHTFLAIL    : sType = "Light Flail"; break;
    case BASE_ITEM_LIGHTHAMMER   : sType = "Light Hammer"; break;
    case BASE_ITEM_LIGHTMACE     : sType = "Light Mace"; break;
    case BASE_ITEM_LONGBOW       : sType = "Longbow"; break;
    case BASE_ITEM_LONGSWORD     : sType = "Longsword"; break;
    case BASE_ITEM_MAGICROD      : sType = "Magic Rod"; break;
    case BASE_ITEM_MAGICSTAFF    : sType = "Magic Staff"; break;
    case BASE_ITEM_MAGICWAND     : sType = "Magic Wand"; break;
    case BASE_ITEM_MISCLARGE     : sType = "Miscellaneous item"; break;
    case BASE_ITEM_MISCMEDIUM    : sType = "Miscellaneous item"; break;
    case BASE_ITEM_MISCSMALL     : sType = "Miscellaneous item"; break;
    case BASE_ITEM_MISCTALL      : sType = "Miscellaneous item"; break;
    case BASE_ITEM_MISCTHIN      : sType = "Miscellaneous item"; break;
    case BASE_ITEM_MISCWIDE      : sType = "Miscellaneous item"; break;
    case BASE_ITEM_MORNINGSTAR   : sType = "Morningstar"; break;
    case BASE_ITEM_POTIONS       : sType = "Potion"; break;
    case BASE_ITEM_QUARTERSTAFF  : sType = "Quarterstaff"; break;
    case BASE_ITEM_RAPIER        : sType = "Rapier"; break;
    case BASE_ITEM_RING          : sType = "Ring"; break;
    case BASE_ITEM_SCIMITAR      : sType = "Scimitar"; break;
    case BASE_ITEM_SCROLL        : sType = "Magical Scroll"; break;
    case BASE_ITEM_SCYTHE        : sType = "Scythe"; break;
    case BASE_ITEM_SHORTBOW      : sType = "Shortbow"; break;
    case BASE_ITEM_SHORTSPEAR    : sType = "Short Spear"; break;
    case BASE_ITEM_SHORTSWORD    : sType = "Short Sword"; break;
    case BASE_ITEM_SHURIKEN      : sType = "Shuriken"; break;
    case BASE_ITEM_SICKLE        : sType = "Sickle"; break;
    case BASE_ITEM_SLING         : sType = "Sling"; break;
    case BASE_ITEM_SMALLSHIELD   : sType = "Small Shield"; break;
    case BASE_ITEM_SPELLSCROLL   : sType = "Magical Scroll"; break;
    case BASE_ITEM_THIEVESTOOLS  : sType = "Thieves' Tools"; break;
    case BASE_ITEM_THROWINGAXE   : sType = "Throwing Axe"; break;
    case BASE_ITEM_TORCH         : sType = "Torch"; break;
    case BASE_ITEM_TOWERSHIELD   : sType = "Tower Shield"; break;
    case BASE_ITEM_TRAPKIT       : sType = "Trap Kit"; break;
    case BASE_ITEM_TWOBLADEDSWORD: sType = "Two-bladed Sword"; break;
    case BASE_ITEM_WARHAMMER     : sType = "Warhammer"; break;
    default                      : sType = "Object"; break;
  }
  return sType;
}

void MarkInv(object oContainer, int iStatus)
{
    return;
  //this marks all items in a chest to be autosplit
  //It is called from the chest's OnOpen event
  //only items with a pals_owner of 1 get split
  //
  //posible values for pals_owner are:
  // 0 = (default) never owned, don't autosplit. Useually something that starts on the ground
  // 1 = treasure, autosplit (marked in this proceedure
  // 2 = dropped by a pc, don't autosplit

  object oItem=GetFirstItemInInventory(oContainer);
  while(oItem!=OBJECT_INVALID)
  {
    //note this does not check for equiped items, but is designed for chests anyway
    //all container gold is given when object is opened so destroy it here
    if(GetTag(oItem)=="NW_IT_GOLD001")
      DestroyObject(oItem);
    else
      SetLocalInt(oItem,"pals_owner",iStatus);
    oItem=GetNextItemInInventory(oContainer);
  }
}

// count PCs in the same party (and area) as oPC
int GetPartySize(object oPC, int sameArea=FALSE)
{
  object area = GetArea(oPC);
  object partyMember = GetFirstFactionMember(oPC, TRUE);
  int numMembers = 0;
  while ( partyMember != OBJECT_INVALID )
  {
     if ( !sameArea || area == GetArea(partyMember) )
         numMembers++;
     partyMember = GetNextFactionMember(oPC, TRUE);
  }
  return numMembers;
}
// pick a random PC in the same party (and area) as oPC
object GetRandomPartyMember(object oPC, int sameArea=FALSE)
{
    int numMembers = GetPartySize(oPC, sameArea);
    object area = GetArea(oPC);
    int iWinner = Random(numMembers)+1;
    int i = 1;
    object oWinner = OBJECT_INVALID;
    object partyMember = GetFirstFactionMember(oPC);
    while (oWinner == OBJECT_INVALID && partyMember != OBJECT_INVALID)
    {
         if ( !sameArea || area == GetArea(partyMember) )
         {
             if (i == iWinner)
                   oWinner = partyMember;
             else
                    i++;
         }
         partyMember = GetNextFactionMember(oPC);
    }
    if (oWinner == OBJECT_INVALID)
    {
        // this never happened in testing with 1 and 2 PCs
        //SendMessageToPC(oPC, "fallback: winner is PC");
        oWinner = oPC; // just to be safe
    }
    return oWinner;
}
// send a message to each PC in same party (and area) as oPC
void SendMessageToPartyMembers(object oPC, string message, int sameArea=FALSE)
{
    object area = GetArea(oPC);
    object partyMember = GetFirstFactionMember(oPC, TRUE);
    int numMembers = 0;
    while ( partyMember != OBJECT_INVALID )
    {
        if ( !sameArea || area == GetArea(partyMember) )
            SendMessageToPC(partyMember, message);
        partyMember = GetNextFactionMember(oPC, TRUE);
    }
}
// split loot to party members in same area by Bohuntin
void AutoSplitItem(object oItem, object oPC)
{
    if (GetLocalInt(oItem, "pals_owner") == 1)
    {
        string sName = GetName(oItem);
        if ( !GetIdentified(oItem) )
            sName = "Unidentified " + GetUnidentifiedDescriptin(oItem);
        int iStackSize = GetNumStackedItems(oItem);
        if (iStackSize > 1)
            sName = sName + " (" + IntToString(iStackSize) + ")";

        object theItem = oItem;
        object oWinner = oPC;
        if ( !GetPlotFlag(oItem) )
            oWinner = GetRandomPartyMember(oPC, TRUE);
        if (oWinner != oPC)
        {
            theItem = CreateItemOnObject(GetTag(oItem), oWinner, iStackSize);
            DestroyObject(oItem);
        }
        SetLocalInt(theItem, "pals_owner", 2);
        string message =
            "The party has acquired an item [" + sName + "] which goes to "
             + GetName(oWinner);
        SendMessageToPartyMembers(oPC, message, TRUE);
        if (GetPlotFlag(oItem))
            SendMessageToAllDMs(
               GetName(oWinner) + " picked up plot item: " + GetName(oItem));
    }
}
// give amount of gold to each PC in the same party (and area) as oPC
void GiveGoldToPartyMembers(object oPC, int amount, int sameArea=FALSE)
{
    object area = GetArea(oPC);
    object partyMember = GetFirstFactionMember(oPC, TRUE);
    string share = "Your share of the treasure is " + IntToString(amount) + "GP";
    while ( partyMember != OBJECT_INVALID )
    {
        if ( !sameArea || area == GetArea(partyMember) )
        {
            GiveGoldToCreature(partyMember, amount);
            SendMessageToPC(partyMember, share);
        }
        partyMember = GetNextFactionMember(oPC, TRUE);
    }
}

// split gold to party members in same area by Bohuntin
void AutoSplitGold(object oContainer, object oPC)
{
    if (GetGold(oContainer) == 0)
        return;
    if (!GetIsPC(oPC))
        oPC = GetMaster(oPC);
    if (oPC == OBJECT_INVALID || !GetIsPC(oPC))
        return;

    int numMembers = GetPartySize(oPC, TRUE);
    int iGold = GetGold(oContainer);
    TakeGoldFromCreature(iGold,oContainer,TRUE);

    if (GetItemPossessedBy(oContainer, "NoGoldDrop") != OBJECT_INVALID)
        return;

    int iShare = FloatToInt(iGold/numMembers + 0.5);
    if (iShare > 0)
    {
        PlaySound("it_coins");
        GiveGoldToPartyMembers(oPC, iShare, TRUE);
    }
}

void DoPALSAcquired(object oItem, object oPC)
//If an item is picked up and marked for splitting in the party (pals_owner=1)
//this script calls AutoSplitLoot to divide it into the party.
//If it is not marked for autosplitting, it makes sure the item is marked as player owned
//changing the default of 0 if needed.
//
//This is called from the OnAcquiredItem event
{
  if(GetLocalInt(oItem,"pals_owner")==1)
  {
    AutoSplitItem(oItem,oPC);
  }
  else
  {
    if(GetIsPC(GetItemPossessor(oItem)))
      SetLocalInt(oItem,"pals_owner",2);//make the item as player owned
  }

}

void DoPALSUnAcquired(object oItem)
{
  //This script marks dropped items to be set for autolooting (pals_owner = 1)
  //unless they were already owned by a PC (pals_owner = 2)
  if(GetLocalInt(oItem,"pals_owner")!=2)//this sets a dropped item to be autosplit
  {
    SetLocalInt(oItem,"pals_owner",1);
  }
}

