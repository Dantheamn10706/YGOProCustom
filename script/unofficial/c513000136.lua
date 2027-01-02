--オシリスの天空竜 (Anime)
--Slifer the Sky Dragon (Anime)
--Scripted by Larry126
local s,id=GetID()

-- Main Monster Zone rule (shared by the anime/manga Egyptian Gods):
-- an opponent's Trap that chose one of this God's controller's Main Monster
-- Zones applies in full to whatever stands in that zone (Ground Erosion,
-- Springans Blast!, Zenet Cataract, Boompoline!!). Every other opponent Trap is
-- blocked (Red Cocoon, Compulsory Evacuation Device, Mirror Force...).
if not GodZoneRule then
	GodZoneRule=true
	GOD_ZONE_FLAG=513000999
	local function markZoneTrap(zone)
		-- bits 16-20 = the selecting player's opponent's Main Monster Zones
		if type(zone)~="number" or zone&0x1f0000==0 then return end
		if Duel.GetCurrentChain()==0 then return end
		local te=Duel.GetChainInfo(0,CHAININFO_TRIGGERING_EFFECT)
		local tc=te and te:GetHandler()
		if tc and tc:IsOriginalType(TYPE_TRAP) then
			tc:RegisterFlagEffect(GOD_ZONE_FLAG,RESET_EVENT+RESETS_STANDARD,0,1)
		end
	end
	local selectFieldZone=Duel.SelectFieldZone
	Duel.SelectFieldZone=function(...)
		local zone=selectFieldZone(...)
		markZoneTrap(zone)
		return zone
	end
	local selectDisableField=Duel.SelectDisableField
	Duel.SelectDisableField=function(...)
		local zone=selectDisableField(...)
		markZoneTrap(zone)
		return zone
	end
end
function s.initial_effect(c)
	-- Summon with 3 Tribute
	aux.AddNormalSummonProcedure(c,true,false,3,3)
	aux.AddNormalSetProcedure(c,true,false,3,3)

	-- Destroy Equip
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_EQUIP)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)

	-- Control of this card cannot switch
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CANNOT_CHANGE_CONTROL)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	c:RegisterEffect(e2)

	-- Effect immunity (except DIVINE monsters)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(s.efilter)
	c:RegisterEffect(e3)

	-- Opponent cannot Tribute/Release this card
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_RELEASE)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(0,1) -- opponent only
	e4:SetTarget(function(e,tc) return tc==e:GetHandler() end)
	c:RegisterEffect(e4)

	-- Opponent cannot use this card as Fusion/Synchro/Xyz/Link material
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_CANNOT_BE_MATERIAL)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetValue(s.matval)
	c:RegisterEffect(e5)

	-- Last for 1 turn & block
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e6:SetCode(EVENT_TURN_END)
	e6:SetRange(LOCATION_MZONE)
	e6:SetOperation(s.stgop)
	c:RegisterEffect(e6)

	-- Special Summon check
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e7:SetCode(EVENT_SPSUMMON_SUCCESS)
	e7:SetOperation(s.spchk)
	c:RegisterEffect(e7)

	-- Race "Dragon"
	local e8=Effect.CreateEffect(c)
	e8:SetType(EFFECT_TYPE_SINGLE)
	e8:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e8:SetRange(LOCATION_MZONE)
	e8:SetCode(EFFECT_ADD_RACE)
	e8:SetValue(RACE_DRAGON)
	c:RegisterEffect(e8)

	-- X000 internal identifier
	local e9=Effect.CreateEffect(c)
	e9:SetType(EFFECT_TYPE_SINGLE)
	e9:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e9:SetCode(513000136)
	c:RegisterEffect(e9)

	-- Gain ATK based on hand size
	local e10=Effect.CreateEffect(c)
	e10:SetType(EFFECT_TYPE_SINGLE)
	e10:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_UNCOPYABLE)
	e10:SetRange(LOCATION_MZONE)
	e10:SetCode(EFFECT_SET_BASE_ATTACK)
	e10:SetCondition(function(e) return e:GetHandler():IsHasEffect(513000136) end)
	e10:SetValue(s.adval)
	c:RegisterEffect(e10)

	-- Gain DEF based on hand size
	local e11=e10:Clone()
	e11:SetCode(EFFECT_SET_BASE_DEFENSE)
	c:RegisterEffect(e11)

	-- Summon Thunder Bullet
	local e12=Effect.CreateEffect(c)
	e12:SetDescription(aux.Stringid(id,0))
	e12:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE+CATEGORY_DESTROY)
	e12:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e12:SetCode(EVENT_SUMMON_SUCCESS)
	e12:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e12:SetRange(LOCATION_MZONE)
	e12:SetCondition(s.atkcon)
	e12:SetTarget(s.atktg)
	e12:SetOperation(s.atkop)
	c:RegisterEffect(e12)

	local e13=e12:Clone()
	e13:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e13)

	local e14=e12:Clone()
	e14:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e14)
end

-- Opponent cannot use this card as Fusion/Synchro/Xyz/Link material
function s.matval(e,c,sumtype,tp)
	if tp~=1-e:GetHandlerPlayer() then return false end
	for _,st in ipairs({SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ,SUMMON_TYPE_LINK}) do
		if sumtype&st==st then return true end
	end
	return false
end

function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Destroy(eg:Filter(function(ec) return ec:GetEquipTarget()==c end,nil),REASON_EFFECT)
end

