// destroy the emergency kit when empty
#include "_mod_include"
void main()
{
    object item = GetFirstItemInInventory();
    if ( GetIsObjectValid(item) )
    {
        PrintString("[noc_deathkitc] not empty");
        return;
    }
    // empty: destroy
    PrintString("[noc_deathkitc] empty: destroying");
    AssignCommand(GetModule(), ForceDestroyObject(OBJECT_SELF, 2.0f));
}
