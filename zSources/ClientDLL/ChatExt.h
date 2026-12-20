//////////////////////////////////////////////////////////////////////
// ChatExt.h
// S22 Extended Chat / Whisper (up to 120 chars), dump IGC_dump.dll (base 0x10CF0000):
// Init 0x10D4EDC0, buffer 0x10F92098, return slots 0x10EC0B28..0x10EC0B34.
// Confirmed against MuClient/unpacked_main.exe (ImageBase 0x00400000).
//////////////////////////////////////////////////////////////////////
#ifndef CHAT_EXT_H
#define CHAT_EXT_H

// Byte patches in unpacked_main.exe
#define MAIN_CHAT_LEN_PATCH1		0x009C9159	// 0x78 (120)
#define MAIN_CHAT_LEN_PATCH2		0x009C7FCE	// 0x78 (120)
#define MAIN_CHAT_LEN_PATCH3		0x009C7FDD	// 0x78 (120)
#define MAIN_CHAT_LEN_PATCH4		0x009C9475	// 0x79 (121)
#define MAIN_CHAT_LEN_PATCH5		0x009C9479	// 0x79 (121)

// JMP hook sites in unpacked_main.exe
#define MAIN_CHAT_SEND_HOOK1		0x0083765D
#define MAIN_CHAT_SEND_RET1			0x008376AF	// dump 10EC0B28
#define MAIN_CHAT_RECV_LEN_HOOK		0x009C831F
#define MAIN_CHAT_RECV_LEN_RET		0x009C832D	// dump 10EC0B2C
#define MAIN_CHAT_SEND_HOOK2		0x009CA291
#define MAIN_CHAT_SEND_RET2			0x009CA2D4	// dump 10EC0B30
#define MAIN_CHAT_RECV_COPY_HOOK	0x009C86F4
#define MAIN_CHAT_RECV_COPY_RET		0x009C86FE	// dump 10EC0B34

#define CHAT_EXT_MAX_LEN			0x79		// 121 (max strnlen)
#define CHAT_EXT_BUFFER_SIZE		0x7A		// 122

class CChatExt
{
public:
	void Init();	// dump 10D4EDC0
};

extern CChatExt gChatExt;

#endif
