-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00008
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[49389523]=true,[77506119]=true,[13995824]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  local function eligible(c) return c:IsControler(1-p) and c:IsFacedown() and c:IsDestructable() end
  local g=D.GetMatchingGroup(eligible,p,0,LOCATION_SZONE,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_DESTROY) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true if D.Destroy(c,REASON_EFFECT)>0 then Relic.Flash() end busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_BATTLE_DAMAGE,function(e,p,eg,ep,ev)
  local c=D.GetAttacker()
  if available() and ep==(1-p) and ev>0 and face(c,p) and match(c,p) then queue(e,p) end
 end)
 end
end
