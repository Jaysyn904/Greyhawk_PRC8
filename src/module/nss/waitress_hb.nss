//::///////////////////////////////////////////////
//:: Name waitress_hb
//:://////////////////////////////////////////////
/*
    Heartbeat script for an interactive waitress.

    This waitress will notice PC's (and NPC's) who
    sit on a placeable, and will go over to take
    orders (start a conversation).
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: August 2007
//:://////////////////////////////////////////////


#include "nw_i0_generic"
#include "waitress_inc"

const string DEFAULT_SCRIPT = "nw_c2_default1";


//------------------------------------------------------------------------------
// Prototypes

// Checks to make sure we are not stuck while walking to a customer.
void CheckProgress();

// Finds the nearest new customer.
// Returns the chair the new customer is sitting in.
// Returns OBJECT_INVALID if no new customers are found.
object FindNewCustomer();

// Finds the nearest old customer who is due for a visit.
// Returns the chair the old customer is sitting in.
// Returns OBJECT_INVALID if no old customers are due for a visit.
object FindOldCustomer();

// Waitress goes on break.
// This involves walking waypoints, if set. Otherwise ambient mobile
// animations are used.
void GoOnBreak();

// Handles the looking for a customer to visit.
// If no customers, does some ambient animations.
void ServeCustomers();


//------------------------------------------------------------------------------
// Main Function


//------------------------------------------------
// main()
//
void main()
{
    // Abort (for performance) if no PC's are in the area.
    if ( GetAILevel() == AI_LEVEL_VERY_LOW )
        return;

    // Abort (for appearances) if in a conversation.
    if ( IsInConversation(OBJECT_SELF) )
        return;

    // If in combat, use default handling.
    if ( GetIsInCombat() )
    {
        // Clear the state.
        SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_DEFAULT);
        // Flag this so we can "cool-down" after combat.
        SetLocalInt(OBJECT_SELF, WAITRESS_FLAG_COMBAT, TRUE);
        // Fall back to default AI.
        ExecuteScript(DEFAULT_SCRIPT, OBJECT_SELF);
        return;
    }

    // If recently in combat, use default handling.
    if ( GetLocalInt(OBJECT_SELF, WAITRESS_FLAG_COMBAT) )
    {
        // Remove the flag.
        SetLocalInt(OBJECT_SELF, WAITRESS_FLAG_COMBAT, FALSE);
        // Fall back to default AI.
        ExecuteScript(DEFAULT_SCRIPT, OBJECT_SELF);
        return;
    }

    // Figure out what we are currently doing.
    switch ( GetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS) )
    {
        case WAITRESS_STATUS_DEFAULT: ServeCustomers(); break;

        case WAITRESS_STATUS_ENROUTE: CheckProgress(); break;

        case WAITRESS_STATUS_ONBREAK:
                // Make sure we didn't get interrupted.
                if ( GetCurrentAction() != ACTION_MOVETOPOINT  &&
                     GetCurrentAction() != ACTION_WAIT )
                    GoOnBreak();
                break;

        // Getting drinks. (Not implemented yet.)
        case WAITRESS_STATUS_GETDRINKS:
        // Delivering drinks.  (Not implemented yet.)
        case WAITRESS_STATUS_SERVEDRINKS:
        // Unknown; reset to default.
        default:
            SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_DEFAULT);
            // Look lively.
            PlayMobileAmbientAnimations();
    }
}


//------------------------------------------------------------------------------
// Other Functions


//------------------------------------------------
// CheckProgress
//
// Checks to make sure we are not stuck while walking to a customer.
//
void CheckProgress()
{
    // Have we moved since the last heartbeat?
    if ( GetLocalLocation(OBJECT_SELF, WAITRESS_LOCAL_LOCATION) == GetLocation(OBJECT_SELF) )
    {
        // Seem to be stuck. Try a random walk.
        ClearAllActions();
        ActionRandomWalk();

        // Let other waitresses (if any) claim this customer.
        object oChair = GetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_TARGET);
        SetLocalObject(GetArea(OBJECT_SELF),
                       WAITRESS_LOCAL_CLAIMBOARD + ObjectToString(oChair),
                       OBJECT_INVALID);
        // Return to default status.
        SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_DEFAULT);
        SetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_TARGET, OBJECT_INVALID);
    }
    else
        // Update our location record.
        SetLocalLocation(OBJECT_SELF, WAITRESS_LOCAL_LOCATION, GetLocation(OBJECT_SELF));
}


//------------------------------------------------
// FindNewCustomer
//
// Finds the nearest new customer.
// Returns the chair the new customer is sitting in.
// Returns OBJECT_INVALID if no new customers are found.
//
object FindNewCustomer()
{
    object oArea = GetArea(OBJECT_SELF);
    object oChair = OBJECT_INVALID;
    object oCustomer = OBJECT_INVALID;
    object oServer = OBJECT_INVALID;
    string sChair = "";

    // Error check: must not be in limbo.
    if ( oArea == OBJECT_INVALID )
        return OBJECT_INVALID;

    // Loop through the placeables in the area, starting with the nearest, until
    // a customer is found.
    int nCount = 1;
    oChair = GetNearestObject(OBJECT_TYPE_PLACEABLE);
    while ( GetArea(oChair) == oArea  &&  !GetIsObjectValid(oCustomer) )
    {
        // Customers are anything sitting on a placeable.
        oCustomer = GetSittingCreature(oChair);
        // Also check the claim board.
        sChair = ObjectToString(oChair);
        oServer = GetLocalObject(oArea, WAITRESS_LOCAL_CLAIMBOARD + sChair);

        // See if the customer is (valid and) new and not already claimed.
        if ( GetIsObjectValid(oCustomer) )
        {
            if ( oCustomer == GetLocalObject(oArea, WAITRESS_LOCAL_LOG + sChair) )
                // Not a new customer.
                oCustomer = OBJECT_INVALID;
            else if ( GetIsObjectValid(oServer)  &&  oServer != OBJECT_SELF )
                // Someone else is handling this customer.
                oCustomer = OBJECT_INVALID;
        }

        // Only update the chair if the loop looks like it will continue.
        if ( !GetIsObjectValid(oCustomer) )
            oChair = GetNearestObject(OBJECT_TYPE_PLACEABLE, OBJECT_SELF, ++nCount);
    }

    // Was a customer found?
    if ( GetIsObjectValid(oCustomer) )
        return oChair;
    else
        return OBJECT_INVALID;
}


//------------------------------------------------
// FindOldCustomer
//
// Finds the nearest old customer who is due for a visit.
// Returns the chair the old customer is sitting in.
// Returns OBJECT_INVALID if no old customers are due for a visit.
//
object FindOldCustomer()
{
    object oArea = GetArea(OBJECT_SELF);
    object oChair = OBJECT_INVALID;
    object oCustomer = OBJECT_INVALID;
    object oServer = OBJECT_INVALID;
    string sChair = "";
    int nCurTime = GetTimeHour();
    int nServeTime;

    // Error check: must not be in limbo.
    if ( oArea == OBJECT_INVALID )
        return OBJECT_INVALID;

    // Loop through the placeables in the area, starting with the nearest, until
    // a customer is found.
    int nCount = 1;
    oChair = GetNearestObject(OBJECT_TYPE_PLACEABLE);
    while ( GetArea(oChair) == oArea  &&  !GetIsObjectValid(oCustomer) )
    {
        // Customers are anything sitting on a placeable.
        oCustomer = GetSittingCreature(oChair);
        // Also check the claim board.
        sChair = ObjectToString(oChair);
        oServer = GetLocalObject(oArea, WAITRESS_LOCAL_CLAIMBOARD + sChair);

        // See if the customer is (valid and) old, not already claimed, and due for a visit.
        if ( GetIsObjectValid(oCustomer) )
        {
            nServeTime = GetLocalInt(oArea, WAITRESS_LOCAL_LOGTIME + sChair);
            if ( oCustomer != GetLocalObject(oArea, WAITRESS_LOCAL_LOG + sChair) )
                // Not an old customer.
                oCustomer = OBJECT_INVALID;
            else if ( GetIsObjectValid(oServer)  &&  oServer != OBJECT_SELF )
                // Someone else is handling this customer.
                oCustomer = OBJECT_INVALID;
            else if ( nCurTime == nServeTime  ||
                      nCurTime % WAITRESS_WAIT_TIME != nServeTime % WAITRESS_WAIT_TIME )
                // Customer is not due for a re-visit.
                oCustomer = OBJECT_INVALID;
        }

        // Only update the chair if the loop looks like it will continue.
        if ( !GetIsObjectValid(oCustomer) )
            oChair = GetNearestObject(OBJECT_TYPE_PLACEABLE, OBJECT_SELF, ++nCount);
    }

    // Was a customer found?
    if ( GetIsObjectValid(oCustomer) )
        return oChair;
    else
        return OBJECT_INVALID;
}


//------------------------------------------------
// GoOnBreak
//
// Waitress goes on break.
// This involves walking waypoints, if set. Otherwise ambient mobile
// animations are used.
//
// Partially copied from BioWare's WalkWayPoints().
// Waypoints should be initialized during the OnSpawn event.
//
void GoOnBreak()
{
    // Just in case:
    ClearAllActions();

    // Get the next waypoint, with a little fake-out to improve upon
    // BioWare's WalkWayPoints().
    int nPrevWayPt = GetLocalInt(OBJECT_SELF, "WP_CUR");
    object oDestination = GetNextWalkWayPoint();
    int nCurWayPt = GetLocalInt(OBJECT_SELF, "WP_CUR");

    // See if we are doing waypoints or ambient animations.
    if ( GetIsObjectValid(oDestination) )
    {
        // Walk to the next waypoint.
        ActionMoveToObject(oDestination, FALSE, 0.0);
        // Set facing at the ends of a lap.
        if ( nCurWayPt == 1  ||  nCurWayPt == GetLocalInt(OBJECT_SELF, "WP_NUM") )
            ActionDoCommand(SetFacing(GetFacing(oDestination)));
        // Fake-out so that interrupted walking resumes where it was left off.
        SetLocalInt(OBJECT_SELF, "WP_CUR", nPrevWayPt);
        ActionDoCommand(SetLocalInt(OBJECT_SELF, "WP_CUR", nCurWayPt));
        // Pause, then check for new customers (which might result in a new break).
        ActionWait(1.0);
        ActionDoCommand(ServeCustomers());

        // Update status.
        SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_ONBREAK);
    }
    else
    {
        // No waypoints set, so just do ambient animations.
        PlayMobileAmbientAnimations();

        // Update status.
        SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_DEFAULT);
    }
}


//------------------------------------------------
// ServeCustomers
//
// Handles the looking for a customer to visit.
// If no customers, does some ambient animations.
//
void ServeCustomers()
{
    // See if there are any new customers waiting.
    object oChair = FindNewCustomer();

    if ( oChair == OBJECT_INVALID )
        // See if any old customers should be checked up on.
        oChair = FindOldCustomer();

    if ( oChair == OBJECT_INVALID )
        // No customers, so might as well take a break.
        GoOnBreak();
    else
    {
        // Update our status.
        SetLocalInt(OBJECT_SELF, WAITRESS_LOCAL_STATUS, WAITRESS_STATUS_ENROUTE);
        // Tell other waitresses (if any) that this customer is claimed.
        SetLocalObject(GetArea(OBJECT_SELF),
                       WAITRESS_LOCAL_CLAIMBOARD + ObjectToString(oChair),
                       OBJECT_SELF);
        // Record our position (to detect being stuck).
        SetLocalLocation(OBJECT_SELF, WAITRESS_LOCAL_LOCATION, GetLocation(OBJECT_SELF));
        // Record our target (in case we get stuck or interrupted).
        SetLocalObject(OBJECT_SELF, WAITRESS_LOCAL_TARGET, oChair);
        // Head over to the customer and take their order.
        ClearAllActions();
        ActionMoveToObject(oChair, FALSE, 3.0);
        ActionDoCommand(TakeOrder(oChair));
    }
}


