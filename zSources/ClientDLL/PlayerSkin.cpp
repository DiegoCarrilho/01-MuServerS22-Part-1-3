//////////////////////////////////////////////////////////////////////
// PlayerSkin.cpp
// S22 Player Skin on Monsters, dump IGC_dump.dll (base 0x10CF0000):
// Object 0x10F91FA8, Setup call #34 (0x10D49970),
// confirmed against MuClient/unpacked_main.exe.
//////////////////////////////////////////////////////////////////////
#include "stdafx.h"
#include "PlayerSkin.h"
#include "HookManager.h"
#include <cstdarg>
#include <cstdio>
#include <cstring>

CPlayerSkin gPlayerSkin;	// dump 10F91FA8

static DWORD g_dwAnimSpeedRet = MAIN_PLAYER_SKIN_ANIM_SPEED_RET;			// dump 10EC0AC4
static DWORD g_dwChangeCharExtRet = MAIN_PLAYER_SKIN_CHANGE_CHAR_RET;		// dump 10EC0ACC
static DWORD g_dwPostRenderRet = MAIN_PLAYER_SKIN_POST_RENDER_RET;			// dump 10EC0AD0
static BYTE* g_lpLastRenderedChar = NULL;									// dump 10F92014

typedef void* (__cdecl* tGetMainMgr)();
typedef BYTE* (__thiscall* tFindCharByKey)(void*, int);
typedef BYTE* (__thiscall* tGetModel)(void*, int);
typedef BYTE(__cdecl* tDecodeItemLevel)(int);
typedef void(__cdecl* tDecodeWingCharSet)(const BYTE*, BYTE*);
typedef void(__cdecl* tRenderPartObject)(float, float, float, BYTE*, BYTE*, int, int, int, int, int, int, int);
typedef bool(__cdecl* tOrigRenderEquip)(BYTE*, BYTE*, int);

// dump 10D4A030
void CPlayerSkin::Log(const char* lpszFmt, ...)
{
	FILE* fp = NULL;

	if (fopen_s(&fp, "PlayerSkin.log", "a") == 0 && fp != NULL)
	{
		va_list args;
		va_start(args, lpszFmt);
		vfprintf(fp, lpszFmt, args);
		va_end(args);
		fputc('\n', fp);
		fclose(fp);
	}
}

// dump 10D4A080 (prologue of 0x011520C3, jmp to 0x011520C9)
static float __declspec(naked) __cdecl CallOrigCalcAnimSpeed(BYTE* lpChar)
{
	__asm
	{
		PUSH EBP;
		MOV EBP, ESP;
		SUB ESP, 0x1C;
		JMP DWORD PTR DS:[g_dwAnimSpeedRet];
	}
}

// dump 10D49690 (hook at 0x011520C3)
static float __cdecl CalcAttackSpeedHook(BYTE* lpChar)
{
	if (lpChar != NULL && lpChar[0x0E] != 0 && lpChar[0x3297] == 1)
	{
		DWORD* lpModel = reinterpret_cast<DWORD*>(lpChar + 0x32B8);

		if (*lpModel != MAIN_PLAYER_SKIN_MODEL_PLAYER)
		{
			DWORD dwOrig = *lpModel;
			*lpModel = MAIN_PLAYER_SKIN_MODEL_PLAYER;
			float fSpeed = CallOrigCalcAnimSpeed(lpChar);
			*lpModel = dwOrig;
			return fSpeed;
		}
	}

	return CallOrigCalcAnimSpeed(lpChar);
}

// dump 10D4A090
static bool __cdecl OnChangeCharacterExt(int iKey, BYTE* lpCharSet, BYTE* lpChar, int iArg4)
{
	(void)iArg4;

	if (lpChar == NULL)
	{
		void* lpMgr = reinterpret_cast<tGetMainMgr>(0x0069BD81)();
		lpChar = reinterpret_cast<tFindCharByKey>(0x006DF2A0)(lpMgr, iKey);
	}

	if (lpCharSet != NULL && gPlayerSkin.IsPlayerSkin(lpChar))
	{
		gPlayerSkin.DecodeEquipment(lpChar, lpCharSet);
		return true;
	}

	return false;
}

