-- SRS × AKUMA ANTI LAG v5.2 | FEITAN EDITION | Developed by Knight SH | Executor edition
-- Somente otimizacao visual LOCAL. Nada aqui afeta outros jogadores nem o servidor.
-- IMAGEM do Feitan: salve como feitan.png na pasta "workspace" do executor
-- OU cole o ID aqui, ex.: "rbxassetid://123456789"
local IMG="" -- opcional: rbxassetid://ID_DA_IMAGEM_DO_FEITAN

local P,L,W,R=game:GetService("Players"),game:GetService("Lighting"),workspace,game:GetService("RunService")
local TS,UIS=game:GetService("TweenService"),game:GetService("UserInputService")
local me,K,t0=P.LocalPlayer,Color3.fromRGB,os.clock()

-- ===== recursos do executor (nada de adivinhar) =====
local function has(n) local ok,v=pcall(function() return getfenv()[n] end) return ok and v~=nil end
local HAS={gethui=has("gethui"),isfile=has("isfile"),asset=has("getcustomasset"),
 hidden=has("gethiddenproperty") and has("sethiddenproperty")}

local A={c=K(220,20,42),anim=true,sound=true}
local BG,DRK,GR,WH,PANEL,MUTED=K(12,10,14),K(110,20,35),K(42,42,50),K(255,255,255),K(30,24,34),K(160,160,170)
local U,C,F,cn,errs,mode={},{},{},{},0,"Custom"

-- ===== restauracao: guarda o valor original 1 vez e permite desfazer =====
-- chaves fracas: objeto removido do jogo some do registro sozinho
local function s(c,i,p,v)
 -- (11 = Outros Jogadores: objetos ficam com Parent nil, entao precisam de referencia forte)
 local t=U[c] if not t then t=c==11 and {} or setmetatable({},{__mode="k"}) U[c]=t C[c]=0 end
 local r=t[i] if not r then r={} t[i]=r end
 if not r[p] then r[p]={i[p]} C[c]+=1 end
 i[p]=v
end
local function undo(c)
 for i,r in pairs(U[c] or {}) do for p,w in pairs(r) do pcall(function() i[p]=w[1] end) end end
 U[c],C[c]=nil,0
end
local function ch(i) local m=i:FindFirstAncestorOfClass("Model") return m and m:FindFirstChildOfClass("Humanoid") end
local function part(cls,c,p,v) return function(i) if i:IsA(cls) then s(c,i,p,v) end end end
local decoOld

