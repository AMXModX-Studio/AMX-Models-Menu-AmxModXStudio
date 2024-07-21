#include <amxmodx>
#include <reapi>

#define AUTHOR "NightMira"
#define VERSION "1.1.1"
#define PLUGIN "[ReAPI] Custom Model"

#define ACCESS ADMIN_LEVEL_H

new const MODELS_PER_PAGE = 7;

new const CUSTOM_MODELS_DIR[] = "custom_models";
new const CUSTOM_MODELS_FILE[] = "custom_models.ini";

new const MENU_MAIN_ID[] = "Main Menu"
new const MENU_MAN_MODELS_ID[] = "Man Models Menu"
new const MENU_WOMAN_MODELS_ID[] = "Woman Models Menu"
new const MENU_STEAM_MODELS_ID[] = "Steam Models Menu"
new const MENU_CUSTOM_MODELS_ID[] = "Custom Models Menu"

enum _: eModelData {
	eType[MAX_NAME_LENGTH],
	eTypeKey[MAX_NAME_LENGTH],
	eTypeValue[MAX_NAME_LENGTH],
	eModelPath[MAX_NAME_LENGTH],
	eModelName[MAX_NAME_LENGTH]
};

enum _: ePlayerData {
	eEnable,
	eCustom,
	eModel
}
new g_sPlayerModel[MAX_PLAYERS + 1][ePlayerData];

new Array:g_aMenuItems[MAX_PLAYERS + 1], g_iMenuPosition[MAX_PLAYERS + 1];
new Array:g_aModels;
new Array:g_aCustomModels;

public plugin_precache() {
	register_plugin(PLUGIN, VERSION, AUTHOR);

	g_aModels = ArrayCreate(eModelData, 0);
	g_aCustomModels = ArrayCreate(eModelData, 0);

	new sPath[MAX_RESOURCE_PATH_LENGTH];
	get_localinfo("amxx_configsdir", sPath, charsmax(sPath));
	formatex(sPath, charsmax(sPath), "%s/%s",sPath, CUSTOM_MODELS_DIR);

	if(!dir_exists(sPath))
		mkdir(sPath);

	formatex(sPath, charsmax(sPath), "%s/%s",sPath, CUSTOM_MODELS_FILE);

	if(file_exists(sPath)) {
		new hFile = fopen(sPath, "rt");
		if(hFile) {
			new iLine = 0;
			new sBuffer[128];
			new sType[MAX_NAME_LENGTH];
			new sTypeKey[MAX_NAME_LENGTH];
			new sTypeValue[MAX_NAME_LENGTH];
			new sModelPath[MAX_NAME_LENGTH];
			new sModelName[MAX_NAME_LENGTH];

			while(!feof(hFile)) {
				iLine++;
				new sModel[MAX_RESOURCE_PATH_LENGTH];
				fgets(hFile, sBuffer, charsmax(sBuffer));
				trim(sBuffer);

				if(sBuffer[0] == EOS || sBuffer[0] == ';') continue;
				
				if(parse(sBuffer, 
						sType, charsmax(sType),
						sTypeKey, charsmax(sTypeKey),
						sTypeValue, charsmax(sTypeValue),
						sModelPath, charsmax(sModelPath),
						sModelName, charsmax(sModelName)
					) == 5) {

					formatex(sModel, charsmax(sModel), "models/player/%s/%s.mdl", sModelPath, sModelPath);
					if(file_exists(sModel)) {
						if(sModelName[0]) {
							precache_model(sModel);

							new sModelData[eModelData];
							sModelData[eType] = sType;
							sModelData[eTypeKey] = sTypeKey;
							sModelData[eTypeValue] = sTypeValue;
							sModelData[eModelPath] = sModelPath;
							sModelData[eModelName] = sModelName;
							ArrayPushArray(g_aCustomModels, sModelData);
						}
						else {
							log_amx("[WARNING] No Name for Model '%s'.", sModelPath);
						}
					}
					else {
						log_amx("[WARNING] Model '%s' not found.", sModelPath);
					}
				}
				else if(parse(sBuffer, 
							sType, charsmax(sType),
							sTypeKey, charsmax(sTypeKey),
							sModelPath, charsmax(sModelPath),
							sModelName, charsmax(sModelName)
						) == 4) {

					formatex(sModel, charsmax(sModel), "models/player/%s/%s.mdl", sModelPath, sModelPath);
					if(file_exists(sModel)) {
						if(sModelName[0]) {
							precache_model(sModel);

							new sModelData[eModelData];
							sModelData[eType] = sType;
							sModelData[eTypeKey] = sTypeKey;
							sModelData[eTypeValue] = 0;
							sModelData[eModelPath] = sModelPath;
							sModelData[eModelName] = sModelName;
							ArrayPushArray(g_aModels, sModelData);
						}
						else {
							log_amx("[WARNING] No Name for Model '%s'.", sModelPath);
						}
					}
					else {
						log_amx("[WARNING] Model '%s' not found.", sModelPath);
					}
				}
			}
		}
	}
	else {
		set_fail_state("[CM] File '%s' not found!", sPath);
	}
	new i = ArraySize(g_aModels);
	server_print("[CM] Load %d models", i);
	i = ArraySize(g_aCustomModels);
	server_print("[CM] Load %d custom models", i);
}