// dump 10D498C0 (hook at 0x0113622E)
static void __declspec(naked) ChangeCharacterExtHook()
{
	__asm
	{
		PUSH DWORD PTR SS:[ESP + 0x10];
		PUSH DWORD PTR SS:[ESP + 0x10];
		PUSH DWORD PTR SS:[ESP + 0x10];
		PUSH DWORD PTR SS:[ESP + 0x10];
		CALL OnChangeCharacterExt;
		ADD ESP, 0x10;
		TEST AL, AL;
		JNE Done;
		PUSH EBP;
		MOV EBP, ESP;
		PUSH 0xFFFFFFFF;
		JMP DWORD PTR DS:[g_dwChangeCharExtRet];
	Done:
		RET;
	}
}

// dump 10D4A640 (hook call at 0x01124C70)
static bool __cdecl RenderEquipCallHook(BYTE* lpChar, BYTE* lpObj, int iFlag)
{
	if (gPlayerSkin.IsPlayerSkin(lpChar))
	{
		gPlayerSkin.RenderEquipment(lpChar, lpObj, iFlag);
		g_lpLastRenderedChar = lpChar;
		return true;
	}

	return reinterpret_cast<tOrigRenderEquip>(MAIN_PLAYER_SKIN_RENDER_EQUIP_ORIG)(lpChar, lpObj, iFlag);
}

static void __cdecl OnPostMonsterRender(BYTE* lpChar, BYTE* lpObj, int iFlag)
{
	if (g_lpLastRenderedChar == lpChar)
	{
		g_lpLastRenderedChar = NULL;
		return;
	}

	if (gPlayerSkin.IsPlayerSkin(lpChar))
	{
		gPlayerSkin.RenderEquipment(lpChar, lpObj, iFlag);
	}
}

// dump 10D498F0 (hook at 0x01133518)
static void __declspec(naked) PostMonsterRenderHook()
{
	__asm
	{
		MOVZX EAX, BYTE PTR SS:[EBP - 0x989];
		PUSH EAX;
		PUSH DWORD PTR SS:[EBP + 0x0C];
		PUSH DWORD PTR SS:[EBP + 0x08];
		CALL OnPostMonsterRender;
		ADD ESP, 0x0C;
		MOV ECX, 0x020913A0;
		JMP DWORD PTR DS:[g_dwPostRenderRet];
	}
}

// dump 10D49970
void CPlayerSkin::Init()
{
	SetOp(MAIN_PLAYER_SKIN_CHANGE_CHAR_HOOK, ASM_JMP, reinterpret_cast<DWORD>(&ChangeCharacterExtHook));
	SetOp(MAIN_PLAYER_SKIN_RENDER_EQUIP_CALL, ASM_CALL, reinterpret_cast<DWORD>(&RenderEquipCallHook));
	SetOp(MAIN_PLAYER_SKIN_POST_RENDER_HOOK, ASM_JMP, reinterpret_cast<DWORD>(&PostMonsterRenderHook));
	SetOp(MAIN_PLAYER_SKIN_ANIM_SPEED_HOOK, ASM_JMP, reinterpret_cast<DWORD>(&CalcAttackSpeedHook));
}

// dump 10D4A680
void CPlayerSkin::SetMonsters(const std::unordered_set<int>& setMonsters)
{
	this->m_setMonsters = setMonsters;
	Log("SetPlayerSkins: %d monsters", static_cast<int>(this->m_setMonsters.size()));
}

// dump 10D499D0
bool CPlayerSkin::IsPlayerSkin(const BYTE* lpChar) const
{
	if (lpChar == NULL || lpChar[0x0E] == 0 || lpChar[0x3297] != 1)
	{
		return false;
	}

	if (*reinterpret_cast<const DWORD*>(lpChar + 0x32B8) == MAIN_PLAYER_SKIN_MODEL_PLAYER)
	{
		return false;
	}

	int iMonster = static_cast<int>(*reinterpret_cast<const short*>(lpChar + 0x14E));
	return this->m_setMonsters.count(iMonster) != 0;
}

