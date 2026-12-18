//////////////////////////////////////////////////////////////////////
// ChatExt.cpp
// S22 Extended Chat / Whisper, dump IGC_dump.dll (base 0x10CF0000):
// Setup call #11 (0x10D4EDC0), confirmed against MuClient/unpacked_main.exe.
//////////////////////////////////////////////////////////////////////
#include "stdafx.h"
#include "ChatExt.h"
#include "HookManager.h"
#include "ProtocolParse.h"

CChatExt gChatExt;

static DWORD g_dwChatSendRet1 = MAIN_CHAT_SEND_RET1;			// dump 10EC0B28
static DWORD g_dwChatRecvLenRet1 = MAIN_CHAT_RECV_LEN_RET;		// dump 10EC0B2C
static DWORD g_dwChatSendRet2 = MAIN_CHAT_SEND_RET2;			// dump 10EC0B30
static DWORD g_dwChatRecvCopyRet2 = MAIN_CHAT_RECV_COPY_RET;	// dump 10EC0B34
static char g_szChatCopyBuffer[CHAT_EXT_BUFFER_SIZE];			// dump 10F92098

// dump 10D4ECC0
static size_t __cdecl GetChatTextLength(const BYTE* lpPacket)
{
	size_t iSize = lpPacket[1];
	size_t iMax = (iSize >= 0x0D) ? (iSize - 0x0D) : 0;

	if (iMax > CHAT_EXT_MAX_LEN)
	{
		iMax = CHAT_EXT_MAX_LEN;
	}

	return strnlen(reinterpret_cast<const char*>(lpPacket + 0x0D), iMax);
}

// dump 10D4ECF0
static const char* __cdecl CopyChatText(const BYTE* lpPacket)
{
	size_t iLen = GetChatTextLength(lpPacket);

	if (iLen >= sizeof(g_szChatCopyBuffer))
	{
		iLen = sizeof(g_szChatCopyBuffer) - 1;
	}

	memcpy(g_szChatCopyBuffer, lpPacket + 0x0D, iLen);
	g_szChatCopyBuffer[iLen] = '\0';
	return g_szChatCopyBuffer;
}

// dump 10D4EE60
static void __cdecl SendExtendedChat(const char* lpszText, const BYTE* lpPacket)
{
	size_t iLen = strnlen(lpszText, CHAT_EXT_MAX_LEN);
	BYTE btBuf[0x88];
	BYTE btSize = static_cast<BYTE>(iLen + 0x0E);

	btBuf[0] = 0xC1;
	btBuf[1] = btSize;
	btBuf[2] = lpPacket[2];
	memcpy(btBuf + 3, lpPacket + 3, 10);
	memcpy(btBuf + 0x0D, lpszText, iLen);
	btBuf[0x0D + iLen] = 0;

	gProtocolParse.DataSend(btBuf, btSize, 0, 0);
}

// dump 10D4ED30 (hook at 0x009C5C71)
static void __declspec(naked) ChatRecvLenHook()
{
	__asm
	{
		MOV EAX, DWORD PTR SS:[EBP + 8];
		PUSH DWORD PTR DS:[EAX];
		CALL GetChatTextLength;
		ADD ESP, 4;
		PUSH EAX;
		MOV EAX, DWORD PTR SS:[EBP + 8];
		MOV EAX, DWORD PTR DS:[EAX];
		ADD EAX, 0x0D;
		PUSH EAX;
		LEA ECX, DWORD PTR SS:[EBP - 0x28];
		JMP DWORD PTR DS:[g_dwChatRecvLenRet1];
	}
}

// dump 10D4ED60 (hook at 0x00835021)
static void __declspec(naked) ChatSendHook1()
{
	__asm
	{
		ADD ESP, 0x0C;
		PUSH DWORD PTR SS:[EBP + 8];
		LEA EAX, DWORD PTR SS:[EBP - 0xA4];
		PUSH EAX;
		CALL SendExtendedChat;
		ADD ESP, 8;
		JMP DWORD PTR DS:[g_dwChatSendRet1];
	}
}

// dump 10D4ED80 (hook at 0x009C6046)
static void __declspec(naked) ChatRecvCopyHook()
{
	__asm
	{
		MOV EAX, DWORD PTR SS:[EBP + 8];
		PUSH DWORD PTR DS:[EAX];
		CALL CopyChatText;
		ADD ESP, 4;
		PUSH EAX;
		LEA ECX, DWORD PTR SS:[EBP - 0x8C];
		JMP DWORD PTR DS:[g_dwChatRecvCopyRet2];
	}
}

// dump 10D4EDA0 (hook at 0x009C7BE3)
static void __declspec(naked) ChatSendHook2()
{
	__asm
	{
		ADD ESP, 0x0C;
		PUSH DWORD PTR SS:[EBP + 0x0C];
		LEA EAX, DWORD PTR SS:[EBP - 0x74];
		PUSH EAX;
		CALL SendExtendedChat;
		ADD ESP, 8;
		JMP DWORD PTR DS:[g_dwChatSendRet2];
	}
}

// dump 10D4EDC0
void CChatExt::Init()
{
	SetByte(MAIN_CHAT_LEN_PATCH1, 0x78);
	SetByte(MAIN_CHAT_LEN_PATCH2, 0x78);
	SetByte(MAIN_CHAT_LEN_PATCH3, 0x78);
	SetByte(MAIN_CHAT_LEN_PATCH4, 0x79);
	SetByte(MAIN_CHAT_LEN_PATCH5, 0x79);

	SetOp(MAIN_CHAT_SEND_HOOK1, ASM_JMP, reinterpret_cast<DWORD>(&ChatSendHook1));
	SetOp(MAIN_CHAT_RECV_LEN_HOOK, ASM_JMP, reinterpret_cast<DWORD>(&ChatRecvLenHook));
	SetOp(MAIN_CHAT_SEND_HOOK2, ASM_JMP, reinterpret_cast<DWORD>(&ChatSendHook2));
	SetOp(MAIN_CHAT_RECV_COPY_HOOK, ASM_JMP, reinterpret_cast<DWORD>(&ChatRecvCopyHook));
}
