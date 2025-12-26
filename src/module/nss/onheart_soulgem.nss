#include "prc_x2_itemprop"
#include "tk_odye_include"


const string COUNTUP_LV = "RayCountup";
const int FREE_ROUNDS = 2;  // The number of rounds before a ray fires the first time.


// Returns a random visual effect to be applied along the Gem's ray's path.
effect ExplodeVisual();
// Creates the visual (and sound) effects of the Gem' beam/ray.
void BeamVisuals(int nOctant, object oGem, object oArea);
// Implements the Soul Gem's attack.
void DoGemHit(object oTarget);
// Causes a ghost to emanate from the caller to oTarget.
void MakeGhostVisual(object oTarget);
// Drains all magic from all items possessed by oTarget.
void DrainMagic(object oTarget);
// Sets all colors of the item in slot nSlot to white (166).
// Returns the bleached item (which will be scheduled for re-equipping).
object BleachItemInSlot(int nSlot, object oCreature=OBJECT_SELF);
// Removes all item properties from oItem, with exclusions for WoG and the
// Soul Gem quest.
void DrainItemProperties(object oItem);
// Approximates the ILR of oItem based on a formula, rather than .2da lookup.
// This approximation is within 1 of the actual ILR for levels 7 through 19, as
// well as the beginning of the ILR 20 range.
int ApproxILR(object oItem);
// Checks for items that should be assumed non-magical, so should not have
// permanent item properties removed.
int AssumedNonMagical(object oItem);
// Creates the item given by sResRef in the inventory of oOwner, and sets the
// identified flag to bIdentified. If nSlot is not negative, the new item will
// be equipped in slot nSlot. (Note: items need to be identified in order to
// be equipped.)
// If oOwner is OBJECT_INVALID, the item will be created at lHere.
void CreateItemAndEquip(string sResRef, object oOwner, location lHere, int bIdentified, int nSlot=-1);


// -----------------------------------------------------------------------------


void main()
{
    object oGem = OBJECT_SELF;

    // Quick aborts.
    object oArea = GetArea(oGem);
    if ( !GetLocalInt(oArea, "SomeoneEntered")  ||  // no one is here, OR
         GetLocalInt(oGem, "ForceFieldDestroyed") ) // forcefield is gone
        return;

    // Backup quick abort -- make sure there is still someone in the area.
    if ( GetArea(GetNearestObject(OBJECT_TYPE_CREATURE, oGem)) != oArea )
    {
        SetLocalInt(oArea, "SomeoneEntered", FALSE);
        DeleteLocalInt(oGem, COUNTUP_LV);
        return;
    }

    // Target one of the eight slices around us.
    int nOctant = d8();

    // Special targeting for the first few rounds.
    int nCountUp = GetLocalInt(oGem, COUNTUP_LV);
    if ( nCountUp < FREE_ROUNDS )
    {
        // No rays for the first two rounds.
        SetLocalInt(oGem, COUNTUP_LV, nCountUp + 1);
        return;
    }
    else if ( nCountUp == FREE_ROUNDS )
    {
        // Avoid octant 1 the first round the ray fires.
        nOctant = Random(7) + 2;
        SetLocalInt(oGem, COUNTUP_LV, FREE_ROUNDS + 1);
    }

    // Iterate through creatures in the targeted octant.
    object oOctant = GetNearestObjectByTag("TriggerSoulGem" + IntToString(nOctant), oGem);
    object oTarget = GetFirstInPersistentObject(oOctant, OBJECT_TYPE_CREATURE | OBJECT_TYPE_ITEM);
    while ( oTarget != OBJECT_INVALID )
    {
        if ( GetObjectType(oTarget) == OBJECT_TYPE_ITEM )
            DrainItemProperties(oTarget);
        else
            // Assign the attack in case someone has overflowing inventory (TMI risk).
            AssignCommand(oGem, DoGemHit(oTarget));
        // Update the loop.
        oTarget = GetNextInPersistentObject(oOctant, OBJECT_TYPE_CREATURE | OBJECT_TYPE_ITEM);
    }

    // Spiffy visual effects.
    BeamVisuals(nOctant, oGem, oArea);
}


