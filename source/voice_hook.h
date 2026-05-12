#pragma once
#include <string>

bool InstallVoiceHook();
void UninstallVoiceHook();

std::string GetSteamID64ForKey(int key);
void EraseSteamIdKey(int key);
