//////////////////////////////////////////////////////////////////////
// LuaDataBindings.cpp
// S22 Lua bindings Data.LoadBmd and Lang.GetText / Lang.TYPE,
// dump IGC_dump.dll (base 0x10CF0000): 0x10D4A8C0..0x10D4AEB8.
//////////////////////////////////////////////////////////////////////
#include "stdafx.h"
#include "LuaDataBindings.h"
#include "Language.h"
#include "MuCrypto.h"
#include "..\Library\Pugixml\src\pugixml.hpp"
#include <cstdio>

// dump 10EC0AD4: 32-byte XOR key for Data.LoadBmd
static const BYTE g_btBmdXorKey[32] =
{
	0x3E, 0xE2, 0x99, 0x90, 0xB7, 0x2D, 0xD7, 0xB5,
	0xE8, 0x85, 0xE0, 0x07, 0x91, 0x93, 0x4E, 0x02,
	0x37, 0x9D, 0xB3, 0x39, 0x8F, 0x4A, 0xE1, 0x09,
	0x2D, 0x32, 0xA1, 0xB8, 0xCB, 0x9F, 0x12, 0xE1
};

// dump 10D4A8C0
static void PushXmlNode(lua_State* lpLua, const pugi::xml_node& Node, int iDepth)
{
	lua_createtable(lpLua, 0, 0);
	lua_pushstring(lpLua, Node.name());
	lua_setfield(lpLua, -2, "name");

	lua_createtable(lpLua, 0, 0);

	for (pugi::xml_attribute Attr = Node.first_attribute(); Attr; Attr = Attr.next_attribute())
	{
		lua_pushstring(lpLua, Attr.value());
		lua_setfield(lpLua, -2, Attr.name());
	}

	lua_setfield(lpLua, -2, "attr");

	lua_createtable(lpLua, 0, 0);

	if (iDepth < 32)
	{
		int iKidIndex = 0;

		for (pugi::xml_node Child = Node.first_child(); Child; Child = Child.next_sibling())
		{
			if (Child.type() == pugi::node_element)
			{
				if (lua_checkstack(lpLua, 8) == 0)
				{
					break;
				}

				PushXmlNode(lpLua, Child, iDepth + 1);
				iKidIndex++;
				lua_rawseti(lpLua, -2, iKidIndex);
			}
		}
	}

	lua_setfield(lpLua, -2, "kids");
}

// dump 1262DD70: shared XML parse & push helper for Data.LoadBmd / Data.LoadXdc
static int PushXmlBuffer(lua_State* lpLua, const void* lpData, size_t iSize, const char* lpszFunc, const char* lpszPath)
{
	pugi::xml_document Document;
	pugi::xml_parse_result Result = Document.load_buffer(lpData, iSize, pugi::parse_default);

	if (!Result)
	{
		lua_pushnil(lpLua);
		lua_pushfstring(lpLua, "%s: '%s' is corrupted (%s)", lpszFunc, lpszPath, Result.description());
		return 2;
	}

	pugi::xml_node Root = Document.first_child();

	while (Root && Root.type() != pugi::node_element)
	{
		Root = Root.next_sibling();
	}

	if (!Root)
	{
		lua_pushnil(lpLua);
		lua_pushfstring(lpLua, "%s: '%s' has no root element", lpszFunc, lpszPath);
		return 2;
	}

	PushXmlNode(lpLua, Root, 0);
	return 1;
}

// dump 10D4AB40 / 1262E170
static int LuaDataLoadBmd(lua_State* lpLua)
{
	const char* lpszPath = luaL_checkstring(lpLua, 1);
	FILE* lpFile = NULL;

	if (fopen_s(&lpFile, lpszPath, "rb") != 0 || lpFile == NULL)
	{
		lua_pushnil(lpLua);
		lua_pushfstring(lpLua, "Data.LoadBmd: cannot open '%s'", lpszPath);
		return 2;
	}

	fseek(lpFile, 0, SEEK_END);
	long iSize = ftell(lpFile);
	rewind(lpFile);

	if (iSize <= 0)
	{
		fclose(lpFile);
		lua_pushnil(lpLua);
		lua_pushfstring(lpLua, "Data.LoadBmd: '%s' is empty", lpszPath);
		return 2;
	}

	std::vector<BYTE> vtData(static_cast<size_t>(iSize));
	size_t iRead = fread(vtData.data(), 1, vtData.size(), lpFile);
	fclose(lpFile);

	if (iRead < vtData.size())
	{
		vtData.resize(iRead);
	}

	for (size_t i = 0; i < vtData.size(); i++)
	{
		vtData[i] ^= g_btBmdXorKey[i & 31];
	}

	return PushXmlBuffer(lpLua, vtData.data(), vtData.size(), "Data.LoadBmd", lpszPath);
}

// dump 1262E360: S22 Part 1-3 Data.LoadXdc (reads IGC File Encrypt .xdc XML)
static int LuaDataLoadXdc(lua_State* lpLua)
{
	const char* lpszPath = luaL_checkstring(lpLua, 1);
	std::string strPath(lpszPath);
	std::vector<BYTE> vtData;

	if (ReadEncryptedFile(strPath, vtData) == false)
	{
		lua_pushnil(lpLua);
		lua_pushfstring(lpLua, "Data.LoadXdc: cannot open '%s'", lpszPath);
		return 2;
	}

	if (vtData.empty())
	{
		lua_pushnil(lpLua);
		lua_pushfstring(lpLua, "Data.LoadXdc: '%s' is empty", lpszPath);
		return 2;
	}

	int iRet = PushXmlBuffer(lpLua, vtData.data(), vtData.size(), "Data.LoadXdc", lpszPath);
	memset(vtData.data(), 0, vtData.size());
	return iRet;
}

// dump 10D4AE20
static int LuaLangGetText(lua_State* lpLua)
{
	int iSection = static_cast<int>(luaL_checkinteger(lpLua, 1));
	int iIndex = static_cast<int>(luaL_checkinteger(lpLua, 2));
	std::string strText = gLanguage.GetText(iSection, iIndex);

	lua_pushstring(lpLua, strText.c_str());
	return 1;
}

// dump 10D4AA30
void RegisterLuaDataBindings(lua_State* lpLua)
{
	if (lpLua == NULL)
	{
		return;
	}

	lua_createtable(lpLua, 0, 0);
	lua_pushcclosure(lpLua, LuaDataLoadBmd, 0);
	lua_setfield(lpLua, -2, "LoadBmd");
	lua_pushcclosure(lpLua, LuaDataLoadXdc, 0);
	lua_setfield(lpLua, -2, "LoadXdc");
	lua_setfield(lpLua, LUA_GLOBALSINDEX, "Data");

	lua_createtable(lpLua, 0, 0);
	lua_pushcclosure(lpLua, LuaLangGetText, 0);
	lua_setfield(lpLua, -2, "GetText");

	lua_createtable(lpLua, 0, 0);
	const std::map<std::string, int>& mapSections = gLanguage.GetSections();

	for (std::map<std::string, int>::const_iterator it = mapSections.begin(); it != mapSections.end(); ++it)
	{
		lua_pushinteger(lpLua, it->second);
		lua_setfield(lpLua, -2, it->first.c_str());
	}

	lua_setfield(lpLua, -2, "TYPE");
	lua_setfield(lpLua, LUA_GLOBALSINDEX, "Lang");
}
