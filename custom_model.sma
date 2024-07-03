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
	eDefault[MAX_NAME_LENGTH],
	eModel
}
new g_sPlayerModel[MAX_PLAYERS + 1];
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

@TakeOff(iPlayer) {
	SetGlobalTransTarget(iPlayer);
	client_print_color(iPlayer, print_team_default, "^1[^4%l^1 ^3%l", "CM_PREFIX", "CM_CHAT_TAKEOFF");
	g_sPlayerModel[iPlayer][eModel] = -1;
	if(is_user_alive(iPlayer)) {
		rg_reset_user_model(iPlayer);
	}
}
@TakeOn(iPlayer, iModel) {
	new aModelData[eModelData];
	ArrayGetArray(g_aModels, iModel, aModelData);

	SetGlobalTransTarget(iPlayer);
	client_print_color(iPlayer, print_team_default, "^1[^4%l^1 ^3%l", "CM_PREFIX", "CM_CHAT_TAKEON", aModelData[eModelName]);
	g_sPlayerModel[iPlayer][eModel] = iModel;
	if(is_user_alive(iPlayer)) {
		rg_set_user_model(iPlayer, aModelData[eModelPath]);
	}
}