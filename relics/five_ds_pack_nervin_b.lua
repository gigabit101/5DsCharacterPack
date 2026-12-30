-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00304
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[31812496]=true,[47372349]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local function armed(c,p) return face(c,p) and c:GetEquipGroup():IsExists(function(ec) local k=ec:GetOriginalCodeRule() return ec:IsOwner(p) and ec:IsControler(p) and ec:IsFaceup() and ec:GetEquipTarget()==c and (k==5183693 or k==97687912 or k==79068663) end,1,nil) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  mark() busy=true Relic.Flash() D.Damage(1-p,350,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 local defender=nil
 reg(EVENT_BATTLED,function(e,p)
  local c,t=D.GetAttacker(),D.GetAttackTarget()
  if available() and c and c:IsControler(1-p) and match(t,p) and face(t,p) and t:IsDefensePos() and not t:IsStatus(STATUS_BATTLE_DESTROYED) then defender=t else defender=nil end
 end)
 reg(EVENT_DAMAGE_STEP_END,function(e,p)
  local t=defender defender=nil
  if available() and match(t,p) and face(t,p) and t:IsDefensePos() and not t:IsStatus(STATUS_BATTLE_DESTROYED) then reward(e,p) end
 end)
 end
end