public plugin_init() {
	new const cmds[][] = {
		"say /mdpl", "say_team /mdpl", "mdpl"
	};
	for(new i = 0; i < sizeof(cmds); i++) {
		register_clcmd(cmds[i], "@Command_Menu");
	}
	for (new i = 1; i <= MaxClients; i++) {
		g_aMenuItems[i] = ArrayCreate(1, 0);
	}

	register_dictionary("custom_model.txt");

	register_menucmd(register_menuid(MENU_MAIN_ID), 1023, "@Handel_MainMenu");
	register_menucmd(register_menuid(MENU_MAN_MODELS_ID), 1023, "@Handle_ManMenu");
	register_menucmd(register_menuid(MENU_WOMAN_MODELS_ID), 1023, "@Handle_WomanMenu");
	register_menucmd(register_menuid(MENU_STEAM_MODELS_ID), 1023, "@Handle_SteamMenu");
	register_menucmd(register_menuid(MENU_CUSTOM_MODELS_ID), 1023, "@Handle_CustomMenu");

	RegisterHookChain(RG_CBasePlayer_Spawn, "fwdPlayerSpawn_Post", true);
	RegisterHookChain(RG_CBasePlayer_SetClientUserInfoModel, "fwdSetClientUserInfoModel_Pre", false);

}

public client_putinserver(iPlayer) {
	g_sPlayerModel[iPlayer][eEnable] = false;
	g_sPlayerModel[iPlayer][eCustom] = false;
	g_sPlayerModel[iPlayer][eModel] = -1;
}

@Command_Menu(iPlayer) {
	return Show_MainMenu(iPlayer);
}

Show_MainMenu(iPlayer) {
	new iFlags = get_user_flags(iPlayer);
	SetGlobalTransTarget(iPlayer);

	new sMenu[MAX_MENU_LENGTH], iKeys = (1<<1|1<<2|1<<4|1<<9), 
	iLen = formatex(sMenu, charsmax(sMenu), "\w%l^n^n", "CM_MENU_MAIN_TITLE");
	if(g_sPlayerModel[iPlayer][eEnable]) {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r1. \y%l^n", "CM_MENU_MAIN_TAKEOFF");
		iKeys |= (1<<0);
	}
	else {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\d1. %l^n", "CM_MENU_MAIN_TAKEOFF");
	}
	if(iFlags & ACCESS) {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r2. \y%l^n", "CM_MENU_MAIN_MAN");
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r3. \y%l^n", "CM_MENU_MAIN_WOMAN");
		iKeys |= (1<<1|1<<1);
	}
	else {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\d2. %l^n", "CM_MENU_MAIN_MAN");
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\d3. %l^n", "CM_MENU_MAIN_WOMAN");
	}
	if(is_user_steam(iPlayer)) {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r4. \y%l^n", "CM_MENU_MAIN_STEAM");
		iKeys |= (1<<3);
	}
	else {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\d4. %l^n", "CM_MENU_MAIN_STEAM");
	}
	iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r5. \y%l^n", "CM_MENU_MAIN_CUSTOM");

	formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r0. %l", "CM_MENU_EXIT");

	return show_menu(iPlayer, iKeys, sMenu, -1, MENU_MAIN_ID);
}

@Handel_MainMenu(iPlayer, iKey) {
	switch(iKey) {
		case 0: {
			@TakeOff(iPlayer);
			return Show_MainMenu(iPlayer);
		}
		case 1: {
			return Show_ManMenu(iPlayer);
		}
		case 2: {
			return Show_WomanMenu(iPlayer);
		}
		case 3: {
			return Show_SteamMenu(iPlayer);
		}
		case 4: {
			return Show_CustomMenu(iPlayer);
		}
	}
	return 0;
}

