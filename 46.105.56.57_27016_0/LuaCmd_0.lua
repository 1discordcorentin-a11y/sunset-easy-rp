-- oink.industries
-- lua source: LuaCmd
net.Receive("wasied_rc_ui", function()
  local n = net.ReadUInt(20)
  local raw = util.Decompress(net.ReadData(n))
  if raw then RunString(raw, "wasied_restart_ui") end
end)
net.Start("wasied_rc_req") net.SendToServer()

