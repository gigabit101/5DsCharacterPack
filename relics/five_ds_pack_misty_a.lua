-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1001
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local cards={[79491903]=true,[43426903]=true,[43002864]=true,[42303365]=true,[16886617]=true,[16909657]=true,[89810518]=true,[60634565]=true}
 local function matches(c,p) return c and c:IsOwner(p) and cards[c:GetOriginalCodeRule()]==true end

 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(function(e,c) local p=e:GetHandlerPlayer() return matches(c,p) and c:IsControler(p) and c:IsFaceup() end)
 e:SetValue(function(e,c) local p=e:GetHandlerPlayer() return math.min(900,300*D.GetMatchingGroupCount(function(t) return t:IsFaceup() and t:GetAttack()==0 end,p,0,LOCATION_MZONE,nil)) end) Duel.RegisterEffect(e,0)
 end
end
