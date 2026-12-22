// Directional Swarmer atlas (tools/rammer_shadows.py)
class TAASwarmerAtlasShade : TAAAtlasShade
{
    override double AtlasExtent() { return 1.0; }
    override class<Actor> AtlasPeerClass() { return "TAASwarmerAtlasShade"; }
    override int ShaderPoseIndex()
    {
        if (master.sprite == GetSpriteIndex('S3DI')) {
            switch (master.frame) {
                case 0: return 0;
                case 1: return 1;
                case 2: return 2;
                case 3: return 3;
            }
        }
        if (master.sprite == GetSpriteIndex('S3DW')) {
            switch (master.frame) {
                case 0: return 4;
                case 1: return 5;
                case 2: return 6;
                case 3: return 7;
                case 4: return 8;
                case 5: return 9;
                case 6: return 10;
                case 7: return 11;
                case 8: return 12;
                case 9: return 13;
                case 10: return 14;
                case 11: return 15;
                case 12: return 16;
                case 13: return 17;
                case 14: return 18;
                case 15: return 19;
            }
        }
        if (master.sprite == GetSpriteIndex('S3DA')) {
            switch (master.frame) {
                case 0: return 20;
                case 1: return 21;
                case 2: return 22;
                case 3: return 23;
                case 4: return 24;
                case 5: return 25;
                case 6: return 26;
                case 7: return 27;
            }
        }
        if (master.sprite == GetSpriteIndex('S3DP')) {
            switch (master.frame) {
                case 0: return 28;
                case 1: return 29;
            }
        }
        if (master.sprite == GetSpriteIndex('S3DD')) {
            switch (master.frame) {
                case 0: return 30;
                case 1: return 31;
                case 2: return 32;
                case 3: return 33;
                case 4: return 34;
                case 5: return 35;
                case 6: return 36;
                case 7: return 37;
            }
        }
        return -1;
    }

    override bool SelectShaderPage(int page)
    {
        switch (page) {
            case 0: return SetStateLabel("ShaderPage0");
            case 1: return SetStateLabel("ShaderPage1");
            case 2: return SetStateLabel("ShaderPage2");
            case 3: return SetStateLabel("ShaderPage3");
            case 4: return SetStateLabel("ShaderPage4");
        }
        return false;
    }
    States
    {
    ShaderPage0: K000 AB -1; Stop;
    ShaderPage1: K001 AB -1; Stop;
    ShaderPage2: K002 AB -1; Stop;
    ShaderPage3: K003 AB -1; Stop;
    ShaderPage4: K004 AB -1; Stop;
    }
}
