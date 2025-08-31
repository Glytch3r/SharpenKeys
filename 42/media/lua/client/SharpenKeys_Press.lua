----------------------------------------------------------------
-----  ▄▄▄   ▄    ▄   ▄  ▄▄▄▄▄   ▄▄▄   ▄   ▄   ▄▄▄    ▄▄▄  -----
----- █   ▀  █    █▄▄▄█    █    █   ▀  █▄▄▄█  ▀  ▄█  █ ▄▄▀ -----
----- █  ▀█  █      █      █    █   ▄  █   █  ▄   █  █   █ -----
-----  ▀▀▀▀  ▀▀▀▀   ▀      ▀     ▀▀▀   ▀   ▀   ▀▀▀   ▀   ▀ -----
----------------------------------------------------------------
--                                                            --
--   Project Zomboid Modding Commissions                      --
--   https://steamcommunity.com/id/glytch3r/myworkshopfiles   --
--                                                            --
--   ▫ Discord  ꞉   glytch3r                                  --
--   ▫ Support  ꞉   https://ko-fi.com/glytch3r                --
--   ▫ Youtube  ꞉   https://www.youtube.com/@glytch3r         --
--   ▫ Github   ꞉   https://github.com/Glytch3r               --
--                                                            --
----------------------------------------------------------------
----- ▄   ▄   ▄▄▄   ▄   ▄   ▄▄▄     ▄      ▄   ▄▄▄▄  ▄▄▄▄  -----
----- █   █  █   ▀  █   █  ▀   █    █      █      █  █▄  █ -----
----- ▄▀▀ █  █▀  ▄  █▀▀▀█  ▄   █    █    █▀▀▀█    █  ▄   █ -----
-----  ▀▀▀    ▀▀▀   ▀   ▀   ▀▀▀   ▀▀▀▀▀  ▀   ▀    ▀   ▀▀▀  -----
----------------------------------------------------------------

SharpenKeys = SharpenKeys or {}
function SharpenKeys.isUnarmed(pl)
	return tostring(WeaponType.getWeaponType(pl)) == 'barehand' 
end


function SharpenKeys.hasBlade(pl)   
   if not SharpenKeys.isUnarmed(pl) then 
      local blade = pl:getPrimaryHandItem()      
      return blade and blade:hasTag("Sharpenable")  
   end
   return false
end


function SharpenKeys.debug()

    local pl =  getPlayer()
    if not pl or not pl:isAlive() then return end
    
    local inv = pl:getInventory()
    local item = inv:AddItem('Whetstone')
    
    item = inv:AddItem('Axe_Old')
    if not item then return end
    item:setSharpness(0.01)
    pl:setPrimaryHandItem(item)
    pl:setSecondaryHandItem(item)    
end

function SharpenKeys.isCanSharpen(pl)
   pl = pl or getPlayer()
   if not pl or not pl:isAlive() then return false end
   if not isIngameState() then return false end
   local blade = nil
   local tool = SharpenKeys.getWhetstone(pl)
   if SharpenKeys.hasBlade(pl)  then 
      blade = pl:getPrimaryHandItem()       
   end
   return blade and tool 
end

function SharpenKeys.getWhetstone(pl)
   pl = pl or getPlayer()
   if not pl then return false end
   local inv = pl:getInventory()
   local tool = inv:getFirstTagRecurse("Whetstone")   
   return tool or nil
end

function SharpenKeys.press(key)
   if not isIngameState() then return end
   local pl = getPlayer()
   if key == getCore():getKey("Sharpen Blade") then  -- /
   
      if pl and SharpenKeys.isCanSharpen(pl) then
         local tool = SharpenKeys.getWhetstone(pl)
         local blade = pl:getPrimaryHandItem() 
         if tool and blade then
            SharpenKeys.doSharpenBlade(targetItem)
         end
      end
   end
   return key
end
Events.OnKeyPressed.Add(SharpenKeys.press)
-----------------------            ---------------------------

function SharpenKeys.recipeExists(recipeName)
    local all = ScriptManager.instance:getAllCraftRecipes()
    for i=0, all:size()-1 do
        local recipe = all:get(i)
        if recipe:getName() == recipeName then
            return true
        end
    end
    return false
end
-----------------------            ---------------------------