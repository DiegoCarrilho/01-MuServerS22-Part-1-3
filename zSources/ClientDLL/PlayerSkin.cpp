//////////////////////////////////////////////////////////////////////
// PlayerSkin.cpp
// S22 Part 1-3 SkinShop custom player-skin models (.xdc),
// dump IGC_dump.dll 22.13.0+13 (base 0x12590000):
// Init 0x125F0190, Load 0x125F01C0, ParseModel 0x125F0D90,
// Hook 0x125F0110, Render 0x125F19A0.
// Confirmed against MuClient/unpacked_main.exe 1.21.25.0.
//////////////////////////////////////////////////////////////////////
#include "stdafx.h"
#include "PlayerSkin.h"
#include "HookManager.h"
#include "MuCrypto.h"
#include "..\Library\Pugixml\src\pugixml.hpp"
#include <cstdio>
#include <cstring>
#include <vector>

CPlayerSkin gPlayerSkin;	// dump 12A16220

static DWORD g_dwSkinShopRenderDone = MAIN_SKINSHOP_RENDER_DONE;	// dump 12967868
static DWORD g_dwSkinShopRenderNext = MAIN_SKINSHOP_RENDER_NEXT;	// dump 1296786C

static BYTE* g_lpSkinChar = NULL;		// dump 12A16284
static BYTE* g_lpSkinObj = NULL;		// dump 12A16288
static BYTE* g_lpSkinArg3 = NULL;		// dump 12A1628C
static DWORD g_dwSkinArg4 = 0;			// dump 12A16290

typedef void(__cdecl* tRenderSkinModel)(
	BYTE* lpObj,
	DWORD dwModelType,
	DWORD dwZero1,
	BYTE* lpExtraVec,
	float fScale,
	DWORD dwZ0,
	DWORD dwZ1,
	DWORD dwZ2,
	DWORD dwZ3,
	DWORD dwZ4,
	BYTE* lpArg3,
	DWORD dwArg4,
	int iTwo,
	int iMinusOne1,
	int iMinusOne2,
	DWORD dwZero2);

// dump 125F0110 (jmp at 0x01148A3C)
static void __declspec(naked) SkinShopRenderHook()
{
	__asm
	{
		MOV EAX, DWORD PTR SS:[EBP + 0x08];
		MOV g_lpSkinChar, EAX;
		MOV EAX, DWORD PTR SS:[EBP + 0x0C];
		MOV g_lpSkinObj, EAX;
		MOV EAX, DWORD PTR SS:[EBP + 0x10];
		MOV g_lpSkinArg3, EAX;
		MOV EAX, DWORD PTR SS:[EBP - 0x8B1];
		MOV g_dwSkinArg4, EAX;
		PUSH g_lpSkinArg3;
		PUSH g_dwSkinArg4;
		PUSH g_lpSkinObj;
		PUSH g_lpSkinChar;
		LEA ECX, gPlayerSkin;
		CALL CPlayerSkin::RenderSkinModel;
		MOVZX ECX, AL;
		TEST ECX, ECX;
		JE NOT_HANDLED;
		JMP DWORD PTR DS:[g_dwSkinShopRenderDone];
	NOT_HANDLED:
		MOV EAX, DWORD PTR SS:[EBP + 0x08];
		MOVZX EAX, BYTE PTR DS:[EAX + 0x0E];
		TEST EAX, EAX;
		JE CONTINUE_VANILLA;
		JMP DWORD PTR DS:[g_dwSkinShopRenderDone];
	CONTINUE_VANILLA:
		JMP DWORD PTR DS:[g_dwSkinShopRenderNext];
	}
}

static bool IsRelativeClientPath(const std::string& strPath)
{
	if (strPath.empty())
	{
		return false;
	}

	if (strPath[0] == '\\' || strPath[0] == '/')
	{
		return false;
	}

	if (strPath.find(':') != std::string::npos)
	{
		return false;
	}

	if (strPath.find("..\\") != std::string::npos || strPath.find("../") != std::string::npos)
	{
		return false;
	}

	return true;
}

static bool SkinFileExists(const std::string& strPath)
{
	DWORD dwAttr = GetFileAttributesA(strPath.c_str());
	return (dwAttr != INVALID_FILE_ATTRIBUTES && (dwAttr & FILE_ATTRIBUTE_DIRECTORY) == 0);
}

