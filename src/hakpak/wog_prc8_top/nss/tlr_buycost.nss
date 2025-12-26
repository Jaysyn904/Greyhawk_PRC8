//::///////////////////////////////////////////////
//:: Tailoring - Buy Cost
//:: tlr_buycost.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On: March 8, 2004
//-- bloodsong base cost and xer for adjusting price ranges
//-- The Krit: additional modifications
//:://////////////////////////////////////////////

const int   BASE_COST       = 0;   // Added to each price
const float BASE_MULTIPLIER = 2.0; // Each base cost is multiplied by this; milamber's default is 2.0

// Calculates the cost for an item before being overridden by NPC-specific settings.
int GetGeneralCost(object oItem);
int GetGeneralCost(object oItem)
{
    return BASE_COST + FloatToInt((IntToFloat(GetGoldPieceValue(oItem)) * BASE_MULTIPLIER));
}

// Calculates the cost for an item including NPC-specific settings.
int GetSpecificCost(object oItem);
int GetSpecificCost(object oItem)
{
    int iModifier = GetLocalInt(OBJECT_SELF, "Cloth_Mod_Buy");
    int iValue = GetLocalInt(OBJECT_SELF, "Cloth_Value_Buy");

    switch ( iModifier )
    {
       case 0: //Variable-set price modifying is OFF
           return GetGeneralCost(oItem);

       case 1: //Variable "Value" will be used to ADD to the price
           return GetGeneralCost(oItem) + iValue;

       case 2: //Variable "Value" will be used to SUBTRACT from the price
           return GetGeneralCost(oItem) - iValue;

       case 3: //Variable "Value" will be used to MULTIPLY by the price
           return GetGeneralCost(oItem) * iValue;

       case 4: //Variable "Value" will be used to DIVIDE by the price
           if ( 0 == iValue )
              iValue = 1;
           return GetGeneralCost(oItem) / iValue;

       case 5: //Variable "Value" will be used to SET the price
           return iValue;
    }

    // Default return for unrecognized modifier codes.
    return GetGeneralCost(oItem);
}

// Returns a string mentioning which feat is required for this AC (assuming this
// is the base AC, not modified by item properties).
// This string is either empty or ends with a newline.
string FeatNote(int iAC);
string FeatNote(int iAC)
{
    if ( iAC > 5 )
        return "(Note: Heavy armor proficiency is required to wear this.)\n";
    if ( iAC > 3 )
        return "(Note: Medium armor proficiency is required to wear this.)\n";
    if ( iAC > 0 )
        return "(Note: Light armor proficiency is required to wear this.)\n";
    return "";
}


int StartingConditional()
{
    object oItem = GetItemInSlot(INVENTORY_SLOT_CHEST);
    int iCost = GetSpecificCost(oItem);
    int iAC = GetItemACValue(oItem);

    string sOut = "Cost: " + IntToString(iCost) + " gold.\n";
    sOut += "AC: " + IntToString(iAC) + "\n";
    sOut += FeatNote(iAC);
    sOut += "\nDo you wish to continue with the purchase?";

    SetCustomToken(9876, sOut);
    //-- this is called to check if the PC has the money to buy
    SetLocalInt(OBJECT_SELF, "CURRENTPRICE", iCost);

    return TRUE;
}
