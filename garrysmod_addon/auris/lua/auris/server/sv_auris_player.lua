-- Player lookup and per-player rate limiting for flush signals.
-- Centralised here so sv_auris_feed and sv_auris_poll stay free of player logic.

-- One flush signal per player per this many seconds.
-- Below 0.5 s a modified client could spam auris.Flush on every frame.
local FLUSH_INTERVAL = 0.5

---@type table<string, number>  SteamID64 → earliest allowed next flush time
local _flushTimes = {}

-- Returns nil instead of an invalid entity so callers skip IsValid boilerplate.
---@param sid string
---@return Player|nil
function Auris.GetPlayerBySID64(sid)
    for _, ply in ipairs(player.GetAll()) do
        if ply:SteamID64() == sid then return ply end
    end
    return nil
end

---@param ply Player
---@return boolean  true = allowed, false = rate limited
function Auris.CheckRateLimit(ply)
    local sid = ply:SteamID64()
    if (_flushTimes[sid] or 0) > CurTime() then return false end
    _flushTimes[sid] = CurTime() + FLUSH_INTERVAL
    return true
end

-- Cleans up per-player state so long-running servers do not accumulate
-- stale entries indefinitely. The C++ audio buffer only erases a key when
-- Flush() is called from the end-voice netmsg path; if a player DCs while
-- talking (or never sends the netmsg) their unflushed PCM stays in m_buffers
-- for the lifetime of the process. DropUser releases both the audio buffer
-- entry and the steamid map entry for that player.
hook.Add("PlayerDisconnected", "Auris_CleanPlayerState", function(ply)
    _flushTimes[ply:SteamID64()] = nil
    if auris and auris.DropUser then
        auris.DropUser(ply:AccountID())
    end
end)