-- ===== as 12 funcoes (st = roda 1 vez | f = roda em cada objeto | off = extra ao desligar) =====
local FT={
 {"Low Graphics","Qualidade global baixa + materiais simples",
  st=function()
   -- Tenta ajustar a qualidade global; se o executor/jogo bloquear, registra falha sem interromper o script.
   local render=settings().Rendering
   s(1,render,"QualityLevel",Enum.QualityLevel.Level01)
  end,
  f=function(i) if i:IsA("BasePart") and not ch(i) then
    s(1,i,"Material",Enum.Material.SmoothPlastic) if i.Reflectance>0 then s(1,i,"Reflectance",0) end end end},
 {"Shadow Optimizer","Desliga sombras globais e das pecas",
  st=function() s(2,L,"GlobalShadows",false) end,f=part("BasePart",2,"CastShadow",false)},
 {"Particle Reducer","Desliga particulas, fogo e fumaca",
  f=function(i) if i:IsA("ParticleEmitter") or i:IsA("Trail") or i:IsA("Beam") or i:IsA("Fire")
    or i:IsA("Smoke") or i:IsA("Sparkles") then s(3,i,"Enabled",false) end end},
 {"Texture Optimizer","Esconde texturas e decals",
  f=function(i)
   if i:IsA("Texture") then s(4,i,"Transparency",1) end
  end},
 {"Mesh Visual Optimizer","Detalhe global e individual das malhas reduzido",
  st=function()
   -- Enum varia conforme a versao; escolhe o nivel mais baixo disponivel.
   local render=settings().Rendering
   local items=Enum.MeshPartDetailLevel:GetEnumItems()
   if #items>0 then s(5,render,"MeshPartDetailLevel",items[1]) end
  end,
  f=part("MeshPart",5,"RenderFidelity",Enum.RenderFidelity.Performance)},
 {"Lighting Optimizer","Desliga luzes locais e reflexo do ambiente",
  st=function() pcall(s,6,L,"EnvironmentSpecularScale",0) end,f=part("Light",6,"Enabled",false)},
 {"Effects Optimizer","Explosoes, brilhos, nevoa e nuvens",
  st=function() s(7,L,"FogEnd",1e6) end,
  f=function(i)
   if i:IsA("Explosion") then s(7,i,"Visible",false)
   elseif i:IsA("Highlight") or i:IsA("Clouds") then s(7,i,"Enabled",false)
   elseif i:IsA("Atmosphere") then s(7,i,"Density",0) end end},
 {"Post Processing Optimizer","Desliga bloom, blur e filtros de cor",f=part("PostEffect",8,"Enabled",false)},
 {"Decal Optimizer","Esconde decals (menos rostos)",
  f=function(i) if i:IsA("Decal") and i.Name~="face" then s(9,i,"Transparency",1) end end},
 {"Terrain Visual Optimizer","Agua simples e sem grama",
  st=function()
   for _,p in ipairs{"WaterWaveSize","WaterWaveSpeed","WaterReflectance"} do s(10,W.Terrain,p,0) end
   if HAS.hidden then local ok,v=pcall(gethiddenproperty,W.Terrain,"Decoration")
    if ok then decoOld=v pcall(sethiddenproperty,W.Terrain,"Decoration",false) end end end,
  off=function() if decoOld~=nil then pcall(sethiddenproperty,W.Terrain,"Decoration",decoOld) decoOld=nil end end},
 {"Outros Jogadores","Tira os acessorios dos outros (so na sua tela)",
  f=function(i)
   local p=i:IsA("Accessory") and i.Parent and P:GetPlayerFromCharacter(i.Parent)
   if p and p~=me then s(11,i,"Parent",nil) end end},
 {"Interpolation Throttle","Menos calculo de movimento de longe",
  st=function() s(12,W,"InterpolationThrottling",Enum.InterpolationThrottlingMode.Enabled) end},
 {"Surface Detail Reducer","Remove mapas PBR de materiais compativeis",
  f=function(i)
   if i:IsA("SurfaceAppearance") then
    for _,p in ipairs({"ColorMap","MetalnessMap","NormalMap","RoughnessMap"}) do
     local ok,v=pcall(function() return i[p] end)
     if ok and type(v)=="string" and v~="" then s(13,i,p,"") end
    end
   end
  end},
 {"Water Visual Reducer","Reduz ondas e reflexos da agua",
  st=function()
   for _,p in ipairs({"WaterWaveSize","WaterWaveSpeed","WaterReflectance","WaterTransparency"}) do
    pcall(s,14,W.Terrain,p,0)
   end
  end},
}
for id=1,#FT do F[id]={on=false,e=0,t=0,p=0,done=false} end

local PR={Balanced={1,2,3,8},Performance={1,2,3,4,6,7,8,9,12,13},Ultra={1,2,3,4,6,7,8,9,10,11,12,13,14}}
local DV={{"Celular de entrada","Ultra",PR.Ultra,"Reducao visual mais forte; pode ocultar detalhes"},
 {"Celular intermediario","Performance",PR.Performance,"Reduz efeitos para aliviar a renderizacao"},
 {"Celular potente","Balanced",PR.Balanced,"Reducao moderada, preserva mais detalhes"},
 {"Computador","Computador",{2,3,8},"So sombras, particulas e filtros"}}

local paintRow=function() end
local paintProf=function() end

local function scan(id)
 local o,S,n=FT[id],F[id],0
 for _,d in ipairs{W,L} do for _,i in ipairs(d:GetDescendants()) do
  if not S.on then return end
  if not pcall(o.f,i) then S.e+=1 errs+=1 end
  n+=1 S.p=n if n%500==0 then task.wait() end
 end end
