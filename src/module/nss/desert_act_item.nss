// Foul water penalty?

//::///////////////////////////////////////////////
//:: desert_act_item
//:://////////////////////////////////////////////
/*
 * This file handles item activation as related
 * to desert areas. Any other activation gets
 * sent to the secondary HCR item activation
 * script.
 *
 * This should be executed from the main HCR script
 * (hc_on_act_item) whenever a handled item is
 * activated.
 *
 * There will be a problem if this script is
 * expanded to handle an item covered by
 * hc_on_act_item.
 *
 * Currently, this script handles canteens.
 */
//:://////////////////////////////////////////////
//:: Created By: The_Krit
//:: Created On: 12/13/06
//:://////////////////////////////////////////////
/*
*/


// Desert utilities:
#include "desert_include"
// Canteen messages:
#include "hc_text_htf"


// Prototypes.
void Drink(object oCanteen);
void FillCanteenFromObject(object oCanteen, object oSource);
void FillCanteenAtLocation(object oCanteen);
void FillCanteen(object oCanteen, int bFoulWater = FALSE);


// The capacity of a canteen.
const int CANTEEN_CHARGES = 2;

///////////////////////////////////////////////////////////////////////////////
// main()
//
void main()
{
    object oUser = GetItemActivator();
    object oItem = GetItemActivated();
    object oTarget = GetItemActivatedTarget();
    string sItemTag = GetTag(oItem);

    // Canteens
    if ( sItemTag == CANTEEN_TAG )
        // Only handle canteens when affected by a desert.
        if ( IsDesertArea(GetArea(oUser))  ||
             GetLocalInt(oItem, DESERT_ACTIVE) )
        {
            if ( oTarget == oUser )
                // Drink from the canteen.
                AssignCommand(oUser, Drink(oItem));
            else if ( oTarget != OBJECT_INVALID )
            {
                // Clear actions so the animations fire correctly.
                ClearAllActions();
                // Move to the object.
                AssignCommand(oUser, ActionMoveToObject(oTarget, TRUE));
                // Fill the canteen from the target object.
                AssignCommand(oUser, ActionDoCommand(FillCanteenFromObject(oItem, oTarget)));
            }
            else
            {
                // Clear actions so the animations fire correctly.
                AssignCommand(oUser, ClearAllActions());
                // Move to the location.
                AssignCommand(oUser, ActionMoveToLocation(GetItemActivatedTargetLocation(), TRUE));
                // After moving, fill the canteen.
                AssignCommand(oUser, ActionDoCommand(FillCanteenAtLocation(oItem)));
            }

            // Done.
            return;
        }

    // If we get to this point, the item cannot be handled by this script.
    // Turn this over to HCR:
    SetLocalObject(oUser, "OTHER", oTarget);
    SetLocalObject(oUser, "ITEM", oItem);
    SetLocalString(oUser, "TAG", sItemTag);
    ExecuteScript("hc_act_others", oUser);
}


