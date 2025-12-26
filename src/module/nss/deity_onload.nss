///////////////////////////////////////////////////////////////////////////////
// deity_onload.nss
//
// This file defines the pantheon for the WoG server.
///////////////////////////////////////////////////////////////////////////////
//
// If additional types of information needs to be stored for each deity,
// first add the appropriate functions to deity_include.
//
// For the core info concerning allowed alignments, races, and domains, keep
// in mind that the default is to accept all. If you specify certain races,
// then those races are the only ones that will be able to level as clerics
// of that deity (and similarly for alignments and domains).
//
///////////////////////////////////////////////////////////////////////////////
//
// To use this pantheon system, InitializePantheon() needs to be called in
// the module's OnLoad event.
//
///////////////////////////////////////////////////////////////////////////////
//
// A minimal deity definition would look something like:
//
//    // Name
//    nDeity = AddDeity("Name");
//
//        // Allow all alignments.
//        // AddClericAlignment(nDeity, ALIGNMENT_,  ALIGNMENT_);
//
//        // Allow all races.
//        // AddClericRace(nDeity, RACIAL_TYPE_);
//
//        // Allow all domains,
//        // AddClericDomain(nDeity, DOMAIN_);
//
// A full (but not maximal, especially if you add fields in deity_include)
// deity definition would look something like:
//
//    // Name
//    nDeity = AddDeity("Name");
//        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
//        SetDeityGender(nDeity, GENDER_MALE);
//        SetDeityHolySymbol(nDeity, "HolySymbolTag");
//        SetDeityPortfolio(nDeity, "Ice");
//        SetDeitySwear(nDeity, "By Jack's Frosty Face!");
//        SetDeityTitle(nDeity, "Super Cool One");
//        SetDeityTitleAlternates(nDeity, "Frosty the Snowman and Jack Frost");
//
//        // Allowed alignments.
//        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
//        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
//        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);
//
//        // Allowed races.
//        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
//        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
//        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);
//
//        // Domain choices.
//        AddClericDomain(nDeity, DOMAIN_GOOD);
//        AddClericDomain(nDeity, DOMAIN_HEALING);
//        AddClericDomain(nDeity, DOMAIN_PROTECTION);
//        AddClericDomain(nDeity, DOMAIN_WATER);
//
//
// NOTE: There are two parts of the current conversation to keep in mind when
//       filling in titles and descriptions. The first entry looks like:
//       "<Name> is <Title>. <Description>"
//       The second reads:
//       "Let it be known that you worship <Title>."
//       In particular, sticking too many titles in the title may look bad. ;)
//
///////////////////////////////////////////////////////////////////////////////


#include "deity_include"


// Sets some module variables to represent the supported pantheon.
// This pantheon consists of the Greyhawk deities.
void InitializePantheon();



