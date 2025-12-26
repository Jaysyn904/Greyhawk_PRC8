//:://////////////////////////////////////////////////
//:: wog_bodak_transf
//::    This is an OnEntered script for a generic trigger.
//::    When a PC enters the trigger area, it will transform
//::    the nearest object (placeable, creature, item) with
//::    a matching tag into the specified creature, using
//::    the specified effect named below.
//::    Based on the Mummy scripts
//::    Creature to be created: Bodak Ancient
//::    Challenge Rating: 11
//::    Effect to be used: VFX_FNF_SUMMON_EPIC_UNDEAD
//::
//:: Copyright (c) 2002 Floodgate Entertainment
//:: Created By: Naomi Novik
//:: Created On: 08/13/2017
//:://////////////////////////////////////////////////

#include "x0_i0_transform"


void main()
{
    TriggerObjectTransform("wog_bodakgreat", VFX_FNF_SUMMON_EPIC_UNDEAD);
}

