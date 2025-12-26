// find effect creator object, creating if necessary
#include "x0_i0_position"

//void main() { }

// get a global object to act as effect creator for a class of effects
// the object is created and re-used if necessary (invisible placeable
// in entrance area) so you don't need to add it to the module specifically
object GetEffectCreatorObject(string tag);

// remove bad effects: intended for respawn and temple heal script
void RemoveBadEffects(object oCreature);

object GetEffectCreatorObject(string tag)
{
    object mod = GetModule();
    // check cached value
    object ret = GetLocalObject(mod, tag);
    if (GetIsObjectValid(ret))
    {
        PrintString("[wog_effect_inc] GetEffectCreatorObject: found cached " + tag);
        return ret;
    }

    // create waypoint near the start location
    object entrance = GetAreaFromLocation(GetStartingLocation());
    if (GetIsObjectValid(entrance))
    {
        location loc = GetRandomLocation(entrance);
        // set tag and name to help debugging elsewhere
        ret = CreateObject(OBJECT_TYPE_PLACEABLE, "plc_invisobj", loc, FALSE, tag);
        if ( GetIsObjectValid(ret) )
        {
            SetName(ret, tag);
            SetLocalObject(mod, tag, ret);
            PrintString("[wog_effect_inc] GetEffectCreatorObject: created " + tag);
            return ret;
        }
        PrintString("[wog_effect_inc] GetEffectCreatorObject: failed to create plc_invisobj");
    }
    PrintString("[wog_effect_inc] GetEffectCreatorObject: failed to find start area");
    return OBJECT_INVALID;
}

void RemoveBadEffects(object oCreature)
{
    if ( !GetIsObjectValid(oCreature) )
        return;

    // hack: avoid circular include by hard-coding name of horse effect creator
    object horseEffects = GetEffectCreatorObject("WOG_HORSE_EFFECT");

    effect e = GetFirstEffect(oCreature);
    while ( GetIsEffectValid(e) )
    {
        if (GetEffectCreator(e) != horseEffects)
        {
            int et = GetEffectType(e);
            switch(et)
            {
                case EFFECT_TYPE_ABILITY_DECREASE:
                case EFFECT_TYPE_AC_DECREASE:
                case EFFECT_TYPE_ATTACK_DECREASE:
                case EFFECT_TYPE_DAMAGE_DECREASE:
                case EFFECT_TYPE_DAMAGE_IMMUNITY_DECREASE:
                case EFFECT_TYPE_SAVING_THROW_DECREASE:
                case EFFECT_TYPE_SPELL_RESISTANCE_DECREASE:
                case EFFECT_TYPE_SKILL_DECREASE:
                case EFFECT_TYPE_BLINDNESS:
                case EFFECT_TYPE_DEAF:
                case EFFECT_TYPE_CURSE:
                case EFFECT_TYPE_DISEASE:
                case EFFECT_TYPE_POISON:
                case EFFECT_TYPE_PARALYZE:
                case EFFECT_TYPE_NEGATIVELEVEL:
                case EFFECT_TYPE_PETRIFY:
                    RemoveEffect(oCreature, e);
            }
        }
        e = GetNextEffect(oCreature);
    }
}
