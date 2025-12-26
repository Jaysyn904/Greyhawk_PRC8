//Tag-based script for "Leomund's Secure Shelter" custom scroll.
//Using a scroll creates a portal at the target location.  The portal always leads
//to a small custom area where it is safe to rest.  The exit to the area changes based
//on where the shelter was last used.

#include "x2_inc_switches"

void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    if ( nEvent == X2_ITEM_EVENT_ACTIVATE )
    {
        object oPC = GetItemActivator();
        location lTargetLocation = GetItemActivatedTargetLocation();

        if ( GetLocalInt(GetArea(oPC), "NO_PORTALS") )
        {
            // Portals are blocked; activation goes "POOF!"
            SendMessageToPC(oPC, "The " + GetName(GetItemActivated()) + " fails to function.");
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                EffectVisualEffect(VFX_IMP_MAGIC_PROTECTION), lTargetLocation);
        }
        else
        {
            object oPortal;
            string sDest = "WP_M001_Start";
            effect eViz = EffectVisualEffect(VFX_IMP_DEATH_WARD);

            //Create a portal object and set the destination
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eViz, lTargetLocation);
            oPortal = CreateObject(OBJECT_TYPE_PLACEABLE, "mvi_pl_leoportal", lTargetLocation);
            SetLocalString(oPortal, "portal_dest", sDest);

            //Set a variable to tell the Shelter where to exit the PCs to
            SetLocalLocation(oPortal, "shelter_exit", lTargetLocation);

            //The entrance portal vanishes after 60 seconds
            DelayCommand(60.0f, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eViz, lTargetLocation));
            DestroyObject(oPortal, 60.0f);
        }

        // This event was handled.
        SetExecutedScriptReturnValue();
    }

    //else if (nEvent ==X2_ITEM_EVENT_EQUIP)
    //{}

    //else if (nEvent ==X2_ITEM_EVENT_UNEQUIP)
    //{}

    //else if (nEvent == X2_ITEM_EVENT_ACQUIRE)
    //{}

    //else if (nEvent == X2_ITEM_EVENT_UNACQUIRE)
    //{}

    //else if (nEvent == X2_ITEM_EVENT_SPELLCAST_AT)
    //{}
}
