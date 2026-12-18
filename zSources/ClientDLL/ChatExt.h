//////////////////////////////////////////////////////////////////////
// ChatExt.h
// S22 Extended Chat / Whisper (up to 120 chars), dump IGC_dump.dll (base 0x10CF0000):
// Init 0x10D4EDC0, buffer 0x10F92098, return slots 0x10EC0B28..0x10EC0B34.
// Confirmed against MuClient/unpacked_main.exe (ImageBase 0x00400000).
//////////////////////////////////////////////////////////////////////
#ifndef CHAT_EXT_H
#define CHAT_EXT_H

// Byte patches in unpacked_main.exe
#define MAIN_CHAT_LEN_PATCH1		0x009C6AAB	// 0x78 (120)
#define MAIN_CHAT_LEN_PATCH2		0x009C5920	// 0x78 (120)
#define MAIN_CHAT_LEN_PATCH3		0x009C592F	// 0x78 (120)
#define MAIN_CHAT_LEN_PATCH4		0x009C6DC7	// 0x79 (121)
#define MAIN_CHAT_LEN_PATCH5		0x009C6DCB	// 0x79 (121)

// JMP hook sites in unpacked_main.exe
#define MAIN_CHAT_SEND_HOOK1		0x00835021
#define MAIN_CHAT_SEND_RET1			0x00835073	// dump 10EC0B28
#define MAIN_CHAT_RECV_LEN_HOOK		0x009C5C71
#define MAIN_CHAT_RECV_LEN_RET		0x009C5C7F	// dump 10EC0B2C
#define MAIN_CHAT_SEND_HOOK2		0x009C7BE3
#define MAIN_CHAT_SEND_RET2			0x009C7C26	// dump 10EC0B30
#define MAIN_CHAT_RECV_COPY_HOOK	0x009C6046
#define MAIN_CHAT_RECV_COPY_RET		0x009C6050	// dump 10EC0B34

#define CHAT_EXT_MAX_LEN			0x79		// 121 (max strnlen)
#define CHAT_EXT_BUFFER_SIZE		0x7A		// 122

class CChatExt
{
public:
	void Init();	// dump 10D4EDC0
};

extern CChatExt gChatExt;

#endif
