// Baked floor shadows (tools/shadows.py)
class TAAShadowFrames : Actor
{
    static bool Supports(Name kind)
    {
        return kind == 'S3GHead' ||
            kind == 'S3GClaw' ||
            kind == 'S3GHeap' ||
            kind == 'S3GShin' ||
            kind == 'S3GArm' ||
            kind == 'S3GRib' ||
            kind == 'TAASwarmer' ||
            kind == 'TAARioter' ||
            kind == 'TAASorcerer' ||
            kind == 'VJBracer' ||
            kind == 'VJClaw' ||
            kind == 'VJShin' ||
            kind == 'VJHeel' ||
            kind == 'VJChest' ||
            kind == 'TAAPrism' ||
            kind == 'TAARammer' ||
            kind == 'VJCrown' ||
            kind == 'TAAGibBeak' ||
            kind == 'TAAGibArm' ||
            kind == 'TAAGibRibs' ||
            kind == 'TAAGibFoot' ||
            kind == 'TAAGibHand' ||
            kind == 'TAAGibDome' ||
            kind == 'TAAGibFist' ||
            kind == 'TAAGibHoof' ||
            kind == 'TAAGibPec' ||
            kind == 'TAAGibTail' ||
            kind == 'TAAGibHorn' ||
            kind == 'TAAGibKnee' ||
            kind == 'TAAGibPlate' ||
            kind == 'TAAGibBoot' ||
            kind == 'TAAGibGauntlet';
    }

