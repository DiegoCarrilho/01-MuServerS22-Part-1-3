#include "ServerInfoBmd.h"

#include <cctype>
#include <fstream>

namespace
{
	const char* kKnownTags[] =
	{
		"ServerInfo",
		"Connection",
		"Main",
		"ScreenShot",
		"Launcher",
		"Runner",
		"Dashboard",
		"BattleCore",
		"Reconnect",
	};

	bool IsIdentChar(char c)
	{
		unsigned char u = static_cast<unsigned char>(c);
		return std::isalnum(u) != 0 || c == '_' || c == ':' || c == '.' || c == '-';
	}

	bool IsSpaceChar(char c)
	{
		return c == ' ' || c == '\t' || c == '\r' || c == '\n';
	}

	bool ReadAllBytes(const std::wstring& path, std::vector<BYTE>& outBytes, std::wstring& outError)
	{
		HANDLE hFile = CreateFileW(path.c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
		if (hFile == INVALID_HANDLE_VALUE)
		{
			outError = L"Nao foi possivel abrir o arquivo para leitura.";
			return false;
		}

		LARGE_INTEGER size{};
		if (!GetFileSizeEx(hFile, &size) || size.QuadPart < 0 || size.QuadPart > 64 * 1024 * 1024)
		{
			CloseHandle(hFile);
			outError = L"Tamanho de arquivo invalido ou muito grande.";
			return false;
		}

		outBytes.resize(static_cast<size_t>(size.QuadPart));
		DWORD totalRead = 0;
		while (totalRead < outBytes.size())
		{
			DWORD chunk = 0;
			if (!ReadFile(hFile, outBytes.data() + totalRead, static_cast<DWORD>(outBytes.size() - totalRead), &chunk, nullptr))
			{
				CloseHandle(hFile);
				outError = L"Falha ao ler os bytes do arquivo.";
				return false;
			}
			if (chunk == 0)
			{
				break;
			}
			totalRead += chunk;
		}
		CloseHandle(hFile);
		outBytes.resize(totalRead);
		return true;
	}

	bool WriteAllBytes(const std::wstring& path, const BYTE* data, size_t size, std::wstring& outError)
	{
		HANDLE hFile = CreateFileW(path.c_str(), GENERIC_WRITE, 0, nullptr, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
		if (hFile == INVALID_HANDLE_VALUE)
		{
			outError = L"Nao foi possivel abrir o arquivo para escrita.";
			return false;
		}

		size_t totalWritten = 0;
		while (totalWritten < size)
		{
			DWORD chunk = 0;
			DWORD toWrite = static_cast<DWORD>(size - totalWritten);
			if (!WriteFile(hFile, data + totalWritten, toWrite, &chunk, nullptr))
			{
				CloseHandle(hFile);
				outError = L"Falha ao gravar os bytes no arquivo.";
				return false;
			}
			totalWritten += chunk;
		}
		CloseHandle(hFile);
		return true;
	}

	bool FindTagRange(const std::string& xml, const std::string& tagName, size_t& outAttrsStart, size_t& outAttrsEnd)
	{
		const size_t len = xml.size();
		size_t i = 0;
		while (i < len)
		{
			if (xml[i] != '<')
			{
				++i;
				continue;
			}

			// Pular comentarios <!-- ... -->
			if (i + 3 < len && xml.compare(i, 4, "<!--") == 0)
			{
				size_t endComment = xml.find("-->", i + 4);
				if (endComment == std::string::npos)
				{
					return false;
				}
				i = endComment + 3;
				continue;
			}

			// Pular declaracoes XML <?...?> ou <!...> ou tags de fechamento </...>
			if (i + 1 < len && (xml[i + 1] == '?' || xml[i + 1] == '!' || xml[i + 1] == '/'))
			{
				bool inQuote = false;
				size_t j = i + 2;
				while (j < len)
				{
					if (xml[j] == '"')
					{
						inQuote = !inQuote;
					}
					else if (!inQuote && xml[j] == '>')
					{
						break;
					}
					++j;
				}
				i = (j < len) ? (j + 1) : len;
				continue;
			}

			size_t nameStart = i + 1;
			size_t nameEnd = nameStart;
			while (nameEnd < len && IsIdentChar(xml[nameEnd]))
			{
				++nameEnd;
			}

			bool isTarget = (nameEnd - nameStart == tagName.size() && xml.compare(nameStart, tagName.size(), tagName) == 0);
			if (isTarget && nameEnd < len && (IsSpaceChar(xml[nameEnd]) || xml[nameEnd] == '/' || xml[nameEnd] == '>'))
			{
				size_t j = nameEnd;
				bool inQuote = false;
				while (j < len)
				{
					if (xml[j] == '"')
					{
						inQuote = !inQuote;
					}
					else if (!inQuote && xml[j] == '>')
					{
						size_t closePos = j;
						if (closePos > nameEnd && xml[closePos - 1] == '/')
						{
							--closePos;
						}
						while (closePos > nameEnd && IsSpaceChar(xml[closePos - 1]))
						{
							--closePos;
						}
						outAttrsStart = nameEnd;
						outAttrsEnd = closePos;
						return true;
					}
					++j;
				}
				return false;
			}

			// Pular qualquer outra tag respeitando aspas
			bool inQuote = false;
			size_t j = nameEnd;
			while (j < len)
			{
				if (xml[j] == '"')
				{
					inQuote = !inQuote;
				}
				else if (!inQuote && xml[j] == '>')
				{
					break;
				}
				++j;
			}
			i = (j < len) ? (j + 1) : len;
		}
		return false;
	}

	struct AttrSpan
	{
		size_t valueStart = 0;
		size_t valueEnd = 0;
	};

	std::map<std::string, AttrSpan> ScanAttributes(const std::string& xml, size_t start, size_t end)
	{
		std::map<std::string, AttrSpan> attrs;
		size_t i = start;
		while (i < end)
		{
			while (i < end && IsSpaceChar(xml[i]))
			{
				++i;
			}
			size_t keyStart = i;
			while (i < end && IsIdentChar(xml[i]))
			{
				++i;
			}
			if (i == keyStart)
			{
				++i;
				continue;
			}
			std::string key = xml.substr(keyStart, i - keyStart);

			while (i < end && IsSpaceChar(xml[i]))
			{
				++i;
			}
			if (i >= end || xml[i] != '=')
			{
				continue;
			}
			++i;
			while (i < end && IsSpaceChar(xml[i]))
			{
				++i;
			}
			if (i >= end || xml[i] != '"')
			{
				continue;
			}
			++i;
			size_t valStart = i;
			while (i < end && xml[i] != '"')
			{
				++i;
			}
			if (i >= end)
			{
				break;
			}
			attrs[key] = AttrSpan{ valStart, i };
			++i;
		}
		return attrs;
	}

	bool FileExistsW(const std::wstring& path)
	{
		DWORD attr = GetFileAttributesW(path.c_str());
		return attr != INVALID_FILE_ATTRIBUTES && (attr & FILE_ATTRIBUTE_DIRECTORY) == 0;
	}
}

void XorBmdBuffer(std::vector<BYTE>& data)
{
	for (size_t i = 0; i < data.size(); ++i)
	{
		data[i] ^= BMD_XOR_KEY[i & 0x1F];
	}
}

std::wstring Utf8ToWide(const std::string& utf8)
{
	if (utf8.empty())
	{
		return L"";
	}
	int len = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, utf8.data(), static_cast<int>(utf8.size()), nullptr, 0);
	UINT cp = CP_UTF8;
	DWORD flags = MB_ERR_INVALID_CHARS;
	if (len <= 0)
	{
		cp = CP_ACP;
		flags = 0;
		len = MultiByteToWideChar(cp, flags, utf8.data(), static_cast<int>(utf8.size()), nullptr, 0);
	}
	if (len <= 0)
	{
		return L"";
	}
	std::wstring out(static_cast<size_t>(len), L'\0');
	MultiByteToWideChar(cp, flags, utf8.data(), static_cast<int>(utf8.size()), out.data(), len);
	return out;
}

std::string WideToUtf8(const std::wstring& wide)
{
	if (wide.empty())
	{
		return "";
	}
	int len = WideCharToMultiByte(CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()), nullptr, 0, nullptr, nullptr);
	if (len <= 0)
	{
		return "";
	}
	std::string out(static_cast<size_t>(len), '\0');
	WideCharToMultiByte(CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()), out.data(), len, nullptr, nullptr);
	return out;
}

