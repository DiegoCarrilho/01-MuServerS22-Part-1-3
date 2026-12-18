//////////////////////////////////////////////////////////////////////
// PlayerSkin.h
// S22 Player Skin on Monsters, dump IGC_dump.dll (base 0x10CF0000):
// Object 0x10F91FA8, Init 0x10D49970 (S22 Setup #34).
// Confirmed against MuClient/unpacked_main.exe (ImageBase 0x00400000).
//////////////////////////////////////////////////////////////////////
#pragma once

#include <unordered_map>
#include <unordered_set>
#include <vector>

// Hook sites & helpers in unpacked_main.exe
#define MAIN_PLAYER_SKIN_CHANGE_CHAR_HOOK	0x0113622E
#define MAIN_PLAYER_SKIN_CHANGE_CHAR_RET	0x01136233	// dump 10EC0ACC

#define MAIN_PLAYER_SKIN_RENDER_EQUIP_CALL	0x01124C70
#define MAIN_PLAYER_SKIN_RENDER_EQUIP_ORIG	0x0115A4A6

#define MAIN_PLAYER_SKIN_POST_RENDER_HOOK	0x01133518
#define MAIN_PLAYER_SKIN_POST_RENDER_RET	0x0113351D	// dump 10EC0AD0

#define MAIN_PLAYER_SKIN_ANIM_SPEED_HOOK	0x011520C3
#define MAIN_PLAYER_SKIN_ANIM_SPEED_RET		0x011520C9	// dump 10EC0AC4

#define MAIN_PLAYER_SKIN_MODEL_PLAYER		0x0A94		// 2708 (MODEL_PLAYER)
#define MAIN_PLAYER_SKIN_MODEL_ITEM			0x0AE9		// 2793 (MODEL_ITEM)

struct PLAYER_SKIN_EQUIP
{
	WORD wItem[3];
	BYTE btLevel[3];
	BYTE btExc[3];
	BYTE btSet[3];
	bool bLogged;
};

struct PLAYER_SKIN_LINKS
{
	int iBone[3];
	float fMatrix[3][3][4];
};

class CPlayerSkin
{
public:
	void Init();	// dump 10D49970
	void SetMonsters(const std::unordered_set<int>& setMonsters);	// dump 10D4A680
	bool IsPlayerSkin(const BYTE* lpChar) const;	// dump 10D499D0
	void DecodeEquipment(BYTE* lpChar, const BYTE* lpCharSet);	// dump 10D496F0
	void RenderEquipment(BYTE* lpChar, BYTE* lpObj, int iFlag);	// dump 10D4A110
	static void Log(const char* lpszFmt, ...);	// dump 10D4A030

private:
	const PLAYER_SKIN_LINKS& ResolveModelLinks(int iModel);	// dump 10D49A50
	static BYTE* GetPartSlot(BYTE* lpChar, int iSlot);	// dump 10D4A0E0

	std::unordered_set<int> m_setMonsters;
	std::unordered_map<BYTE*, PLAYER_SKIN_EQUIP> m_mapEquip;
	std::unordered_map<int, PLAYER_SKIN_LINKS> m_mapLinks;
	std::vector<float> m_vtBoneBuffer;
};

extern CPlayerSkin gPlayerSkin;