end
local function setO(id,on)
 local o,S=FT[id],F[id] if S.on==on then return end
 S.on=on
 if on then
  S.e,S.p,S.done=0,0,false
  task.spawn(function()
   local c0=os.clock()
   if o.st and not pcall(o.st) then S.e+=1 errs+=1 end
   if o.f then scan(id) end
   if S.on then S.t,S.done=os.clock()-c0,true end
   paintRow(id)
  end)
 else
  undo(id) if o.off then pcall(o.off) end S.t,S.done=0,false
 end
 paintRow(id)
end
local function apply(list,name)
 mode=name local on={} for _,id in ipairs(list) do on[id]=true end
 for id=1,#FT do setO(id,on[id]==true) end paintProf()
end

-- objetos que aparecem durante o jogo recebem as otimizacoes ligadas
for _,d in ipairs{W,L} do
 cn[#cn+1]=d.DescendantAdded:Connect(function(i) task.defer(function()
  for id,o in ipairs(FT) do local S=F[id]
   if S.on and o.f and not pcall(o.f,i) then S.e+=1 errs+=1 end end end) end)
end

-- ===== interface =====
pcall(function()
 local oldParent=(HAS.gethui and gethui()) or me:FindFirstChildOfClass("PlayerGui")
 local old=oldParent and oldParent:FindFirstChild("SRS_AKUMA")
 if old then old:Destroy() end
end)
local g=Instance.new("ScreenGui") g.Name="SRS_AKUMA" g.ResetOnSpawn=false
local guiParent
if HAS.gethui then
 local ok,parent=pcall(gethui)
 if ok and parent then guiParent=parent end
end
guiParent=guiParent or me:WaitForChild("PlayerGui")
g.Parent=guiParent

local function mk(c,par,p,r)
 local o=Instance.new(c) for k,v in pairs(p) do o[k]=v end o.Parent=par
 if r~=false then Instance.new("UICorner",o).CornerRadius=UDim.new(0,r or 8) end return o end
local function tx(par,t,sz,col,pos,size,bold)
 return mk("TextLabel",par,{Text=t,TextSize=sz,TextColor3=col,Position=pos,Size=size,BackgroundTransparency=1,
  Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
  TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true},false) end
local function btn(par,t,pos,size,col) return mk("TextButton",par,{Text=t,Position=pos,Size=size,BackgroundColor3=col or GR,
 TextColor3=WH,TextSize=12,Font=Enum.Font.GothamBold}) end
local function tw(o,p)
 if A.anim then TS:Create(o,TweenInfo.new(.18,Enum.EasingStyle.Quad),p):Play()
 else for k,v in pairs(p) do o[k]=v end end end
local acc={}
local function reg(o,p) acc[#acc+1]={o,p} o[p]=A.c return o end

local snd=Instance.new("Sound") snd.SoundId="rbxasset://sounds/switch.wav" snd.Volume=.4 snd.Parent=g
local function click() if A.sound then pcall(function() snd:Play() end) end end

local main=mk("Frame",g,{Size=UDim2.new(0,380,0,0),Position=UDim2.new(.5,-190,.5,-170),BackgroundColor3=WH,
 BackgroundTransparency=.05,ClipsDescendants=true},14)
local gr=Instance.new("UIGradient",main) gr.Color=ColorSequence.new(K(34,10,18),K(10,8,12)) gr.Rotation=90
local stk=reg(Instance.new("UIStroke",main),"Color") stk.Thickness=1.5
local scl=Instance.new("UIScale",main)
tw(main,{Size=UDim2.new(0,380,0,340)})

local top=mk("Frame",main,{Size=UDim2.new(1,0,0,50),BackgroundTransparency=1,Active=true},false)
local side=mk("Frame",main,{Size=UDim2.new(0,84,1,0),BackgroundColor3=K(14,10,16),BackgroundTransparency=.15},14)
reg(tx(side,"SRS ×\nAKUMA",15,WH,UDim2.new(0,8,0,10),UDim2.new(1,-10,0,44),true),"TextColor3")
tx(top,"FEITAN EDITION  •  ANTI LAG  v5.2",13,WH,UDim2.new(0,94,0,8),UDim2.new(1,-170,0,20),true)
local fps=tx(top,"FPS --",13,A.c,UDim2.new(0,94,0,28),UDim2.new(1,-170,0,18),true)

local bubble=reg(mk("TextButton",g,{Size=UDim2.new(0,46,0,46),Position=UDim2.new(0,14,.5,-23),
 Text="SA",TextColor3=WH,TextSize=14,Font=Enum.Font.GothamBold,Visible=false},23),"BackgroundColor3")
local function minimize(v) main.Visible=not v bubble.Visible=v end
bubble.MouseButton1Click:Connect(function() minimize(false) end)
local function close()
 for id=1,#FT do setO(id,false) end
 for _,c in ipairs(cn) do c:Disconnect() end g:Destroy() end
btn(main,"–",UDim2.new(1,-60,0,8),UDim2.new(0,24,0,24)).MouseButton1Click:Connect(function() minimize(true) end)
btn(main,"X",UDim2.new(1,-32,0,8),UDim2.new(0,24,0,24),DRK).MouseButton1Click:Connect(close)

local ds,sp
top.InputBegan:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
  ds,sp=i.Position,main.Position
  i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then ds=nil end end) end end)