std::string NormalizeCrlf(const std::string& text)
{
	std::string out;
	out.reserve(text.size() + 32);
	for (size_t i = 0; i < text.size(); ++i)
	{
		if (text[i] == '\r')
		{
			out.push_back('\r');
			if (i + 1 < text.size() && text[i + 1] == '\n')
			{
				out.push_back('\n');
				++i;
			}
			else
			{
				out.push_back('\n');
			}
		}
		else if (text[i] == '\n')
		{
			out.push_back('\r');
			out.push_back('\n');
		}
		else
		{
			out.push_back(text[i]);
		}
	}
	return out;
}

bool LoadBmdXml(const std::wstring& path, std::string& outXml, std::wstring& outError)
{
	std::vector<BYTE> data;
	if (!ReadAllBytes(path, data, outError))
	{
		return false;
	}
	XorBmdBuffer(data);
	outXml.assign(reinterpret_cast<const char*>(data.data()), data.size());
	return true;
}

bool SaveBmdXml(const std::wstring& path, const std::string& xml, bool createBackup, std::wstring& outError)
{
	if (createBackup && FileExistsW(path))
	{
		std::wstring bakPath = path + L".bak";
		if (!CopyFileW(path.c_str(), bakPath.c_str(), FALSE))
		{
			outError = L"Nao foi possivel criar o arquivo de backup (.bak).";
			return false;
		}
	}

	std::vector<BYTE> data(xml.begin(), xml.end());
	XorBmdBuffer(data);
	return WriteAllBytes(path, data.data(), data.size(), outError);
}

