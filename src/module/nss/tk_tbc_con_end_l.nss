// Krit's generic tag-based conversation with a listener ender.
// For technical reasons, this should not be used if a conversation is
// aborted. For an aborted conversation, only destroy the listener (with
// tk_w_destlisten).

// Deletes all local variables used in the conversation (for tidiness) and
// destroys the listener.

#include "tk_listener_i0"
#include "tk_tbc_include"

void main()
{
    // Destroy the listener and what it heard.
    DestroyListener();
    DeleteLocalString(OBJECT_SELF, TBC_RESPONSE);

    // Delete the tag-based conversation local variables.
    DeleteLocalInt(OBJECT_SELF, TBC_SELECTION);
    DeleteLocalObject(OBJECT_SELF, TBC_ACTIVATED);
    DeleteLocalObject(OBJECT_SELF, TBC_TARGET);
    DeleteLocalLocation(OBJECT_SELF, TBC_TARGET_LOC);
}

