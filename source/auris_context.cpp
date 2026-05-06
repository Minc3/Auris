// Whisper backend stripped — only OpenAI remote path is supported.
// These stubs let lua_bindings.cpp compile without pulling in whisper.cpp/ggml,
// which removes the static-initializer self-conflict that fired on dlopen.
#include "auris_context.h"

bool InitWhisper(const std::string& /*modelPath*/) {
    return false;  // local backend unavailable; Lua falls back to OpenAI path
}

void ShutdownWhisper() {}

void QueueTranscription(int /*key*/, std::vector<float> /*audio*/) {}

bool PollResult(TranscriptResult& /*out*/) { return false; }
