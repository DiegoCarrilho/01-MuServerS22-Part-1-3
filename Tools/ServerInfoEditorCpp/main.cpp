#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <commctrl.h>
#include <commdlg.h>
#include <shellapi.h>

#include "ServerInfoBmd.h"

#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

#pragma comment(lib, "comctl32.lib")
#pragma comment(lib, "comdlg32.lib")
#pragma comment(lib, "shell32.lib")

#pragma comment(linker, "\"/manifestdependency:type='win32' name='Microsoft.Windows.Common-Controls' version='6.0.0.0' processorArchitecture='*' publicKeyToken='6595b64144ccf1df' language='*'\"")

namespace
{
	enum ControlId : int
	{
		IDC_BTN_OPEN = 101,
		IDC_BTN_SAVE,
		IDC_BTN_EXPORT_XML,
		IDC_BTN_IMPORT_XML,
		IDC_BTN_RELOAD,
		IDC_CHK_BACKUP,
		IDC_CHK_SHOW_SECRETS,
		IDC_EDIT_PATH,
		IDC_TAB_MAIN,
		IDC_STATUS_BAR,
		IDC_EDIT_XML_RAW,

		// Campos do formulario (ID base 200+)
		IDC_FLD_GAME_WINDOW_NAME = 200,
		IDC_LBL_TITLE_PREVIEW,
		IDC_LBL_TITLE_LEN,
		IDC_FLD_LANG_MPR_PASS,
		IDC_FLD_BLOCK_VM,
		IDC_FLD_EXIT_CONFIRM,
		IDC_FLD_PERF_MODE,

		IDC_FLD_CONN_IP,
		IDC_FLD_CONN_PORT,
		IDC_FLD_CONN_VERSION,
		IDC_FLD_CONN_SERIAL,

		IDC_FLD_SERVER_PASS,
		IDC_FLD_SCREENSHOT_PATH,
		IDC_FLD_BATTLECORE_EXE,
		IDC_FLD_RECONNECT_TIME,

		IDC_FLD_LAUNCHER_ENABLED,
		IDC_FLD_LAUNCHER_EXE,
		IDC_FLD_RUNNER_ENABLED,
		IDC_FLD_RUNNER_EXE,

		IDC_FLD_DASH_RUN,
		IDC_FLD_DASH_IS_NATIVE,
		IDC_FLD_DASH_EXE,
		IDC_FLD_DASH_PATH,
		IDC_FLD_DASH_MAIN_PROC,
		IDC_FLD_DASH_MEM_SHARE,
		IDC_FLD_DASH_PROXY_ID,
	};

	struct FieldBinding
	{
		int id;
		const char* tag;
		const char* attr;
		bool isCheck;
		bool isSecret;
	};

	const FieldBinding kFieldBindings[] =
	{
		{ IDC_FLD_GAME_WINDOW_NAME, "Main", "GameWindowName", false, false },
		{ IDC_FLD_LANG_MPR_PASS, "Main", "LangMPRPassword", false, true },
		{ IDC_FLD_BLOCK_VM, "Main", "BlockVirtualMachine", true, false },
		{ IDC_FLD_EXIT_CONFIRM, "Main", "ExitWindowEnable", true, false },
		{ IDC_FLD_PERF_MODE, "Main", "PerformanceMode", true, false },

		{ IDC_FLD_CONN_IP, "Connection", "IP", false, false },
		{ IDC_FLD_CONN_PORT, "Connection", "Port", false, false },
		{ IDC_FLD_CONN_VERSION, "Connection", "Version", false, false },
		{ IDC_FLD_CONN_SERIAL, "Connection", "Serial", false, false },

		{ IDC_FLD_SERVER_PASS, "ServerInfo", "Password", false, true },
		{ IDC_FLD_SCREENSHOT_PATH, "ScreenShot", "Path", false, false },
		{ IDC_FLD_BATTLECORE_EXE, "BattleCore", "LauncherExeName", false, false },
		{ IDC_FLD_RECONNECT_TIME, "Reconnect", "MaxTime", false, false },

		{ IDC_FLD_LAUNCHER_ENABLED, "Launcher", "Enabled", true, false },
		{ IDC_FLD_LAUNCHER_EXE, "Launcher", "ExeName", false, false },
		{ IDC_FLD_RUNNER_ENABLED, "Runner", "Enabled", true, false },
		{ IDC_FLD_RUNNER_EXE, "Runner", "ExeName", false, false },

		{ IDC_FLD_DASH_RUN, "Dashboard", "Run", true, false },
		{ IDC_FLD_DASH_IS_NATIVE, "Dashboard", "IsNative", true, false },
		{ IDC_FLD_DASH_EXE, "Dashboard", "ExeName", false, false },
		{ IDC_FLD_DASH_PATH, "Dashboard", "Path", false, false },
		{ IDC_FLD_DASH_MAIN_PROC, "Dashboard", "MainProcessName", false, false },
		{ IDC_FLD_DASH_MEM_SHARE, "Dashboard", "MemoryShareName", false, false },
		{ IDC_FLD_DASH_PROXY_ID, "Dashboard", "LauncherProxyConnectServerID", false, false },
	};

	struct AppState
	{
		HINSTANCE hInst = nullptr;
		HWND hMain = nullptr;
		HWND hVisualPanel = nullptr;
		HWND hTab = nullptr;
		HWND hStatus = nullptr;
		HWND hPathEdit = nullptr;
		HWND hXmlEdit = nullptr;
		HWND hChkBackup = nullptr;
		HWND hChkSecrets = nullptr;

		HFONT hUiFont = nullptr;
		HFONT hBoldFont = nullptr;
		HFONT hMonoFont = nullptr;
		HBRUSH hPanelBg = nullptr;

		std::wstring currentPath;
		std::string rawXml;
		int currentTab = 0;
		int scrollY = 0;
		bool populating = false;
	};

	constexpr int kVisualContentHeight = 552;

	AppState g_App;

	std::wstring GetControlTextW(HWND hCtrl)
	{
		int len = GetWindowTextLengthW(hCtrl);
		if (len <= 0)
		{
			return L"";
		}
		std::wstring buf(static_cast<size_t>(len) + 1, L'\0');
		int actual = GetWindowTextW(hCtrl, buf.data(), len + 1);
		buf.resize(actual > 0 ? static_cast<size_t>(actual) : 0);
		return buf;
	}

	std::wstring GetFieldTextW(int id)
	{
		return GetControlTextW(GetDlgItem(g_App.hVisualPanel, id));
	}

