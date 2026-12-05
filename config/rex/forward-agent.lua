local SERVER = os.getenv("REX_FORWARD_SERVER")
local AGENT = os.getenv("HOME") .. "/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"

-- one forward per session; a repeated start replaces the session's earlier forward
local function forward(session_id)
  local _, err = rex.exec.start(
    { "rex", "-S", SERVER, "forward", "ssh-agent", "--agent", AGENT, "-s", session_id },
    { detach = true }
  )
  print((err and "failed " or "forwarding ") .. session_id .. (err and (": " .. err) or ""))
end

for _, session in ipairs(rex.call("session.list").sessions) do
  forward(session.session_id)
end

rex.on("session_created", function(_, ev)
  forward(ev.session.session_id)
end)
