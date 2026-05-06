// Whisper backend stripped — declarations kept as stubs so the OpenAI path
// (steam voice decode + audio buffer + FlushRaw) compiles unchanged.
#pragma once
#include <string>
#include <vector>

struct TranscriptResult {
    int key;
    std::string text;
};

struct TranscriptJob {
    int key;
    std::vector<float> audio;
};

bool InitWhisper(const std::string& modelPath);
void ShutdownWhisper();
void QueueTranscription(int key, std::vector<float> audio);
bool PollResult(TranscriptResult& out);
