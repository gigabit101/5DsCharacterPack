-- 5D's Character Pack. Side-specific guard survives mirrored and fused registration.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x54ae1100
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)

 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(function(e,c) local p=e:GetHandlerPlayer() return c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and (c:GetOriginalCodeRule()==47507260 or c:GetOriginalCodeRule()==74591968 or c:GetOriginalCodeRule()==60482781) and (D.IsExistingMatchingCard(function(c) return c:IsOwner(p) and (c:GetOriginalCodeRule()==1995985 or c:GetOriginalCodeRule()==74388798 or c:GetOriginalCodeRule()==37267041)  end,p,LOCATION_GRAVE,0,1,nil)) end)
 e:SetValue(400) Duel.RegisterEffect(e,0)
 end
end