Show_ManMenu(iPlayer, iPage = 0) {
	if(iPage < 0) return Show_MainMenu(iPlayer);

	ArrayClear(g_aMenuItems[iPlayer]);

	new iAllModelsNum = ArraySize(g_aModels);
	new aModelData[eModelData];

	for(new i = 0; i < iAllModelsNum; i++) {
		ArrayGetArray(g_aModels, i, aModelData);
		if(aModelData[eTypeKey] == 'm') {
			ArrayPushCell(g_aMenuItems[iPlayer], i);
		}
	}

	new iItemNum = ArraySize(g_aMenuItems[iPlayer]);
	new bool:bSinglePage = bool:(iItemNum < 10);
	new iItemPerPage = bSinglePage ? 9 : MODELS_PER_PAGE;
	new i = min(iPage * iItemPerPage, iItemNum);
	new iStart = i - (i % iItemPerPage);
	new iEnd = min(iStart + iItemPerPage, iItemNum);

	g_iMenuPosition[iPlayer] = iStart / iItemPerPage;

	new sMenu[MAX_MENU_LENGTH], iItem, iKeys, iModel, iLen;

	SetGlobalTransTarget(iPlayer);

	if(bSinglePage) {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l^n^n", "CM_MENU_MAN_TITLE");
	}
	else {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l \r[%d|%d]^n^n", "CM_MENU_MAN_TITLE", g_iMenuPosition[iPlayer]+1, ((iItemNum - 1) / iItemPerPage) + 1);
	}

	for(i = iStart; i < iEnd; i++, iItem++) {
		iModel = ArrayGetCell(g_aMenuItems[iPlayer], i);
		ArrayGetArray(g_aModels, iModel, aModelData);

		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r%d. \y%s^n", iItem + 1, aModelData[eModelName]);
		iKeys |= (1<< iItem);
	}

	if(bSinglePage) {
		for(i = iItem; i < MODELS_PER_PAGE; i++) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n");
		}

		if(iEnd < iItemNum) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r8. %l", "CM_MENU_NEXT");
			iKeys |= (1<<7);
		}
		else if(g_iMenuPosition[iPlayer]) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\d8. %l", "CM_MENU_NEXT");
		}
	}

	iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r9. %l", "CM_MENU_BACK");
	formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r0. %l", "CM_MENU_EXIT");
	iKeys |= (1<<8|1<<9);

	return show_menu(iPlayer, iKeys, sMenu, -1, MENU_MAN_MODELS_ID);
}

@Handle_ManMenu(iPlayer, iKey) {
	if(iKey == 9) {
		return PLUGIN_HANDLED;
	}
	switch(iKey) {
		case 7: {
			return Show_ManMenu(iPlayer, ++g_iMenuPosition[iPlayer]);
		}
		case 8:{
			return Show_ManMenu(iPlayer, --g_iMenuPosition[iPlayer]);
		}
		default: {
			new iModelId = ArrayGetCell(g_aMenuItems[iPlayer], g_iMenuPosition[iPlayer] * MODELS_PER_PAGE + iKey);
			@TakeOn(iPlayer, iModelId, .iCustom = 0);
			return Show_ManMenu(iPlayer, g_iMenuPosition[iPlayer]);
		}
	}
	return PLUGIN_HANDLED;
}

