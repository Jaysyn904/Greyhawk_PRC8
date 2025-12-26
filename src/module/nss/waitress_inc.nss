//::///////////////////////////////////////////////
//:: Name waitress_inc
//:://////////////////////////////////////////////
/*
    Include file for an interactive waitress.

    Defines constants and a few utility functions
    for waitresses who will start conversations
    with seated PC's and NPC's.
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: August 2007
//:://////////////////////////////////////////////


//------------------------------------------------------------------------------
// Settings


// The number of game hours that will pass before a waitress returns to check up
// on a customer.
const int WAITRESS_WAIT_TIME = 4;


//------------------------------------------------------------------------------
// Other Constants


// Status of a waitress.
const int WAITRESS_STATUS_DEFAULT     = 0; // Not doing anything yet.
const int WAITRESS_STATUS_ENROUTE     = 1; // Moving to a customer.
const int WAITRESS_STATUS_ONBREAK     = 2; // Doing non-customer stuff (walking Waypoints).
const int WAITRESS_STATUS_GETDRINKS   = 3; // Going to bar to get drinks.
const int WAITRESS_STATUS_SERVEDRINKS = 4; // Returning from bar with drinks.

// Local variable names
const string WAITRESS_FLAG_COMBAT      = "TK_WAITRESS_RecentCombat";
const string WAITRESS_FLAG_NEWCUSTOMER = "TK_WAITRESS_NewCustomerFlag";
const string WAITRESS_FLAG_TAKINGORDER = "TK_WAITRESS_TakingOrderFlag";
const string WAITRESS_LOCAL_CLAIMBOARD = "TK_WAITRESS_ClaimBoard_";
const string WAITRESS_LOCAL_LOCATION   = "TK_WAITRESS_MyLocation";
const string WAITRESS_LOCAL_LOG        = "TK_WAITRESS_Log_";
const string WAITRESS_LOCAL_LOGTIME    = "TK_WAITRESS_LogTime_";
const string WAITRESS_LOCAL_SPEAKINGTO = "TK_WAITRESS_SpeakingTo";
const string WAITRESS_LOCAL_STATUS     = "TK_WAITRESS_Status";
const string WAITRESS_LOCAL_TARGET     = "TK_WAITRESS_Target";


//------------------------------------------------------------------------------
// Prototypes


// Sit in oChair, and act as if been sitting there for hours.
// (Wrapper for ActionSit(), with some additional initializations
// for the interactive waitresses.)
void ActionSitInit(object oChair);

// Starts a conversation with the customer sitting in oChair.
// (Also some internal bookkeeping going on here.)
void TakeOrder(object oChair);


//------------------------------------------------------------------------------
// Functions


//------------------------------------------------
// ActionSitInit
//
// Sit in oChair, and act as if been sitting there for hours.
//
void ActionSitInit(object oChair)
{
    // Sit in the chair.
    ActionSit(oChair);

    // See if initializations have been made.
    object oArea = GetArea(OBJECT_SELF);
    string sChair = ObjectToString(oChair);
    if ( OBJECT_SELF != GetLocalObject(oArea, WAITRESS_LOCAL_LOG + sChair) )
    {
        // Mark this customer as served at some random time.
        SetLocalObject(oArea, WAITRESS_LOCAL_LOG + sChair, OBJECT_SELF);
        SetLocalInt(oArea, WAITRESS_LOCAL_LOGTIME + sChair, Random(WAITRESS_WAIT_TIME));
    }
}


//------------------------------------------------
// TakeOrder
//
// Starts a conversation with the customer sitting in oChair.
// (Also some internal bookkeeping going on here.)
//
void TakeOrder(object oChair)
{
    object oArea = GetArea(OBJECT_SELF);
    object oCustomer = GetSittingCreature(oChair);
    string sChair = ObjectToString(oChair);

    // Reset status.
    SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_DEFAULT);
    // Clear claimboard.
    SetLocalObject(oArea, WAITRESS_LOCAL_CLAIMBOARD + sChair, OBJECT_INVALID);

    if ( oCustomer != OBJECT_INVALID  &&  !IsInConversation(oCustomer) )
    {
        // Flag whether or not this is a new customer.
        SetLocalInt(OBJECT_SELF, WAITRESS_FLAG_NEWCUSTOMER,
            oCustomer != GetLocalObject(oArea, WAITRESS_LOCAL_LOG + sChair));
        // Mark this customer as served.
        SetLocalObject(oArea, WAITRESS_LOCAL_LOG + sChair, oCustomer);
        SetLocalInt(oArea, WAITRESS_LOCAL_LOGTIME + sChair, GetTimeHour());

        // Take the order.
        SetLocalInt(OBJECT_SELF, WAITRESS_FLAG_TAKINGORDER, TRUE);
        SetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_SPEAKINGTO, oCustomer);
        // Keep customer seated. (Only for PC's -- NPC's would break the conversation.)
        if ( GetIsPC(oCustomer)  &&  GetCommandable(oCustomer) )
        {
            SetCommandable(FALSE, oCustomer);
            DelayCommand(2.0, SetCommandable(TRUE, oCustomer));
        }
        // I didn't like the way this looked. I'll play something in the convo. -- TK.
        //PlayVoiceChat(VOICE_CHAT_HELLO);
        ActionStartConversation(oCustomer);
        // Note: the conversation must clear the "taking order" flag.
    }
    else
    {
        // Customer got up (or is talking to someone else).
        PlayVoiceChat(VOICE_CHAT_CUSS);
        PlayAnimation(ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD);
    }
}

