#include <amxmodx>
#include <reapi>

#define AUTHOR "NightMira"
#define VERSION "1.0"
#define PLUGIN "[ReAPI] Custom Model + Menu"

#define ACCESS ADMIN_LEVEL_H

new const MODELS_PER_PAGE = 8;

new const CUSTOM_MODELS_DIR[] = "custom_models";
new const CUSTOM_MODELS_FILE[] = "custom_models.ini";

new const MENU_MAIN_ID[] = "Main Menu"
new const MENU_MAN_MODELS_ID[] = "Man Models Menu"
new const MENU_WOMAN_MODELS_ID[] = "Woman Models Menu"

enum _: eModelData {
	eTypeKey,
	eModelPath[MAX_RESOURCE_PATH_LENGTH],
	eModelName[MAX_NAME_LENGTH]
};

enum _: ePlayerData {
	eEnable,
	eModel
}
new g_sPlayerModel[MAX_PLAYERS + 1][ePlayerData];
new Array:g_aModels;

public plugin_precache() {
	register_plugin(PLUGIN, VERSION, AUTHOR);

	g_aModels = ArrayCreate(eModelData, 0);

	new sPath[MAX_RESOURCE_PATH_LENGTH];
	get_localinfo("amxx_configsdir", sPath, charsmax(sPath));
	formatex(sPath, charsmax(sPath), "/%s", CUSTOM_MODELS_DIR);

	if(!dir_exists(sPath))
		mkdir(sPath);

	formatex(sPath, charsmax(sPath), "/%s", CUSTOM_MODELS_FILE);

	if(file_exists(sPath)) {
		new hFile = fopen(sPath, "rt");
		if(hFile) {
			new sBuffer[128];
			new sTypeModel;
			new sModelPath[MAX_RESOURCE_PATH_LENGTH];
			new sModelName[MAX_NAME_LENGTH]

			while(!feof(hFile)) {
				fgets(hFile, sBuffer, charsmax(sBuffer));

				if(sBuffer[0] == EOS || sBuffer[0] == ';')
					continue;
			}
		}
	}
}

public plugin_init() {
	new const cmds[][] = {
		"say /mdpl", "say_team /mdpl", "mdpl"
	};
	for(new i = 0; i < sizeof(cmds); i++) {
		register_clcmd(cmds[i], "@command_Menu");
	}
	register_menucmd(register_menuid(MENU_MAIN_ID), 1023, "@Handel_MainMenu");
	register_menucmd(register_menuid(MENU_MAN_MODELS_ID), 1023, "@Handle_ManMenu");
	register_menucmd(register_menuid(MENU_WOMAN_MODELS_ID), 1023, "@Handle_WomanMenu");
}

@Command_Menu(iPlayer) {
	new iFlags = get_user_flags(iPlayer);
	if(iFlags & ACCESS) {
		return Show_MainMenu(iPlayer);
	}
	return 0;
}

Show_MainMenu(iPlayer) {
	SetGlobalTransTarget(iPlayer);

	new sMenu[512], iKeys = (1<<1|1<<2|1<<9), 
	iLen = formatex(sMenu, charsmax(sMenu), "\w%l^n^n", "CM_MENU_MAIN_TITLE");
	if(g_sPlayerModel[iPlayer][eEnable]) {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\w1. \y%l^n", "CM_MENU_MAIN_TAKEOFF");
		iKeys |= (1<<0);
	}
	else {
		iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\d1. %l^n", "CM_MENU_MAIN_TAKEOFF");
	}
	iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\w2. \y%l^n", "CM_MENU_MAIN_MAN");
	iLen += formatex(sMenu[iLen], charsmax(sMenu) - iLen, "\w3. \y%l^n", "CM_MENU_MAIN_WOMAN");

	formatex(sMenu[iLen], charsmax(sMenu) - iLen, "^n\w0. \r%l", "CM_MENU_EXIT");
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
	}
	return 0;
}