// Returns a random visual effect to be applied along the Gem's ray's path.
effect ExplodeVisual()
{
    switch ( Random(15) )
    {
        case 0: return EffectVisualEffect(VFX_FNF_PWSTUN);
        case 1: // VFX_IMP_BREACH
        case 2: // VFX_IMP_BREACH
        case 3: // VFX_IMP_BREACH
        case 4: return EffectVisualEffect(VFX_IMP_BREACH);
        case 5: // VFX_IMP_DISPEL
        case 6: // VFX_IMP_DISPEL
        case 7: // VFX_IMP_DISPEL
        case 8: return EffectVisualEffect(VFX_IMP_DISPEL);
        case 9: // VFX_IMP_LIGHTNING_S
        case 10: return EffectVisualEffect(VFX_IMP_LIGHTNING_S);
        case 11: // VFX_IMP_MAGBLUE
        case 12: return EffectVisualEffect(VFX_IMP_MAGBLUE);
        case 13: // VFX_IMP_STUN
        case 14: return EffectVisualEffect(VFX_IMP_STUN);
    }
    // Never used, but we need a default return.
    return EffectVisualEffect(VFX_IMP_BREACH);
}


// Creates the visual (and sound) effects of the Gem's beam/ray.
void BeamVisuals(int nOctant, object oGem, object oArea)
{
    // Locations for the special effects.
    location lOuter = GetLocation(GetWaypointByTag("WP_GT_GEM_Octant_" + IntToString(nOctant)));
    location lInner; // Used in a loop.
    vector vOuter = GetPositionFromLocation(lOuter) + Vector(0.0, 0.0, 0.5);
    vector vCenter = GetPosition(oGem);

    // "Central" effects.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_DUR_PROT_PREMONITION), oGem);
    SoundObjectPlay(GetNearestObjectByTag("SoulGemAttack"));

    // Beam effect from Gem to edge of area.
    object oBeamEnd = CreateObject(OBJECT_TYPE_PLACEABLE, "soulgemcone", lOuter);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                        EffectBeam(VFX_BEAM_SILENT_LIGHTNING, oGem, BODY_NODE_HAND),
                        oBeamEnd, 0.6);
    DestroyObject(oBeamEnd, 0.7);

    // Explosions along beam.
    int nCount = 0;
    while ( nCount++ < 19 ) // Loops with nCount = 1 through 19.
    {
        // Calculate locations along the beam's path.
        lInner = Location(oArea, vOuter * IntToFloat(20-nCount)/20.0 +
                                 vCenter * IntToFloat(nCount)/20.0, 0.0);
        DelayCommand(IntToFloat(Random(12))/20.0,
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, ExplodeVisual(), lInner));
    }
}


