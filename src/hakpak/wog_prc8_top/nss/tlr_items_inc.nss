//::///////////////////////////////////////////////
//:: Tailoring - Items Include File
//:: tlr_items_inc.nss
//::
//:://////////////////////////////////////////////
/*
    Includes functions for scrolling through and
    recoloring equipped items
*/
//:://////////////////////////////////////////////
//:: Created By: Stacy L. Ropella
//:: Created On: January 28, 2006
//:: Edited by 420 for CEP where indicated
//:: The Krit modified
//:://////////////////////////////////////////////

const int    PART_NEXT  = 0;
const int    PART_PREV  = 1;
const int    COLOR_NEXT = 3;
const int    COLOR_PREV = 4;
const int    HELMET = 8888;
const int    SHIELD = 8889;

int GetIsShieldInvalid(int nCurrApp, int nBaseType);
int GetIsWeaponInvalid(int nCurrApp, int nBaseType, int nPart);

//Cloak crafting added for CEP
void RemakeCloak(object oNPC, object oItem, int nMode, int iSetTo=-1)
{
    string sCurrLabel = "";
    int nCurrApp = (iSetTo >= 0) ? iSetTo : GetItemAppearance(oItem, ITEM_APPR_TYPE_SIMPLE_MODEL, 0);
    int nMin = 1;
    int nMax = 255;

    // Loop to the next defined appearance.
    do {
        if ( nMode == PART_NEXT ) {
            if ( ++nCurrApp > nMax )
                nCurrApp = nMin;
        }
        else {
            if ( --nCurrApp < nMin )
                nCurrApp = nMax;
        }
        sCurrLabel = Get2DAString("cloakmodel", "LABEL", nCurrApp);
    }
    while ( sCurrLabel == "" );

    // Replace the item with a copy with the new appearance.
    object oNew = CopyItemAndModify(oItem, ITEM_APPR_TYPE_SIMPLE_MODEL, 0, nCurrApp, TRUE);
    if ( oNew != OBJECT_INVALID ) {
        DestroyObject(oItem);
        AssignCommand(oNPC, ClearAllActions(TRUE));
        AssignCommand(oNPC, ActionEquipItem(oNew, INVENTORY_SLOT_CLOAK));
        AssignCommand(oNPC, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));
    }

    // Feedback for the player:
    SendMessageToPC(GetPCSpeaker(),
        "New Appearance: " + IntToString(nCurrApp) + " " + sCurrLabel);
}

void RemakeShield(object oNPC, object oItem, int nMode)
{
    ///////////////////////////////////////////////////////////////////
    /*
       Change the following values to the highest shield model
       numbers used in your module.  The default NWN values (no haks)
       are already listed.
    */
    ///////////////////////////////////////////////////////////////////
    int MaxSmallShield = 88;
    int MaxLargeShield = 255;
    int MaxTowerShield = 237; //CEP 2.1 Tower Shield Max
    ///////////////////////////////////////////////////////////////////

    object oNew = OBJECT_INVALID;

    int nCurrApp = GetItemAppearance(oItem, ITEM_APPR_TYPE_SIMPLE_MODEL, 0);
    int nBaseType = GetBaseItemType(oItem);
    int nMin = 11;
    int nMax = (nBaseType == BASE_ITEM_SMALLSHIELD) ? MaxSmallShield :
               (nBaseType == BASE_ITEM_LARGESHIELD) ? MaxLargeShield :
               (nBaseType == BASE_ITEM_TOWERSHIELD) ? MaxTowerShield : 255;

    // Loop to the next defined appearance.
    do {
        do {
            if ( nMode == PART_NEXT ) {
                if ( ++nCurrApp > nMax )
                    nCurrApp = nMin;
            }
            else {
                if ( --nCurrApp < nMin )
                    nCurrApp = nMax;
            }
        } while( GetIsShieldInvalid(nCurrApp, nBaseType) );

        oNew = CopyItemAndModify(oItem, ITEM_APPR_TYPE_SIMPLE_MODEL, 0, nCurrApp, TRUE);
    } while ( !GetIsObjectValid(oNew) );

    // The new item is valid at this point, since we got out of the loop.
    DestroyObject(oItem);
    AssignCommand(oNPC, ClearAllActions(TRUE));
    AssignCommand(oNPC, ActionEquipItem(oNew, INVENTORY_SLOT_LEFTHAND));
    AssignCommand(oNPC, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));

    // Feedback for the player:
    SendMessageToPC(GetPCSpeaker(), "New Appearance: " + IntToString(nCurrApp));
}