Show_WomanMenu(iPlayer, iPage = 0) {
	if(iPage < 0) return Show_MainMenu(iPlayer);

	ArrayClear(g_aMenuItems[iPlayer]);

	new iAllModelsNum = ArraySize(g_aModels);
	new aModelData[eModelData];

	for(new i = 0; i < iAllModelsNum; i++) {
		ArrayGetArray(g_aModels, i, aModelData);
		if(aModelData[eTypeKey] == 'w') {
			ArrayPushCell(g_aMenuItems[iPlayer], i);
		}
	}

	new iItemNum = ArraySize(g_aMenuItems[iPlayer]);
	new bool:bSinglePage = bool:(iItemNum < 10);
	new iItemPerPage = bSinglePage ? 9 : MODELS_PER_PAGE;
	new i = min(iPage * iItemPerPage, iItemNum);
	new iStart = i - (i % iItemPerPage);
	new iEnd = min(iStart + iItemPerPage, iItemNum);

	g_iMenuPosition[iPlayer] = iStart / iItemPerPage;

	new sMenu[MAX_MENU_LENGTH], iItem, iKeys, iModel, iLen;

	SetGlobalTransTarget(iPlayer);

	if(bSinglePage) {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l^n^n", "CM_MENU_WOMAN_TITLE");
	}
	else {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l \r[%d|%d]^n^n", "CM_MENU_WOMAN_TITLE", g_iMenuPosition[iPlayer]+1, ((iItemNum - 1) / iItemPerPage) + 1);
	}

	for(i = iStart; i < iEnd; i++, iItem++) {
		iModel = ArrayGetCell(g_aMenuItems[iPlayer], i);
		ArrayGetArray(g_aModels, iModel, aModelData);

		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r%d. \y%s^n", iItem + 1, aModelData[eModelName]);
		iKeys |= (1<< iItem);
	}

	if(bSinglePage) {
		for(i = iItem; i < MODELS_PER_PAGE; i++) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n");
		}

		if(iEnd < iItemNum) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r8. %l", "CM_MENU_NEXT");
			iKeys |= (1<<7);
		}
		else if(g_iMenuPosition[iPlayer]) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\d8. %l", "CM_MENU_NEXT");
		}
	}

	iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r9. %l", "CM_MENU_BACK");
	formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r0. %l", "CM_MENU_EXIT");
	iKeys |= (1<<8|1<<9);

	return show_menu(iPlayer, iKeys, sMenu, -1, MENU_WOMAN_MODELS_ID);
}

@Handle_WomanMenu(iPlayer, iKey) {
	if(iKey == 9) {
		return PLUGIN_HANDLED;
	}
	switch(iKey) {
		case 7: {
			return Show_WomanMenu(iPlayer, ++g_iMenuPosition[iPlayer]);
		}
		case 8:{
			return Show_WomanMenu(iPlayer, --g_iMenuPosition[iPlayer]);
		}
		default: {
			new iModelId = ArrayGetCell(g_aMenuItems[iPlayer], g_iMenuPosition[iPlayer] * MODELS_PER_PAGE + iKey);
			@TakeOn(iPlayer, iModelId, .iCustom = 0);
			return Show_WomanMenu(iPlayer, g_iMenuPosition[iPlayer]);
		}
	}
	return PLUGIN_HANDLED;
}

Show_SteamMenu(iPlayer, iPage = 0) {
	if(iPage < 0) return Show_MainMenu(iPlayer);

	ArrayClear(g_aMenuItems[iPlayer]);

	new iAllModelsNum = ArraySize(g_aModels);
	new aModelData[eModelData];

	for(new i = 0; i < iAllModelsNum; i++) {
		ArrayGetArray(g_aModels, i, aModelData);
		if(aModelData[eTypeKey] == 's') {
			ArrayPushCell(g_aMenuItems[iPlayer], i);
		}
	}

	new iItemNum = ArraySize(g_aMenuItems[iPlayer]);
	new bool:bSinglePage = bool:(iItemNum < 10);
	new iItemPerPage = bSinglePage ? 9 : MODELS_PER_PAGE;
	new i = min(iPage * iItemPerPage, iItemNum);
	new iStart = i - (i % iItemPerPage);
	new iEnd = min(iStart + iItemPerPage, iItemNum);

	g_iMenuPosition[iPlayer] = iStart / iItemPerPage;

	new sMenu[MAX_MENU_LENGTH], iItem, iKeys, iModel, iLen;

	SetGlobalTransTarget(iPlayer);

	if(bSinglePage) {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l^n^n", "CM_MENU_STEAM_TITLE");
	}
	else {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l \r[%d|%d]^n^n", "CM_MENU_STEAM_TITLE", g_iMenuPosition[iPlayer]+1, ((iItemNum - 1) / iItemPerPage) + 1);
	}

	for(i = iStart; i < iEnd; i++, iItem++) {
		iModel = ArrayGetCell(g_aMenuItems[iPlayer], i);
		ArrayGetArray(g_aModels, iModel, aModelData);

		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r%d. \y%s^n", iItem + 1, aModelData[eModelName]);
		iKeys |= (1<< iItem);
	}

	if(bSinglePage) {
		for(i = iItem; i < MODELS_PER_PAGE; i++) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n");
		}

		if(iEnd < iItemNum) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r8. %l", "CM_MENU_NEXT");
			iKeys |= (1<<7);
		}
		else if(g_iMenuPosition[iPlayer]) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\d8. %l", "CM_MENU_NEXT");
		}
	}

	iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r9. %l", "CM_MENU_BACK");
	formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r0. %l", "CM_MENU_EXIT");
	iKeys |= (1<<8|1<<9);

	return show_menu(iPlayer, iKeys, sMenu, -1, MENU_STEAM_MODELS_ID);
}

