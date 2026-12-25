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
    MaskZ030: Z030 ABCDEFGHI -1; Stop;
    MaskZ031: Z031 ABCDEFGHI -1; Stop;
    MaskZ032: Z032 ABCDEFGHI -1; Stop;
    MaskZ033: Z033 ABCDEFGHI -1; Stop;
    MaskZ034: Z034 ABCDEFGHI -1; Stop;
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
    }
}
