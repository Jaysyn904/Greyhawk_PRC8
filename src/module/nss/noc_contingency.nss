// tag-based script for Contingency Orb
#include "_mod_include"
#include "x2_inc_switches"

const string NAME_ACTIVE = "Contingency Orb (Active)";
const string NAME_INACTIVE = "Contingency Orb (Inactive)";

void main()
{
    int ev = GetUserDefinedItemEventNumber();

    object orb;
    object pc;
    object item;

    switch(ev)
    {
        case X2_ITEM_EVENT_ACTIVATE:
            orb = GetItemActivated();
            if ( GetLocalInt(orb, "Active") )
            {
                SetName(orb, NAME_INACTIVE);
                DeleteLocalInt(orb, "Active");
            }
            else
            {
                SetName(orb, NAME_ACTIVE);
                SetLocalInt(orb, "Active", TRUE);
                effect viz = EffectVisualEffect(VFX_FNF_DECK);
                ApplyEffectToObject(DURATION_TYPE_INSTANT, viz, pc);
            }
            break;

        case X2_ITEM_EVENT_ACQUIRE:
            orb = GetModuleItemAcquired();
            pc = GetModuleItemAcquiredBy();
            item = GetFirstItemInInventory(pc);
            while ( GetIsObjectValid(item) )
            {
                if ( GetTag(item) == "noc_contingency"
                    && item != orb )
                {
                    // PC already has one: destroy the acquired one
                    SetLocalInt(orb, "Destroyed", TRUE);
                    ForceDestroyObject(orb, 0.2);
                    effect dmg = EffectDamage(1000, DAMAGE_TYPE_MAGICAL);
                    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                        EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_MIND), GetLocation(pc));
                    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                        EffectVisualEffect(VFX_FNF_HOWL_MIND), GetLocation(pc));
                    ApplyEffectToObject(DURATION_TYPE_INSTANT, dmg, pc);
                }
                item = GetNextItemInInventory(pc);
            }
    }
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);

}
