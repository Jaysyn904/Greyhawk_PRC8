//Baby's first encounter with PCs, gives them key/token for a future meeting

void main()
{
    object oPC = GetPCSpeaker();
    CreateItemOnObject("dmw_babyskey", oPC);
    FloatingTextStringOnCreature
    ("She slips a small key into the palm of your hand and gives you a slight wink.", oPC);
}