// dump 125F0D90
bool CPlayerSkin::ParseSkinModel(const void* lpXmlNode, SKINSHOP_MODEL_INFO& OutInfo, std::string& strError)
{
	const pugi::xml_node& SkinNode = *static_cast<const pugi::xml_node*>(lpXmlNode);
	pugi::xml_node ModelNode = SkinNode.child("Model");

	if (!ModelNode)
	{
		return false;
	}

	OutInfo.iMonster = SkinNode.attribute("Monster").as_int(0);
	OutInfo.iPlayer = SkinNode.attribute("Player").as_int(0);
	OutInfo.fScale = ModelNode.attribute("Scale").as_float(1.0f);
	OutInfo.iHiddenMesh = ModelNode.attribute("HiddenMesh").as_int(-1);
	OutInfo.iBlendMesh = ModelNode.attribute("BlendMesh").as_int(-1);
	OutInfo.fAnimSpeed = ModelNode.attribute("AnimSpeed").as_float(0.25f);
	OutInfo.strPath = ModelNode.attribute("Path").as_string("");
	OutInfo.strFile = ModelNode.attribute("File").as_string("");

	if (OutInfo.iMonster < SKINSHOP_MIN_MONSTER || OutInfo.iMonster > SKINSHOP_MAX_MONSTER)
	{
		char szBuf[128];
		sprintf_s(szBuf, "Monster of a skin with a Model must be %d-%d", SKINSHOP_MIN_MONSTER, SKINSHOP_MAX_MONSTER);
		strError = szBuf;
		return false;
	}

	if (OutInfo.strFile.empty() || OutInfo.strFile.length() > SKINSHOP_MAX_FILE_LEN ||
		OutInfo.strFile.find_first_of("\\/:") != std::string::npos)
	{
		char szBuf[128];
		sprintf_s(szBuf, "Model File must be a file name without .bmd, up to %d characters", SKINSHOP_MAX_FILE_LEN);
		strError = szBuf;
		return false;
	}

	if (!IsRelativeClientPath(OutInfo.strPath))
	{
		strError = "Model Path must be relative to the client folder";
		return false;
	}

	char cLast = OutInfo.strPath.back();
	std::string strNormPath = OutInfo.strPath;
	if (cLast != '\\' && cLast != '/')
	{
		strNormPath += '\\';
	}

	std::string strRelBmd = strNormPath + OutInfo.strFile + ".bmd";
	if (strRelBmd.length() > SKINSHOP_MAX_PATH_LEN)
	{
		char szBuf[128];
		sprintf_s(szBuf, "Model Path + File + .bmd must be at most %d characters", SKINSHOP_MAX_PATH_LEN);
		strError = szBuf;
		return false;
	}

	if (!SkinFileExists(strRelBmd) && !SkinFileExists(std::string("Data\\") + strRelBmd))
	{
		strError = strRelBmd + " not found";
		return false;
	}

	OutInfo.strPath = strNormPath;
	OutInfo.strFullPath = strRelBmd;
	return true;
}

// dump 125F01C0
bool CPlayerSkin::Load()
{
	this->m_mapModels.clear();
	this->m_bHasPlayerModel = false;

	std::vector<BYTE> vtData;
	if (!ReadEncryptedFile(std::string(SKINSHOP_FILE), vtData))
	{
		return false;
	}

	pugi::xml_document Doc;
	pugi::xml_parse_result Res = Doc.load_buffer(vtData.data(), vtData.size(), pugi::parse_default);
	if (!Res)
	{
		return false;
	}

	std::string strErrors;
	pugi::xml_node SkinNode = Doc.child("SkinShop").child("Skins").child("Skin");

	for (; SkinNode; SkinNode = SkinNode.next_sibling("Skin"))
	{
		if (!SkinNode.child("Model"))
		{
			continue;
		}

		SKINSHOP_MODEL_INFO Info{};
		std::string strError;
		int iSkinID = SkinNode.attribute("ID").as_int(0);

		if (!this->ParseSkinModel(&SkinNode, Info, strError))
		{
			char szLine[256];
			sprintf_s(szLine, "Skin %d: %s\n", iSkinID, strError.c_str());
			strErrors += szLine;
			continue;
		}

		if (this->m_mapModels.find(Info.iMonster) != this->m_mapModels.end())
		{
			char szLine[256];
			sprintf_s(szLine, "Skin %d: Monster %d already has a Model in another skin\n", iSkinID, Info.iMonster);
			strErrors += szLine;
			continue;
		}

		if (Info.iPlayer == 1)
		{
			this->m_bHasPlayerModel = true;
		}

		this->m_mapModels.insert(std::make_pair(Info.iMonster, Info));
	}

	if (!strErrors.empty())
	{
		MessageBoxA(NULL, strErrors.c_str(), "SkinShop.xdc", MB_ICONERROR);
	}

	return true;
}

// dump 125F19A0
bool CPlayerSkin::RenderSkinModel(BYTE* lpChar, BYTE* lpObj, BYTE* lpArg3, DWORD dwArg4)
{
	if (lpChar == NULL || lpObj == NULL)
	{
		return false;
	}

	if (*reinterpret_cast<DWORD*>(lpObj + 0x5C) != SKINSHOP_MODEL_PLAYER_TYPE ||
		*reinterpret_cast<BYTE*>(lpObj + 0x3B) != 1)
	{
		return false;
	}

	DWORD dwModelType = *reinterpret_cast<DWORD*>(lpObj + 0x60);
	std::unordered_map<int, SKINSHOP_MODEL_INFO>::const_iterator it = this->m_mapModels.find(static_cast<int>(dwModelType));

	if (it == this->m_mapModels.end())
	{
		return false;
	}

	float fScale = *reinterpret_cast<float*>(lpObj + 0xDC);
	tRenderSkinModel fnRender = reinterpret_cast<tRenderSkinModel>(MAIN_SKINSHOP_RENDER_MODEL);

	fnRender(
		lpObj,
		dwModelType,
		0,
		lpChar + 0x1C0,
		fScale,
		0, 0, 0, 0, 0,
		lpArg3,
		dwArg4,
		2, -1, -1, 0);

	return true;
}

// dump 125F0190 (S22 Part 1-3 Setup #32)
void CPlayerSkin::Init()
{
	if (this->Load() && this->m_bHasPlayerModel)
	{
		SetOp(MAIN_SKINSHOP_RENDER_HOOK, ASM_JMP, reinterpret_cast<DWORD>(&SkinShopRenderHook));
	}
}