// Implements the Soul Gem's attack.
void DoGemHit(object oTarget)
{
    // Ignore the dead.
    if ( GetCurrentHitPoints(oTarget) < -9 )
        return;

    // Allow a saving throw.
    if ( WillSave(oTarget, 15, SAVING_THROW_TYPE_DEATH) )
    {
        // Success: items bleached and stripped of magic.
        FloatingTextStringOnCreature("Your petty magicks are powerless against the Soul Gem!", oTarget);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_WILL_SAVING_THROW_USE), oTarget);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_BREACH), oTarget);
        DrainMagic(oTarget);
    }
    else
    {
        // Failure: painful, horrible death.
        object oGem = OBJECT_SELF;
        AssignCommand(oTarget, ClearAllActions(TRUE)); // Clearing combat state is needed for clothes bleaching.

        // Pick one of 10 possible screams.
        string sScreamResRef = "as_pl_x2scream";
        if ( GetGender(oTarget) == GENDER_FEMALE )
            sScreamResRef += "f";
        else
            sScreamResRef += "m";
        sScreamResRef += IntToString(Random(5) + 1);
        // The screams are awfully quiet. Let's play one multiple times to make it LOUD!
        int nCount = 10;
        while ( nCount-- > 0 )
            AssignCommand(oTarget, PlaySound(sScreamResRef));

        // Death effect and visuals.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_PWSTUN), oTarget);
        // For now, not draining item props, but the clothes should turn white.
        BleachItemInSlot(INVENTORY_SLOT_CLOAK, oTarget);
        BleachItemInSlot(INVENTORY_SLOT_CHEST, oTarget);
        BleachItemInSlot(INVENTORY_SLOT_HEAD, oTarget);
        DelayCommand(1.0, AssignCommand(oTarget, MakeGhostVisual(oGem)));
        DelayCommand(1.2, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                               SupernaturalEffect(EffectDeath()),
                                               oTarget));

        // Record this as a drained victim.
        SetLocalInt(oTarget, "SoulGem_Victim", TRUE);
        if ( !GetIsPC(oTarget)  ||  GetIsPossessedFamiliar(oTarget) )
            // Leave a decorative non-raisable corpse.
            AssignCommand(oTarget, SetIsDestroyable(FALSE, FALSE, FALSE)); // This will work because death is delayed.
        else
        {
            object oArea = GetArea(oGem);
            int nVictimCount = GetLocalInt(oArea, "SoulGem_Victim_Count");
            string sVictimCount = IntToString(nVictimCount);

            // Bookkeeping so the PC's soul can be visually released later.
            SetLocalObject(oArea, "SoulGem_Victim_" + sVictimCount, oTarget);
            SetLocalLocation(oArea, "SoulGem_Victim_Location_" + sVictimCount, GetLocation(oTarget));
            SetLocalInt(oArea, "SoulGem_Victim_Count", nVictimCount+1);
        }

        // Drop the Seer's amulet so it is accessible to other party members.
        object oAmulet = GetItemPossessedBy(oTarget, "GT_SeersAmulet");
        if ( oAmulet != OBJECT_INVALID )
        {
            // Copy and destroy to make sure this succeeds.
            CopyObject(oAmulet, GetLocation(oTarget));
            DestroyObject(oAmulet);
        }
    }//else failed saving throw
}


// Causes a ghost to emanate from the caller to oTarget.
void MakeGhostVisual(object oTarget)
{
    ClearAllActions();
    ActionCastSpellAtObject(SPELL_PHANTASMAL_KILLER, oTarget, METAMAGIC_ANY,
                            TRUE, 0, PROJECTILE_PATH_TYPE_DEFAULT, TRUE);
}


// Drains all magic from all items possessed by oTarget.
void DrainMagic(object oTarget)
{
    // Allow bashing to resume afterwards.
    object oAttacking = OBJECT_INVALID;
    if ( GetCurrentAction(oTarget) == ACTION_ATTACKOBJECT )
        oAttacking = GetAttackTarget(oTarget);

    // Clear actions so that armor can be equipped after bleaching.
    AssignCommand(oTarget, ClearAllActions(TRUE));

    // Iterate through the inventory slots (multiple loops).
    int nSlot = NUM_INVENTORY_SLOTS;
    while ( nSlot-- > INVENTORY_SLOT_CWEAPON_L ) // The lowest-numbered creature slot.
        // Creature items: remove temporary properties.
        IPRemoveAllItemProperties(GetItemInSlot(nSlot, oTarget), DURATION_TYPE_TEMPORARY);
    // Compensate for doubled decrement. (Do not skip the bolts.)
    nSlot++;
    while ( --nSlot > INVENTORY_SLOT_CLOAK )
        // Most equipped inventory: remove all properties.
        DrainItemProperties(GetItemInSlot(nSlot, oTarget));
     // Cloak: remove all properties and bleach.
    DrainItemProperties(BleachItemInSlot(INVENTORY_SLOT_CLOAK, oTarget));
    while ( --nSlot > INVENTORY_SLOT_CHEST )
        // Most equipped inventory: remove all properties.
        DrainItemProperties(GetItemInSlot(nSlot, oTarget));
     // Chest and head: remove all properties and bleach.
    DrainItemProperties(BleachItemInSlot(INVENTORY_SLOT_CHEST, oTarget));
    DrainItemProperties(BleachItemInSlot(INVENTORY_SLOT_HEAD, oTarget));

    // Iterate through main inventory.
    object oItem = GetFirstItemInInventory(oTarget);
    while ( GetIsObjectValid(oItem) )
    {
        DrainItemProperties(oItem);
        oItem = GetNextItemInInventory(oTarget);
    }

    // Resume bashing.
    if ( oAttacking != OBJECT_INVALID )
        AssignCommand(oTarget, ActionDoCommand(ActionAttack(oAttacking)));
}