///////////////////////////////////////////////////////////////////////////////
// Drink()
//
// Have the caller (presumable a PC) attempt to drink from oCanteen.
void Drink(object oCanteen)
{
    int nCharges = GetLocalInt(oCanteen, "CHARGES");
    // Check for a "normal" canteen.
    if ( !GetLocalInt(oCanteen, DESERT_ACTIVE) )
    {
        // Mark this canteen.
        SetLocalInt(oCanteen, DESERT_ACTIVE, TRUE);
        // This canteen gets one charge.
        nCharges = 1;
    }

    // See if there are charges left.
    if ( nCharges == 0 )
        // Tell the player that the canteen is empty.
        SendMessageToPC(OBJECT_SELF, EMPTYCANTEEN);
    else if ( nCharges < 0 ) // Canteen contains foul water.
    {
        // Feedback animation and text:
        PlayAnimation(ANIMATION_FIREFORGET_DRINK);
        DelayCommand(1.5, FloatingTextStringOnCreature("*Ugh!*", OBJECT_SELF));
        DelayCommand(3.0, SendMessageToPC(OBJECT_SELF, FOULWATER));

        // Empty the canteen.
        SetLocalInt(oCanteen, "CHARGES", 0);
        SetName(oCanteen, "Empty Canteen");

        // Apply a temporary penalty.
        //DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
        //    ExtraordinaryEffect(EffectAbilityDecrease(ABILITY_STRENGTH, 2)),
        //    OBJECT_SELF, RoundsToSeconds(10));
        // Apply a disease.
        DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                            EffectDisease(DISEASE_BLINDING_SICKNESS), OBJECT_SELF));
    }
    else
    {
        // Feedback animation and text:
        PlayAnimation(ANIMATION_FIREFORGET_DRINK);
        DelayCommand(1.5, FloatingTextStringOnCreature(GULP, OBJECT_SELF));

        // Decrease the charges.
        SetLocalInt(oCanteen, "CHARGES", nCharges-1);
        // Set the name of the canteen.
        if ( nCharges == 1 )
            // Now empty.
            SetName(oCanteen, "Empty Canteen");
        else
            // Now not full.
            SetName(oCanteen, "Partially Filled Canteen");

        // Heal a desert effect.
        if ( !RemoveDesertEffect(OBJECT_SELF) )
        {
            // There were no effects to heal, so
            // reset the desert timer if there is one.
            object oArea = GetArea(OBJECT_SELF);
            object oMe = OBJECT_SELF;
            if ( IsDesertArea(oArea) )
                AssignCommand(oArea, DesertBeatRestart(oMe));
        }
    }
}


///////////////////////////////////////////////////////////////////////////////
// FillCanteenFromObject()
//
// Have the caller (presumably a PC) attempt to fill oCanteen with water from
// oSource.
//
// If that fails, try the ground.
void FillCanteenFromObject(object oCanteen, object oSource)
{
    // Feedback animation:
    PlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, 3.0);

    // Get some boolean flags.
    string sTag = GetTag(oSource);
    int bFoulWater = GetLocalInt(oSource, "FoulWaterSource");
    int bWaterSource = bFoulWater || GetLocalInt(oSource, "WaterSource");

    if ( !bWaterSource )
        // Not a water source, try the location.
        DelayCommand(3.0, FillCanteenAtLocation(oCanteen));
    else
    {
        DelayCommand(3.0, SendMessageToPC(OBJECT_SELF, FILLCANTEEN));
        DelayCommand(3.0, FillCanteen(oCanteen, bFoulWater));
    }
}


///////////////////////////////////////////////////////////////////////////////
// FillCanteenAtLocation()
//
// Have the caller (presumably a PC) attempt to fill oCanteen with water from
// the current location.
void FillCanteenAtLocation(object oCanteen)
{
    // Feedback animation:
    PlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 3.0);

    // Get some boolean flags.
    int bFoulWater = GetIsInSubArea(OBJECT_SELF,
                        GetNearestObjectByTag("FoulWaterSourceMarker", OBJECT_SELF));
    int bWaterSource = bFoulWater ||
                       GetIsInSubArea(OBJECT_SELF,
                            GetNearestObjectByTag("WaterSourceMarker", OBJECT_SELF));

    if ( !bWaterSource )
        // Not a water source.
        DelayCommand(3.0, SendMessageToPC(OBJECT_SELF, INVALIDWATERSRC));
    else
    {
        DelayCommand(3.0, SendMessageToPC(OBJECT_SELF, FILLCANTEEN));
        DelayCommand(3.0, FillCanteen(oCanteen, bFoulWater));
    }
}


///////////////////////////////////////////////////////////////////////////////
// FillCanteen()
//
// Fill oCanteen. If bFoulWater is TRUE, oCanteen will contain foul water.
void FillCanteen(object oCanteen, int bFoulWater = FALSE)
{
    // Set the name of the canteen.
    SetName(oCanteen, "Full Canteen");
    // Mark this canteen.
    SetLocalInt(oCanteen, DESERT_ACTIVE, TRUE);
    // Set the charges.
    if ( bFoulWater )
        SetLocalInt(oCanteen, "CHARGES", -CANTEEN_CHARGES);
    else
        SetLocalInt(oCanteen, "CHARGES", CANTEEN_CHARGES);
}

