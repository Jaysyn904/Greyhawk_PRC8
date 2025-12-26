// sr6.1
// took out delay for pcs to remover healed variable.
// 5.5 new script to handle healing and hcr.

#include "hc_inc"
#include "hc_text_bleed"

int DisabledHeal(object oPC, int nHealPoints)
{
        // 5.5 disabled code.
        int iCurrentHitPoints = GetCurrentHitPoints(oPC);
        //SendMessageToPC(oPC, "Before Heal Points "+ IntToString(nHealPoints));
        int iNeg = GetLocalInt(GetModule(), "NEGHPS"+ GetName(oPC)+ GetPCPlayerName(oPC));
        int iNewHPs = nHealPoints - iNeg;
        if (iNewHPs > 0)
           ExecuteScript("hc_rdisabled", oPC);
        else
        {
          SetLocalInt(GetModule(), "NEGHPS" + GetName(oPC) + GetPCPlayerName(oPC), abs(iNewHPs));
          ExecuteScript("hc_bleeding", oPC);
        }
        int nDis = 0;
        if (iNeg == 0) nDis = 1;
        nHealPoints = nHealPoints - iNeg - nDis;
        if (nHealPoints < 0)
           nHealPoints = 0;
        //SendMessageToPC(oPC, "After Heal Points "+ IntToString(nHealPoints));
        return nHealPoints;
}

void main()
{
object oPC = OBJECT_SELF;
int nHealPoints = GetLocalInt(oPC, "HEALPTS");
SetLocalInt(oPC, "HEALED", TRUE);
// if disabled do code.
if (GetLocalInt(GetModule(),"DR_APPLIED"+ GetName(oPC)+ GetPCPlayerName(oPC)))
    nHealPoints = DisabledHeal(oPC, nHealPoints);
SetLocalInt(oPC, "HEALPTS", nHealPoints);
if (GetIsPC(oPC))
  DeleteLocalInt(oPC, "HEALED");
else
  DelayCommand(6.0, DeleteLocalInt(oPC, "HEALED"));
}