    bool SelectMask(Name kind, int band)
    {
        if (kind == 'S3GHead' && master.sprite == GetSpriteIndex('SGHD'))
        {
            if (band == 0) return SetStateLabel("MaskZ000");
        }
        if (kind == 'S3GClaw' && master.sprite == GetSpriteIndex('SGCL'))
        {
            if (band == 0) return SetStateLabel("MaskZ001");
        }
        if (kind == 'S3GHeap' && master.sprite == GetSpriteIndex('SGHP'))
        {
            if (band == 0) return SetStateLabel("MaskZ002");
        }
        if (kind == 'S3GShin' && master.sprite == GetSpriteIndex('SXSN'))
        {
            if (band == 0) return SetStateLabel("MaskZ003");
        }
        if (kind == 'S3GArm' && master.sprite == GetSpriteIndex('SXAR'))
        {
            if (band == 0) return SetStateLabel("MaskZ004");
        }
        if (kind == 'S3GRib' && master.sprite == GetSpriteIndex('SXRB'))
        {
            if (band == 0) return SetStateLabel("MaskZ005");
        }
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DI'))
        {
            if (band == 0) return SetStateLabel("MaskZ006");
            if (band == 1) return SetStateLabel("MaskY006");
            if (band == 2) return SetStateLabel("MaskX006");
        }
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DW'))
        {
            if (band == 0) return SetStateLabel("MaskZ007");
            if (band == 1) return SetStateLabel("MaskY007");
            if (band == 2) return SetStateLabel("MaskX007");
        }
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DA'))
        {
            if (band == 0) return SetStateLabel("MaskZ008");
            if (band == 1) return SetStateLabel("MaskY008");
            if (band == 2) return SetStateLabel("MaskX008");
        }
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DP'))
        {
            if (band == 0) return SetStateLabel("MaskZ009");
            if (band == 1) return SetStateLabel("MaskY009");
            if (band == 2) return SetStateLabel("MaskX009");
        }
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DD'))
        {
            if (band == 0) return SetStateLabel("MaskZ010");
            if (band == 1) return SetStateLabel("MaskY010");
            if (band == 2) return SetStateLabel("MaskX010");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQID'))
        {
            if (band == 0) return SetStateLabel("MaskZ011");
            if (band == 1) return SetStateLabel("MaskY011");
            if (band == 2) return SetStateLabel("MaskX011");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQWA'))
        {
            if (band == 0) return SetStateLabel("MaskZ012");
            if (band == 1) return SetStateLabel("MaskY012");
            if (band == 2) return SetStateLabel("MaskX012");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQWB'))
        {
            if (band == 0) return SetStateLabel("MaskZ013");
            if (band == 1) return SetStateLabel("MaskY013");
            if (band == 2) return SetStateLabel("MaskX013");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQIN'))
        {
            if (band == 0) return SetStateLabel("MaskZ014");
            if (band == 1) return SetStateLabel("MaskY014");
            if (band == 2) return SetStateLabel("MaskX014");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQVO'))
        {
            if (band == 0) return SetStateLabel("MaskZ015");
            if (band == 1) return SetStateLabel("MaskY015");
            if (band == 2) return SetStateLabel("MaskX015");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQEX'))
        {
            if (band == 0) return SetStateLabel("MaskZ016");
            if (band == 1) return SetStateLabel("MaskY016");
            if (band == 2) return SetStateLabel("MaskX016");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQPU'))
        {
            if (band == 0) return SetStateLabel("MaskZ017");
            if (band == 1) return SetStateLabel("MaskY017");
            if (band == 2) return SetStateLabel("MaskX017");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQKI'))
        {
            if (band == 0) return SetStateLabel("MaskZ018");
            if (band == 1) return SetStateLabel("MaskY018");
            if (band == 2) return SetStateLabel("MaskX018");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQPN'))
        {
            if (band == 0) return SetStateLabel("MaskZ019");
            if (band == 1) return SetStateLabel("MaskY019");
            if (band == 2) return SetStateLabel("MaskX019");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQDA'))
        {
            if (band == 0) return SetStateLabel("MaskZ020");
            if (band == 1) return SetStateLabel("MaskY020");
            if (band == 2) return SetStateLabel("MaskX020");
        }
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQDB'))
        {
            if (band == 0) return SetStateLabel("MaskZ021");
            if (band == 1) return SetStateLabel("MaskY021");
            if (band == 2) return SetStateLabel("MaskX021");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJID'))
        {
            if (band == 0) return SetStateLabel("MaskZ022");
            if (band == 1) return SetStateLabel("MaskY022");
            if (band == 2) return SetStateLabel("MaskX022");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJWK'))
        {
            if (band == 0) return SetStateLabel("MaskZ023");
            if (band == 1) return SetStateLabel("MaskY023");
            if (band == 2) return SetStateLabel("MaskX023");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJCH'))
        {
            if (band == 0) return SetStateLabel("MaskZ024");
            if (band == 1) return SetStateLabel("MaskY024");
            if (band == 2) return SetStateLabel("MaskX024");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJBM'))
        {
            if (band == 0) return SetStateLabel("MaskZ025");
            if (band == 1) return SetStateLabel("MaskY025");
            if (band == 2) return SetStateLabel("MaskX025");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJEN'))
        {
            if (band == 0) return SetStateLabel("MaskZ026");
            if (band == 1) return SetStateLabel("MaskY026");
            if (band == 2) return SetStateLabel("MaskX026");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJKK'))
        {
            if (band == 0) return SetStateLabel("MaskZ027");
            if (band == 1) return SetStateLabel("MaskY027");
            if (band == 2) return SetStateLabel("MaskX027");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJPN'))
        {
            if (band == 0) return SetStateLabel("MaskZ028");
            if (band == 1) return SetStateLabel("MaskY028");
            if (band == 2) return SetStateLabel("MaskX028");
        }
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJDE'))
        {
            if (band == 0) return SetStateLabel("MaskZ029");
            if (band == 1) return SetStateLabel("MaskY029");
            if (band == 2) return SetStateLabel("MaskX029");
        }
        if (kind == 'VJBracer' && master.sprite == GetSpriteIndex('VJGA'))
        {
            if (band == 0) return SetStateLabel("MaskZ030");
        }
        if (kind == 'VJClaw' && master.sprite == GetSpriteIndex('VJGC'))
        {
            if (band == 0) return SetStateLabel("MaskZ031");
        }
        if (kind == 'VJShin' && master.sprite == GetSpriteIndex('VJGS'))
        {
            if (band == 0) return SetStateLabel("MaskZ032");
        }
        if (kind == 'VJHeel' && master.sprite == GetSpriteIndex('VJGF'))
        {
            if (band == 0) return SetStateLabel("MaskZ033");
        }
        if (kind == 'VJChest' && master.sprite == GetSpriteIndex('VJGT'))
        {
            if (band == 0) return SetStateLabel("MaskZ034");
        }
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRID'))
        {
            if (band == 0) return SetStateLabel("MaskZ035");
            if (band == 1) return SetStateLabel("MaskY035");
            if (band == 2) return SetStateLabel("MaskX035");
        }
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRWK'))
        {
            if (band == 0) return SetStateLabel("MaskZ036");
            if (band == 1) return SetStateLabel("MaskY036");
            if (band == 2) return SetStateLabel("MaskX036");
        }
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRPN'))
        {
            if (band == 0) return SetStateLabel("MaskZ037");
            if (band == 1) return SetStateLabel("MaskY037");
            if (band == 2) return SetStateLabel("MaskX037");
        }
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRCS'))
        {
            if (band == 0) return SetStateLabel("MaskZ038");
            if (band == 1) return SetStateLabel("MaskY038");
            if (band == 2) return SetStateLabel("MaskX038");
        }
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRDY'))
        {
            if (band == 0) return SetStateLabel("MaskZ039");
            if (band == 1) return SetStateLabel("MaskY039");
            if (band == 2) return SetStateLabel("MaskX039");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DI'))
        {
            if (band == 0) return SetStateLabel("MaskZ040");
            if (band == 1) return SetStateLabel("MaskY040");
            if (band == 2) return SetStateLabel("MaskX040");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DA'))
        {
            if (band == 0) return SetStateLabel("MaskZ041");
            if (band == 1) return SetStateLabel("MaskY041");
            if (band == 2) return SetStateLabel("MaskX041");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DP'))
        {
            if (band == 0) return SetStateLabel("MaskZ042");
            if (band == 1) return SetStateLabel("MaskY042");
            if (band == 2) return SetStateLabel("MaskX042");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DD'))
        {
            if (band == 0) return SetStateLabel("MaskZ043");
            if (band == 1) return SetStateLabel("MaskY043");
            if (band == 2) return SetStateLabel("MaskX043");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RAML'))
        {
            if (band == 0) return SetStateLabel("MaskZ044");
            if (band == 1) return SetStateLabel("MaskY044");
            if (band == 2) return SetStateLabel("MaskX044");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RAMR'))
        {
            if (band == 0) return SetStateLabel("MaskZ045");
            if (band == 1) return SetStateLabel("MaskY045");
            if (band == 2) return SetStateLabel("MaskX045");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RAMV'))
        {
            if (band == 0) return SetStateLabel("MaskZ046");
            if (band == 1) return SetStateLabel("MaskY046");
            if (band == 2) return SetStateLabel("MaskX046");
        }
        if (kind == 'VJCrown' && master.sprite == GetSpriteIndex('VJGH'))
        {
            if (band == 0) return SetStateLabel("MaskZ047");
        }
        if (kind == 'TAAGibBeak' && master.sprite == GetSpriteIndex('GQRA'))
        {
            if (band == 0) return SetStateLabel("MaskZ048");
        }
        if (kind == 'TAAGibArm' && master.sprite == GetSpriteIndex('GQRB'))
        {
            if (band == 0) return SetStateLabel("MaskZ049");
        }
        if (kind == 'TAAGibRibs' && master.sprite == GetSpriteIndex('GQRC'))
        {
            if (band == 0) return SetStateLabel("MaskZ050");
        }
        if (kind == 'TAAGibFoot' && master.sprite == GetSpriteIndex('GQRD'))
        {
            if (band == 0) return SetStateLabel("MaskZ051");
        }
        if (kind == 'TAAGibHand' && master.sprite == GetSpriteIndex('GQRE'))
        {
            if (band == 0) return SetStateLabel("MaskZ052");
        }
        if (kind == 'TAAGibDome' && master.sprite == GetSpriteIndex('GQPA'))
        {
            if (band == 0) return SetStateLabel("MaskZ053");
        }
        if (kind == 'TAAGibFist' && master.sprite == GetSpriteIndex('GQPB'))
        {
            if (band == 0) return SetStateLabel("MaskZ054");
        }
        if (kind == 'TAAGibHoof' && master.sprite == GetSpriteIndex('GQPC'))
        {
            if (band == 0) return SetStateLabel("MaskZ055");
        }
        if (kind == 'TAAGibPec' && master.sprite == GetSpriteIndex('GQPD'))
        {
            if (band == 0) return SetStateLabel("MaskZ056");
        }
        if (kind == 'TAAGibTail' && master.sprite == GetSpriteIndex('GQPE'))
        {
            if (band == 0) return SetStateLabel("MaskZ057");
        }
        if (kind == 'TAAGibHorn' && master.sprite == GetSpriteIndex('GQMA'))
        {
            if (band == 0) return SetStateLabel("MaskZ058");
        }
        if (kind == 'TAAGibKnee' && master.sprite == GetSpriteIndex('GQMB'))
        {
            if (band == 0) return SetStateLabel("MaskZ059");
        }
        if (kind == 'TAAGibPlate' && master.sprite == GetSpriteIndex('GQMC'))
        {
            if (band == 0) return SetStateLabel("MaskZ060");
        }
        if (kind == 'TAAGibBoot' && master.sprite == GetSpriteIndex('GQMD'))
        {
            if (band == 0) return SetStateLabel("MaskZ061");
        }
        if (kind == 'TAAGibGauntlet' && master.sprite == GetSpriteIndex('GQME'))
        {
            if (band == 0) return SetStateLabel("MaskZ062");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMWA'))
        {
            if (band == 0) return SetStateLabel("MaskZ063");
            if (band == 1) return SetStateLabel("MaskY063");
            if (band == 2) return SetStateLabel("MaskX063");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMWB'))
        {
            if (band == 0) return SetStateLabel("MaskZ064");
            if (band == 1) return SetStateLabel("MaskY064");
            if (band == 2) return SetStateLabel("MaskX064");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMDV'))
        {
            if (band == 0) return SetStateLabel("MaskZ065");
            if (band == 1) return SetStateLabel("MaskY065");
            if (band == 2) return SetStateLabel("MaskX065");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMVX'))
        {
            if (band == 0) return SetStateLabel("MaskZ066");
            if (band == 1) return SetStateLabel("MaskY066");
            if (band == 2) return SetStateLabel("MaskX066");
        }
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMUP'))
        {
            if (band == 0) return SetStateLabel("MaskZ067");
            if (band == 1) return SetStateLabel("MaskY067");
            if (band == 2) return SetStateLabel("MaskX067");
        }
        return false;
    }

    States
    {
    Spawn: TNT1 A -1; Stop;
    MaskZ000: Z000 ABCDEFGHI -1; Stop;
    MaskZ001: Z001 ABCDEFGHI -1; Stop;
    MaskZ002: Z002 A -1; Stop;
    MaskZ003: Z003 ABCDEFGHI -1; Stop;
    MaskZ004: Z004 ABCDEFGHI -1; Stop;
    MaskZ005: Z005 ABCDEFGHI -1; Stop;
    MaskZ006: Z006 ABCD -1; Stop;
    MaskY006: Y006 ABCD -1; Stop;
    MaskX006: X006 ABCD -1; Stop;
    MaskZ007: Z007 ABCDEFGHIJKLMNOP -1; Stop;
    MaskY007: Y007 ABCDEFGHIJKLMNOP -1; Stop;
    MaskX007: X007 ABCDEFGHIJKLMNOP -1; Stop;
    MaskZ008: Z008 ABCDEFGH -1; Stop;
    MaskY008: Y008 ABCDEFGH -1; Stop;
    MaskX008: X008 ABCDEFGH -1; Stop;
    MaskZ009: Z009 AB -1; Stop;
    MaskY009: Y009 AB -1; Stop;
    MaskX009: X009 AB -1; Stop;
    MaskZ010: Z010 ABCDEFGH -1; Stop;
    MaskY010: Y010 ABCDEFGH -1; Stop;
    MaskX010: X010 ABCDEFGH -1; Stop;
    MaskZ011: Z011 ABCDEF -1; Stop;
    MaskY011: Y011 ABCDEF -1; Stop;
    MaskX011: X011 ABCDEF -1; Stop;
    MaskZ012: Z012 ABCDEFGHIJKLMNOPQRS -1; Stop;
    MaskY012: Y012 ABCDEFGHIJKLMNOPQRS -1; Stop;
    MaskX012: X012 ABCDEFGHIJKLMNOPQRS -1; Stop;
    MaskZ013: Z013 ABCDEFGHIJKLMNOPQRS -1; Stop;
    MaskY013: Y013 ABCDEFGHIJKLMNOPQRS -1; Stop;
    MaskX013: X013 ABCDEFGHIJKLMNOPQRS -1; Stop;
    MaskZ014: Z014 ABCDEFGHIJKL -1; Stop;
    MaskY014: Y014 ABCDEFGHIJKL -1; Stop;
    MaskX014: X014 ABCDEFGHIJKL -1; Stop;
    MaskZ015: Z015 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    MaskY015: Y015 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    MaskX015: X015 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    MaskZ016: Z016 ABCDEFGHI -1; Stop;
    MaskY016: Y016 ABCDEFGHI -1; Stop;
    MaskX016: X016 ABCDEFGHI -1; Stop;
    MaskZ017: Z017 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    MaskY017: Y017 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    MaskX017: X017 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    MaskZ018: Z018 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    MaskY018: Y018 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    MaskX018: X018 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    MaskZ019: Z019 ABC -1; Stop;
    MaskY019: Y019 ABC -1; Stop;
    MaskX019: X019 ABC -1; Stop;
    MaskZ020: Z020 ABCDEFGHIJKLMNOPQ -1; Stop;
    MaskY020: Y020 ABCDEFGHIJKLMNOPQ -1; Stop;
    MaskX020: X020 ABCDEFGHIJKLMNOPQ -1; Stop;
    MaskZ021: Z021 ABCDEFGHIJKLMNOPQ -1; Stop;
    MaskY021: Y021 ABCDEFGHIJKLMNOPQ -1; Stop;
    MaskX021: X021 ABCDEFGHIJKLMNOPQ -1; Stop;
    MaskZ022: Z022 ABCDEFGHIJKLMNOPQRSTU -1; Stop;
    MaskY022: Y022 ABCDEFGHIJKLMNOPQRSTU -1; Stop;
    MaskX022: X022 ABCDEFGHIJKLMNOPQRSTU -1; Stop;
    MaskZ023: Z023 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskY023: Y023 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskX023: X023 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskZ024: Z024 ABCDEFGHI -1; Stop;
    MaskY024: Y024 ABCDEFGHI -1; Stop;
    MaskX024: X024 ABCDEFGHI -1; Stop;
    MaskZ025: Z025 ABCDEFGHIJKLMN -1; Stop;
    MaskY025: Y025 ABCDEFGHIJKLMN -1; Stop;
    MaskX025: X025 ABCDEFGHIJKLMN -1; Stop;
    MaskZ026: Z026 ABCDEFG -1; Stop;
    MaskY026: Y026 ABCDEFG -1; Stop;
    MaskX026: X026 ABCDEFG -1; Stop;
    MaskZ027: Z027 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskY027: Y027 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskX027: X027 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskZ028: Z028 ABC -1; Stop;
    MaskY028: Y028 ABC -1; Stop;
    MaskX028: X028 ABC -1; Stop;
    MaskZ029: Z029 ABCDEFGHIJKLMNOPQRSTUVWX -1; Stop;
    MaskY029: Y029 ABCDEFGHIJKLMNOPQRSTUVWX -1; Stop;
    MaskX029: X029 ABCDEFGHIJKLMNOPQRSTUVWX -1; Stop;
    MaskZ030: Z030 ABCDEFGHI -1; Stop;
    MaskZ031: Z031 ABCDEFGHI -1; Stop;
    MaskZ032: Z032 ABCDEFGHI -1; Stop;
    MaskZ033: Z033 ABCDEFGHI -1; Stop;
    MaskZ034: Z034 ABCDEFGHI -1; Stop;
    MaskZ035: Z035 ABCDEFGHIJK -1; Stop;
    MaskY035: Y035 ABCDEFGHIJK -1; Stop;
    MaskX035: X035 ABCDEFGHIJK -1; Stop;
    MaskZ036: Z036 ABCDEFGHIJK -1; Stop;
    MaskY036: Y036 ABCDEFGHIJK -1; Stop;
    MaskX036: X036 ABCDEFGHIJK -1; Stop;
    MaskZ037: Z037 ABCDEFGHIJKL -1; Stop;
    MaskY037: Y037 ABCDEFGHIJKL -1; Stop;
    MaskX037: X037 ABCDEFGHIJKL -1; Stop;
    MaskZ038: Z038 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    MaskY038: Y038 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    MaskX038: X038 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    MaskZ039: Z039 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskY039: Y039 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskX039: X039 ABCDEFGHIJKLMNOPQR -1; Stop;
    MaskZ040: Z040 ABCD -1; Stop;
    MaskY040: Y040 ABCD -1; Stop;
    MaskX040: X040 ABCD -1; Stop;
    MaskZ041: Z041 ABCDEFGH -1; Stop;
    MaskY041: Y041 ABCDEFGH -1; Stop;
    MaskX041: X041 ABCDEFGH -1; Stop;
    MaskZ042: Z042 AB -1; Stop;
    MaskY042: Y042 AB -1; Stop;
    MaskX042: X042 AB -1; Stop;
    MaskZ043: Z043 ABCDEFGH -1; Stop;
    MaskY043: Y043 ABCDEFGH -1; Stop;
    MaskX043: X043 ABCDEFGH -1; Stop;
    MaskZ044: Z044 ABCDE -1; Stop;
    MaskY044: Y044 ABCDE -1; Stop;
    MaskX044: X044 ABCDE -1; Stop;
    MaskZ045: Z045 ABCDEFGHIJKLMNOP -1; Stop;
    MaskY045: Y045 ABCDEFGHIJKLMNOP -1; Stop;
    MaskX045: X045 ABCDEFGHIJKLMNOP -1; Stop;
    MaskZ046: Z046 ABCDEFGHIJKLMNOP -1; Stop;
    MaskY046: Y046 ABCDEFGHIJKLMNOP -1; Stop;
    MaskX046: X046 ABCDEFGHIJKLMNOP -1; Stop;
    MaskZ047: Z047 ABCDEFGHIJK -1; Stop;
    MaskZ048: Z048 ABCDEFGHIJK -1; Stop;
    MaskZ049: Z049 ABCDEFGHIJK -1; Stop;
    MaskZ050: Z050 ABCDEFGHIJK -1; Stop;
    MaskZ051: Z051 ABCDEFGHIJK -1; Stop;
    MaskZ052: Z052 ABCDEFGHIJK -1; Stop;
    MaskZ053: Z053 ABCDEFGHIJK -1; Stop;
    MaskZ054: Z054 ABCDEFGHIJK -1; Stop;
    MaskZ055: Z055 ABCDEFGHIJK -1; Stop;
    MaskZ056: Z056 ABCDEFGHIJK -1; Stop;
    MaskZ057: Z057 ABCDEFGHIJK -1; Stop;
    MaskZ058: Z058 ABCDEFGHIJK -1; Stop;
    MaskZ059: Z059 ABCDEFGHIJK -1; Stop;
    MaskZ060: Z060 ABCDEFGHIJK -1; Stop;
    MaskZ061: Z061 ABCDEFGHIJK -1; Stop;
    MaskZ062: Z062 ABCDEFGHIJK -1; Stop;
    MaskZ063: Z063 ABCDEFGHIJKLMNOP -1; Stop;
    MaskY063: Y063 ABCDEFGHIJKLMNOP -1; Stop;
    MaskX063: X063 ABCDEFGHIJKLMNOP -1; Stop;
    MaskZ064: Z064 ABCDEFGHIJKLMNOP -1; Stop;
    MaskY064: Y064 ABCDEFGHIJKLMNOP -1; Stop;
    MaskX064: X064 ABCDEFGHIJKLMNOP -1; Stop;
    MaskZ065: Z065 ABCDEFGHIJK -1; Stop;
    MaskY065: Y065 ABCDEFGHIJK -1; Stop;
    MaskX065: X065 ABCDEFGHIJK -1; Stop;
    MaskZ066: Z066 ABCDEFGHIJK -1; Stop;
    MaskY066: Y066 ABCDEFGHIJK -1; Stop;
    MaskX066: X066 ABCDEFGHIJK -1; Stop;
    MaskZ067: Z067 ABCDEFGHIJKLMNOPQRSTUV -1; Stop;
    MaskY067: Y067 ABCDEFGHIJKLMNOPQRSTUV -1; Stop;
    MaskX067: X067 ABCDEFGHIJKLMNOPQRSTUV -1; Stop;
    }
}