bool LoadPlainXml(const std::wstring& path, std::string& outXml, std::wstring& outError)
{
	std::vector<BYTE> data;
	if (!ReadAllBytes(path, data, outError))
	{
		return false;
	}
	outXml.assign(reinterpret_cast<const char*>(data.data()), data.size());
	return true;
}

bool SavePlainXml(const std::wstring& path, const std::string& xml, std::wstring& outError)
{
	return WriteAllBytes(path, reinterpret_cast<const BYTE*>(xml.data()), xml.size(), outError);
}

TagAttrMap ParseKnownTags(const std::string& xml)
{
	TagAttrMap result;
	for (const char* tag : kKnownTags)
	{
		size_t start = 0;
		size_t end = 0;
		if (!FindTagRange(xml, tag, start, end))
		{
			continue;
		}
		auto spans = ScanAttributes(xml, start, end);
		auto& dst = result[tag];
		for (const auto& kv : spans)
		{
			dst[kv.first] = xml.substr(kv.second.valueStart, kv.second.valueEnd - kv.second.valueStart);
		}
	}
	return result;
}

bool UpdateXmlAttribute(
	std::string& xml,
	const std::string& tagName,
	const std::string& attrName,
	const std::string& newValue,
	std::wstring& outError)
{
	if (newValue.find('"') != std::string::npos)
	{
		outError = L"O valor de " + Utf8ToWide(tagName + "." + attrName) + L" nao pode conter aspas duplas (\").";
		return false;
	}
	if (newValue.find('\r') != std::string::npos || newValue.find('\n') != std::string::npos)
	{
		outError = L"O valor de " + Utf8ToWide(tagName + "." + attrName) + L" nao pode conter quebra de linha.";
		return false;
	}

	size_t start = 0;
	size_t end = 0;
	if (!FindTagRange(xml, tagName, start, end))
	{
		outError = L"Tag <" + Utf8ToWide(tagName) + L"> nao encontrada no XML.";
		return false;
	}

	auto spans = ScanAttributes(xml, start, end);
	auto it = spans.find(attrName);
	if (it != spans.end())
	{
		xml.replace(it->second.valueStart, it->second.valueEnd - it->second.valueStart, newValue);
	}
	else
	{
		std::string insertion = (end > start && IsSpaceChar(xml[end - 1]))
			? (attrName + "=\"" + newValue + "\"")
			: (" " + attrName + "=\"" + newValue + "\"");
		xml.insert(end, insertion);
	}
	return true;
}

