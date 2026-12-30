-- 5D's Character Pack: exact original-card identity; native mirror-safe per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00005
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[58685438]=true}
 local targets={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=0 end
 local function mark() used=0 end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  if D.GetFieldGroupCount(1-p,LOCATION_DECK,0)<2 then return end
  mark() busy=true Relic.Flash() D.DiscardDeck(1-p,2,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_SPSUMMON_SUCCESS,function(e,p,eg)
  if not available() then return end
  for c in eg:Iter() do if c:IsSummonPlayer(p) and c:IsControler(p) and c:IsSummonType(SUMMON_TYPE_SYNCHRO) then for m in c:GetMaterial():Iter() do if match(m,p) then queue(e,p) return end end end end
 end)
 end
end
