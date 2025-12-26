#include "_mod_include"

void main()
{
    object trig;

    trig = GetObjectByTag("wpm_symbol_east");
    if (dbg) PrintString("[wpm_etrusca_dis] enable: " + GetTag(trig));
    SetLocalInt(trig, "Disabled", FALSE);

    trig = GetObjectByTag("wpm_symbol_north");
    if (dbg) PrintString("[wpm_etrusca_dis] enable: " + GetTag(trig));
    SetLocalInt(trig, "Disabled", FALSE);

    trig = GetObjectByTag("wpm_symbol_west");
    if (dbg) PrintString("[wpm_etrusca_dis] enable: " + GetTag(trig));
    SetLocalInt(trig, "Disabled", FALSE);
}