///////////////////////////////////////////////////////////////////////////////
// InitializePantheon()
//
// Sets some module variables to represent the supported pantheon.
//
// Customize to suit your world. No string has a special meaning to this system,
// so feel free to change them, as well as the alignment, racial, domain, and
// gender constants, and add and delete deities as needed.
// (You can even make such changes "on the fly" -- outside the OnModuleLoad
// event -- even though I do not know why WoG in particular would do that.)
void InitializePantheon()
{
    int nDeity; // Index for the deity being added.


    // Initializations for unknown deities:
    SetDeitySwear(-1, "By the gods!");      // (See Swear() in deity_example.)


    // The pantheon:

    // Primary racial deities
    // ----------------------
    // (Listed first here so they get listed first in the Altar of Worship convo.)


    // Corellon Larethian (greater god)
    nDeity = AddDeity("Corellon Larethian");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy071");
        SetDeityTitle(nDeity, "the Creator of the Elves");
        SetDeityDescription(nDeity, "He is chaotic good and governs all things esteemed amongst elves.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);

        // Domain choices.
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_GOOD);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);
        AddClericDomain(nDeity, DOMAIN_WAR);


    // Garl Glittergold (greater god)
    nDeity = AddDeity("Garl Glittergold");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy005");
        SetDeityTitle(nDeity, "the Sparkling Wit");
        SetDeityDescription(nDeity, "He is neutral good and governs the domains of Good, Protection, and Trickery.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_GNOME);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_GOOD);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);


    // Gruumsh (greater god)
    nDeity = AddDeity("Gruumsh");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy009");
        SetDeityTitle(nDeity, "One-Eye");
        SetDeityDescription(nDeity, "He is chaotic evil and governs the domains of Chaos, Evil, Strength, and War.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_EVIL);
        AddClericDomain(nDeity, DOMAIN_STRENGTH);
        AddClericDomain(nDeity, DOMAIN_WAR);


    // Lolth (intermediate goddess)
    nDeity = AddDeity("Lolth");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy081");
        SetDeityTitle(nDeity, "the Queen of the Demonweb Pits");
        SetDeityDescription(nDeity, "She is chaotic evil and governs the domains of Chaos, Destruction, Evil, and Trickery.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        // Required subrace.
        SetClericSubrace(nDeity, "Drow");
        // Female requirement is handled elsewhere with special coding
        // (CheckDeityRestrictions() in deity_onlevel, to be specific).

        // Domain choices.
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_DESTRUCTION);
        AddClericDomain(nDeity, DOMAIN_EVIL);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);


    // Moradin (greater god)
    nDeity = AddDeity("Moradin");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy024");
        SetDeityTitle(nDeity, "the Soul Forger");
        SetDeityDescription(nDeity, "He is lawful good and governs the domains of Earth, Good, Law, and Protection.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_DWARF);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_EARTH);
        AddClericDomain(nDeity, DOMAIN_GOOD);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);


    // Yondalla (greater goddess)
    nDeity = AddDeity("Yondalla");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy042");
        SetDeityTitle(nDeity, "the Nurturing Matriarch");
        SetDeityDescription(nDeity, "She is lawful good and governs the domains of Good, Law, and Protection.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_HALFLING);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_GOOD);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);



    // The remaining deities
    // ---------------------
    // (In alphabetical order for some measure of sanity.)


    // Avoreen (intermediate god)
    nDeity = AddDeity("Avoreen");
        SetDeityAltName(nDeity, "Arvoreen"); // This is the spelling I found on Wikipedia.
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy153");
        SetDeityTitle(nDeity, "the Vigilant Guardian");
        SetDeityDescription(nDeity, "Also known as the Defender and the Wary Sword, he is lawful good and governs the domains of War and Good.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_HALFLING);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_GOOD);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);
        AddClericDomain(nDeity, DOMAIN_WAR);


    // Bahamut
    nDeity = AddDeity("Bahamut");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy121");
        SetDeityTitle(nDeity, "the King of Good Dragons");
        SetDeityDescription(nDeity, "He is lawful good and governs the domains of Air, Good, Luck, and Protection.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_AIR);
        AddClericDomain(nDeity, DOMAIN_GOOD);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LUCK);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);

    // Beory (greater goddess, human)
    nDeity = AddDeity("Beory");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy011");
        SetDeityPortfolio(nDeity, "Oerth, Nature and Rain");
        SetDeitySwear(nDeity, "Let the Earth take you!");
        SetDeityTitle(nDeity, "Oerth Mother");
        SetDeityDescription(nDeity, "She is neutral and governs the domains of Animal, Earth, and Plant. Beory is considered to be a manifestation of the Oerth itself.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_ANIMAL);
        AddClericDomain(nDeity, DOMAIN_EARTH);
        AddClericDomain(nDeity, DOMAIN_PLANT);
        //AddClericDomain(nDeity, DOMAIN_WATER); Not water? She is the goddess of rain.


    // Boccob (greater god)
    nDeity = AddDeity("Boccob");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy001");
        SetDeityTitle(nDeity, "the Archmage of the Deities");
        SetDeityDescription(nDeity, "He is true neutral and governs the domains of Knowledge, Magic, and Trickery.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_GNOME);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFLING);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_KNOWLEDGE);
        AddClericDomain(nDeity, DOMAIN_MAGIC);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);


    // Clanggedin Silverbeard (intermediate god)
    nDeity = AddDeity("Clanggedin Silverbeard");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy154");
        SetDeityTitle(nDeity, "the dwarf deity of battle");
        SetDeityDescription(nDeity,
            "His titles include the Father of Battle, Lord of the Twin Axes, Giantkiller, Goblinbane, Wyrmslayer, and Rock of Battle. " +
            "Clanggedin's priests wear silver war helms and chain mail. In battle, his priests wear dwarven plate armor. " +
            "He is worshipped before and during battle, and weapons are sacrificed to him in honor.  His followers are Good and Dwarven.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_DWARF);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_STRENGTH);
        AddClericDomain(nDeity, DOMAIN_WAR);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LUCK);
        AddClericDomain(nDeity, DOMAIN_GOOD);

    // Ehlonna (intermediate goddess)
    nDeity = AddDeity("Ehlonna");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy041");
        SetDeityTitle(nDeity, "the goddess of the woodlands");
        SetDeityDescription(nDeity, "She is neutral good and governs the domains of Animal, Good, Plant, and Sun.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_GNOME);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFLING);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_ANIMAL);
        AddClericDomain(nDeity, DOMAIN_GOOD);
        AddClericDomain(nDeity, DOMAIN_PLANT);
        AddClericDomain(nDeity, DOMAIN_SUN);


    // Erythnul (intermediate god)
    nDeity = AddDeity("Erythnul");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy006");
        SetDeityTitle(nDeity, "The Many");
        SetDeityDescription(nDeity, "He is chaotic evil and governs the domains of Chaos, Evil, Trickery, and War.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_DWARF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_EVIL);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);
        AddClericDomain(nDeity, DOMAIN_WAR);


    // Fharlanghn (intermediate god)
    nDeity = AddDeity("Fharlanghn");
        // Note: It's not really practical to try to accommodate misspellings. ;)
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy102");
        SetDeityTitle(nDeity, "the Dweller on the Horizon");
        SetDeityDescription(nDeity, "He is true neutral and governs the domains of Luck, Protection, and Travel.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_GNOME);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFLING);
        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LUCK);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);
        AddClericDomain(nDeity, DOMAIN_TRAVEL);


    // Heironeous (intermediate god)
    nDeity = AddDeity("Heironeous");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy123");
        SetDeityTitle(nDeity, "The Arch Paladin and the God of Valor");
        SetDeityDescription(nDeity, "He is lawful good and governs the domains of Good, Law, and War  His signature weapon is a great magical battleaxe, though he has recently taken to the longsword.");
        SetDeityPortfolio(nDeity, "Chivalry, Justice, Honor, War, Daring, Valor");
        SetDeitySwear(nDeity, "Heironeous Blast Your Blasphemous Soul!");
        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_GOOD);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_WAR);


    // Hextor (intermediate god)
    nDeity = AddDeity("Hextor");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "holysymbol021");
        SetDeityTitle(nDeity, "the Scourge of Battle");
        SetDeityDescription(nDeity, "He is lawful evil and governs the domains of Destruction, Evil, Law, and War.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_DESTRUCTION);
        AddClericDomain(nDeity, DOMAIN_EVIL);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_WAR);


    // Iuz(intermediate god)
    nDeity = AddDeity("Iuz");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "HolySymbolIuz");
        SetDeityPortfolio(nDeity, "Deceit, pain, oppression, and Evil");
        SetDeitySwear(nDeity, "Eyes of the Old One burn you!");
        SetDeityTitle(nDeity, "The Old One");
        SetDeityDescription(nDeity, "He is the chaotic evil demigod of Deceit, Oppression, Pain and Wickedness.");