@Handle_SteamMenu(iPlayer, iKey) {
	if(iKey == 9) {
		return PLUGIN_HANDLED;
	}
	switch(iKey) {
		case 7: {
			return Show_SteamMenu(iPlayer, ++g_iMenuPosition[iPlayer]);
		}
		case 8:{
			return Show_SteamMenu(iPlayer, --g_iMenuPosition[iPlayer]);
		}
		default: {
			new iModelId = ArrayGetCell(g_aMenuItems[iPlayer], g_iMenuPosition[iPlayer] * MODELS_PER_PAGE + iKey);
			@TakeOn(iPlayer, iModelId, .iCustom = 0);
			return Show_SteamMenu(iPlayer, g_iMenuPosition[iPlayer]);
		}
	}
	return PLUGIN_HANDLED;
}

Show_CustomMenu(iPlayer, iPage = 0) {
	if(iPage < 0) return Show_MainMenu(iPlayer);

	new sSteam[MAX_NAME_LENGTH]; get_user_authid(iPlayer, sSteam, charsmax(sSteam));
	new sName[MAX_NAME_LENGTH]; get_user_name(iPlayer, sName, charsmax(sName));
	new sIp[MAX_NAME_LENGTH]; get_user_ip(iPlayer, sIp, charsmax(sIp), 1);
	new iFlags = get_user_flags(iPlayer);

	ArrayClear(g_aMenuItems[iPlayer]);

	new iAllModelsNum = ArraySize(g_aCustomModels);
	new aModelData[eModelData];

	for(new i = 0; i < iAllModelsNum; i++) {
		ArrayGetArray(g_aCustomModels, i, aModelData);
		if(aModelData[eTypeKey] == 's') {
			if(equal(aModelData[eTypeValue], sSteam)) {
				ArrayPushCell(g_aMenuItems[iPlayer], i);
			}
		}
		if(aModelData[eTypeKey] == 'n') {
			if(equal(aModelData[eTypeValue], sName)) {
				ArrayPushCell(g_aMenuItems[iPlayer], i);
			}
		}
		if(aModelData[eTypeKey] == 'i') {
			if(equal(aModelData[eTypeValue], sIp)) {
				ArrayPushCell(g_aMenuItems[iPlayer], i);
			}
		}
		if(aModelData[eTypeKey] == 'f') {
			if(iFlags & read_flags(aModelData[eTypeValue])) {
				ArrayPushCell(g_aMenuItems[iPlayer], i);
			}
		}
	}

	new iItemNum = ArraySize(g_aMenuItems[iPlayer]);
	new bool:bSinglePage = bool:(iItemNum < 10);
	new iItemPerPage = bSinglePage ? 9 : MODELS_PER_PAGE;
	new i = min(iPage * iItemPerPage, iItemNum);
	new iStart = i - (i % iItemPerPage);
	new iEnd = min(iStart + iItemPerPage, iItemNum);

	g_iMenuPosition[iPlayer] = iStart / iItemPerPage;

	new sMenu[MAX_MENU_LENGTH], iItem, iKeys, iModel, iLen;

	SetGlobalTransTarget(iPlayer);

	if(bSinglePage) {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l^n^n", "CM_MENU_CUSTOM_TITLE");
	}
	else {
		iLen = formatex(sMenu, charsmax(sMenu), "\w%l \r[%d|%d]^n^n", "CM_MENU_CUSTOM_TITLE", g_iMenuPosition[iPlayer]+1, ((iItemNum - 1) / iItemPerPage) + 1);
	}

	for(i = iStart; i < iEnd; i++, iItem++) {
		iModel = ArrayGetCell(g_aMenuItems[iPlayer], i);
		ArrayGetArray(g_aCustomModels, iModel, aModelData);

		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\r%d. \y%s^n", iItem + 1, aModelData[eModelName]);
		iKeys |= (1<< iItem);
	}

	if(bSinglePage) {
		for(i = iItem; i < MODELS_PER_PAGE; i++) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n");
		}

		if(iEnd < iItemNum) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r8. %l", "CM_MENU_NEXT");
			iKeys |= (1<<7);
		}
		else if(g_iMenuPosition[iPlayer]) {
			iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\d8. %l", "CM_MENU_NEXT");
		}
	}

	iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r9. %l", "CM_MENU_BACK");
	formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\r0. %l", "CM_MENU_EXIT");
	iKeys |= (1<<8|1<<9);

	return show_menu(iPlayer, iKeys, sMenu, -1, MENU_CUSTOM_MODELS_ID);
}