// dump 10D496F0
void CPlayerSkin::DecodeEquipment(BYTE* lpChar, const BYTE* lpCharSet)
{
	PLAYER_SKIN_EQUIP& equip = this->m_mapEquip[lpChar];
	equip.bLogged = false;

	DWORD dwLevelBits = (static_cast<DWORD>(lpCharSet[5]) << 16)
		| (static_cast<DWORD>(lpCharSet[6]) << 8)
		| static_cast<DWORD>(lpCharSet[7]);

	int iIdx[2] =
	{
		((lpCharSet[0x0B] & 0xF0) << 4) | lpCharSet[0],
		((lpCharSet[0x0C] & 0xF0) << 4) | lpCharSet[1],
	};

	for (int i = 0; i < 2; ++i)
	{
		equip.wItem[i] = (iIdx[i] == 0x0FFF) ? 0xFFFF : static_cast<WORD>(iIdx[i] + MAIN_PLAYER_SKIN_MODEL_ITEM);
		equip.btLevel[i] = reinterpret_cast<tDecodeItemLevel>(0x0115204F)(static_cast<int>((dwLevelBits >> (i * 3)) & 7));
		equip.btExc[i] = (lpCharSet[9] >> (2 - i)) & 1;
		equip.btSet[i] = (lpCharSet[10] >> (2 - i)) & 1;
	}

	// Decode wing slot temporarily using lpChar+0x21AC, then restore original bytes
	WORD wSaveWing = *reinterpret_cast<WORD*>(lpChar + 0x21AC);
	BYTE btSaveWingLevel = lpChar[0x21AE];
	BYTE btSaveWingExc = lpChar[0x21AF];
	BYTE btSaveWingSet = lpChar[0x21B0];

	reinterpret_cast<tDecodeWingCharSet>(0x01137373)(lpCharSet, lpChar);

	equip.wItem[2] = *reinterpret_cast<WORD*>(lpChar + 0x21AC);
	equip.btLevel[2] = lpChar[0x21AE];
	equip.btExc[2] = lpChar[0x21AF];
	equip.btSet[2] = lpChar[0x21B0];

	*reinterpret_cast<WORD*>(lpChar + 0x21AC) = wSaveWing;
	lpChar[0x21AE] = btSaveWingLevel;
	lpChar[0x21AF] = btSaveWingExc;
	lpChar[0x21B0] = btSaveWingSet;

	Log("Decode: monster %d model %d right %d left %d wing %d",
		static_cast<int>(*reinterpret_cast<const short*>(lpChar + 0x14E)),
		static_cast<int>(*reinterpret_cast<const DWORD*>(lpChar + 0x32B8)),
		static_cast<int>(equip.wItem[0]),
		static_cast<int>(equip.wItem[1]),
		static_cast<int>(equip.wItem[2]));
}