//      SetDeityTitleAlternates(nDeity, "the Evil and Old Wicked");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC,  ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);
        AddClericRace(nDeity, RACIAL_TYPE_DWARF);
        AddClericRace(nDeity, RACIAL_TYPE_ELF);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_EVIL);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);

    // Kord (intermediate god)
    nDeity = AddDeity("Kord");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy019");
        SetDeityTitle(nDeity, "the Brawler");
        SetDeityDescription(nDeity, "He is chaotic good and governs the domains of Chaos, Good, Luck, and Strength.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_DWARF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_GOOD);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LUCK);
        AddClericDomain(nDeity, DOMAIN_STRENGTH);


    // Mayaheine (promoted mortal)
    nDeity = AddDeity("Mayaheine");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy022");
        SetDeityTitle(nDeity, "the Shieldmaiden");
        SetDeityDescription(nDeity, "She is lawful good and governs the domains of Protection and War.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_PROTECTION);
        AddClericDomain(nDeity, DOMAIN_WAR);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_GOOD);

    // Nerull (greater god)
    nDeity = AddDeity("Nerull");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy014");
        SetDeityTitle(nDeity, "The Reaper");
        SetDeityDescription(nDeity, "He is neutral evil and governs the domains of Death, Evil, and Trickery.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_DEATH);
        AddClericDomain(nDeity, DOMAIN_EVIL);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);


    // Obad-Hai (intermediate god)
    nDeity = AddDeity("Obad-Hai");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy151");
        SetDeityTitle(nDeity, "the Shalm");
        SetDeityDescription(nDeity, "He is true neutral and governs the domains of Air, Animal, Earth, Fire, Plant, and Water.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_DWARF);
        AddClericRace(nDeity, RACIAL_TYPE_GNOME);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFLING);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_AIR);
        AddClericDomain(nDeity, DOMAIN_ANIMAL);
        AddClericDomain(nDeity, DOMAIN_EARTH);
        AddClericDomain(nDeity, DOMAIN_FIRE);
        AddClericDomain(nDeity, DOMAIN_PLANT);
        AddClericDomain(nDeity, DOMAIN_WATER);


    // Olidammara (intermediate god)
    nDeity = AddDeity("Olidammara");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy031");
        SetDeityTitle(nDeity, "The Laughing Rogue");
        SetDeityDescription(nDeity, "He is chaotic neutral and governs the domains of Chaos, Luck, and Trickery.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_GNOME);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFLING);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        if ( bUseNewDomains )
        {
            AddClericDomain(nDeity, DOMAIN_CHAOS);
            AddClericDomain(nDeity, DOMAIN_LUCK);
        }
        AddClericDomain(nDeity, DOMAIN_PROTECTION); // Or change this to a second trickery, and allow trickery + anything
        AddClericDomain(nDeity, DOMAIN_TRICKERY);


    // Pelor (greater god)
    nDeity = AddDeity("Pelor");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy023");
        SetDeityTitle(nDeity, "The Shining One");
        SetDeityDescription(nDeity, "He is neutral good and governs the domains of Good, Healing, Strength, and Sun.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFORC);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_GOOD);
        AddClericDomain(nDeity, DOMAIN_HEALING);
        AddClericDomain(nDeity, DOMAIN_STRENGTH);
        AddClericDomain(nDeity, DOMAIN_SUN);


    // Pholtus (intermediate god)
    nDeity = AddDeity("Pholtus");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy032");
        SetDeityTitle(nDeity, "the Provider of the One True Path");
        SetDeityDescription(nDeity, "He is lawful good and governs the domains of Good, Knowledge, Law, and Sun.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_GOOD);
        AddClericDomain(nDeity, DOMAIN_KNOWLEDGE);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_SUN);


    // Pyremius (intermediate god)
    nDeity = AddDeity("Pyremius");
        SetDeityAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy175");
        SetDeityTitle(nDeity, "The Firelord");
        SetDeityDescription(nDeity, "He is neutral evil and governs the domains of assassins, fire, poison and murder.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_FIRE);
        AddClericDomain(nDeity, DOMAIN_DESTRUCTION);
        AddClericDomain(nDeity, DOMAIN_EVIL);


    // Ralishaz (intermediate god)
    nDeity = AddDeity("Ralishaz");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy152");
        SetDeityTitle(nDeity, "the Bringer of Misfortune");
        SetDeityDescription(nDeity, "He is chaotic neutral and governs the domains of Chaos, Destruction, Luck, and Trickery.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_EVIL);

        // Allowed races.
        // (Any)

        // Domain choices.
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_DESTRUCTION);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LUCK);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);


    // Rao (greater god)
    nDeity = AddDeity("Rao");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy122");
        SetDeityTitle(nDeity, "The Peaceful One");
        SetDeityDescription(nDeity, "He is lawful good and governs the domains of Peace, Serenity, and Reason.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_NEUTRAL);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_GOOD);
        AddClericDomain(nDeity, DOMAIN_KNOWLEDGE);
        AddClericDomain(nDeity, DOMAIN_HEALING);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);


    // Saint Cuthbert (intermediate god)
    nDeity = AddDeity("Saint Cuthbert");
        SetDeityAltName(nDeity, "St. Cuthbert");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "deity_holy101");
        SetDeityTitle(nDeity, "Saint Cuthbert of the Cudgel");
        SetDeityDescription(nDeity, "He is lawful neutral and governs the domains of Destruction, Law, Protection, and Strength.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_DESTRUCTION);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_PROTECTION);
        AddClericDomain(nDeity, DOMAIN_STRENGTH);


    // Sehanine Moonbow (intermediate goddess)
    nDeity = AddDeity("Sehanine Moonbow");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "holysymbolofmoon");
        SetDeityTitle(nDeity, "the Moon Goddess");
        SetDeityDescription(nDeity, "She is chaotic good and governs the subtle side of magic.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_TRAVEL);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);
        AddClericDomain(nDeity, DOMAIN_KNOWLEDGE);

    // Sotillion
    nDeity = AddDeity("Sotillion");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy093");
        SetDeityTitle(nDeity, "the Summer Queen");
        SetDeityDescription(nDeity, "She is chaotic good and governs the domains of Summer, South Wind, Ease, and Comfort.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_NEUTRAL);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_AIR);
        AddClericDomain(nDeity, DOMAIN_GOOD);
        AddClericDomain(nDeity, DOMAIN_HEALING);
        AddClericDomain(nDeity, DOMAIN_PLANT);


    // Tiamat
    nDeity = AddDeity("Tiamat");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_EVIL);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy082");
        SetDeityTitle(nDeity, "the Chromatic Dragon");
        SetDeityDescription(nDeity, "She is lawful evil and governs the domains of Destruction, Evil, Law, and Trickery.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL,  ALIGNMENT_EVIL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_EVIL);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_DESTRUCTION);
        AddClericDomain(nDeity, DOMAIN_EVIL);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_TRICKERY);


    // Trithereon (intermediate god)
    nDeity = AddDeity("Trithereon");
        SetDeityAlignment(nDeity, ALIGNMENT_CHAOTIC, ALIGNMENT_GOOD);
        SetDeityGender(nDeity, GENDER_MALE);
        SetDeityHolySymbol(nDeity, "wog_triskelion");
        SetDeityPortfolio(nDeity, "Individuality, Liberty, Retribution, Self-Defense");
        SetDeitySwear(nDeity, "Hounds of the Summoner take you!");
        SetDeityTitle(nDeity, "The Summoner");
        SetDeityDescription(nDeity, "Trithereon is the god of Individuality, Liberty, Retribution, and Self-Defense.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC,  ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_CHAOTIC,  ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_NEUTRAL, ALIGNMENT_NEUTRAL);

        // Allowed races.
        // (Any)

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_ANIMAL);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_CHAOS);
        AddClericDomain(nDeity, DOMAIN_WAR);
        AddClericDomain(nDeity, DOMAIN_GOOD);

    // Wee Jas (intermediate goddess)
    nDeity = AddDeity("Wee Jas");
        SetDeityAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_NEUTRAL);
        SetDeityGender(nDeity, GENDER_FEMALE);
        SetDeityHolySymbol(nDeity, "deity_holy013");
        SetDeityTitle(nDeity, "Death's Guardian");
        SetDeityDescription(nDeity, "She is lawful neutral and governs the domains of Death, Law, and Magic.");

        // Allowed alignments.
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_GOOD);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_NEUTRAL);
        AddClericAlignment(nDeity, ALIGNMENT_LAWFUL, ALIGNMENT_EVIL);

        // Allowed races.
        AddClericRace(nDeity, RACIAL_TYPE_ELF);
        AddClericRace(nDeity, RACIAL_TYPE_HALFELF);
        AddClericRace(nDeity, RACIAL_TYPE_HUMAN);

        // Domain choices.
        AddClericDomain(nDeity, DOMAIN_DEATH);
        if ( bUseNewDomains )
            AddClericDomain(nDeity, DOMAIN_LAW);
        AddClericDomain(nDeity, DOMAIN_MAGIC);
}