	void SetStatus(const std::wstring& msg)
	{
		if (g_App.hStatus)
		{
			SendMessageW(g_App.hStatus, SB_SETTEXTW, 0, reinterpret_cast<LPARAM>(msg.c_str()));
		}
	}

	void UpdateTitlePreview()
	{
		std::wstring name = GetFieldTextW(IDC_FLD_GAME_WINDOW_NAME);
		std::string utf8Name = WideToUtf8(name);

		std::wstring preview = L"Pr\u00e9via: \"" + name + L" - Powered by IGCN\"";
		std::wstring lenText = std::to_wstring(utf8Name.size()) + L"/63 bytes";

		SetWindowTextW(GetDlgItem(g_App.hVisualPanel, IDC_LBL_TITLE_PREVIEW), preview.c_str());
		SetWindowTextW(GetDlgItem(g_App.hVisualPanel, IDC_LBL_TITLE_LEN), lenText.c_str());
	}

	void ApplySecretMasking()
	{
		bool show = (SendMessageW(g_App.hChkSecrets, BM_GETCHECK, 0, 0) == BST_CHECKED);
		wchar_t maskChar = show ? 0 : L'*';
		for (const auto& b : kFieldBindings)
		{
			if (b.isSecret)
			{
				HWND hEdit = GetDlgItem(g_App.hVisualPanel, b.id);
				SendMessageW(hEdit, EM_SETPASSWORDCHAR, static_cast<WPARAM>(maskChar), 0);
				InvalidateRect(hEdit, nullptr, TRUE);
			}
		}
	}

	void PopulateFormFromXml(const std::string& xml)
	{
		g_App.populating = true;
		TagAttrMap tags = ParseKnownTags(xml);

		for (const auto& b : kFieldBindings)
		{
			HWND hCtrl = GetDlgItem(g_App.hVisualPanel, b.id);
			std::string val;
			auto tagIt = tags.find(b.tag);
			if (tagIt != tags.end())
			{
				auto attrIt = tagIt->second.find(b.attr);
				if (attrIt != tagIt->second.end())
				{
					val = attrIt->second;
				}
			}

			if (b.isCheck)
			{
				SendMessageW(hCtrl, BM_SETCHECK, (val == "1") ? BST_CHECKED : BST_UNCHECKED, 0);
			}
			else
			{
				SetWindowTextW(hCtrl, Utf8ToWide(val).c_str());
			}
		}

		g_App.populating = false;
		UpdateTitlePreview();
	}

	void SetXmlEditorText(const std::string& xml)
	{
		std::string crlf = NormalizeCrlf(xml);
		SetWindowTextW(g_App.hXmlEdit, Utf8ToWide(crlf).c_str());
	}

	bool ApplyFormToRawXml(std::wstring& outError)
	{
		if (g_App.rawXml.find("<ServerInfo") == std::string::npos)
		{
			return true;
		}

		std::string updated = g_App.rawXml;
		TagAttrMap existing = ParseKnownTags(updated);

		for (const auto& b : kFieldBindings)
		{
			if (existing.find(b.tag) == existing.end())
			{
				continue;
			}
			HWND hCtrl = GetDlgItem(g_App.hVisualPanel, b.id);
			std::string newVal;
			if (b.isCheck)
			{
				newVal = (SendMessageW(hCtrl, BM_GETCHECK, 0, 0) == BST_CHECKED) ? "1" : "0";
			}
			else
			{
				newVal = WideToUtf8(GetControlTextW(hCtrl));
			}

			auto attrIt = existing[b.tag].find(b.attr);
			if (attrIt == existing[b.tag].end() || attrIt->second != newVal)
			{
				if (!UpdateXmlAttribute(updated, b.tag, b.attr, newVal, outError))
				{
					return false;
				}
			}
		}

		g_App.rawXml = updated;
		return true;
	}

	bool SyncAndCollectCurrentXml(std::wstring& outError)
	{
		if (g_App.currentTab == 1)
		{
			g_App.rawXml = WideToUtf8(GetControlTextW(g_App.hXmlEdit));
		}
		else
		{
			if (!ApplyFormToRawXml(outError))
			{
				return false;
			}
			SetXmlEditorText(g_App.rawXml);
		}
		return true;
	}

