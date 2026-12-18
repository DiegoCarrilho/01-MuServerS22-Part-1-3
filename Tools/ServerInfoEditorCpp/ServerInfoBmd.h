#pragma once

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>

#include <map>
#include <string>
#include <vector>

// Chave XOR de 32 bytes identica a zSources/ClientDLL/ServerInfo.cpp (g_btBMDKey)
constexpr BYTE BMD_XOR_KEY[32] =
{
	0x3E, 0xE2, 0x99, 0x90, 0xB7, 0x2D, 0xD7, 0xB5,
	0xE8, 0x85, 0xE0, 0x07, 0x91, 0x93, 0x4E, 0x02,
	0x37, 0x9D, 0xB3, 0x39, 0x8F, 0x4A, 0xE1, 0x09,
	0x2D, 0x32, 0xA1, 0xB8, 0xCB, 0x9F, 0x12, 0xE1,
};

using TagAttrMap = std::map<std::string, std::map<std::string, std::string>>;

void XorBmdBuffer(std::vector<BYTE>& data);
std::wstring Utf8ToWide(const std::string& utf8);
std::string WideToUtf8(const std::wstring& wide);
std::string NormalizeCrlf(const std::string& text);

bool LoadBmdXml(const std::wstring& path, std::string& outXml, std::wstring& outError);
bool SaveBmdXml(const std::wstring& path, const std::string& xml, bool createBackup, std::wstring& outError);
bool LoadPlainXml(const std::wstring& path, std::string& outXml, std::wstring& outError);
bool SavePlainXml(const std::wstring& path, const std::string& xml, std::wstring& outError);

TagAttrMap ParseKnownTags(const std::string& xml);
bool UpdateXmlAttribute(
	std::string& xml,
	const std::string& tagName,
	const std::string& attrName,
	const std::string& newValue,
	std::wstring& outError);

bool ValidateServerInfoXml(
	const std::string& xml,
	bool requireServerInfo,
	std::vector<std::wstring>& outWarnings,
	std::wstring& outFatalError);

std::wstring FindDefaultServerInfoBmd();