// Sets all colors of the item in slot nSlot to white (166).
// Returns the bleached item (which will be scheduled for re-equipping).
object BleachItemInSlot(int nSlot, object oCreature=OBJECT_SELF)
{
    object oItem = GetItemInSlot(nSlot, oCreature);

    // Pre-emptive abort: No need to mess with things if the item is already bleached.
    if ( 166 == GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_COLOR, ITEM_APPR_ARMOR_COLOR_CLOTH1)    &&
         166 == GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_COLOR, ITEM_APPR_ARMOR_COLOR_CLOTH2)    &&
         166 == GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_COLOR, ITEM_APPR_ARMOR_COLOR_LEATHER1)  &&
         166 == GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_COLOR, ITEM_APPR_ARMOR_COLOR_LEATHER2)  &&
         166 == GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_COLOR, ITEM_APPR_ARMOR_COLOR_METAL1)    &&
         166 == GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_COLOR, ITEM_APPR_ARMOR_COLOR_METAL2) )
        // No need to bleach. Just return the original item.
        return oItem;

    // Go to a working container so the PC does not get 6 copies in inventory.
    object oWorkspace = IPGetIPWorkContainer();
    DestroyObject(oItem); // Remember, this does not take effect until after this script finishes.
    oItem = CopyItem(oItem, oWorkspace, TRUE);

    // Set each color to white.
    int nColor = ITEM_APPR_ARMOR_NUM_COLORS;
    while ( nColor-- > 0 )
    {
        DestroyObject(oItem); // Remember, this does not take effect until after this script finishes.
        oItem = CopyItemAndModify(oItem, ITEM_APPR_TYPE_ARMOR_COLOR, nColor, 166, TRUE);
    }

    // Return the item to the slot.
    DestroyObject(oItem); // Remember, this does not take effect until after this script finishes.
    oItem = CopyItem(oItem, oCreature, TRUE);
    AssignCommand(oCreature, ActionEquipItem(oItem, nSlot));

    return oItem;
}


// Removes all item properties from oItem, with exclusions for WoG and the
// Soul Gem quest.
void DrainItemProperties(object oItem)
{
    int nPropType;

    // Pre-emptive abort.
    if ( oItem == OBJECT_INVALID )
        return;

    // Allow a "saving throw" of sorts to preserve permanent properties.
    if ( d20() + ApproxILR(oItem) >= 23 ) // Not sure abut the DC. Current guess: 11 + max goal level (12).
        IPRemoveAllItemProperties(oItem, DURATION_TYPE_TEMPORARY);

    // Some items have item properties, but are not (ever?) magical.
    // For these, only remove the temporary properties.
    // Note: The AssumedNonMagical() function drains some special items.
    else if ( AssumedNonMagical(oItem) )
        IPRemoveAllItemProperties(oItem, DURATION_TYPE_TEMPORARY);

    else
    {
        // Loop through the item properties.
        itemproperty ipRemove = GetFirstItemProperty(oItem);
        while ( GetIsItemPropertyValid(ipRemove) )
        {
            // Exclude certain item properties from removal.
            nPropType = GetItemPropertyType(ipRemove);
            if ( nPropType != ITEM_PROPERTY_BASE_ITEM_WEIGHT_REDUCTION  &&
                 nPropType != ITEM_PROPERTY_NO_DAMAGE                   &&
                 nPropType != ITEM_PROPERTY_WEIGHT_INCREASE             &&
                 nPropType != ITEM_PROPERTY_MATERIAL                    &&
                 nPropType != ITEM_PROPERTY_QUALITY                     &&
                 nPropType != ITEM_PROPERTY_ADDITIONAL )
                // OK to remove this.
                RemoveItemProperty(oItem, ipRemove);

            // Update the loop.
            ipRemove = GetNextItemProperty(oItem);
        }
    }
}