cn[#cn+1]=UIS.InputChanged:Connect(function(i)
 if ds and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
  local d=(i.Position-ds)/scl.Scale
  main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end)

-- abas
local names,pg,tabs,cur={"HOME","ANTI LAG","FPS BOOST","DEVICE","DIAGNOSTIC","SETTINGS"},{},{},"HOME"
local function show(n) cur=n
 for k,p in pairs(pg) do local a=(k==n) p.Visible=a
  tw(tabs[k],{BackgroundTransparency=a and 0 or 1,BackgroundColor3=A.c}) tabs[k].TextColor3=a and WH or MUTED end end
for k,n in ipairs(names) do
 local p=mk("ScrollingFrame",main,{Position=UDim2.new(0,94,0,56),Size=UDim2.new(1,-102,1,-64),BackgroundTransparency=1,
  ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,BorderSizePixel=0,Visible=false},false)
 reg(p,"ScrollBarImageColor3")
 local ly=Instance.new("UIListLayout",p) ly.Padding=UDim.new(0,6) ly.SortOrder=Enum.SortOrder.LayoutOrder pg[n]=p
 tabs[n]=mk("TextButton",side,{Text=n,Position=UDim2.new(0,6,0,64+(k-1)*34),Size=UDim2.new(1,-12,0,30),
  BackgroundColor3=A.c,BackgroundTransparency=1,TextColor3=MUTED,TextSize=10,Font=Enum.Font.GothamBold})
 tabs[n].MouseButton1Click:Connect(function() click() show(n) end)
end

local function para(page,size,col)
 return mk("TextLabel",page,{Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,
  TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
  TextSize=size or 12,TextColor3=col or WH,Font=Enum.Font.Gotham,Text=""},false) end
local function row(page,title,sub,h)
 local r=mk("Frame",page,{Size=UDim2.new(1,-6,0,h or 46),BackgroundColor3=PANEL})
 local a=tx(r,title,12,WH,UDim2.new(0,10,0,6),UDim2.new(1,-62,0,16),true)
 local b=tx(r,sub or "",11,MUTED,UDim2.new(0,10,0,23),UDim2.new(1,-62,0,20))
 local hit=mk("TextButton",r,{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text=""},false)
 return r,a,b,hit
end
local function pill(r)
 local p=mk("Frame",r,{Size=UDim2.new(0,38,0,20),Position=UDim2.new(1,-46,.5,-10),BackgroundColor3=GR},10)
 local k=mk("Frame",p,{Size=UDim2.new(0,16,0,16),Position=UDim2.new(0,2,.5,-8),BackgroundColor3=WH},8)
 return function(on) tw(p,{BackgroundColor3=on and A.c or GR})
  tw(k,{Position=on and UDim2.new(1,-18,.5,-8) or UDim2.new(0,2,.5,-8)}) end
end

