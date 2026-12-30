-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00128
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[26302522]=true,[52768103]=true,[53828396]=true}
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
  mark() busy=true Relic.Flash() D.Damage(1-p,300,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_DAMAGE,function(e,p,eg,ep,ev,re,r,rp)
  if available() and ep==(1-p) and ev>0 and r&REASON_EFFECT~=0 and rp==p and re and match(re:GetHandler(),p) and re:GetHandler():GetOriginalCodeRule()~=53828396 then queue(e,p) end
 end)
reg(EVENT_TO_GRAVE,function(e,p,eg)
  if not available() then return end
  for c in eg:Iter() do local re=c:GetReasonEffect() if c:IsPreviousControler(1-p) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==p and re and match(re:GetHandler(),p) and re:GetHandler():GetOriginalCodeRule()==53828396 then queue(e,p) return end end
 end)
 end
end
