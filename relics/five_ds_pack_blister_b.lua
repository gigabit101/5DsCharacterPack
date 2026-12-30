-- 5D's Character Pack: exact card identity and mirror-safe per-player guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54b00204
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[58054262]=true}
 local targets={[22666164]=true}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
 local used=-1
 local function available() return used~=D.GetTurnCount() end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available() then return end
  local function eligible(c) return face(c,p) and source[c:GetOriginalCodeRule()]==true end
 local c=D.GetMatchingGroup(eligible,p,LOCATION_MZONE,0,nil):GetFirst()
 if not c then return end
 mark() busy=true local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(500) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q) Relic.Flash() busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available() then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,flush)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_SPSUMMON_SUCCESS,function(e,p,eg,ep,ev,re)
 if not available() or not re or re:GetHandler():GetOriginalCodeRule()~=22666164 or not re:GetHandler():IsOwner(p) then return end
 for c in eg:Iter() do if match(c,p) and c:IsControler(p) and c:IsSummonPlayer(p) then queue(e,p) return end end
 end)
 end
end
