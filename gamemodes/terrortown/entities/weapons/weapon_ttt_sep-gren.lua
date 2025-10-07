AddCSLuaFile()
SWEP.CSMuzzleX = true

if CLIENT then
   SWEP.PrintName = "SEP!-Grenade"
   SWEP.Slot = 3
   SWEP.Icon = "vgui/ttt/ttt-sepgrenade-icon.vmt"
end

SWEP.Base = "weapon_tttbasegrenade"
SWEP.HoldType = "grenade"


SWEP.UseHands = true
SWEP.ViewModelFlip = false
SWEP.ViewModelFOV = 72 -- = 72
SWEP.ViewModel = Model( "models/weapons/c_grenade.mdl" )
SWEP.WorldModel = Model( "models/weapons/w_grenade.mdl" )

--new
SWEP.BodyMaterial	 	= 'sepgrenade/zap_grenade_body'
SWEP.PinMaterial	 	= 'sepgrenade/zap_grenade_handle'
SWEP.RimMaterial		= 'sepgrenade/zap_grenade_rim'
SWEP.SealMaterial		= 'sepgrenade/zap_grenade_seal'
SWEP.WorldMaterial 		= 'sepgrenade/models/items/w_grenadesheet'
SWEP.TopMaterial 		= 'sepgrenade/zap_grenade_top'
-- /new

SWEP.Kind = WEAPON_NADE
SWEP.AutoSpawnable = true
SWEP.AllowDrop = true
SWEP.NoSights = true
SWEP.detonate_timer     = 5

function SWEP:GetGrenadeName()
   return "ttt_sepgrenade_proj"
end


if CLIENT then
   SWEP.EquipMenuData = {
      type = "Grenade",
      desc = "A highly explosive grenade.\n\nCareful! It can explode in your hand if you \ncook it too long!"
   }
   
    function SWEP:Initialize()
      self:AddHUDHelp("Throw the SEP!-Grenade at other players to shock them and make them drop their weapon.  It detonates on impact.", "Throw the SEP!-Grenade at NPCs, explosive barrels or traps to safely disintegrate them.", false)

      return self.BaseClass.Initialize(self)
   end
end

hook.Add( "PreRender", "SepGren_DynamicLight", function()
		for k, v in pairs( ents.FindByClass( "weapon_ttt_sep-gren" ) ) do
				
				if((!IsValid(v.Owner) or v.Owner:GetActiveWeapon() == v) and IsValid(v)) then
					local dlight = DynamicLight( v:EntIndex() )
					if ( dlight ) then
						dlight.pos = v:GetPos()
						dlight.r = 173
						dlight.g = 255
						dlight.b = 236
						dlight.brightness = 2
						dlight.Decay = 256
						dlight.Size = 64
						dlight.DieTime = CurTime() + 0.1
						dlight.Style = 6
					end
				end
		end
	end )

function SWEP:PreDrawViewModel(vm, ply, wep)
	vm:SetSubMaterial(0, self.TopMaterial)
	vm:SetSubMaterial(1, self.PinMaterial)
	vm:SetSubMaterial(2, self.RimMaterial)
    vm:SetSubMaterial(3, self.BodyMaterial)
	vm:SetSubMaterial(4, self.SealMaterial)
end

function SWEP:ViewModelDrawn(vm)
    if vm:IsValid() then
        vm:SetSubMaterial()
    end
end

function SWEP:DrawWorldModel(flags)
    self:SetSubMaterial(0, self.WorldMaterial)
    self:DrawModel(flags)
end

function SWEP:PullPin()
	self.BaseClass.PullPin(self)
	self:SendWeaponAnim(ACT_VM_PULLBACK_HIGH)
end
