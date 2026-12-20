//////////////////////////////////////////////////////////////////////
// PlayerSkin.h
// S22 Part 1-3 SkinShop custom player-skin models (.xdc),
// dump IGC_dump.dll 22.13.0+13 (base 0x12590000):
// Object 0x12A16220, Init 0x125F0190 (S22 Part 1-3 Setup #32),
// Load 0x125F01C0, ParseModel 0x125F0D90, Hook 0x125F0110, Render 0x125F19A0.
// Confirmed against MuClient/unpacked_main.exe 1.21.25.0 (ImageBase 0x00400000).
//////////////////////////////////////////////////////////////////////
#pragma once

#include <string>
#include <unordered_map>

// Hook site & helper in unpacked_main.exe 1.21.25.0
#define MAIN_SKINSHOP_RENDER_HOOK	0x01148B89	// 15 bytes -> jmp SkinShopRenderHook
#define MAIN_SKINSHOP_RENDER_DONE	0x01149739	// dump 12967868: skip vanilla render
#define MAIN_SKINSHOP_RENDER_NEXT	0x01148B98	// dump 1296786C: continue vanilla render
#define MAIN_SKINSHOP_RENDER_MODEL	0x015F2F08	// cdecl 16 args (dump 125F1A12)

#define SKINSHOP_FILE				".\\Data\\Local\\SkinShop.xdc"
#define SKINSHOP_MIN_MONSTER		995
#define SKINSHOP_MAX_MONSTER		2499
#define SKINSHOP_MAX_FILE_LEN		47
#define SKINSHOP_MAX_PATH_LEN		63
#define SKINSHOP_MODEL_PLAYER_TYPE	0x0A96		// 2710

struct SKINSHOP_MODEL_INFO
{
	int iMonster;
	int iPlayer;
	float fScale;
	int iHiddenMesh;
	int iBlendMesh;
	float fAnimSpeed;
	std::string strPath;
	std::string strFile;
	std::string strFullPath;
};

class CPlayerSkin
{
public:
	void Init();	// dump 125F0190
	bool Load();	// dump 125F01C0
	bool RenderSkinModel(BYTE* lpChar, BYTE* lpObj, BYTE* lpArg3, DWORD dwArg4);	// dump 125F19A0

private:
	bool ParseSkinModel(const void* lpXmlNode, SKINSHOP_MODEL_INFO& OutInfo, std::string& strError);	// dump 125F0D90

	std::unordered_map<int, SKINSHOP_MODEL_INFO> m_mapModels;
	bool m_bHasPlayerModel = false;
};

extern CPlayerSkin gPlayerSkin;