-- HOME
local img=mk("ImageLabel",pg.HOME,{Size=UDim2.new(1,-6,0,110),BackgroundColor3=DRK,ScaleType=Enum.ScaleType.Crop})
local src=IMG
if src=="" and HAS.isfile and HAS.asset then pcall(function() if isfile("feitan.png") then src=getcustomasset("feitan.png") end end) end
if src~="" then img.Image=src
else tx(img,"FEITAN • SRS × AKUMA\nColoque feitan.png na pasta workspace do executor ou informe o ID em IMG.",12,WH,UDim2.new(0,10,0,10),UDim2.new(1,-20,1,-20),true) end
local home=para(pg.HOME,12)

-- ANTI LAG
local rowsF={}
for id,o in ipairs(FT) do
 local r,a,b,hit=row(pg["ANTI LAG"],o[1],o[2])
 rowsF[id]={desc=b,set=pill(r)}
 hit.MouseButton1Click:Connect(function() click() mode="Custom" setO(id,not F[id].on) paintProf() end)
end
paintRow=function(id)
 local x,S=rowsF[id],F[id] x.set(S.on)
 x.desc.Text=S.on and (S.done and ("OK: %d alterados, %d erros, %.2fs"):format(C[id] or 0,S.e,S.t) or "Aplicando...") or FT[id][2]
end