bool ValidateServerInfoXml(
	const std::string& xml,
	bool requireServerInfo,
	std::vector<std::wstring>& outWarnings,
	std::wstring& outFatalError)
{
	outWarnings.clear();
	outFatalError.clear();

	bool hasContent = false;
	for (char c : xml)
	{
		if (!IsSpaceChar(c))
		{
			hasContent = true;
			break;
		}
	}
	if (!hasContent)
	{
		outFatalError = L"O conteudo XML esta vazio.";
		return false;
	}

	// Rejeita comentarios dentro de tags (<... <!-- ...>)
	for (size_t i = 0; i < xml.size(); ++i)
	{
		if (xml[i] == '<' && i + 1 < xml.size() && xml[i + 1] != '?' && xml[i + 1] != '!' && xml[i + 1] != '/')
		{
			bool inQuote = false;
			size_t j = i + 1;
			while (j < xml.size())
			{
				if (xml[j] == '"')
				{
					inQuote = !inQuote;
				}
				else if (!inQuote && xml.compare(j, 4, "<!--") == 0)
				{
					outFatalError = L"Comentario XML detectado dentro de uma tag (<... <!-- ...>). Remova-o.";
					return false;
				}
				else if (!inQuote && xml[j] == '>')
				{
					break;
				}
				++j;
			}
			i = j;
		}
	}

	bool hasRoot = (xml.find("<ServerInfo") != std::string::npos || xml.find("</ServerInfo>") != std::string::npos);
	if (requireServerInfo || hasRoot)
	{
		if (xml.find("<ServerInfo") == std::string::npos || xml.find("</ServerInfo>") == std::string::npos)
		{
			outFatalError = L"Tag raiz <ServerInfo>...</ServerInfo> incompleta.";
			return false;
		}

		TagAttrMap tags = ParseKnownTags(xml);
		std::string launcherOn = tags["Launcher"]["Enabled"];
		std::string runnerOn = tags["Runner"]["Enabled"];
		if (launcherOn == "1" && runnerOn == "1")
		{
			outFatalError = L"Launcher.Enabled=1 e Runner.Enabled=1 nao podem ficar ativos ao mesmo tempo (a IGC.dll fecha o cliente).";
			return false;
		}

		const std::string& serial = tags["Connection"]["Serial"];
		if (!serial.empty() && serial.size() != 16)
		{
			outWarnings.push_back(L"Serial tem " + std::to_wstring(serial.size()) + L" caracteres (padrao esperado: 16).");
		}

		const std::string& winName = tags["Main"]["GameWindowName"];
		if (winName.size() > 63)
		{
			outWarnings.push_back(L"GameWindowName tem " + std::to_wstring(winName.size()) + L" bytes (limite do buffer no cliente: 63).");
		}
	}

	return true;
}

std::wstring FindDefaultServerInfoBmd()
{
	wchar_t exePath[MAX_PATH]{};
	GetModuleFileNameW(nullptr, exePath, MAX_PATH);
	std::wstring exeDir(exePath);
	size_t slash = exeDir.find_last_of(L"\\/");
	if (slash != std::wstring::npos)
	{
		exeDir.resize(slash);
	}

	std::wstring probe = exeDir;
	for (int depth = 0; depth < 6; ++depth)
	{
		std::wstring cand1 = probe + L"\\MuClient\\Data\\Local\\ServerInfo.bmd";
		if (FileExistsW(cand1))
		{
			return cand1;
		}
		std::wstring cand2 = probe + L"\\Data\\Local\\ServerInfo.bmd";
		if (FileExistsW(cand2))
		{
			return cand2;
		}
		size_t up = probe.find_last_of(L"\\/");
		if (up == std::wstring::npos)
		{
			break;
		}
		probe.resize(up);
	}

	wchar_t cwd[MAX_PATH]{};
	if (GetCurrentDirectoryW(MAX_PATH, cwd) > 0)
	{
		std::wstring cwdStr(cwd);
		std::wstring cand3 = cwdStr + L"\\MuClient\\Data\\Local\\ServerInfo.bmd";
		if (FileExistsW(cand3))
		{
			return cand3;
		}
		std::wstring cand4 = cwdStr + L"\\Data\\Local\\ServerInfo.bmd";
		if (FileExistsW(cand4))
		{
			return cand4;
		}
		std::wstring cand5 = cwdStr + L"\\ServerInfo.bmd";
		if (FileExistsW(cand5))
		{
			return cand5;
		}
	}

	return L"";
}