void RemakeHelm(object oModel, object oItem, int nMode)
{
    object oNew = OBJECT_INVALID;

    int nCurrApp = GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, 0);
    int nMin = 1;
    int nMax = StringToInt(Get2DAString("baseitems", "MaxRange", BASE_ITEM_HELMET));

    // Loop to the next defined appearance.
    do {
        if ( nMode == PART_NEXT ) {
            if ( ++nCurrApp > nMax )
                nCurrApp = nMin;
        }
        else {
            if ( --nCurrApp < nMin )
                nCurrApp = nMax;
        }

        oNew = CopyItemAndModify(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, 0, nCurrApp, TRUE);
    } while ( !GetIsObjectValid(oNew) );


    // The new item is valid at this point, since we got out of the loop.
    DestroyObject(oItem);
    AssignCommand(oModel, ClearAllActions(TRUE));
    AssignCommand(oModel, ActionEquipItem(oNew, INVENTORY_SLOT_HEAD));
    AssignCommand(oModel, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));

    // Feedback for the player:
    SendMessageToPC(GetPCSpeaker(), "New Appearance: " + IntToString(nCurrApp));
}

void RemakeWeapon(object oNPC, object oItem, int nPart, int nMode)
{
    object oNew = OBJECT_INVALID;

    int nCurrApp = GetItemAppearance(oItem, ITEM_APPR_TYPE_WEAPON_MODEL, nPart);
    int nBaseType = GetBaseItemType(oItem);
    int nMin = StringToInt(Get2DAString("baseitems", "MinRange", nBaseType)) /10;
    int nMax = StringToInt(Get2DAString("baseitems", "MaxRange", nBaseType)) /10;

    // Loop to the next defined appearance.
    do {
        do {
            if ( nMode == PART_NEXT ) {
                if ( ++nCurrApp > nMax )
                    nCurrApp = nMin;
            }
            else {
                if ( --nCurrApp < nMin )
                    nCurrApp = nMax;
            }
        } while ( GetIsWeaponInvalid(nCurrApp, nBaseType, nPart) );

        oNew = CopyItemAndModify(oItem, ITEM_APPR_TYPE_WEAPON_MODEL, nPart, nCurrApp, TRUE);
     } while ( !GetIsObjectValid(oNew) );


    // The new item is valid at this point, since we got out of the loop.
    DestroyObject(oItem);
    AssignCommand(oNPC, ClearAllActions(TRUE));
    AssignCommand(oNPC, ActionEquipItem(oNew, INVENTORY_SLOT_RIGHTHAND));
    AssignCommand(oNPC, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));

    // Feedback for the player:
    SendMessageToPC(GetPCSpeaker(), "New Appearance: " + IntToString(nCurrApp));
}

void ColorItem(object oNPC, object oItem, int nPart, int nMode)
{
    object oNew;

    int nCurrApp = GetItemAppearance(oItem, ITEM_APPR_TYPE_WEAPON_COLOR, nPart);
    int nMin = 1;
    int nMax = 4;

    // Loop to the next defined color.
    do {
        if ( nMode == COLOR_NEXT ) {
            if ( ++nCurrApp > nMax )
                nCurrApp = nMin;
        }
        else {
            if ( --nCurrApp < nMin )
                nCurrApp = nMax;
        }

        oNew = CopyItemAndModify(oItem, ITEM_APPR_TYPE_WEAPON_COLOR, nPart, nCurrApp, TRUE);
    } while ( !GetIsObjectValid(oNew) );

    // The new item is valid at this point, since we got out of the loop.
    DestroyObject(oItem);
    AssignCommand(oNPC, ClearAllActions(TRUE));
    AssignCommand(oNPC, ActionEquipItem(oNew, INVENTORY_SLOT_RIGHTHAND));
    AssignCommand(oNPC, ActionPlayAnimation(ANIMATION_LOOPING_PAUSE, 1.0, 1.0));

    // Feedback for the player:
    SendMessageToPC(GetPCSpeaker(), "New Color: " + IntToString(nCurrApp));
}

/*
///////////////////////////////////////////////////////
   Invalid Model Numbers and Restriction List
///////////////////////////////////////////////////////

   To Restrict Individual Numbers:
   Place a list of case statements above the return TRUE; line.
   ie:
        case 1:
        case 53:
        case 42:
            return TRUE;

  To Restrict Number Ranges:
  Replace the [low#] and [high#] with your starting and ending numbers
  (inclusive), in the if statement.  Copy the base if statment for more
  ranges.
  ie, to exclude 1, 2, 3, 4, and 5:

       if( nBaseType >= 1 && nBaseType <= 5)
           return TRUE;

  To Find the Numbers to Restrict:

      Shields:
      Edit a small, large, and tower shield in the toolset and mark
      which shield model numbers you do not want players to be able
      to use, and put the unwanted numbers into the above format in the
      GetIsShieldInvalid function.

      Weapons:
      Follow the above method for weapons to determine which model numbers
      you don't want to allow.

*/