function s.efilter(e,te)
	local c=e:GetHandler()
	local tc=te:GetOwner()
	local tp=te:GetHandlerPlayer()

	-- Check if the effect is from an opponent
	if tp~=e:GetHandlerPlayer() then
		-- Allow effects from DIVINE monsters
		if te:IsActiveType(TYPE_MONSTER) and tc:IsOriginalAttribute(ATTRIBUTE_DIVINE) then
			return false
		end
		-- Opponent's Traps: unaffected, unless the Trap chose a Main Monster Zone
		if tc:IsOriginalType(TYPE_TRAP) and not te:IsActiveType(TYPE_MONSTER) then
			return not tc:HasFlagEffect(GOD_ZONE_FLAG)
		end

		-- Block targeting by opponent's card effects
		if te:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
			return true
		end

		-- Blocks being targeted or destroyed by other card effects
		if te:IsActiveType(TYPE_SPELL+TYPE_TRAP+TYPE_MONSTER)
			and (te:GetCategory() & (
				CATEGORY_DESTROY+
				CATEGORY_TOHAND+
				CATEGORY_TODECK+
				CATEGORY_TOGRAVE+
				CATEGORY_RELEASE+
				CATEGORY_REMOVE
			))~=0 then
			return true
		end
	end
	return false
end

function s.stgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local effs={c:GetCardEffect()}
	for _,eff in ipairs(effs) do
		if eff:GetOwner()~=c
			and not eff:GetOwner():IsCode(0)
			and not eff:IsHasProperty(EFFECT_FLAG_IGNORE_IMMUNE)
			and eff:GetCode()~=EFFECT_SPSUMMON_PROC
			and (eff:GetTarget()==aux.PersistentTargetFilter
				or not eff:IsHasType(EFFECT_TYPE_GRANT+EFFECT_TYPE_FIELD)) then
			eff:Reset()
		end
	end
end

function s.spchk(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()

	-- Capture the Special Summon origin immediately.
	-- Label 1 = from GY, label 2 = from banished.
	local return_label=0
	if c:IsPreviousLocation(LOCATION_GRAVE) then
		return_label=1
	elseif c:IsPreviousLocation(LOCATION_REMOVED) then
		return_label=2
	end

	-- Only Special Summons from GY or banished get the End Phase return.
	-- Special Summons from hand, Deck, Extra Deck, etc. stay on the field.
	if return_label~=0 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCountLimit(1)
		e1:SetLabel(return_label)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetOperation(s.epreturn)
		c:RegisterEffect(e1)
	end

	if c:IsAttackPos() then return end

	local ac=Duel.GetAttacker()
	if Duel.CheckEvent(EVENT_ATTACK_ANNOUNCE)
		and ac
		and ac:CanAttack()
		and ac:GetAttackableTarget():IsContains(c)
		and Duel.SelectEffectYesNo(tp,c,aux.Stringid(68823957,0)) then
		Duel.HintSelection(c,true)
		Duel.ChangeAttackTarget(c)
	end

	local te,tg=Duel.GetChainInfo(ev+1,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TARGET_CARDS)
	if te
		and te~=re
		and tg
		and te:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
		and #tg==1
		and c:IsCanBeEffectTarget(te)
		and Duel.SelectEffectYesNo(tp,c,aux.Stringid(68823957,1)) then
		Duel.ChangeTargetCard(ev+1,Group.FromCards(c))
	end
end

function s.epreturn(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local return_label=e:GetLabel()
	e:Reset()

	-- If Slifer is no longer face-up in the Monster Zone, do nothing.
	if not c:IsLocation(LOCATION_MZONE) then return end

	if return_label==1 then
		Duel.SendtoGrave(c,REASON_EFFECT)
	elseif return_label==2 then
		Duel.Remove(c,POS_FACEUP,REASON_EFFECT)
	end
end

-------------------------------------------------------------------
function s.adval(e,c)
	return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_HAND,0)*1000
end
-------------------------------------------------------------------

function s.atkfilter(c,p,e)
	return c:IsControler(p) and c:IsFaceup() and c:IsCanBeEffectTarget(e)
end

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return (not c:IsHasEffect(EFFECT_CANNOT_ATTACK_ANNOUNCE)
		and not c:IsHasEffect(EFFECT_FORBIDDEN)
		and not c:IsHasEffect(EFFECT_CANNOT_ATTACK)
		and not Duel.IsPlayerAffectedByEffect(tp,EFFECT_CANNOT_ATTACK_ANNOUNCE)
		and not Duel.IsPlayerAffectedByEffect(tp,EFFECT_CANNOT_ATTACK))
		or c:IsHasEffect(EFFECT_UNSTOPPABLE_ATTACK)
end

function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return eg:IsContains(chkc) and s.atkfilter(chkc,1-tp,e)
	end
	if chk==0 then
		return eg:IsExists(s.atkfilter,1,nil,1-tp,e)
	end
	Duel.SetTargetCard(eg:Filter(s.atkfilter,nil,1-tp,e))
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetTargetCards(e):Filter(Card.IsFaceup,nil)
	if #g==0 then return end

	local dg=Group.CreateGroup()
	local c=e:GetHandler()
	for tc in aux.Next(g) do
		if tc:IsPosition(POS_FACEUP_ATTACK) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(-2000)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			if tc:GetAttack()==0 then
				dg:AddCard(tc)
			end
		elseif tc:IsPosition(POS_FACEUP_DEFENSE) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_DEFENSE)
			e1:SetValue(-2000)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			if tc:GetDefense()==0 then
				dg:AddCard(tc)
			end
		end
	end

	if #dg==0 then return end
	Duel.BreakEffect()
	Duel.Destroy(dg,REASON_EFFECT)
end
