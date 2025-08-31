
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

function SharpenKeys.doSharpenBlade(targetItem)
    local pl = getPlayer() 
    local containers = ISInventoryPaneContextMenu.getContainers(pl)
    
    local recipe = getScriptManager():getCraftRecipe("SharpenBlade")
    if not recipe then
        return false
    end
    
    local logic = HandcraftLogic.new(pl, nil, nil)
    logic:setContainers(containers)
    logic:setRecipeFromContextClick(recipe, targetItem)
    
    if not logic:canPerformCurrentRecipe() then
        return false
    end
    
    local items = logic:getRecipeData():getAllInputItems()
    local itemsToReturn = logic:getRecipeData():getAllPutBackInputItems()
    
    local returnToContainer = {}
    
    if not recipe:isCanBeDoneFromFloor() then
        local itemsWereMoved = false
        for i=1,items:size() do
            local item = items:get(i-1)
            if item:getContainer() ~= pl:getInventory() then
                ISTimedActionQueue.add(ISInventoryTransferAction:new(pl, item, item:getContainer(), pl:getInventory(), nil))
                if itemsToReturn:contains(item) then
                    table.insert(returnToContainer, item)
                end
                itemsWereMoved = true
            end
        end
        if itemsWereMoved then
            logic:setRecipeFromContextClick(recipe, targetItem)
        end
    end
    
    local action = ISEntityUI.HandcraftStart(pl, logic, false, true)
    if action then 
        action:setOnComplete(function(logic)  
            logic:stopCraftAction()
        end, logic)
        logic:startCraftAction(action)
        
        ISCraftingUI.ReturnItemsToOriginalContainer(pl, returnToContainer)
        return true
    else     
        return false
    end
end

function SharpenKeys.canSharpenBlade(pl, item)
	pl = pl or getPlayer()
	if not pl or not pl:isAlive() then return end
    local containerList = ISInventoryPaneContextMenu.getContainers(pl)
    local recipes = CraftRecipeManager.getUniqueRecipeItems(item, pl, containerList)
    
  --[[   if recipes then
        for i=0, recipes:size()-1 do
            local recipe = recipes:get(i)
            if recipe:getName() == "SharpenBlade" then
                return true
            end
        end
    end ]]
    return SharpenKeys.recipeExists("SharpenBlade")
end