-- FPS BOOST e DEVICE
local cards={}
local function card(page,title,sub,key,fn)
 local r,a,b,hit=row(page,title,sub,46)
 local st=Instance.new("UIStroke",r) st.Thickness=1.5 st.Color=A.c st.Enabled=false
 cards[#cards+1]={key=key,st=st}
 hit.MouseButton1Click:Connect(function() click() fn() end) end
card(pg["FPS BOOST"],"Balanced Mode","Reducao moderada de efeitos","Balanced",function() apply(PR.Balanced,"Balanced") end)
card(pg["FPS BOOST"],"Performance Mode","Reducao maior de itens opcionais","Performance",function() apply(PR.Performance,"Performance") end)
card(pg["FPS BOOST"],"Ultra Performance","Visual minimo, jogo continua jogavel","Ultra",function() apply(PR.Ultra,"Ultra") end)
card(pg["FPS BOOST"],"Custom Mode","Voce escolhe em ANTI LAG","Custom",function() mode="Custom" paintProf() show("ANTI LAG") end)
paintProf=function() for _,c in ipairs(cards) do c.st.Enabled=(c.key==mode) c.st.Color=A.c end end

local envT=para(pg.DEVICE,11,MUTED)
envT.Text=("Entrada detectada: %s%s\nIsso nao mede o hardware. Escolha o perfil que combina com o seu aparelho."):format(
 UIS.TouchEnabled and "toque " or "",UIS.KeyboardEnabled and "teclado" or "")
for _,d in ipairs(DV) do card(pg.DEVICE,d[1],d[4],d[2],function() apply(d[3],d[2]) end) end

-- DIAGNOSTIC
local diagT=para(pg.DIAGNOSTIC,11)

-- SETTINGS
local function toggle(title,sub,get,set)
 local r,a,b,hit=row(pg.SETTINGS,title,sub,40) local p=pill(r) p(get())
 hit.MouseButton1Click:Connect(function() set(not get()) p(get()) click() end)
 return function() p(get()) end
end
local rA=toggle("Animacoes","Movimentos leves do menu",function() return A.anim end,function(v) A.anim=v end)
local rS=toggle("Sons","Som ao tocar nos botoes",function() return A.sound end,function(v) A.sound=v end)
local rr=row(pg.SETTINGS,"Escala da interface","Para telas pequenas ou grandes",40)
local function setScale(v) scl.Scale=math.clamp(v,.7,1.3) end
btn(rr,"-",UDim2.new(1,-62,.5,-12),UDim2.new(0,24,0,24)).MouseButton1Click:Connect(function() setScale(scl.Scale-.1) end)
btn(rr,"+",UDim2.new(1,-32,.5,-12),UDim2.new(0,24,0,24)).MouseButton1Click:Connect(function() setScale(scl.Scale+.1) end)
local rc=row(pg.SETTINGS,"Cor do tema","Toque em uma cor",54)
local COL={K(200,30,55),K(140,20,40),K(127,119,221),K(55,140,230)}
local function paintAll()
 for _,r in ipairs(acc) do r[1][r[2]]=A.c end
 show(cur) for id=1,#FT do paintRow(id) end paintProf() end
for k,c in ipairs(COL) do
 btn(rc,"",UDim2.new(0,10+(k-1)*34,0,26),UDim2.new(0,28,0,20),c).MouseButton1Click:Connect(function()
  A.c=c paintAll() end) end
btn(pg.SETTINGS,"Restaurar configuracoes",UDim2.new(),UDim2.new(1,-6,0,36),DRK).MouseButton1Click:Connect(function()
 for id=1,#FT do setO(id,false) end
 mode="Custom" A.anim,A.sound,A.c=true,true,COL[1] setScale(1) rA() rS() paintAll() end)
btn(pg.SETTINGS,"Minimizar interface",UDim2.new(),UDim2.new(1,-6,0,36)).MouseButton1Click:Connect(function() minimize(true) end)

-- ===== relatorio (so dados reais) =====
local function report()
 local on,mod,eff,prc=0,0,0,0
 local lines={}
 for id,o in ipairs(FT) do local S=F[id]
  if S.on then on+=1 end mod+=(C[id] or 0) prc+=S.p
  lines[#lines+1]=("%s %s: %d alterados, %d erros%s"):format(S.on and "[ON]" or "[OFF]",o[1],C[id] or 0,S.e,
   (S.on and S.done) and (", %.2fs"):format(S.t) or "")
 end
 for _,id in ipairs{3,6,7,8,13,14} do eff+=(C[id] or 0) end
 local na={}
 if not HAS.gethui then na[#na+1]="gethui (menu usa PlayerGui)" end
 if not HAS.hidden then na[#na+1]="gethiddenproperty/sethiddenproperty (grama do terreno)" end
 if not (HAS.isfile and HAS.asset) then na[#na+1]="isfile/getcustomasset (imagem local feitan.png)" end
 return on,mod,eff,prc,lines,na
end
local function texts()
 local on,mod,eff,prc,lines,na=report()
 home.Text=("SRS × AKUMA ANTI LAG v5.2 • FEITAN EDITION\nPerfil atual: %s\nOtimizacoes ativas: %d de %d\nObjetos alterados: %d\nEfeitos controlados: %d\nErros: %d\n\nOtimiza somente elementos visuais locais. O FPS mostrado e uma medicao aproximada dos quadros renderizados; nao altera o limite de FPS do Roblox nem garante melhoria em todo jogo."):format(mode,on,#FT,mod,eff,errs)
 diagT.Text=table.concat(lines,"\n")..("\n\nObjetos processados: %d\nObjetos alterados: %d\nEfeitos controlados: %d\nTempo de execucao: %ds\nErros: %d\nIndisponivel neste executor: %s"):format(
  prc,mod,eff,math.floor(os.clock()-t0),errs,#na>0 and table.concat(na,"; ") or "nada")
 diagT.Text=diagT.Text.."\n\nLimites: nao controla ping, servidor, scripts pesados do jogo, temperatura ou limite de FPS do aparelho."
end

for id=1,#FT do paintRow(id) end
paintProf() show("HOME")
local frames,elapsed,lastFps,frameTimeMs=0,0,0,0
local frameSamples={}
local frameSampleIndex=0
cn[#cn+1]=R.RenderStepped:Connect(function(dt)
 frames+=1
 elapsed+=dt
 frameSampleIndex=frameSampleIndex%10+1
 frameSamples[frameSampleIndex]=dt
 local total,count=0,0
 for _,v in pairs(frameSamples) do total+=v count+=1 end
 if count>0 then frameTimeMs=(total/count)*1000 end
 if elapsed>=1 then
  lastFps=math.floor(frames/elapsed+0.5)
  frames,elapsed=0,0
 end
end)
while g.Parent do
 task.wait(1)
 fps.Text=("FPS %d | %.1f ms"):format(lastFps,frameTimeMs)
 fps.TextColor3=lastFps>=50 and K(90,220,130) or lastFps>=30 and K(240,200,80) or K(240,90,90)
 texts()
end
