// Directional Prism atlas (tools/rammer_shadows.py)
class TAAPrismAtlasShade : TAAAtlasShade
{
    override double AtlasExtent() { return 1.0; }
    override class<Actor> AtlasPeerClass() { return "TAAPrismAtlasShade"; }
    override int ShaderPoseIndex()
    {
        if (master.sprite == GetSpriteIndex('PRID')) {
            switch (master.frame) {
                case 0: return 0;
                case 1: return 1;
                case 2: return 2;
                case 3: return 3;
                case 4: return 4;
                case 5: return 5;
                case 6: return 6;
                case 7: return 7;
                case 8: return 8;
                case 9: return 9;
                case 10: return 10;
            }
        }
        if (master.sprite == GetSpriteIndex('PRWK')) {
            switch (master.frame) {
                case 0: return 11;
                case 1: return 12;
                case 2: return 13;
                case 3: return 14;
                case 4: return 15;
                case 5: return 16;
                case 6: return 17;
                case 7: return 18;
                case 8: return 19;
                case 9: return 20;
                case 10: return 21;
            }
        }
        if (master.sprite == GetSpriteIndex('PRPN')) {
            switch (master.frame) {
                case 0: return 22;
                case 1: return 23;
                case 2: return 24;
                case 3: return 25;
                case 4: return 26;
                case 5: return 27;
                case 6: return 28;
                case 7: return 29;
                case 8: return 30;
                case 9: return 31;
                case 10: return 32;
                case 11: return 33;
            }
        }
        if (master.sprite == GetSpriteIndex('PRCS')) {
            switch (master.frame) {
                case 0: return 34;
                case 1: return 35;
                case 2: return 36;
                case 3: return 37;
                case 4: return 38;
                case 5: return 39;
                case 6: return 40;
                case 7: return 41;
                case 8: return 42;
                case 9: return 43;
                case 10: return 44;
                case 11: return 45;
                case 12: return 56;
                case 13: return 55;
                case 14: return 46;
                case 15: return 47;
                case 16: return 48;
                case 17: return 49;
                case 18: return 50;
                case 19: return 51;
                case 20: return 52;
                case 21: return 53;
                case 22: return 54;
            }
        }
        if (master.sprite == GetSpriteIndex('PRDY')) {
            switch (master.frame) {
                case 0: return 57;
                case 1: return 58;
                case 2: return 59;
                case 3: return 60;
                case 4: return 61;
                case 5: return 62;
                case 6: return 63;
                case 7: return 64;
                case 8: return 65;
                case 9: return 66;
                case 10: return 67;
                case 11: return 68;
                case 12: return 69;
                case 13: return 70;
                case 14: return 71;
                case 15: return 72;
                case 16: return 73;
                case 17: return 74;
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
            case 5: return SetStateLabel("ShaderPage5");
            case 6: return SetStateLabel("ShaderPage6");
            case 7: return SetStateLabel("ShaderPage7");
            case 8: return SetStateLabel("ShaderPage8");
        }
        return false;
    }
    States
    {
    ShaderPage0: J000 AB -1; Stop;
    ShaderPage1: J001 AB -1; Stop;
    ShaderPage2: J002 AB -1; Stop;
    ShaderPage3: J003 AB -1; Stop;
    ShaderPage4: J004 AB -1; Stop;
    ShaderPage5: J005 AB -1; Stop;
    ShaderPage6: J006 AB -1; Stop;
    ShaderPage7: J007 AB -1; Stop;
    ShaderPage8: J008 AB -1; Stop;
    }
}
