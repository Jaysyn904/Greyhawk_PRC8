//::////////////////////////////////////////////////////////////////////////////
//:: Name Flood Area With Water v1.1
//:: FileName se_flood_area
//:: Copyright (c) 2006 Melnibone Corp.
//::////////////////////////////////////////////////////////////////////////////
/*

    Main use. Flooding an area with water:
    =========================================
    - Add this script to the HeartBeat event of any useable, non plot, placeable.
    - Set by default to flood with clear water(401).
    - Optional. You can set a variable on the placeable to change the water type
      to sewer eg. int WATER_TYPE = 461(Sewer water).
    - Note once the area is flooded the placeable will be destroyed.

    Secondary use for some light humour:
    ====================================
    - Add this script to the OnEnter and OnExit events of a trigger in low areas.
      For eg. On a bridge in the Mines & Caverns tilset.
    - Draw the trigger in a way so as they step down into the low part of the tile,
      as they enter they will see "*Blub blub blub*" & the other end of the trigger
      the same so as they exit they will see "*Gasp*".

*/
//::////////////////////////////////////////////////////////////////////////////
//:: Created By: Sir Elric
//:: Created On: 6th February, 2006
//:: Updated On: 23rd February, 2006
//:: Update notes v 1.1 - Small bug fix for floating text
//::////////////////////////////////////////////////////////////////////////////
#include "prc_inc_racial"
#include "x2_inc_toollib"

void main()
{
    object oArea;
    object oSelf = OBJECT_SELF;
    object oPC = GetEnteringObject();

    if(GetIsObjectValid(oPC) && GetIsPC(oPC))
    {
       if((MyPRCGetRacialType(oPC) == RACIAL_TYPE_DWARF || MyPRCGetRacialType(oPC) == RACIAL_TYPE_HALFLING ||
           MyPRCGetRacialType(oPC) == RACIAL_TYPE_GNOME) && !GetLocalInt(oPC, "BLUB"))
       {
          FloatingTextStringOnCreature("*Blub blub blub*", oPC);
          SetLocalInt(oPC, "BLUB", 1);
       }
       else if(GetLocalInt(oPC, "BLUB"))
       {
          FloatingTextStringOnCreature("*Gasp*", oPC);
          PlayVoiceChat (VOICE_CHAT_BADIDEA, oPC);
          DeleteLocalInt(oPC, "BLUB");
       }
    }
    else
    {
       int nWaterType = GetLocalInt(oSelf, "WATER_TYPE");
       if(!nWaterType)
       nWaterType = 401;
       oArea = GetArea(oSelf);
       if(!GetLocalInt(oArea, "FLOOD_AREA"))
       {
          TLChangeAreaGroundTiles(oArea, nWaterType, GetAreaSize(AREA_WIDTH, oArea), GetAreaSize(AREA_HEIGHT, oArea), 2.3f);
          SetLocalInt(oArea, "FLOOD_AREA", 1);
          AssignCommand(oSelf, DestroyObject(oSelf, 2.0));
       }
    }
}
