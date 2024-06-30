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
	eTypeKey[MAX_NAME_LENGTH],
	eModelPath[MAX_RESOURCE_PATH_LENGTH],
	eModelName[MAX_NAME_LENGTH]
};

enum _: ePlayerData {
	eEnable,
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
			new sTypeModel[MAX_NAME_LENGTH];
			new sModelPath[MAX_RESOURCE_PATH_LENGTH];
			new sModelName[MAX_NAME_LENGTH]

			while(!feof(hFile)) {
				fgets(hFile, sBuffer, charsmax(sBuffer));
				trim(sBuffer);

				if(sBuffer[0] == EOS || sBuffer[0] == ';') continue;

				if(parse(sBuffer, 
					sTypeModel, charsmax(sTypeModel), 
					sModelPath, charsmax(sModelPath), 
					sModelName, charsmax(sModelName)
				) == 3) {
					if(sTypeModel[0] == 'w' || sTypeModel[0] == 'm') {
						new sModel[64];
						formatex(sModel, charsmax(sModel), "models/player/%s/%s.mdl", sModelPath, sModelPath);
						if(file_exists(sModel)) {
							if(sModelName[0]) {
								precache_model(sModel);

								new sModelData[eModelData];
								sModelData[eTypeKey] = sTypeModel;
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
					else {
						log_amx("[WARNING] Incorrect Key for Model '%s'.", sModelPath);
					}
				}
			}
		}
	}
}