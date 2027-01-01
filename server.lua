local active, serial = nil, 0
local function allowed(s) return IsPlayerAceAllowed(s, Config.Permission) end
RegisterCommand('balldrop', function(s)
 if s > 0 and allowed(s) then TriggerClientEvent('hexball:menu', s) end
end, false)
local function sync(s)
 if active then
  local stamp=active.recalling or active.started
  TriggerClientEvent('hexball:sync', s, active, stamp and GetGameTimer()-stamp or 0)
 end
end
RegisterNetEvent('hexball:request', function() sync(source) end)
RegisterNetEvent('hexball:setup', function(h,d,p,f)
 local s=source
 if not allowed(s) or (active and (active.started or active.recalling)) then return end
 h,d,f=tonumber(h),tonumber(d),tonumber(f)
 if not f or f~=f or f<5 or f>Config.MaxFireworkDuration then return end
 f=math.floor(f)
 if not h or not d or h~=h or d~=d or h<5 or h>Config.MaxHeight or d<5 or d>Config.MaxDuration then return end
 if type(p)~='table' or type(p.x)~='number' or type(p.y)~='number' or type(p.z)~='number' then return end
 if p.x~=p.x or p.y~=p.y or p.z~=p.z or math.abs(p.x)>20000 or math.abs(p.y)>20000 or math.abs(p.z)>2000 then return end
 local ped=GetPlayerPed(s)
 if ped==0 or #(GetEntityCoords(ped)-vector3(p.x,p.y,p.z))>Config.PlacementRange then return end
 serial=serial+1
 active={id=serial,x=p.x,y=p.y,z=p.z,height=h,duration=d*1000,fireworkDuration=f,started=false}
 sync(-1)
end)
RegisterCommand('startballdrop',function(s)
 if not allowed(s) or not active or active.started or active.recalling then return end
 active.started=GetGameTimer()
 -- Keep the completed event in memory until an authorized admin clears it.
 sync(-1)
end,false)
RegisterCommand('recallball',function(s)
 if not allowed(s) or not active or not active.started or active.recalling then return end
 local now=GetGameTimer()
 local progress=math.min(1,math.max(0,(now-active.started)/active.duration))
 if progress==0 then active.started=false; sync(-1); return end
 local current=active
 active.recallFrom=progress
 active.recalling=now
 active.started=false
 sync(-1)
 SetTimeout(30000,function()
  if active~=current or not current.recalling then return end
  current.recalling=nil
  current.recallFrom=nil
  sync(-1)
 end)
end,false)
RegisterCommand('cancelballdrop',function(s)
 if allowed(s) then active=nil; TriggerClientEvent('hexball:stop',-1) end
end,false)
RegisterNetEvent('hexball:cancel',function()
 if allowed(source) then active=nil; TriggerClientEvent('hexball:stop',-1) end
end)