	void SwitchTab(int tabIdx)
	{
		g_App.currentTab = tabIdx;
		HWND active = (tabIdx == 0) ? g_App.hVisualPanel : g_App.hXmlEdit;
		ShowWindow(g_App.hVisualPanel, (tabIdx == 0) ? SW_SHOW : SW_HIDE);
		ShowWindow(g_App.hXmlEdit, (tabIdx == 1) ? SW_SHOW : SW_HIDE);
		SetWindowPos(g_App.hTab, HWND_BOTTOM, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
		SetWindowPos(active, HWND_TOP, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
		RedrawWindow(active, nullptr, nullptr, RDW_INVALIDATE | RDW_ERASE | RDW_ALLCHILDREN | RDW_UPDATENOW);
	}

	std::wstring FileNameOnly(const std::wstring& path)
	{
		size_t pos = path.find_last_of(L"\\/");
		return (pos == std::wstring::npos) ? path : path.substr(pos + 1);
	}

	DWORD GetFileSizeBytes(const std::wstring& path)
	{
		WIN32_FILE_ATTRIBUTE_DATA fad{};
		if (!GetFileAttributesExW(path.c_str(), GetFileExInfoStandard, &fad))
		{
			return 0;
		}
		return fad.nFileSizeLow;
	}

	void LoadBmdFile(const std::wstring& path)
	{
		std::string xml;
		std::wstring err;
		if (!LoadBmdXml(path, xml, err))
		{
			MessageBoxW(g_App.hMain, (err + L"\n" + path).c_str(), L"Erro ao abrir .bmd", MB_ICONERROR);
			return;
		}

		g_App.currentPath = path;
		g_App.rawXml = xml;
		SetWindowTextW(g_App.hPathEdit, path.c_str());

		SetXmlEditorText(xml);
		PopulateFormFromXml(xml);

		int targetTab = (xml.find("<ServerInfo") != std::string::npos) ? 0 : 1;
		TabCtrl_SetCurSel(g_App.hTab, targetTab);
		SwitchTab(targetTab);

		SetStatus(L"Carregado: " + FileNameOnly(path) + L" (" + std::to_wstring(GetFileSizeBytes(path)) + L" bytes)");
	}

	void LoadPlainXmlFile(const std::wstring& path)
	{
		std::string xml;
		std::wstring err;
		if (!LoadPlainXml(path, xml, err))
		{
			MessageBoxW(g_App.hMain, (err + L"\n" + path).c_str(), L"Erro ao importar XML", MB_ICONERROR);
			return;
		}

		std::vector<std::wstring> warnings;
		if (!ValidateServerInfoXml(xml, false, warnings, err))
		{
			MessageBoxW(g_App.hMain, err.c_str(), L"XML invalido", MB_ICONERROR);
			return;
		}

		g_App.rawXml = xml;
		SetXmlEditorText(xml);
		PopulateFormFromXml(xml);

		int targetTab = (xml.find("<ServerInfo") != std::string::npos) ? 0 : 1;
		TabCtrl_SetCurSel(g_App.hTab, targetTab);
		SwitchTab(targetTab);

		SetStatus(L"XML importado: " + FileNameOnly(path) + L" (clique em Salvar .bmd para gravar)");
	}

	void OnOpenBmd()
	{
		wchar_t fileBuf[MAX_PATH]{};
		OPENFILENAMEW ofn{};
		ofn.lStructSize = sizeof(ofn);
		ofn.hwndOwner = g_App.hMain;
		ofn.lpstrFilter = L"Arquivos BMD (*.bmd)\0*.bmd\0Todos os arquivos (*.*)\0*.*\0";
		ofn.lpstrFile = fileBuf;
		ofn.nMaxFile = MAX_PATH;
		ofn.Flags = OFN_FILEMUSTEXIST | OFN_PATHMUSTEXIST;
		ofn.lpstrTitle = L"Abrir arquivo ServerInfo.bmd";

		if (GetOpenFileNameW(&ofn))
		{
			LoadBmdFile(fileBuf);
		}
	}

	void OnSaveBmd()
	{
		std::wstring err;
		if (!SyncAndCollectCurrentXml(err))
		{
			MessageBoxW(g_App.hMain, err.c_str(), L"Erro nos campos", MB_ICONERROR);
			return;
		}

		bool hasRoot = (g_App.rawXml.find("<ServerInfo") != std::string::npos);
		std::vector<std::wstring> warnings;
		if (!ValidateServerInfoXml(g_App.rawXml, hasRoot, warnings, err))
		{
			MessageBoxW(g_App.hMain, err.c_str(), L"Validacao falhou", MB_ICONERROR);
			return;
		}

		if (!warnings.empty())
		{
			std::wstring msg;
			for (const auto& w : warnings)
			{
				msg += L"- " + w + L"\n";
			}
			msg += L"\nDeseja salvar mesmo assim?";
			if (MessageBoxW(g_App.hMain, msg.c_str(), L"Avisos de validacao", MB_YESNO | MB_ICONWARNING) != IDYES)
			{
				return;
			}
		}

		std::wstring target = g_App.currentPath;
		if (target.empty())
		{
			wchar_t fileBuf[MAX_PATH]{ L"ServerInfo.bmd" };
			OPENFILENAMEW ofn{};
			ofn.lStructSize = sizeof(ofn);
			ofn.hwndOwner = g_App.hMain;
			ofn.lpstrFilter = L"Arquivos BMD (*.bmd)\0*.bmd\0Todos os arquivos (*.*)\0*.*\0";
			ofn.lpstrFile = fileBuf;
			ofn.nMaxFile = MAX_PATH;
			ofn.lpstrDefExt = L"bmd";
			ofn.Flags = OFN_OVERWRITEPROMPT | OFN_PATHMUSTEXIST;
			ofn.lpstrTitle = L"Salvar arquivo .bmd";
			if (!GetSaveFileNameW(&ofn))
			{
				return;
			}
			target = fileBuf;
		}

		bool makeBackup = (SendMessageW(g_App.hChkBackup, BM_GETCHECK, 0, 0) == BST_CHECKED);
		if (!SaveBmdXml(target, g_App.rawXml, makeBackup, err))
		{
			MessageBoxW(g_App.hMain, err.c_str(), L"Erro ao salvar .bmd", MB_ICONERROR);
			return;
		}

		g_App.currentPath = target;
		SetWindowTextW(g_App.hPathEdit, target.c_str());

		std::wstring bakInfo = makeBackup ? L" (backup .bak atualizado)" : L"";
		SetStatus(L"Salvo: " + FileNameOnly(target) + L" (" + std::to_wstring(GetFileSizeBytes(target)) + L" bytes)" + bakInfo);
	}

	void OnExportXml()
	{
		std::wstring err;
		if (!SyncAndCollectCurrentXml(err))
		{
			MessageBoxW(g_App.hMain, err.c_str(), L"Erro ao preparar XML", MB_ICONERROR);
			return;
		}

		wchar_t fileBuf[MAX_PATH]{ L"ServerInfo.xml" };
		OPENFILENAMEW ofn{};
		ofn.lStructSize = sizeof(ofn);
		ofn.hwndOwner = g_App.hMain;
		ofn.lpstrFilter = L"Arquivos XML (*.xml)\0*.xml\0Todos os arquivos (*.*)\0*.*\0";
		ofn.lpstrFile = fileBuf;
		ofn.nMaxFile = MAX_PATH;
		ofn.lpstrDefExt = L"xml";
		ofn.Flags = OFN_OVERWRITEPROMPT | OFN_PATHMUSTEXIST;
		ofn.lpstrTitle = L"Exportar XML decodificado";

		if (!GetSaveFileNameW(&ofn))
		{
			return;
		}

		if (!SavePlainXml(fileBuf, g_App.rawXml, err))
		{
			MessageBoxW(g_App.hMain, err.c_str(), L"Erro ao exportar XML", MB_ICONERROR);
			return;
		}

		SetStatus(L"XML exportado: " + FileNameOnly(fileBuf) + L" (" + std::to_wstring(GetFileSizeBytes(fileBuf)) + L" bytes)");
	}

	void OnImportXml()
	{
		wchar_t fileBuf[MAX_PATH]{};
		OPENFILENAMEW ofn{};
		ofn.lStructSize = sizeof(ofn);
		ofn.hwndOwner = g_App.hMain;
		ofn.lpstrFilter = L"Arquivos XML (*.xml)\0*.xml\0Todos os arquivos (*.*)\0*.*\0";
		ofn.lpstrFile = fileBuf;
		ofn.nMaxFile = MAX_PATH;
		ofn.Flags = OFN_FILEMUSTEXIST | OFN_PATHMUSTEXIST;
		ofn.lpstrTitle = L"Importar arquivo XML";

		if (GetOpenFileNameW(&ofn))
		{
			LoadPlainXmlFile(fileBuf);
		}
	}

	HWND CreateCtrl(
		const wchar_t* cls,
		const wchar_t* text,
		DWORD style,
		DWORD exStyle,
		int x,
		int y,
		int w,
		int h,
		HWND parent,
		int id,
		HFONT font = nullptr)
	{
		HWND hwnd = CreateWindowExW(
			exStyle,
			cls,
			text,
			WS_CHILD | WS_VISIBLE | WS_CLIPSIBLINGS | style,
			x, y, w, h,
			parent,
			reinterpret_cast<HMENU>(static_cast<INT_PTR>(id)),
			g_App.hInst,
			nullptr);
		if (hwnd)
		{
			SendMessageW(hwnd, WM_SETFONT, reinterpret_cast<WPARAM>(font ? font : g_App.hUiFont), TRUE);
		}
		return hwnd;
	}

	struct VisualGroupDef
	{
		int x;
		int y;
		int w;
		int h;
		const wchar_t* title;
	};

	constexpr VisualGroupDef kVisualGroups[5] = {
		{ 12,   8, 804, 124, L"Janela e Main (<Main>)" },
		{ 12, 138, 804,  84, L"Conex\u00e3o (<Connection>)" },
		{ 12, 228, 804,  84, L"Geral (<ServerInfo>, <ScreenShot>, <BattleCore>, <Reconnect>)" },
		{ 12, 318, 804,  82, L"Launcher e Runner (<Launcher>, <Runner>)" },
		{ 12, 406, 804, 136, L"Dashboard (<Dashboard>)" },
	};

	void BuildVisualFormControls(HWND panel)
	{
		const int left = 12;
		const int grpW = 804;

		// 1. Janela e Main
		CreateCtrl(L"STATIC", L"T\u00edtulo da Janela (GameWindowName):", SS_CENTERIMAGE, 0, left + 12, 28, 225, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 242, 28, grpW - 256, 22, panel, IDC_FLD_GAME_WINDOW_NAME);

		CreateCtrl(L"STATIC", L"Pr\u00e9via: \" - Powered by IGCN\"", SS_CENTERIMAGE, 0, left + 242, 53, 450, 18, panel, IDC_LBL_TITLE_PREVIEW);
		CreateCtrl(L"STATIC", L"0/63 bytes", SS_RIGHT | SS_CENTERIMAGE, 0, left + grpW - 108, 53, 94, 18, panel, IDC_LBL_TITLE_LEN);

		CreateCtrl(L"STATIC", L"LangMPRPassword:", SS_CENTERIMAGE, 0, left + 12, 74, 225, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | ES_PASSWORD | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 242, 74, grpW - 256, 22, panel, IDC_FLD_LANG_MPR_PASS);

		CreateCtrl(L"BUTTON", L"BlockVirtualMachine", BS_AUTOCHECKBOX | WS_TABSTOP, 0, left + 12, 102, 165, 22, panel, IDC_FLD_BLOCK_VM);
		CreateCtrl(L"BUTTON", L"Confirmar ao sair (ExitWindowEnable)", BS_AUTOCHECKBOX | WS_TABSTOP, 0, left + 195, 102, 255, 22, panel, IDC_FLD_EXIT_CONFIRM);
		CreateCtrl(L"BUTTON", L"PerformanceMode", BS_AUTOCHECKBOX | WS_TABSTOP, 0, left + 470, 102, 165, 22, panel, IDC_FLD_PERF_MODE);

		// 2. Conexao
		CreateCtrl(L"STATIC", L"IP:", SS_CENTERIMAGE, 0, left + 12, 160, 100, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 115, 160, 265, 22, panel, IDC_FLD_CONN_IP);
		CreateCtrl(L"STATIC", L"Porta:", SS_CENTERIMAGE, 0, left + 405, 160, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 505, 160, 285, 22, panel, IDC_FLD_CONN_PORT);

		CreateCtrl(L"STATIC", L"Version:", SS_CENTERIMAGE, 0, left + 12, 190, 100, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 115, 190, 265, 22, panel, IDC_FLD_CONN_VERSION);
		CreateCtrl(L"STATIC", L"Serial (16):", SS_CENTERIMAGE, 0, left + 405, 190, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 505, 190, 285, 22, panel, IDC_FLD_CONN_SERIAL);

		// 3. Geral
		CreateCtrl(L"STATIC", L"Password:", SS_CENTERIMAGE, 0, left + 12, 250, 100, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | ES_PASSWORD | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 115, 250, 265, 22, panel, IDC_FLD_SERVER_PASS);
		CreateCtrl(L"STATIC", L"ScreenShot:", SS_CENTERIMAGE, 0, left + 405, 250, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 505, 250, 285, 22, panel, IDC_FLD_SCREENSHOT_PATH);

		CreateCtrl(L"STATIC", L"BattleCore Exe:", SS_CENTERIMAGE, 0, left + 12, 280, 100, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 115, 280, 265, 22, panel, IDC_FLD_BATTLECORE_EXE);
		CreateCtrl(L"STATIC", L"Reconnect (s):", SS_CENTERIMAGE, 0, left + 405, 280, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 505, 280, 285, 22, panel, IDC_FLD_RECONNECT_TIME);

		// 4. Launcher e Runner
		CreateCtrl(L"BUTTON", L"Launcher Enabled", BS_AUTOCHECKBOX | WS_TABSTOP, 0, left + 12, 340, 145, 22, panel, IDC_FLD_LAUNCHER_ENABLED);
		CreateCtrl(L"STATIC", L"Launcher Exe:", SS_CENTERIMAGE, 0, left + 170, 340, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 270, 340, 520, 22, panel, IDC_FLD_LAUNCHER_EXE);

		CreateCtrl(L"BUTTON", L"Runner Enabled", BS_AUTOCHECKBOX | WS_TABSTOP, 0, left + 12, 370, 145, 22, panel, IDC_FLD_RUNNER_ENABLED);
		CreateCtrl(L"STATIC", L"Runner Exe:", SS_CENTERIMAGE, 0, left + 170, 370, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 270, 370, 520, 22, panel, IDC_FLD_RUNNER_EXE);

		// 5. Dashboard
		CreateCtrl(L"BUTTON", L"Dashboard Run", BS_AUTOCHECKBOX | WS_TABSTOP, 0, left + 12, 426, 140, 22, panel, IDC_FLD_DASH_RUN);
		CreateCtrl(L"BUTTON", L"IsNative", BS_AUTOCHECKBOX | WS_TABSTOP, 0, left + 170, 426, 120, 22, panel, IDC_FLD_DASH_IS_NATIVE);

		CreateCtrl(L"STATIC", L"ExeName:", SS_CENTERIMAGE, 0, left + 12, 452, 100, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 115, 452, 265, 22, panel, IDC_FLD_DASH_EXE);
		CreateCtrl(L"STATIC", L"Path:", SS_CENTERIMAGE, 0, left + 405, 452, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 505, 452, 285, 22, panel, IDC_FLD_DASH_PATH);

		CreateCtrl(L"STATIC", L"MainProcess:", SS_CENTERIMAGE, 0, left + 12, 482, 100, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 115, 482, 265, 22, panel, IDC_FLD_DASH_MAIN_PROC);
		CreateCtrl(L"STATIC", L"MemoryShare:", SS_CENTERIMAGE, 0, left + 405, 482, 95, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 505, 482, 285, 22, panel, IDC_FLD_DASH_MEM_SHARE);

		CreateCtrl(L"STATIC", L"ProxyServerID:", SS_CENTERIMAGE, 0, left + 12, 512, 100, 22, panel, 0);
		CreateCtrl(L"EDIT", L"", ES_AUTOHSCROLL | WS_TABSTOP, WS_EX_CLIENTEDGE, left + 115, 512, 265, 22, panel, IDC_FLD_DASH_PROXY_ID);
	}

	void ScrollVisualPanelTo(HWND hPanel, int newY)
	{
		RECT rc{};
		GetClientRect(hPanel, &rc);
		int pageH = rc.bottom - rc.top;
		int maxScroll = (kVisualContentHeight > pageH) ? (kVisualContentHeight - pageH) : 0;

		if (newY < 0)
		{
			newY = 0;
		}
		if (newY > maxScroll)
		{
			newY = maxScroll;
		}

		int delta = g_App.scrollY - newY;
		if (delta != 0)
		{
			g_App.scrollY = newY;
			ScrollWindowEx(hPanel, 0, delta, nullptr, nullptr, nullptr, nullptr, SW_SCROLLCHILDREN | SW_INVALIDATE | SW_ERASE);
			InvalidateRect(hPanel, nullptr, TRUE);
		}

		SCROLLINFO si{ sizeof(si) };
		si.fMask = SIF_RANGE | SIF_PAGE | SIF_POS;
		si.nMin = 0;
		si.nMax = kVisualContentHeight - 1;
		si.nPage = static_cast<UINT>(pageH > 0 ? pageH : 1);
		si.nPos = g_App.scrollY;
		SetScrollInfo(hPanel, SB_VERT, &si, TRUE);
	}

	void LayoutChildren(int clientW, int clientH)
	{
		if (!g_App.hTab || !g_App.hStatus)
		{
			return;
		}

		SendMessageW(g_App.hStatus, WM_SIZE, 0, 0);
		RECT stRc{};
		GetWindowRect(g_App.hStatus, &stRc);
		int statusH = stRc.bottom - stRc.top;

		MoveWindow(g_App.hPathEdit, 72, 46, (clientW > 90) ? (clientW - 84) : 100, 22, TRUE);

		int tabX = 10;
		int tabY = 76;
		int tabW = (clientW > 20) ? (clientW - 20) : 200;
		int tabH = (clientH > tabY + statusH + 8) ? (clientH - tabY - statusH - 8) : 200;
		SetWindowPos(g_App.hTab, HWND_BOTTOM, tabX, tabY, tabW, tabH, SWP_NOACTIVATE);

		RECT pageRc{ 0, 0, tabW, tabH };
		TabCtrl_AdjustRect(g_App.hTab, FALSE, &pageRc);
		int px = tabX + pageRc.left;
		int py = tabY + pageRc.top;
		int pw = pageRc.right - pageRc.left;
		int ph = pageRc.bottom - pageRc.top;

		SetWindowPos(g_App.hVisualPanel, HWND_TOP, px, py, pw, ph, SWP_NOACTIVATE);
		ScrollVisualPanelTo(g_App.hVisualPanel, g_App.scrollY);
		SetWindowPos(g_App.hXmlEdit, HWND_TOP, px + 6, py + 6, (pw > 12) ? (pw - 12) : 100, (ph > 12) ? (ph - 12) : 100, SWP_NOACTIVATE);
	}

	LRESULT CALLBACK VisualPanelProc(HWND hWnd, UINT msg, WPARAM wParam, LPARAM lParam)
	{
		switch (msg)
		{
		case WM_ERASEBKGND:
		{
			RECT rc{};
			GetClientRect(hWnd, &rc);
			FillRect(reinterpret_cast<HDC>(wParam), &rc, g_App.hPanelBg);
			return 1;
		}
		case WM_PAINT:
		{
			PAINTSTRUCT ps{};
			HDC hdc = BeginPaint(hWnd, &ps);
			FillRect(hdc, &ps.rcPaint, g_App.hPanelBg);

			HPEN hPen = CreatePen(PS_SOLID, 1, RGB(210, 210, 210));
			HGDIOBJ oldPen = SelectObject(hdc, hPen);
			HGDIOBJ oldBrush = SelectObject(hdc, GetStockObject(NULL_BRUSH));
			HGDIOBJ oldFont = SelectObject(hdc, g_App.hBoldFont);
			SetBkMode(hdc, TRANSPARENT);
			SetTextColor(hdc, RGB(30, 30, 30));

			for (const auto& grp : kVisualGroups)
			{
				const int top = grp.y - g_App.scrollY;
				const int bottom = top + grp.h;
				RoundRect(hdc, grp.x, top + 8, grp.x + grp.w, bottom, 6, 6);

				SIZE sz{};
				GetTextExtentPoint32W(hdc, grp.title, static_cast<int>(wcslen(grp.title)), &sz);
				RECT rcTitle{ grp.x + 10, top, grp.x + 18 + sz.cx, top + 16 };
				FillRect(hdc, &rcTitle, g_App.hPanelBg);

				RECT rcText{ grp.x + 14, top, grp.x + 14 + sz.cx, top + 16 };
				DrawTextW(hdc, grp.title, -1, &rcText, DT_LEFT | DT_VCENTER | DT_SINGLELINE | DT_NOPREFIX);
			}

			SelectObject(hdc, oldFont);
			SelectObject(hdc, oldBrush);
			SelectObject(hdc, oldPen);
			DeleteObject(hPen);
			EndPaint(hWnd, &ps);
			return 0;
		}
		case WM_CTLCOLORSTATIC:
		{
			HDC hdc = reinterpret_cast<HDC>(wParam);
			HWND hCtrl = reinterpret_cast<HWND>(lParam);
			if (GetDlgCtrlID(hCtrl) == IDC_LBL_TITLE_PREVIEW)
			{
				SetTextColor(hdc, RGB(31, 78, 121));
			}
			SetBkMode(hdc, OPAQUE);
			SetBkColor(hdc, GetSysColor(COLOR_WINDOW));
			return reinterpret_cast<LRESULT>(g_App.hPanelBg);
		}
		case WM_CTLCOLORBTN:
		{
			HDC hdc = reinterpret_cast<HDC>(wParam);
			SetBkMode(hdc, OPAQUE);
			SetBkColor(hdc, GetSysColor(COLOR_WINDOW));
			return reinterpret_cast<LRESULT>(g_App.hPanelBg);
		}

		case WM_SIZE:
			ScrollVisualPanelTo(hWnd, g_App.scrollY);
			return 0;

		case WM_VSCROLL:
		{
			SCROLLINFO si{ sizeof(si) };
			si.fMask = SIF_ALL;
			GetScrollInfo(hWnd, SB_VERT, &si);
			int y = g_App.scrollY;
			switch (LOWORD(wParam))
			{
			case SB_LINEUP: y -= 24; break;
			case SB_LINEDOWN: y += 24; break;
			case SB_PAGEUP: y -= static_cast<int>(si.nPage); break;
			case SB_PAGEDOWN: y += static_cast<int>(si.nPage); break;
			case SB_THUMBTRACK: y = si.nTrackPos; break;
			case SB_TOP: y = 0; break;
			case SB_BOTTOM: y = kVisualContentHeight; break;
			}
			ScrollVisualPanelTo(hWnd, y);
			return 0;
		}

		case WM_MOUSEWHEEL:
		{
			int delta = GET_WHEEL_DELTA_WPARAM(wParam);
			ScrollVisualPanelTo(hWnd, g_App.scrollY - (delta / WHEEL_DELTA) * 36);
			return 0;
		}

		case WM_COMMAND:
			return SendMessageW(g_App.hMain, msg, wParam, lParam);
		}
		return DefWindowProcW(hWnd, msg, wParam, lParam);
	}

	LRESULT CALLBACK MainWndProc(HWND hWnd, UINT msg, WPARAM wParam, LPARAM lParam)
	{
		switch (msg)
		{
		case WM_CREATE:
		{
			g_App.hMain = hWnd;
			g_App.hPanelBg = GetSysColorBrush(COLOR_WINDOW);

			NONCLIENTMETRICSW ncm{ sizeof(ncm) };
			if (SystemParametersInfoW(SPI_GETNONCLIENTMETRICS, sizeof(ncm), &ncm, 0))
			{
				g_App.hUiFont = CreateFontIndirectW(&ncm.lfMessageFont);
				ncm.lfMessageFont.lfWeight = FW_BOLD;
				g_App.hBoldFont = CreateFontIndirectW(&ncm.lfMessageFont);
			}
			else
			{
				g_App.hUiFont = static_cast<HFONT>(GetStockObject(DEFAULT_GUI_FONT));
				g_App.hBoldFont = g_App.hUiFont;
			}

			g_App.hMonoFont = CreateFontW(
				-14, 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE,
				DEFAULT_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS,
				CLEARTYPE_QUALITY, FIXED_PITCH | FF_MODERN, L"Consolas");

			// Barra superior
			CreateCtrl(L"BUTTON", L"Abrir .bmd", BS_PUSHBUTTON | WS_TABSTOP, 0, 10, 10, 96, 28, hWnd, IDC_BTN_OPEN);
			CreateCtrl(L"BUTTON", L"Salvar .bmd (Ctrl+S)", BS_DEFPUSHBUTTON | WS_TABSTOP, 0, 112, 10, 138, 28, hWnd, IDC_BTN_SAVE);
			CreateCtrl(L"BUTTON", L"Exportar .xml", BS_PUSHBUTTON | WS_TABSTOP, 0, 256, 10, 106, 28, hWnd, IDC_BTN_EXPORT_XML);
			CreateCtrl(L"BUTTON", L"Importar .xml", BS_PUSHBUTTON | WS_TABSTOP, 0, 368, 10, 106, 28, hWnd, IDC_BTN_IMPORT_XML);
			CreateCtrl(L"BUTTON", L"Recarregar", BS_PUSHBUTTON | WS_TABSTOP, 0, 480, 10, 88, 28, hWnd, IDC_BTN_RELOAD);

			g_App.hChkBackup = CreateCtrl(L"BUTTON", L"Backup (.bak)", BS_AUTOCHECKBOX | WS_TABSTOP, 0, 580, 13, 110, 22, hWnd, IDC_CHK_BACKUP);
			SendMessageW(g_App.hChkBackup, BM_SETCHECK, BST_CHECKED, 0);

			g_App.hChkSecrets = CreateCtrl(L"BUTTON", L"Mostrar senhas", BS_AUTOCHECKBOX | WS_TABSTOP, 0, 696, 13, 124, 22, hWnd, IDC_CHK_SHOW_SECRETS);

			CreateCtrl(L"STATIC", L"Arquivo:", SS_CENTERIMAGE, 0, 10, 46, 58, 22, hWnd, 0);
			g_App.hPathEdit = CreateCtrl(L"EDIT", L"(nenhum arquivo aberto)", ES_AUTOHSCROLL | ES_READONLY, WS_EX_CLIENTEDGE, 72, 46, 760, 22, hWnd, IDC_EDIT_PATH);

			g_App.hTab = CreateCtrl(WC_TABCONTROLW, L"", WS_CLIPSIBLINGS | WS_TABSTOP, 0, 10, 76, 820, 590, hWnd, IDC_TAB_MAIN);

			TCITEMW ti{};
			ti.mask = TCIF_TEXT;
			ti.pszText = const_cast<wchar_t*>(L"Editor Visual (ServerInfo)");
			TabCtrl_InsertItem(g_App.hTab, 0, &ti);
			ti.pszText = const_cast<wchar_t*>(L"XML Decodificado (Direto)");
			TabCtrl_InsertItem(g_App.hTab, 1, &ti);

			g_App.hVisualPanel = CreateWindowExW(
				WS_EX_CONTROLPARENT,
				L"ServerInfoVisualPanelClass",
				L"",
				WS_CHILD | WS_VISIBLE | WS_CLIPCHILDREN | WS_CLIPSIBLINGS | WS_VSCROLL,
				0, 0, 820, 560,
				hWnd,
				nullptr,
				g_App.hInst,
				nullptr);
			BuildVisualFormControls(g_App.hVisualPanel);

			g_App.hXmlEdit = CreateCtrl(
				L"EDIT",
				L"",
				ES_MULTILINE | ES_AUTOVSCROLL | ES_AUTOHSCROLL | ES_WANTRETURN | WS_VSCROLL | WS_HSCROLL | WS_TABSTOP,
				WS_EX_CLIENTEDGE,
				0, 0, 800, 560,
				hWnd,
				IDC_EDIT_XML_RAW,
				g_App.hMonoFont);
			SendMessageW(g_App.hXmlEdit, EM_SETLIMITTEXT, 1024 * 1024, 0);
			ShowWindow(g_App.hXmlEdit, SW_HIDE);

			SetWindowPos(g_App.hTab, HWND_BOTTOM, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
			SetWindowPos(g_App.hVisualPanel, HWND_TOP, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);

			g_App.hStatus = CreateWindowExW(
				0,
				STATUSCLASSNAMEW,
				L"Pronto.",
				WS_CHILD | WS_VISIBLE | SBARS_SIZEGRIP,
				0, 0, 0, 0,
				hWnd,
				reinterpret_cast<HMENU>(static_cast<INT_PTR>(IDC_STATUS_BAR)),
				g_App.hInst,
				nullptr);
			SendMessageW(g_App.hStatus, WM_SETFONT, reinterpret_cast<WPARAM>(g_App.hUiFont), TRUE);

			DragAcceptFiles(hWnd, TRUE);
			return 0;
		}

		case WM_SIZE:
			LayoutChildren(LOWORD(lParam), HIWORD(lParam));
			return 0;

		case WM_GETMINMAXINFO:
		{
			auto* mmi = reinterpret_cast<MINMAXINFO*>(lParam);
			mmi->ptMinTrackSize.x = 860;
			mmi->ptMinTrackSize.y = 560;
			return 0;
		}

		case WM_MOUSEWHEEL:
			if (g_App.currentTab == 0 && g_App.hVisualPanel)
			{
				return SendMessageW(g_App.hVisualPanel, WM_MOUSEWHEEL, wParam, lParam);
			}
			break;

		case WM_DROPFILES:
		{
			HDROP hDrop = reinterpret_cast<HDROP>(wParam);
			wchar_t dropped[MAX_PATH]{};
			if (DragQueryFileW(hDrop, 0, dropped, MAX_PATH) > 0)
			{
				std::wstring path(dropped);
				size_t dot = path.find_last_of(L'.');
				std::wstring ext = (dot == std::wstring::npos) ? L"" : path.substr(dot);
				if (_wcsicmp(ext.c_str(), L".xml") == 0)
				{
					LoadPlainXmlFile(path);
				}
				else
				{
					LoadBmdFile(path);
				}
			}
			DragFinish(hDrop);
			return 0;
		}

		case WM_NOTIFY:
		{
			auto* nmh = reinterpret_cast<NMHDR*>(lParam);
			if (nmh && nmh->idFrom == IDC_TAB_MAIN && nmh->code == TCN_SELCHANGE)
			{
				int nextTab = TabCtrl_GetCurSel(g_App.hTab);
				if (nextTab == g_App.currentTab)
				{
					return 0;
				}
				std::wstring err;
				if (g_App.currentTab == 0 && nextTab == 1)
				{
					if (!ApplyFormToRawXml(err))
					{
						MessageBoxW(hWnd, err.c_str(), L"Erro ao sincronizar XML", MB_ICONERROR);
						TabCtrl_SetCurSel(g_App.hTab, 0);
						return 0;
					}
					SetXmlEditorText(g_App.rawXml);
				}
				else if (g_App.currentTab == 1 && nextTab == 0)
				{
					g_App.rawXml = WideToUtf8(GetControlTextW(g_App.hXmlEdit));
					PopulateFormFromXml(g_App.rawXml);
				}
				SwitchTab(nextTab);
				return 0;
			}
			break;
		}

		case WM_COMMAND:
		{
			int id = LOWORD(wParam);
			int code = HIWORD(wParam);

			if (id == IDC_FLD_GAME_WINDOW_NAME && code == EN_CHANGE && !g_App.populating)
			{
				UpdateTitlePreview();
				return 0;
			}

			if (code == BN_CLICKED)
			{
				switch (id)
				{
				case IDC_BTN_OPEN: OnOpenBmd(); return 0;
				case IDC_BTN_SAVE: OnSaveBmd(); return 0;
				case IDC_BTN_EXPORT_XML: OnExportXml(); return 0;
				case IDC_BTN_IMPORT_XML: OnImportXml(); return 0;
				case IDC_BTN_RELOAD:
					if (!g_App.currentPath.empty())
					{
						LoadBmdFile(g_App.currentPath);
					}
					return 0;
				case IDC_CHK_SHOW_SECRETS:
					ApplySecretMasking();
					return 0;
				}
			}
			break;
		}

		case WM_DESTROY:
			if (g_App.hUiFont && g_App.hUiFont != GetStockObject(DEFAULT_GUI_FONT))
			{
				DeleteObject(g_App.hUiFont);
			}
			if (g_App.hBoldFont && g_App.hBoldFont != g_App.hUiFont)
			{
				DeleteObject(g_App.hBoldFont);
			}
			if (g_App.hMonoFont)
			{
				DeleteObject(g_App.hMonoFont);
			}
			PostQuitMessage(0);
			return 0;
		}
		return DefWindowProcW(hWnd, msg, wParam, lParam);
	}

	int RunSelfTest(const std::wstring& srcBmd, const std::wstring& scratchDir)
	{
		CreateDirectoryW(scratchDir.c_str(), nullptr);
		std::wstring logPath = scratchDir + L"\\self_test_result.txt";

		auto writeLog = [&](const std::string& text)
		{
			std::wstring logErr;
			SavePlainXml(logPath, text, logErr);
		};

		std::string origXml;
		std::wstring err;
		if (!LoadBmdXml(srcBmd, origXml, err))
		{
			writeLog("FAIL: LoadBmdXml: " + WideToUtf8(err) + "\n");
			return 1;
		}

		std::wstring rtBmd = scratchDir + L"\\rt.bmd";
		if (!SaveBmdXml(rtBmd, origXml, false, err))
		{
			writeLog("FAIL: SaveBmdXml: " + WideToUtf8(err) + "\n");
			return 1;
		}

		std::string rtXml;
		if (!LoadBmdXml(rtBmd, rtXml, err) || rtXml != origXml)
		{
			writeLog("FAIL: round-trip mismatch\n");
			return 1;
		}

		// Confirma bytes exatos lendo os dois arquivos diretamente
		std::string origRaw, rtRaw;
		LoadPlainXml(srcBmd, origRaw, err);
		LoadPlainXml(rtBmd, rtRaw, err);
		if (origRaw != rtRaw)
		{
			writeLog("FAIL: raw bytes mismatch\n");
			return 1;
		}

		TagAttrMap origTags = ParseKnownTags(origXml);
		std::string editedXml = origXml;
		if (!UpdateXmlAttribute(editedXml, "Main", "GameWindowName", "TestTitleCpp", err))
		{
			writeLog("FAIL: UpdateXmlAttribute: " + WideToUtf8(err) + "\n");
			return 1;
		}

		std::wstring editBmd = scratchDir + L"\\edit.bmd";
		if (!SaveBmdXml(editBmd, editedXml, false, err))
		{
			writeLog("FAIL: SaveBmdXml(edit): " + WideToUtf8(err) + "\n");
			return 1;
		}

		std::string reloadedXml;
		LoadBmdXml(editBmd, reloadedXml, err);
		TagAttrMap editTags = ParseKnownTags(reloadedXml);
		if (editTags["Main"]["GameWindowName"] != "TestTitleCpp")
		{
			writeLog("FAIL: GameWindowName not updated\n");
			return 1;
		}
		if (editTags["Main"]["LangMPRPassword"] != origTags["Main"]["LangMPRPassword"])
		{
			writeLog("FAIL: LangMPRPassword changed\n");
			return 1;
		}

		std::string conflictXml = editedXml;
		UpdateXmlAttribute(conflictXml, "Launcher", "Enabled", "1", err);
		UpdateXmlAttribute(conflictXml, "Runner", "Enabled", "1", err);
		std::vector<std::wstring> warnings;
		if (ValidateServerInfoXml(conflictXml, true, warnings, err))
		{
			writeLog("FAIL: expected Launcher+Runner conflict error\n");
			return 1;
		}

		std::string okReport = "PASS: roundtrip_bytes=" + std::to_string(rtRaw.size())
			+ " edited_window=" + editTags["Main"]["GameWindowName"]
			+ " lang_pw_preserved=true conflict_guard=true\n";
		SavePlainXml(logPath, okReport, err);
		return 0;
	}
}

int WINAPI wWinMain(HINSTANCE hInstance, HINSTANCE, LPWSTR, int nCmdShow)
{
	int argc = 0;
	LPWSTR* argv = CommandLineToArgvW(GetCommandLineW(), &argc);

	if (argv && argc >= 4 && wcscmp(argv[1], L"--self-test") == 0)
	{
		int rc = RunSelfTest(argv[2], argv[3]);
		LocalFree(argv);
		return rc;
	}

	std::wstring initialPath;
	if (argv && argc >= 2)
	{
		initialPath = argv[1];
	}
	if (argv)
	{
		LocalFree(argv);
	}

	INITCOMMONCONTROLSEX icc{ sizeof(icc), ICC_TAB_CLASSES | ICC_BAR_CLASSES | ICC_STANDARD_CLASSES };
	InitCommonControlsEx(&icc);

	g_App.hInst = hInstance;

	WNDCLASSEXW panelWc{};
	panelWc.cbSize = sizeof(panelWc);
	panelWc.lpfnWndProc = VisualPanelProc;
	panelWc.hInstance = hInstance;
	panelWc.hCursor = LoadCursorW(nullptr, IDC_ARROW);
	panelWc.hbrBackground = GetSysColorBrush(COLOR_WINDOW);
	panelWc.lpszClassName = L"ServerInfoVisualPanelClass";
	RegisterClassExW(&panelWc);

	WNDCLASSEXW mainWc{};
	mainWc.cbSize = sizeof(mainWc);
	mainWc.lpfnWndProc = MainWndProc;
	mainWc.hInstance = hInstance;
	mainWc.hIcon = LoadIconW(nullptr, IDI_APPLICATION);
	mainWc.hCursor = LoadCursorW(nullptr, IDC_ARROW);
	mainWc.hbrBackground = GetSysColorBrush(COLOR_3DFACE);
	mainWc.lpszClassName = L"ServerInfoEditorMainClass";
	mainWc.hIconSm = mainWc.hIcon;
	RegisterClassExW(&mainWc);

	HWND hWnd = CreateWindowExW(
		0,
		L"ServerInfoEditorMainClass",
		L"ServerInfo.bmd Editor (C++ Win32) - MU Online S22",
		WS_OVERLAPPEDWINDOW | WS_CLIPCHILDREN,
		CW_USEDEFAULT, CW_USEDEFAULT, 890, 760,
		nullptr, nullptr, hInstance, nullptr);

	if (!hWnd)
	{
		return 1;
	}

	ShowWindow(hWnd, nCmdShow);
	UpdateWindow(hWnd);

	if (initialPath.empty())
	{
		initialPath = FindDefaultServerInfoBmd();
	}
	if (!initialPath.empty())
	{
		LoadBmdFile(initialPath);
	}

	MSG msg{};
	while (GetMessageW(&msg, nullptr, 0, 0) > 0)
	{
		if (msg.message == WM_KEYDOWN && (GetKeyState(VK_CONTROL) & 0x8000) != 0)
		{
			if (msg.wParam == 'S')
			{
				OnSaveBmd();
				continue;
			}
			if (msg.wParam == 'O')
			{
				OnOpenBmd();
				continue;
			}
		}

		if (g_App.currentTab == 0 && IsDialogMessageW(g_App.hVisualPanel, &msg))
		{
			continue;
		}
		TranslateMessage(&msg);
		DispatchMessageW(&msg);
	}

	return static_cast<int>(msg.wParam);
}