// Approximates the ILR of oItem based on a formula, rather than .2da lookup.
// This approximation is within 1 of the actual ILR for levels 7 through 19, as
// well as the beginning of the ILR 20 range.
// For lower-level items, the ILR is underreported. Going from level 20 to 23,
// the reported ILR jumps from 20 to 30, but after that the reported ILR
// progresses slowly, with the actual ILR catching up to the reported at level
// 39, and the ILR underreported after that. Epics break all the rules. :(
// Sure, I could conjure another formula for epic levels and do something
// special for the low levels. However, the target levels of GToI are around
// 10-12, WoG tends to have lowish magic, and this is only intended to save
// some of the more powerful items a character might have. So I think it is
// close enough as-is.
int ApproxILR(object oItem)
{
    int nValue = GetGoldPieceValue(oItem);
    if ( !GetIdentified(oItem) )
    {
        // Unidentified items should use their true value.
        SetIdentified(oItem, TRUE);
        nValue = GetGoldPieceValue(oItem);
        SetIdentified(oItem, FALSE);
    }

    // Low values play havoc with the formula.
    if ( nValue < 3600 ) // 3600 comes from 3000 * 1.2
        return 0;

    // Magic formula I came up with: log base 1.2 of item value divided by 3000.
    return FloatToInt( log(IntToFloat( nValue/3000 )) / log(1.2) );
}