// shield code modified 22/AUG/2006 by SJGL
// Edited by 420 for CEP 2.x to use cepshieldmodel.2da
int GetIsShieldInvalid(int nCurrApp, int nBaseType)
{
    string sColumnCEP = "";

    ////////////////////////////////////////////////////////////////
    //                       Small Shields
    ////////////////////////////////////////////////////////////////
    if ( nBaseType == BASE_ITEM_SMALLSHIELD )
    {
        sColumnCEP = "BASE_ITEM_SMALLSHIELD";
        /*  Place restricted numbers here and uncomment as necessary
        switch(nCurrApp)
        {
            case 1:
            case 53:
            case 42:
                return TRUE;
        }

        if( nCurrApp >= 1 && nCurrApp <= 5)
            return TRUE;
        */
    }

    ////////////////////////////////////////////////////////////////
    //                       Large Shields
    ////////////////////////////////////////////////////////////////
    if ( nBaseType == BASE_ITEM_LARGESHIELD )
    {
        sColumnCEP = "BASE_ITEM_LARGESHIELD";
        /*  Place restricted numbers here and uncomment as necessary
        switch(nCurrApp)
        {
            case 1:
            case 53:
            case 42:
                return TRUE;
        }

        if( nCurrApp >= 1 && nCurrApp <= 5)
            return TRUE;
        */
    }

    ////////////////////////////////////////////////////////////////
    //                       Tower Shields
    ////////////////////////////////////////////////////////////////
    if ( nBaseType == BASE_ITEM_TOWERSHIELD )
    {
        sColumnCEP = "BASE_ITEM_TOWERSHIELD";
        /*  Place restricted numbers here and uncomment as neccessary
        switch(nCurrApp)
        {
            case #:
            case #:
            case #:
                return TRUE;
        }

        if(nCurrApp >= # && nCurrApp <= #)
            return TRUE;
        */
    }

    // Now check to see if the model does not exist, using CEP's .2da.
    return "" == Get2DAString("cepshieldmodel", sColumnCEP, nCurrApp);
}


int GetIsWeaponInvalid(int nCurrApp, int nBaseType, int nPart)
{
    /*
    //    Uncomment and fill out as neccessary.  Change **** to the base item
    //    type you are wanting to disallow models from.  You can type
    //    "BASE_ITEM_" in the filter to the right, and click the Constants button
    //    to see a list.  For example: BASE_ITEM_DAGGER, BASE_ITEM_CLUB, etc.
    //    Copy and paste the below template if you are wanting to restrict models
    //    from more than one item type.

    //Weapon Top Restrictions
    if(nPart == ITEM_APPR_WEAPON_MODEL_TOP)
    {
        if(nBaseType == BASE_ITEM_****)
        {
            //To restrict individual numbers, replace #
            //with the number to restrict
            switch(nCurrApp)
            {
                case #:
                case #:
                case #:
                    return TRUE;
            }
            //To restrict individual numbers, replace #
            //with the lowest and highest number to restrict (inclusive)
            if(nCurrApp >= # && nCurrApp <= #)
                return TRUE;
        }
    }

    //Weapon Middle Restrictions
    if(nPart == ITEM_APPR_WEAPON_MODEL_MIDDLE)
    {
        if(nBaseType == BASE_ITEM_****)
        {
            //To restrict individual numbers, replace #
            //with the number to restrict
            switch(nCurrApp)
            {
                case #:
                case #:
                case #:
                    return TRUE;
            }
            //To restrict individual numbers, replace #
            //with the lowest and highest number to restrict (inclusive)
            if(nCurrApp >= # && nCurrApp <= #)
                return TRUE;
        }
    }

    //Weapon Bottom Restrictions
    if(nPart == ITEM_APPR_WEAPON_MODEL_BOTTOM)
    {
        if(nBaseType == BASE_ITEM_****)
        {
            //To restrict individual numbers, replace #
            //with the number to restrict
            switch(nCurrApp)
            {
                case #:
                case #:
                case #:
                    return TRUE;
            }
            //To restrict individual numbers, replace #
            //with the lowest and highest number to restrict (inclusive)
            if(nCurrApp >= # && nCurrApp <= #)
                return TRUE;
        }
    }
    */
      return FALSE;
}