// dump 10D49A50
const PLAYER_SKIN_LINKS& CPlayerSkin::ResolveModelLinks(int iModel)
{
	static const PLAYER_SKIN_LINKS s_EmptyLinks =
	{
		{ -1, -1, -1 },
		{
			{ { 1.0f, 0.0f, 0.0f, 0.0f }, { 0.0f, 1.0f, 0.0f, 0.0f }, { 0.0f, 0.0f, 1.0f, 0.0f } },
			{ { 1.0f, 0.0f, 0.0f, 0.0f }, { 0.0f, 1.0f, 0.0f, 0.0f }, { 0.0f, 0.0f, 1.0f, 0.0f } },
			{ { 1.0f, 0.0f, 0.0f, 0.0f }, { 0.0f, 1.0f, 0.0f, 0.0f }, { 0.0f, 0.0f, 1.0f, 0.0f } },
		}
	};

	std::unordered_map<int, PLAYER_SKIN_LINKS>::const_iterator it = this->m_mapLinks.find(iModel);
	if (it != this->m_mapLinks.end())
	{
		return it->second;
	}

	void* lpModelMgr = reinterpret_cast<tGetMainMgr>(0x006A37D2)();
	BYTE* lpModel = reinterpret_cast<tGetModel>(0x00C2E987)(lpModelMgr, iModel);
	BYTE* lpPlayer = reinterpret_cast<tGetModel>(0x00C2E987)(lpModelMgr, MAIN_PLAYER_SKIN_MODEL_PLAYER);

	if (lpModel == NULL
		|| *reinterpret_cast<BYTE**>(lpModel + 0x2C) == NULL
		|| *reinterpret_cast<short*>(lpModel + 0x22) <= 0
		|| lpPlayer == NULL
		|| *reinterpret_cast<BYTE**>(lpPlayer + 0x2C) == NULL)
	{
		int iModelBones = (lpModel != NULL) ? static_cast<int>(*reinterpret_cast<short*>(lpModel + 0x22)) : -1;
		Log("Links: model %d not ready (model %p bones %d, player %p)", iModel, lpModel, iModelBones, lpPlayer);
		return s_EmptyLinks;
	}

	PLAYER_SKIN_LINKS& links = this->m_mapLinks[iModel];
	links = s_EmptyLinks;

	int iModelBones = static_cast<int>(*reinterpret_cast<short*>(lpModel + 0x22));
	BYTE* lpModelBones = *reinterpret_cast<BYTE**>(lpModel + 0x2C);
	int iPlayerBones = static_cast<int>(*reinterpret_cast<short*>(lpPlayer + 0x22));
	BYTE* lpPlayerBones = *reinterpret_cast<BYTE**>(lpPlayer + 0x2C);
	BYTE* lpActions = *reinterpret_cast<BYTE**>(lpPlayer + 0x30);
	bool bHasAction0 = (*reinterpret_cast<short*>(lpPlayer + 0x26) > 0
		&& lpActions != NULL
		&& *reinterpret_cast<short*>(lpActions + 8) > 0);

	static const int kPlayerLinkBones[3] = { 0x21, 0x2A, 0x2F };
	const size_t kBoneStride = 0x8C;

	for (int i = 0; i < 3; ++i)
	{
		int iLinkBone = kPlayerLinkBones[i];
		if (iLinkBone >= iPlayerBones)
		{
			Log("Links: player link bone %d out of %d", iLinkBone, iPlayerBones);
			continue;
		}

		BYTE* lpLinkBone = lpPlayerBones + static_cast<size_t>(iLinkBone) * kBoneStride;
		BYTE btDummy = lpLinkBone[0x22];
		short sParent = *reinterpret_cast<short*>(lpLinkBone + 0x20);

		if (btDummy != 0 || sParent < 0 || sParent >= iPlayerBones)
		{
			Log("Links: player link bone %d dummy %d parent %d", iLinkBone, static_cast<int>(btDummy), static_cast<int>(sParent));
			continue;
		}

		const char* lpszParentName = reinterpret_cast<const char*>(lpPlayerBones + static_cast<size_t>(sParent) * kBoneStride);
		const char* lpszParentSpace = strchr(lpszParentName, ' ');
		int iMatched = -1;

		for (int iPass = 0; iPass < 2 && iMatched < 0; ++iPass)
		{
			if (iPass == 1 && lpszParentSpace == NULL)
			{
				break;
			}

			for (int b = 0; b < iModelBones; ++b)
			{
				BYTE* lpBone = lpModelBones + static_cast<size_t>(b) * kBoneStride;
				if (lpBone[0x22] != 0)
				{
					continue;
				}

				const char* lpszBoneName = reinterpret_cast<const char*>(lpBone);
				if (iPass == 0)
				{
					if (strcmp(lpszBoneName, lpszParentName) == 0)
					{
						iMatched = b;
						break;
					}
				}
				else
				{
					const char* lpszBoneSpace = strchr(lpszBoneName, ' ');
					if (lpszBoneSpace != NULL && strcmp(lpszBoneSpace, lpszParentSpace) == 0)
					{
						iMatched = b;
						break;
					}
				}
			}
		}

		links.iBone[i] = iMatched;

		if (iMatched >= 0 && bHasAction0)
		{
			BYTE* lpBoneMat = *reinterpret_cast<BYTE**>(lpLinkBone + 0x24);
			if (lpBoneMat != NULL)
			{
				const float* lpPos = *reinterpret_cast<const float**>(lpBoneMat + 0x00);
				const float* lpQuat = *reinterpret_cast<const float**>(lpBoneMat + 0x08);
				if (lpPos != NULL && lpQuat != NULL)
				{
					double x = lpQuat[0];
					double y = lpQuat[1];
					double z = lpQuat[2];
					double w = lpQuat[3];

					links.fMatrix[i][0][0] = static_cast<float>(1.0 - 2.0 * (y * y + z * z));
					links.fMatrix[i][0][1] = static_cast<float>(2.0 * (x * y - z * w));
					links.fMatrix[i][0][2] = static_cast<float>(2.0 * (x * z + y * w));
					links.fMatrix[i][0][3] = lpPos[0];

					links.fMatrix[i][1][0] = static_cast<float>(2.0 * (x * y + z * w));
					links.fMatrix[i][1][1] = static_cast<float>(1.0 - 2.0 * (x * x + z * z));
					links.fMatrix[i][1][2] = static_cast<float>(2.0 * (y * z - x * w));
					links.fMatrix[i][1][3] = lpPos[1];

					links.fMatrix[i][2][0] = static_cast<float>(2.0 * (x * z - y * w));
					links.fMatrix[i][2][1] = static_cast<float>(2.0 * (y * z + x * w));
					links.fMatrix[i][2][2] = static_cast<float>(1.0 - 2.0 * (x * x + y * y));
					links.fMatrix[i][2][3] = lpPos[2];
				}
			}
		}

		Log("Links: model %d link %d '%s' under '%s' -> bone %d, offset %.2f %.2f %.2f",
			iModel,
			iLinkBone,
			reinterpret_cast<const char*>(lpLinkBone),
			lpszParentName,
			links.iBone[i],
			links.fMatrix[i][0][3],
			links.fMatrix[i][1][3],
			links.fMatrix[i][2][3]);
	}

	return links;
}

