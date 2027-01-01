local event, origin, objects, orb, sparkle = nil, 0, {}, nil, nil
local generation=0
local nextDistance, near, detail, detailTarget, detailTime = 0, false, 240, 240, 0
local lastOrbZ
local lastFire,lastUI=0,0
local function clear()
 generation=generation+1
 if sparkle then StopParticleFxLooped(sparkle,false); sparkle=nil end
 for _,o in ipairs(objects) do DeleteEntity(o) end
 objects={}; orb=nil; lastOrbZ=nil
end
local function model(name)
 local h=joaat(name)
 if not IsModelInCdimage(h) then return nil end
 RequestModel(h); local untilTime=GetGameTimer()+3000
 while not HasModelLoaded(h) and GetGameTimer()<untilTime do Wait(0) end
 return HasModelLoaded(h) and h or nil
end
local function spawn(h,x,y,z,solid)
 local o=CreateObjectNoOffset(h,x,y,z,false,false,false)
 if o==0 then return nil end
 FreezeEntityPosition(o,true)
 SetEntityCollision(o,solid==true,true)
 SetEntityLodDist(o,1000)
 if solid then
  SetEntityVisible(o,true,false)
  SetEntityAlpha(o,255,false)
  SetEntityLoadCollisionFlag(o,true,1)
 end
 objects[#objects+1]=o; return o
end
local function build(e)
 local g=generation
 local p=model(Config.Pole); local b=model(Config.Orb)
 if g~=generation or event~=e then return end
 if p then
  for z=0,e.height-0.01,Config.PoleSpacing do spawn(p,e.x,e.y,e.z+z,true) end
  SetModelAsNoLongerNeeded(p)
 end
 if b then orb=spawn(b,e.x,e.y,e.z+e.height); if orb then SetEntityAlpha(orb,0,false) end; SetModelAsNoLongerNeeded(b) end
end
local placement, preview = nil, nil
local function menu()
 SetNuiFocus(true,true); SendNUIMessage({type='menu',placed=placement~=nil})
end
RegisterNetEvent('hexball:menu',menu)
RegisterNUICallback('close',function(_,cb) SetNuiFocus(false,false); cb({ok=true}) end)
local function clearPreview()
 if preview then for _,o in ipairs(preview.props) do DeleteEntity(o.entity) end end
 preview=nil
end
RegisterNUICallback('preview',function(data,cb)
 local h=tonumber(data.height)
 if not h or h<5 or h>Config.MaxHeight or preview then cb({ok=false}); return end
 SetNuiFocus(false,false); cb({ok=true})
 local p=GetEntityCoords(PlayerPedId()); local f=GetEntityForwardVector(PlayerPedId())
 preview={pos=p+f*5,height=h,props={},aim=true}
 local v=preview
 CreateThread(function()
  local hash=model(Config.Pole)
  if preview~=v then return end
  if hash then
   for z=0,h-0.01,Config.PoleSpacing do
    local o=CreateObjectNoOffset(hash,v.pos.x,v.pos.y,v.pos.z+z,false,false,false)
    if o~=0 then FreezeEntityPosition(o,true); SetEntityCollision(o,false,false); SetEntityAlpha(o,180,false); v.props[#v.props+1]={entity=o,offset=z} end
   end
   SetModelAsNoLongerNeeded(hash)
  end
  while preview==v do
   local cam=GetGameplayCamCoord(); local rot=GetGameplayCamRot(2)
   local pitch,yaw=math.rad(rot.x),math.rad(rot.z)
   local dir=vector3(-math.sin(yaw)*math.cos(pitch),math.cos(yaw)*math.cos(pitch),math.sin(pitch))
   if v.aim then
    local target=cam+dir*60.0
    local ray=StartExpensiveSynchronousShapeTestLosProbe(cam.x,cam.y,cam.z,target.x,target.y,target.z,1,PlayerPedId(),7)
    local _,hit,point=GetShapeTestResult(ray)
    if hit==1 then v.pos=point end
   end
   for _,key in ipairs({172,173,174,175,38,177,20}) do DisableControlAction(0,key,true) end
   if IsDisabledControlJustPressed(0,20) then v.aim=not v.aim end
   local step=IsControlPressed(0,21) and 0.025 or 0.15
   local dx,dy=0,0
   if IsDisabledControlPressed(0,172) then dy=dy+step end
   if IsDisabledControlPressed(0,173) then dy=dy-step end
   if IsDisabledControlPressed(0,174) then dx=dx-step end
   if IsDisabledControlPressed(0,175) then dx=dx+step end
   if dx~=0 or dy~=0 then v.aim=false; v.pos=v.pos+vector3(dx,dy,0) end
   local ok,gz=GetGroundZFor_3dCoord(v.pos.x,v.pos.y,v.pos.z+50,false)
   if ok then v.pos=vector3(v.pos.x,v.pos.y,gz) end
   for _,o in ipairs(v.props) do SetEntityCoordsNoOffset(o.entity,v.pos.x,v.pos.y,v.pos.z+o.offset,false,false,false) end
   local t=GetGameTimer()/500
   DrawMarker(28,v.pos.x,v.pos.y,v.pos.z+h,0,0,0,0,0,0,Config.OrbRadius*2,Config.OrbRadius*2,Config.OrbRadius*2,math.floor((math.sin(t)+1)*127),math.floor((math.sin(t+2.094)+1)*127),math.floor((math.sin(t+4.188)+1)*127),255,false,false,2,false,nil,nil,false)
   DrawMarker(1,v.pos.x,v.pos.y,v.pos.z,0,0,0,0,0,0,1.0,1.0,0.15,255,180,255,180,false,false,2,false,nil,nil,false)
   BeginTextCommandDisplayHelp('STRING'); AddTextComponentSubstringPlayerName('~INPUT_CONTEXT~ Confirm | Backspace Cancel | Z Aim/Freeze | Arrows Move | Shift Fine'); EndTextCommandDisplayHelp(0,false,false,-1)
   if IsDisabledControlJustPressed(0,38) then
    if #(GetEntityCoords(PlayerPedId())-v.pos)<=Config.PlacementRange then placement={x=v.pos.x,y=v.pos.y,z=v.pos.z}; clearPreview(); menu() end
   elseif IsDisabledControlJustPressed(0,177) then clearPreview(); menu() end
   Wait(0)
  end
 end)
end)
RegisterNUICallback('start',function(data,cb)
 if not placement then cb({ok=false}); menu(); return end
 TriggerServerEvent('hexball:setup',data.height,data.duration,placement,data.fireworks)
 placement=nil; SetNuiFocus(false,false); cb({ok=true})
end)
RegisterNUICallback('cancel',function(_,cb) TriggerServerEvent('hexball:cancel'); SetNuiFocus(false,false); cb({ok=true}) end)
RegisterNetEvent('hexball:sync',function(e,elapsed)
 if not event or event.id~=e.id then clear() end; event=e; origin=GetGameTimer()-elapsed; nextDistance=0; lastFire=0
end)
RegisterNetEvent('hexball:stop',function() event=nil; near=false; nextDistance=0; clear(); SendNUIMessage({type='hide'}) end)
CreateThread(function() Wait(1500); TriggerServerEvent('hexball:request') end)
local function color(t)
 return (math.sin(t)+1)/2,(math.sin(t+2.094)+1)/2,(math.sin(t+4.188)+1)/2
end
local glitterColors={{255,80,190},{65,235,255},{180,95,255},{255,220,75},{95,255,135},{90,140,255},{255,255,255}}
local sin,cos,sqrt,floor=math.sin,math.cos,math.sqrt,math.floor
local radius=Config.OrbRadius*Config.MarkerRadiusFactor
local glitter={}
-- Interleave latitude bands so every detail level covers the whole sphere.
for j=0,239 do
 local i=(j*97)%240+1
 local u=1-2*(i-0.5)/240
 local a=i*2.399963
 local q=sqrt(1-u*u)
 local ca,sa=cos(a),sin(a)
 local nx,ny,nz=q*ca,q*sa,u
 local c=glitterColors[(i-1)%#glitterColors+1]
 glitter[j+1]={nx=nx,ny=ny,nz=nz,tx=-sa,ty=ca,bx=-u*ca,by=-u*sa,bz=q,
  phase=i*2.7,period=230+(i%9)*45,c=c}
end
local clockVisible=false
local lastSeconds
CreateThread(function()
 while true do
  if not event then Wait(500) else
   local e=event; local now=GetGameTimer(); local elapsed=e.started and math.max(0,now-origin) or 0
   local remaining=math.max(0,e.duration-elapsed)
   if now>=nextDistance then
    local distance=#(GetEntityCoords(PlayerPedId())-vector3(e.x,e.y,e.z))
    near=distance<=Config.Radius
    detailTarget=distance<=100 and 240 or distance<=200 and 200 or distance<=300 and 160 or distance<=400 and 120 or 80
    if not near then detail=detailTarget end
    nextDistance=now+200
   end
   local dt=math.min(100,math.max(0,now-detailTime)); detailTime=now
   if detail<detailTarget then detail=math.min(detailTarget,detail+dt*0.12) elseif detail>detailTarget then detail=math.max(detailTarget,detail-dt*0.12) end
   local celebrating=e.started and elapsed<e.duration+(e.fireworkDuration or Config.FireworkDuration)*1000
   if celebrating then
    local seconds=math.ceil(remaining/1000)
    if not clockVisible or seconds~=lastSeconds then lastSeconds=seconds; clockVisible=true; SendNUIMessage({type='tick',seconds=seconds}) end
   elseif clockVisible then
    clockVisible=false; SendNUIMessage({type='hide'})
   end
   if near then
    if #objects==0 then build(e) end
    if event==e then
     local surfaceRadius=Config.OrbRadius*Config.MarkerRadiusFactor
     local fraction=remaining/e.duration
     if e.recalling then
      local t=math.min(1,math.max(0,(now-origin)/30000))
      fraction=1-(e.recallFrom or 1)*(1-t)
     end
     local z=e.z+surfaceRadius+(e.height-surfaceRadius)*fraction
     local r,g,b=color(now/500)
     r,g,b=0.25+0.75*r,0.25+0.75*g,0.25+0.75*b
     if orb and lastOrbZ~=z then SetEntityCoordsNoOffset(orb,e.x,e.y,z,false,false,false); lastOrbZ=z end
     DrawMarker(28,e.x,e.y,z,0,0,0,0,0,0,Config.OrbRadius*2,Config.OrbRadius*2,Config.OrbRadius*2,math.floor(r*255),math.floor(g*255),math.floor(b*255),255,false,false,2,false,nil,nil,false)
     DrawLightWithRange(e.x,e.y,z,math.floor(r*255),math.floor(g*255),math.floor(b*255),35.0,5.0+3.0*(1+math.sin(now/180)))
     -- Cached unit vectors; rotate the entire pattern with one sin/cos pair.
     local ca,sa=cos(now/4200),sin(now/4200)
     local rr=radius-0.005
     for i=1,math.min(240,math.ceil(detail)) do
      local v=glitter[i]
      local pulse=(1+sin(now/v.period+v.phase))/2
      local pp=pulse*pulse
      local w=(0.085+0.16*pp)*0.5/radius
      local white=0.48*pp
      local c=v.c
      local cr,cg,cb=floor(c[1]+(255-c[1])*white),floor(c[2]+(255-c[2])*white),floor(c[3]+(255-c[3])*white)
      local alpha=floor((65+190*pulse)*math.min(1,detail-i+1))
      local nx,ny=v.nx*ca-v.ny*sa,v.nx*sa+v.ny*ca
      local tx,ty=v.tx*ca-v.ty*sa,v.tx*sa+v.ty*ca
      local bx,by=v.bx*ca-v.by*sa,v.bx*sa+v.by*ca
      local cx,cy,cz=e.x+nx*rr,e.y+ny*rr,z+v.nz*rr
      -- Orthonormal tangents share the same projection factor for all four tips.
      local k=rr/sqrt(1+w*w)
      local x,y,zz=e.x+nx*k,e.y+ny*k,z+v.nz*k
      local wk=w*k
      local ax,ay=tx*wk,ty*wk
      local dx,dy,dz=bx*wk,by*wk,v.bz*wk
      DrawPoly(cx,cy,cz,x+ax,y+ay,zz,x+dx,y+dy,zz+dz,cr,cg,cb,alpha)
      DrawPoly(cx,cy,cz,x+dx,y+dy,zz+dz,x-ax,y-ay,zz,cr,cg,cb,alpha)
      DrawPoly(cx,cy,cz,x-ax,y-ay,zz,x-dx,y-dy,zz-dz,cr,cg,cb,alpha)
      DrawPoly(cx,cy,cz,x-dx,y-dy,zz-dz,x+ax,y+ay,zz,cr,cg,cb,alpha)
     end
     if e.started and remaining==0 and celebrating and now-lastFire>=Config.FireworkInterval then
      if not HasNamedPtfxAssetLoaded('scr_indep_fireworks') then RequestNamedPtfxAsset('scr_indep_fireworks') else
       lastFire=now
       for i=1,Config.FireworkCount do
        local a=math.random()*math.pi*2; local dist=math.sqrt(math.random())*Config.Radius
        local x,y=e.x+math.cos(a)*dist,e.y+math.sin(a)*dist
        local ok,gz=GetGroundZFor_3dCoord(x,y,e.z+150,false)
        if not ok then gz=e.z end
        do
         UseParticleFxAssetNextCall('scr_indep_fireworks'); SetParticleFxNonLoopedColour(r,g,b)
         StartParticleFxNonLoopedAtCoord('scr_indep_firework_trailburst',x,y,gz+1,0,0,0,1.5,false,false,false)
         UseParticleFxAssetNextCall('scr_indep_fireworks'); SetParticleFxNonLoopedColour(g,b,r)
         StartParticleFxNonLoopedAtCoord('scr_indep_firework_starburst',x,y,gz+35+math.random(65),0,0,0,2.5,false,false,false)
        end
       end
      end
     end
    end
   elseif #objects>0 or sparkle then clear() end
   Wait(near and 0 or 200)
  end
 end
end)
AddEventHandler('onResourceStop',function(name) if name==GetCurrentResourceName() then clearPreview(); clear(); SetNuiFocus(false,false) end end)
