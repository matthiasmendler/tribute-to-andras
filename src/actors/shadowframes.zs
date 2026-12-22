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

    bool SelectMask(Name kind)
    {
        if (kind == 'S3GHead' && master.sprite == GetSpriteIndex('SGHD'))
            return SetStateLabel("Mask000");
        if (kind == 'S3GClaw' && master.sprite == GetSpriteIndex('SGCL'))
            return SetStateLabel("Mask001");
        if (kind == 'S3GHeap' && master.sprite == GetSpriteIndex('SGHP'))
            return SetStateLabel("Mask002");
        if (kind == 'S3GShin' && master.sprite == GetSpriteIndex('SXSN'))
            return SetStateLabel("Mask003");
        if (kind == 'S3GArm' && master.sprite == GetSpriteIndex('SXAR'))
            return SetStateLabel("Mask004");
        if (kind == 'S3GRib' && master.sprite == GetSpriteIndex('SXRB'))
            return SetStateLabel("Mask005");
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DI'))
            return SetStateLabel("Mask006");
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DW'))
            return SetStateLabel("Mask007");
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DA'))
            return SetStateLabel("Mask008");
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DP'))
            return SetStateLabel("Mask009");
        if (kind == 'TAASwarmer' && master.sprite == GetSpriteIndex('S3DD'))
            return SetStateLabel("Mask010");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQID'))
            return SetStateLabel("Mask011");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQWA'))
            return SetStateLabel("Mask012");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQWB'))
            return SetStateLabel("Mask013");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQIN'))
            return SetStateLabel("Mask014");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQVO'))
            return SetStateLabel("Mask015");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQEX'))
            return SetStateLabel("Mask016");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQPU'))
            return SetStateLabel("Mask017");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQKI'))
            return SetStateLabel("Mask018");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQPN'))
            return SetStateLabel("Mask019");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQDA'))
            return SetStateLabel("Mask020");
        if (kind == 'TAARioter' && master.sprite == GetSpriteIndex('CQDB'))
            return SetStateLabel("Mask021");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJID'))
            return SetStateLabel("Mask022");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJWK'))
            return SetStateLabel("Mask023");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJCH'))
            return SetStateLabel("Mask024");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJBM'))
            return SetStateLabel("Mask025");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJEN'))
            return SetStateLabel("Mask026");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJKK'))
            return SetStateLabel("Mask027");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJPN'))
            return SetStateLabel("Mask028");
        if (kind == 'TAASorcerer' && master.sprite == GetSpriteIndex('VJDE'))
            return SetStateLabel("Mask029");
        if (kind == 'VJBracer' && master.sprite == GetSpriteIndex('VJGA'))
            return SetStateLabel("Mask030");
        if (kind == 'VJClaw' && master.sprite == GetSpriteIndex('VJGC'))
            return SetStateLabel("Mask031");
        if (kind == 'VJShin' && master.sprite == GetSpriteIndex('VJGS'))
            return SetStateLabel("Mask032");
        if (kind == 'VJHeel' && master.sprite == GetSpriteIndex('VJGF'))
            return SetStateLabel("Mask033");
        if (kind == 'VJChest' && master.sprite == GetSpriteIndex('VJGT'))
            return SetStateLabel("Mask034");
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRID'))
            return SetStateLabel("Mask035");
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRWK'))
            return SetStateLabel("Mask036");
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRPN'))
            return SetStateLabel("Mask037");
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRCS'))
            return SetStateLabel("Mask038");
        if (kind == 'TAAPrism' && master.sprite == GetSpriteIndex('PRDY'))
            return SetStateLabel("Mask039");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DI'))
            return SetStateLabel("Mask040");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DA'))
            return SetStateLabel("Mask041");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DP'))
            return SetStateLabel("Mask042");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('S3DD'))
            return SetStateLabel("Mask043");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RAML'))
            return SetStateLabel("Mask044");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RAMR'))
            return SetStateLabel("Mask045");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RAMV'))
            return SetStateLabel("Mask046");
        if (kind == 'VJCrown' && master.sprite == GetSpriteIndex('VJGH'))
            return SetStateLabel("Mask047");
        if (kind == 'TAAGibBeak' && master.sprite == GetSpriteIndex('GQRA'))
            return SetStateLabel("Mask048");
        if (kind == 'TAAGibArm' && master.sprite == GetSpriteIndex('GQRB'))
            return SetStateLabel("Mask049");
        if (kind == 'TAAGibRibs' && master.sprite == GetSpriteIndex('GQRC'))
            return SetStateLabel("Mask050");
        if (kind == 'TAAGibFoot' && master.sprite == GetSpriteIndex('GQRD'))
            return SetStateLabel("Mask051");
        if (kind == 'TAAGibHand' && master.sprite == GetSpriteIndex('GQRE'))
            return SetStateLabel("Mask052");
        if (kind == 'TAAGibDome' && master.sprite == GetSpriteIndex('GQPA'))
            return SetStateLabel("Mask053");
        if (kind == 'TAAGibFist' && master.sprite == GetSpriteIndex('GQPB'))
            return SetStateLabel("Mask054");
        if (kind == 'TAAGibHoof' && master.sprite == GetSpriteIndex('GQPC'))
            return SetStateLabel("Mask055");
        if (kind == 'TAAGibPec' && master.sprite == GetSpriteIndex('GQPD'))
            return SetStateLabel("Mask056");
        if (kind == 'TAAGibTail' && master.sprite == GetSpriteIndex('GQPE'))
            return SetStateLabel("Mask057");
        if (kind == 'TAAGibHorn' && master.sprite == GetSpriteIndex('GQMA'))
            return SetStateLabel("Mask058");
        if (kind == 'TAAGibKnee' && master.sprite == GetSpriteIndex('GQMB'))
            return SetStateLabel("Mask059");
        if (kind == 'TAAGibPlate' && master.sprite == GetSpriteIndex('GQMC'))
            return SetStateLabel("Mask060");
        if (kind == 'TAAGibBoot' && master.sprite == GetSpriteIndex('GQMD'))
            return SetStateLabel("Mask061");
        if (kind == 'TAAGibGauntlet' && master.sprite == GetSpriteIndex('GQME'))
            return SetStateLabel("Mask062");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMWA'))
            return SetStateLabel("Mask063");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMWB'))
            return SetStateLabel("Mask064");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMDV'))
            return SetStateLabel("Mask065");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMVX'))
            return SetStateLabel("Mask066");
        if (kind == 'TAARammer' && master.sprite == GetSpriteIndex('RMUP'))
            return SetStateLabel("Mask067");
        return false;
    }

    States
    {
    Spawn: TNT1 A -1; Stop;
    Mask000: Z000 ABCDEFGHI -1; Stop;
    Mask001: Z001 ABCDEFGHI -1; Stop;
    Mask002: Z002 A -1; Stop;
    Mask003: Z003 ABCDEFGHI -1; Stop;
    Mask004: Z004 ABCDEFGHI -1; Stop;
    Mask005: Z005 ABCDEFGHI -1; Stop;
    Mask006: Z006 ABCD -1; Stop;
    Mask007: Z007 ABCDEFGHIJKLMNOP -1; Stop;
    Mask008: Z008 ABCDEFGH -1; Stop;
    Mask009: Z009 AB -1; Stop;
    Mask010: Z010 ABCDEFGH -1; Stop;
    Mask011: Z011 ABCDEF -1; Stop;
    Mask012: Z012 ABCDEFGHIJKLMNOPQRS -1; Stop;
    Mask013: Z013 ABCDEFGHIJKLMNOPQRS -1; Stop;
    Mask014: Z014 ABCDEFGHIJKL -1; Stop;
    Mask015: Z015 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    Mask016: Z016 ABCDEFGHI -1; Stop;
    Mask017: Z017 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    Mask018: Z018 ABCDEFGHIJKLMNOPQRSTUVWXY -1; Stop;
    Mask019: Z019 ABC -1; Stop;
    Mask020: Z020 ABCDEFGHIJKLMNOPQ -1; Stop;
    Mask021: Z021 ABCDEFGHIJKLMNOPQ -1; Stop;
    Mask022: Z022 ABCDEFGHIJKLMNOPQRSTU -1; Stop;
    Mask023: Z023 ABCDEFGHIJKLMNOPQR -1; Stop;
    Mask024: Z024 ABCDEFGHI -1; Stop;
    Mask025: Z025 ABCDEFGHIJKLMN -1; Stop;
    Mask026: Z026 ABCDEFG -1; Stop;
    Mask027: Z027 ABCDEFGHIJKLMNOPQR -1; Stop;
    Mask028: Z028 ABC -1; Stop;
    Mask029: Z029 ABCDEFGHIJKLMNOPQRSTUVWX -1; Stop;
    Mask030: Z030 ABCDEFGHI -1; Stop;
    Mask031: Z031 ABCDEFGHI -1; Stop;
    Mask032: Z032 ABCDEFGHI -1; Stop;
    Mask033: Z033 ABCDEFGHI -1; Stop;
    Mask034: Z034 ABCDEFGHI -1; Stop;
    Mask035: Z035 ABCDEFGHIJK -1; Stop;
    Mask036: Z036 ABCDEFGHIJK -1; Stop;
    Mask037: Z037 ABCDEFGHIJKL -1; Stop;
    Mask038: Z038 ABCDEFGHIJKLMNOPQRSTUVW -1; Stop;
    Mask039: Z039 ABCDEFGHIJKLMNOPQR -1; Stop;
    Mask040: Z040 ABCD -1; Stop;
    Mask041: Z041 ABCDEFGH -1; Stop;
    Mask042: Z042 AB -1; Stop;
    Mask043: Z043 ABCDEFGH -1; Stop;
    Mask044: Z044 ABCDE -1; Stop;
    Mask045: Z045 ABCDEFGHIJKLMNOP -1; Stop;
    Mask046: Z046 ABCDEFGHIJKLMNOP -1; Stop;
    Mask047: Z047 ABCDEFGHIJK -1; Stop;
    Mask048: Z048 ABCDEFGHIJK -1; Stop;
    Mask049: Z049 ABCDEFGHIJK -1; Stop;
    Mask050: Z050 ABCDEFGHIJK -1; Stop;
    Mask051: Z051 ABCDEFGHIJK -1; Stop;
    Mask052: Z052 ABCDEFGHIJK -1; Stop;
    Mask053: Z053 ABCDEFGHIJK -1; Stop;
    Mask054: Z054 ABCDEFGHIJK -1; Stop;
    Mask055: Z055 ABCDEFGHIJK -1; Stop;
    Mask056: Z056 ABCDEFGHIJK -1; Stop;
    Mask057: Z057 ABCDEFGHIJK -1; Stop;
    Mask058: Z058 ABCDEFGHIJK -1; Stop;
    Mask059: Z059 ABCDEFGHIJK -1; Stop;
    Mask060: Z060 ABCDEFGHIJK -1; Stop;
    Mask061: Z061 ABCDEFGHIJK -1; Stop;
    Mask062: Z062 ABCDEFGHIJK -1; Stop;
    Mask063: Z063 ABCDEFGHIJKLMNOP -1; Stop;
    Mask064: Z064 ABCDEFGHIJKLMNOP -1; Stop;
    Mask065: Z065 ABCDEFGHIJK -1; Stop;
    Mask066: Z066 ABCDEFGHIJK -1; Stop;
    Mask067: Z067 ABCDEFGHIJKLMNOPQRSTUV -1; Stop;
    }
}
