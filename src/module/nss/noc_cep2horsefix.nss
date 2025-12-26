// simple cleanup script for CEP2 horse system
// this should be executed from the module on-enter
// script to fix the phenotype of mounted PCs and
// remove their obsolete horsemanship widget.

// constants and basic code from zep_inc_phenos (CEP 2.0)
const int nMAX_PHENOTYPE_ALLOWED = 2;
const int nMAX_PHENOTYPE_STANDARD = 20;

void main()
{
    object pc = OBJECT_SELF;
    PrintString("[noc_cep2horsefix] target is " + GetName(pc));
    if ( GetObjectType(pc) != OBJECT_TYPE_CREATURE)
        return;
    PrintString("[noc_cep2horsefix] target is a creature");

    // check/remove widget
    object widget = GetItemPossessedBy(pc, "boh_horsemanship");
    if ( GetIsObjectValid(widget) )
    {
        PrintString("[noc_cep2horsefix] target still had horse widget - destroying");
        if (GetLocalInt(widget, "MOUNTED"))
        {
            // check for mounted phenotype
            int nPhenotype_C = GetPhenoType(pc);
            //if (nPhenotype_C < nMAX_PHENOTYPE_ALLOWED+1)
            //    return;
            if (nPhenotype_C > nMAX_PHENOTYPE_ALLOWED)
            {
                PrintString("[noc_cep2horsefix] target phenotype is non-standard... fixing");

                //restore phenotype
                if (nPhenotype_C>nMAX_PHENOTYPE_STANDARD)
                {
                    PrintString("[noc_cep2horsefix] target phenotype -> 2 (FAT)");
                    DelayCommand(1.5, SetPhenoType(2, pc));
                }
                else
                {
                    PrintString("[noc_cep2horsefix] target phenotype -> 0 (REG)");
                    DelayCommand(1.5, SetPhenoType(0, pc));
                }
                SendMessageToPC(pc, "CEP2 horses have been disabled in preparation for the upgrade to 1.69");
            }
        }
        DestroyObject(widget);
    }
    else
        PrintString("[noc_cep2horsefix] no horsemanship widget -- assumed OK");


}
