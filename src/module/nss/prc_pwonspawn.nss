//:://////////////////////////////////////////////////
//:: prc_pwonspawn.nss
/*
	PRC catch-all for anything that needs to run on
	the creature onSpawn event.
 */
//:://////////////////////////////////////////////////
#include "dmfi_db_inc"
//DMFI CODE ADDITIONS BEGIN HERE
#include "dmfi_dmw_inc"
//DMFI CODE ADDITIONS END HERE

void main()
{
    object oSelf = OBJECT_SELF; // For runtime efficiency. -- TK

    SetLocalInt(GetArea(oSelf),"X2_L_WILD_MAGIC", TRUE);

    //DMFI CODE ADDITIONS BEGIN HERE
    if ( DMFI_LISTENING_GLOBAL  ||  GetLocalInt(oSelf, "DMFI_LISTEN") )
   {
        SetListening(oSelf, TRUE);
        SetListenPattern(oSelf, "**", LISTEN_PATTERN);  // listen to all text
        SetLocalInt(oSelf, "hls_Listening", 1);         // But this value is never checked? -- TK
    }
    //DMFI CODE ADDITIONS END HERE
}