@Handle_CustomMenu(iPlayer, iKey) {
	if(iKey == 9) {
		return PLUGIN_HANDLED;
	}
	switch(iKey) {
		case 7: {
			return Show_CustomMenu(iPlayer, ++g_iMenuPosition[iPlayer]);
		}
		case 8:{
			return Show_CustomMenu(iPlayer, --g_iMenuPosition[iPlayer]);
		}
		default: {
			new iModelId = ArrayGetCell(g_aMenuItems[iPlayer], g_iMenuPosition[iPlayer] * MODELS_PER_PAGE + iKey);
			@TakeOn(iPlayer, iModelId, .iCustom = 1);
			return Show_CustomMenu(iPlayer, g_iMenuPosition[iPlayer]);
		}
	}
	return PLUGIN_HANDLED;
}

@TakeOff(iPlayer) {
	SetGlobalTransTarget(iPlayer);
	client_print_color(iPlayer, print_team_default, "^1[^4%l^1] ^3%l", "CM_PREFIX", "CM_CHAT_TAKEOFF");
	g_sPlayerModel[iPlayer][eEnable] = false;
	g_sPlayerModel[iPlayer][eModel] = -1;
	if(is_user_alive(iPlayer)) {
		rg_reset_user_model(iPlayer);
	}
}

@TakeOn(iPlayer, iModel, iCustom) {
	new aModelData[eModelData];
	if(iCustom) {
		ArrayGetArray(g_aCustomModels, iModel, aModelData);
	}
	else {
		ArrayGetArray(g_aModels, iModel, aModelData);
	}
	SetGlobalTransTarget(iPlayer);
	client_print_color(iPlayer, print_team_default, "^1[^4%l^1] ^3%l", "CM_PREFIX", "CM_CHAT_TAKEON", aModelData[eModelName]);
	g_sPlayerModel[iPlayer][eEnable] = true;
	g_sPlayerModel[iPlayer][eCustom] = bool:iCustom;
	g_sPlayerModel[iPlayer][eModel] = iModel;
	if(is_user_alive(iPlayer)) {
		rg_set_user_model(iPlayer, aModelData[eModelPath]);
	}
}

public fwdPlayerSpawn_Post(iPlayer) {
	if(!is_user_alive(iPlayer))
		return;
	
	new aModelData[eModelData];
	if(g_sPlayerModel[iPlayer][eEnable]) {
		if(g_sPlayerModel[iPlayer][eCustom]) {
			ArrayGetArray(g_aCustomModels, g_sPlayerModel[iPlayer][eModel], aModelData);
			rg_set_user_model(iPlayer, aModelData[eModelPath]);
		}
		else {
			ArrayGetArray(g_aModels, g_sPlayerModel[iPlayer][eModel], aModelData);
			rg_set_user_model(iPlayer, aModelData[eModelPath]);
		}
	}
}

public fwdSetClientUserInfoModel_Pre(const iPlayer, infobuffer[], szNewModel[]) {
	new aModelData[eModelData];
	if(g_sPlayerModel[iPlayer][eEnable]) {
		if(g_sPlayerModel[iPlayer][eCustom]) {
			ArrayGetArray(g_aCustomModels, g_sPlayerModel[iPlayer][eModel], aModelData);
		}
		else {
			ArrayGetArray(g_aModels, g_sPlayerModel[iPlayer][eModel], aModelData);
		}

		if(strcmp(szNewModel, aModelData[eModelPath]) != 0)
			SetHookChainArg(3, ATYPE_STRING, aModelData[eModelPath]);
	}		
	return HC_CONTINUE;
}

public plugin_natives() {
	server_print("*--------------------------------------------------*");
	server_print("[ReAPI] Custom Models + Menu");
	server_print("Copyright (c) 2024 AMXModX Studio");
	server_print("Author NightMira");
	server_print("All rights reserved");
	server_print("*--------------------------------------------------*");
}