// Checks for items that should be assumed non-magical, so should not have
// permanent item properties removed.
// This also handles draining certain special cases: dyes, socket gems,
// boots of traveling, and rings of water breathing.
int AssumedNonMagical(object oItem)
{
    // Exclude "non-magical" base items:
    int nBaseItem = GetBaseItemType(oItem);
    if ( nBaseItem == BASE_ITEM_HEALERSKIT        ||
         nBaseItem == BASE_ITEM_THIEVESTOOLS      ||
         nBaseItem == BASE_ITEM_TRAPKIT           ||
         nBaseItem == BASE_ITEM_GRENADE           ||
         nBaseItem == 82                          ||  // Portable encampment
         nBaseItem == BASE_ITEM_CRAFTMATERIALSML  ||
         nBaseItem == 112                         ||  // Crafting base item
         nBaseItem == 201 )                           // Widget (CEP)
        // These items can(?) be assumed non-magical.
        return TRUE;

    // Exclude special items by tag.
    string sTag = GetTag(oItem);
    string sTagPrefix = GetStringLeft(sTag, 3);

    // Start with the BioWare prefixes on the assumption they're the most common.
    if ( sTagPrefix == "NW_"  ||  sTagPrefix == "X0_"  ||  sTagPrefix == "X1_"  ||
         sTagPrefix == "X2_"  ||  sTagPrefix == "x2_"  ||  sTagPrefix == "X3_" )
    {
        // Special treatment for dyes.
        if ( GetStringLeft(sTag, 9) == "x2_it_dye" )
        {
            // Rename this.
            string sName = GetName(oItem, TRUE);
            sName = GetStringLeft(sName, FindSubString(sName, ",")) + ", White";
            SetName(oItem, sName);
            SetLocalString(oItem, "TK_ITEMNAMER_OriginalName", sName);
            // Force this to be a white dye.
            SetLocalInt(oItem, "DYE_INDEX", 166);
            return TRUE;
        }
        else
            return sTag == "NW_IT_MSMLMISC24"  ||  sTag == "NW_IT_TORCH001"  ||  // garlic or torch
                   GetStringLeft(sTag, 12) == "x2_it_poison";                    // poison
    }

    // Next, the HCR items, since a bunch have the same prefix.
    else if ( sTagPrefix == "hc_"  ||  sTagPrefix == "HC_" )
        // Some of these are grenades, some player interfaces, the rest mundane items that can be activated.
        return sTag == "hc_acidflask"    ||  sTag == "hc_alchfire"      ||
               sTag == "hc_holywater"    ||  sTag == "hc_oilflask"      ||
               sTag == "hc_tangle"       ||  sTag == "hc_thunder"       ||
               sTag == "HC_HEAL_NODROP"  ||  sTag == "hc_healkit"       ||
               sTag == "hc_lantern"      ||  sTag == "hc_palbadgecour"  ||
               sTag == "hc_paladinsymb"  ||  sTag == "hc_skinning"      ||
               sTag == "HC_Tinderbox"    ||  sTag == "hc_torch";

    // The C.R.A.P. items:
    else if ( sTagPrefix == "crp" )
        return sTag == "crpi_rope"  ||  sTag == "crpi_graprope"  ||
               sTag == "crpi_graphook";

    // The DMFI items:
    else if ( sTagPrefix == "dmf" )
        return sTag == "dmfi_pc_dicebag"  ||  sTag == "dmfi_pc_emote"  ||
               sTag == "dmfi_pc_follow";

    // Longer prefix items.
    else if ( sTagPrefix == "pln" )
        return GetStringLeft(sTag, 11) == "plns_toggle";    // Loot notification
    else if ( sTagPrefix == "z_p" )
        return GetStringLeft(sTag, 8) == "z_poison";        // CEP poisons

    // The map book and map pages:
    else if ( sTagPrefix == "Map" )
        return sTag == "MapBook"  ||  sTag == "MapPage";

    // Omnidye (and universal dye kit) get special handling.
    else if ( sTag == "TK_OMNIDYE"  ||  sTagPrefix == "UDK" )
    {
        // Force this to white.
        SetLocalInt(oItem, "DYE_INDEX", 166);
        SetDyeName(oItem, 166);
        // Remove the "unique power" property.
        itemproperty ipRemove = GetFirstItemProperty(oItem);
        while ( GetIsItemPropertyValid(ipRemove) )
        {
            if ( GetItemPropertyType(ipRemove)    == ITEM_PROPERTY_CAST_SPELL  &&
                 GetItemPropertySubType(ipRemove) == IP_CONST_CASTSPELL_UNIQUE_POWER_SELF_ONLY )
                RemoveItemProperty(oItem, ipRemove);
            ipRemove = GetNextItemProperty(oItem);
        }
        return TRUE;
    }

    // Socket gems need special disabling (they lack item properties).
    else if ( sTag == "sd_rune" )
    {
        // Invalidate the stored type of gem.
        SetLocalInt(oItem, "IP_TYPE", -1);
        // And since we're nice, we'll change the name to reduce confusion.
        SetName(oItem, "Drained " + GetName(oItem));
        SetLocalString(oItem, "TK_ITEMNAMER_OriginalName", GetName(oItem));
        // Save some processing time by returning TRUE.
        return TRUE;
    }

    // Special disabling of boots of traveling.
    else if ( sTag == "BootsofTraveling" )
    {
        location lItem = GetLocation(oItem);
        object oOwner = GetItemPossessor(oItem);
        int bIdentified = GetIdentified(oItem);
        int nSlot = ( GetItemInSlot(INVENTORY_SLOT_BOOTS, oOwner) == oItem ) ?
                    INVENTORY_SLOT_BOOTS : -1;

        // We need a new tag to cancel the tag-based script, and a new item
        // to eliminate "added value".
        DestroyObject(oItem);
        // New item creation needs to be done after this script finishes so
        // we don't mess up any loops we happen to be in the middle of.
        AssignCommand(GetModule(), CreateItemAndEquip("drainedtravboots", oOwner,
                                        lItem, bIdentified, nSlot));

        // Save some processing time by returning TRUE.
        return TRUE;
    }

    // Special disabling of rope of climbing.
    else if ( sTag == "GT_ClimbingRope" )
    {
        location lItem = GetLocation(oItem);
        object oOwner = GetItemPossessor(oItem);
        int bIdentified = GetIdentified(oItem);

        // Replace the magic rope with a normal rope.
        DestroyObject(oItem);
        // New item creation needs to be done after this script finishes so
        // we don't mess up any loops we happen to be in the middle of.
        AssignCommand(GetModule(), CreateItemAndEquip("crpi_rope", oOwner,
                                        lItem, bIdentified));

        // Save some processing time by returning TRUE.
        return TRUE;
    }

    // Special disabling/elimination of water breathing equipment.
    else if ( sTag == "PotionWater"  ||  sTag == "RingWaterBreathe" )
    {
        // These items have added value (so would need to be replaced if drained)
        // and have no use outside GToI. Just eliminate them and reduce clutter.
        DestroyObject(oItem);
        // Save some processing time by returning TRUE.
        return TRUE;
    }

    else
        // Everything else that gets excluded. Tough to group these.
        return sTag == "GT_SeersAmulet"      ||  // The Seer's amulet is magical, but kind of plot-crucial.
               sTag == "bedroll"             ||  sTag == "wog_horsewhistle"  ||
               sTag == "bookofsummons"       ||  sTag == "EmoteWand"         ||
               sTag == "extrodfastcast"      ||  // The extended rod is more of a player aid than a magic device.
               sTag == "libramofnecroman"    ||  sTag == "RawMeat"           ||
               sTag == "thievesToolsMaster"  ||  sTag == "thievesTools"      ||
               sTag == "tk_cm_leveler"       ||  sTag == "TK_ItemNamer"      ||
               sTag == "TrackerTool"         ||  sTag == "WaterCanteen"      ||
               sTag == "wpm_garlic"          ||  sTag == "ZEP_LANTERN"       ||
               sTag == "GT_ScorpCrown";
}