// dump 10D4A0E0
BYTE* CPlayerSkin::GetPartSlot(BYTE* lpChar, int iSlot)
{
	return (iSlot < 2) ? (lpChar + 0x19B4 + iSlot * 0x3FC) : (lpChar + 0x21AC);
}

// dump 10D4A110
void CPlayerSkin::RenderEquipment(BYTE* lpChar, BYTE* lpObj, int iFlag)
{
	std::unordered_map<BYTE*, PLAYER_SKIN_EQUIP>::iterator it = this->m_mapEquip.find(lpChar);
	if (it == this->m_mapEquip.end())
	{
		return;
	}

	PLAYER_SKIN_EQUIP& equip = it->second;
	int iModel = *reinterpret_cast<int*>(lpObj + 0x5C);
	void* lpModelMgr = reinterpret_cast<tGetMainMgr>(0x006A37D2)();
	BYTE* lpModel = reinterpret_cast<tGetModel>(0x00C2E987)(lpModelMgr, iModel);
	float* lpOrigBones = *reinterpret_cast<float**>(lpObj + 0x318);

	if (lpModel == NULL || lpOrigBones == NULL)
	{
		return;
	}

	int iNumBones = static_cast<int>(*reinterpret_cast<short*>(lpModel + 0x22));
	if (iNumBones <= 0)
	{
		return;
	}

	const PLAYER_SKIN_LINKS& links = this->ResolveModelLinks(iModel);
	this->m_vtBoneBuffer.resize(static_cast<size_t>(iNumBones) * 12);
	memcpy(this->m_vtBoneBuffer.data(), lpOrigBones, static_cast<size_t>(iNumBones) * 12 * sizeof(float));

	for (int i = 0; i < 3; ++i)
	{
		int iBone = links.iBone[i];
		if (iBone >= 0 && iBone < iNumBones)
		{
			const float* lpA = lpOrigBones + static_cast<size_t>(iBone) * 12;
			float* lpOut = this->m_vtBoneBuffer.data() + static_cast<size_t>(iBone) * 12;

			for (int r = 0; r < 3; ++r)
			{
				lpOut[r * 4 + 0] = lpA[r * 4 + 0] * links.fMatrix[i][0][0]
					+ lpA[r * 4 + 1] * links.fMatrix[i][1][0]
					+ lpA[r * 4 + 2] * links.fMatrix[i][2][0];
				lpOut[r * 4 + 1] = lpA[r * 4 + 0] * links.fMatrix[i][0][1]
					+ lpA[r * 4 + 1] * links.fMatrix[i][1][1]
					+ lpA[r * 4 + 2] * links.fMatrix[i][2][1];
				lpOut[r * 4 + 2] = lpA[r * 4 + 0] * links.fMatrix[i][0][2]
					+ lpA[r * 4 + 1] * links.fMatrix[i][1][2]
					+ lpA[r * 4 + 2] * links.fMatrix[i][2][2];
				lpOut[r * 4 + 3] = lpA[r * 4 + 0] * links.fMatrix[i][0][3]
					+ lpA[r * 4 + 1] * links.fMatrix[i][1][3]
					+ lpA[r * 4 + 2] * links.fMatrix[i][2][3]
					+ lpA[r * 4 + 3];
			}
		}
	}

	if (!equip.bLogged)
	{
		equip.bLogged = true;
		Log("Render: monster %d model %d bones %d links %d %d %d",
			static_cast<int>(*reinterpret_cast<const short*>(lpChar + 0x14E)),
			iModel,
			iNumBones,
			links.iBone[0],
			links.iBone[1],
			links.iBone[2]);
	}

	*reinterpret_cast<float**>(lpObj + 0x318) = this->m_vtBoneBuffer.data();

	for (int i = 0; i < 3; ++i)
	{
		if (static_cast<unsigned int>(links.iBone[i]) > 0xFF)
		{
			continue;
		}

		WORD wItem = equip.wItem[i];
		if (wItem == 0xFFFF || wItem == 0x12F0 || wItem == 0x12F8)
		{
			continue;
		}

		if (i == 2 && *reinterpret_cast<const BYTE*>(MAIN_PLAYER_SKIN_RENDER_EQUIP_ORIG) == 0xC3)
		{
			continue;
		}

		BYTE* lpPart = GetPartSlot(lpChar, i);
		WORD wSaveItem = *reinterpret_cast<WORD*>(lpPart);
		BYTE btSave[4] = { lpPart[2], lpPart[3], lpPart[4], lpPart[5] };
		float fSaveScale = *reinterpret_cast<float*>(lpPart + 0x14);

		*reinterpret_cast<WORD*>(lpPart) = wItem;
		lpPart[2] = equip.btLevel[i];
		lpPart[3] = equip.btExc[i];
		lpPart[4] = equip.btSet[i];
		lpPart[5] = static_cast<BYTE>(links.iBone[i]);

		if (i == 2)
		{
			*reinterpret_cast<float*>(lpPart + 0x14) = 0.25f;
		}

		reinterpret_cast<tRenderPartObject>(0x01077410)(
			0.0f,
			0.0f,
			(i == 2) ? 15.0f : 0.0f,
			lpObj,
			lpPart,
			static_cast<short>(wItem),
			static_cast<signed char>(equip.btLevel[i]),
			static_cast<int>(equip.btExc[i]),
			0,
			iFlag,
			0,
			1);

		*reinterpret_cast<WORD*>(lpPart) = wSaveItem;
		lpPart[2] = btSave[0];
		lpPart[3] = btSave[1];
		lpPart[4] = btSave[2];
		lpPart[5] = btSave[3];
		*reinterpret_cast<float*>(lpPart + 0x14) = fSaveScale;
	}

	*reinterpret_cast<float**>(lpObj + 0x318) = lpOrigBones;
}
