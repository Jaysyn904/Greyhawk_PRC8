// tag-based script for wog_horsewhistle
// synopsis:
// look for PCs horse and give alive|dead and location
// if (horse within 10 feet) bring up convo to modify horse appearance

#include "x2_inc_switches"
#include "wog_horse_inc"
#include "tk_tbc_include"
#include "x3_inc_horse"

void main()
{
    if ( GetUserDefinedItemEventNumber() != X2_ITEM_EVENT_ACTIVATE)
        return;

    object widget = GetItemActivated();
    object pc = GetItemActivator();
    if ( !GetIsPC(pc) )
        return;

    if ( HorseGetIsMounted(pc) )
    {
        SendMessageToPC(pc, "Your horse is right where you put it :-)");
        return;
    }

    if (CheckHorseSaved(pc, widget) )
    {
        RestoreHorse(pc, widget);
    }
    else
    {
        object horse = FindHorse(pc, widget);
        if ( GetIsObjectValid(horse) )
        {
            int dead = GetIsDead(horse);
            if ( GetIsDead(horse) )
                SendMessageToPC(pc, GetName(horse) + " is dead in " + GetName(GetArea(horse)));
            else if (GetArea(horse) == GetArea(pc))
            {
                int dist = FloatToInt(GetDistanceBetween(pc, horse));
                string sdist = IntToString(dist);
                AssignCommand(pc, SetFacingPoint(GetPosition(horse)));
                if (dist <= 3) // meters
                {
                    FloatingTextStringOnCreature(GetName(horse) + " is right there", pc);
                    SetLocalObject(pc, "WOG_HORSE_TMP", horse); // for appearance changes
                    SetLocalObject(pc, TBC_TARGET, horse);      // for TK name changes
                    AssignCommand(pc, ClearAllActions());
                    AssignCommand(pc, ActionStartConversation(pc, "wog_horsecraft", TRUE));
                }
                else
                    FloatingTextStringOnCreature(GetName(horse) + " is "
                        + sdist + "m that way", pc);
            }
            else
                SendMessageToPC(pc, GetName(horse) + " is alive in " + GetName(GetArea(horse)));
        }
        else
            SendMessageToPC(pc, "You seem to have lost your horse :-(");
    }

    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}