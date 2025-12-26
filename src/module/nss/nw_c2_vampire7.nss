//::///////////////////////////////////////////////
//:: NW_C2_VAMPIRE7.nss
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Vampire turns into a vampire shadow
    that looks for the nearest coffin
    with the same tag as the vampire.
*/
//:://////////////////////////////////////////////
//:: Created By:
//:: Created On:
//:://////////////////////////////////////////////
void main()
{
    object oVamp = OBJECT_SELF;

    if ( GetLocalInt(oVamp, "I_AM_DOOMED") )
        // For the final death, execute the default script.
        ExecuteScript("nw_c2_default7", oVamp);
    else {
        // If not "really" killed, change into gaseous form.
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectCutsceneGhost(), oVamp);
        object oGas = CreateObject(OBJECT_TYPE_CREATURE, "nw_vampire_shad", GetLocation(oVamp), FALSE, GetTag(oVamp));
        SetLocalObject(oGas, "NW_L_MYCOFFIN", GetLocalObject(oVamp, "NW_L_MYCOFFIN"));
        SetLocalString(oGas, "NW_L_MYCREATOR", GetResRef(oVamp));
        SetLocalObject(oGas, "NW_L_MYKILLER", GetLastKiller());
        DestroyObject(oVamp, 0.5);
    }
}