// Creates the item given by sResRef in the inventory of oOwner, and sets the
// identified flag to bIdentified. If nSlot is not negative, the new item will
// be equipped in slot nSlot. (Note: items need to be identified in order to
// be equipped.)
// If oOwner is OBJECT_INVALID, the item will be created at lHere.
void CreateItemAndEquip(string sResRef, object oOwner, location lHere, int bIdentified, int nSlot=-1)
{
    object oNewItem = OBJECT_INVALID;

    // Determine where to create the item.
    if ( oOwner == OBJECT_INVALID )
        oNewItem = CreateObject(OBJECT_TYPE_ITEM, sResRef, lHere);
    else
    {
        oNewItem = CreateItemOnObject(sResRef, oOwner);
        // See if the new item should be equipped.
        if ( nSlot >= 0 )
            AssignCommand(oOwner, ActionEquipItem(oNewItem, nSlot));
    }

    // Preserve identified state.
    SetIdentified(oNewItem, bIdentified);
}


/* Old version of MakeVisuals().
// Creates the visual (and sound) effects of the Gem's beam/ray.
void MakeVisuals(int nOctant, object oGem, object oArea)
{
    // Generate locations in the targeted slice.
    float fDirection = IntToFloat(-45 * nOctant) - 22.5; // Octant 1 is -45 to -90 degrees.
    float fToEdge = 7.5;
    float fToMiddle = 4.0; // Not literally the middle, though.
    vector vCenter = GetPosition(oGem);
    location lOuter = Location(oArea, Vector(vCenter.x + fToEdge * cos(fDirection),
                                             vCenter.y + fToEdge * sin(fDirection),
                                             0.0),
                               fDirection);
    location lInner = Location(oArea, Vector(vCenter.x + fToMiddle * cos(fDirection),
                                             vCenter.y + fToMiddle * sin(fDirection),
                                             1.0),
                               fDirection);

    // Produce nice special effects.
    SoundObjectPlay(GetNearestObjectByTag("SoulGemAttack"));
    object oBeamEnd = CreateObject(OBJECT_TYPE_PLACEABLE, "soulgemcone", lOuter);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                        EffectBeam(VFX_BEAM_LIGHTNING, oGem, BODY_NODE_HAND),
                        oBeamEnd, 0.5);
    DelayCommand(0.3, ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                            EffectVisualEffect(VFX_FNF_ELECTRIC_EXPLOSION),
                            lInner));
    DestroyObject(oBeamEnd, 0.7);
}
*/

