local PetConfig = T(Config, "PetConfig")
local PetTaskConfig = T(Config, "PetTaskConfig")
local UIAnimationManager = T(UILib, "UIAnimationManager")
local WinPetHeadInfo = M
local updateNormalView, updateStatusBroadcastView, updateStatusReleaseView, toggleLytVisible, getStatusIcon, showNormalLevelExpEffect, try2ShowNormalHadStatus, showAddGoldUI, updateAddGoldView
local showStatusInterval = World.cfg.petHeadInfo.showStatusInterval or 5
local showStatusSpan = World.cfg.petHeadInfo.showStatusSpan or 30
local MainLyt = {
  Normal = 1,
  StatusBroadcast = 2,
  StatusRelease = 3,
  AddGold = 4
}
local DrawColor = {
  Gain = {
    1,
    1,
    1,
    1
  },
  Normal = {
    0.09019607843137255,
    1,
    1,
    1
  }
}

local function getOldExpByPetId(petId)
  local oldExp = Me:data("main").oldExp
  return oldExp and oldExp[petId]
end

local function setOldExpByPetId(petId, val)
  if not Me:data("main").oldExp then
    Me:data("main").oldExp = {}
  end
  local oldExp = Me:data("main").oldExp
  oldExp[petId] = val
end

function toggleLytVisible(self, lyt)
  for k, v in pairs(self.mainLytChild) do
    for _, timer in pairs(v.timer or {}) do
      if timer then
        timer()
      end
    end
    v.timer = {}
    if v.root then
      v.root:SetVisible(k == lyt)
    end
  end
end

function WinPetHeadInfo:init()
  WinBase.init(self, "PetHeadInfo.json")
  self:initUI()
  self:initEvent()
end

function WinPetHeadInfo:initUI()
  self.lytNormal = self:child("Normal")
  self.lytNormalBase = self:child("Normal-Base")
  self.txtNormalName = self:child("Normal-Name")
  self.lytNormalInfo = self:child("Normal-Info")
  self.imgNormalStatusIcon = self:child("Normal-StatusIcon")
  self.grdNormalExp = self:child("Normal-Exp")
  self.imgNormalExpEffect = self:child("Normal-ExpEffect")
  self.imgNormalLevelBG = self:child("Normal-LevelBG")
  self.txtNormalLevel = self:child("Normal-Level")
  self.lytRemoveStatus = self:child("RemoveStatus")
  self.imgRemoveIcon = self:child("RemoveIcon")
  self.grdRemoveProgress = self:child("RemoveProgress")
  self.lytBroadcast = self:child("Broadcast")
  self.imgBroadcastStatus = self:child("BroadcastStatus")
  self.imgNormalExpEffect:SetVisible(false)
  self.imgBg = self:child("PetHeadAddGold-Bg")
  self.lytPetHeadAddGold = self:child("PetHeadAddGold")
  self.lytNumberContent = self:child("PetHeadAddGold-Number-Content")
  self.numberGrid = UIMgr:new_widget("grid_view")
  self.lytNumberContent:AddChildWindow(self.numberGrid)
  self.numberGrid:SetMoveAble(false)
  self.numberGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.numberGrid:InitConfig(0, 0, 10)
  self.numberGrid:SetClipChild(false)
  self.mainLytChild = {
    [MainLyt.Normal] = {
      root = self.lytNormal,
      timer = {}
    },
    [MainLyt.StatusBroadcast] = {
      root = self.lytBroadcast,
      timer = {}
    },
    [MainLyt.StatusRelease] = {
      root = self.lytRemoveStatus,
      timer = {}
    },
    [MainLyt.AddGold] = {
      root = self.lytPetHeadAddGold,
      timer = {}
    }
  }
  toggleLytVisible(self)
end

function WinPetHeadInfo:initEvent()
end

function WinPetHeadInfo:subscribeEvent()
end

function getStatusIcon(status, opt)
  if not status then
    return
  end
  local icons = Define.StatusIcon or {}
  return icons[status] and icons[status][opt]
end

function updateStatusBroadcastView(self, lytType, status)
  toggleLytVisible(self, lytType)
  local lyt = self.mainLytChild[lytType]
  self.imgBroadcastStatus:SetImage(getStatusIcon(status, lytType))
  table.insert(lyt.timer, World.LightTimer("ShowBroadcastStatusTimer", showStatusSpan * 20, function()
    updateNormalView(self, MainLyt.Normal, true)
  end))
end

function updateStatusReleaseView(self, lytType, status, usedT, taskId)
  toggleLytVisible(self, lytType)
  local lyt = self.mainLytChild[lytType]
  local taskData = PetTaskConfig:getTaskDataById(taskId)
  local totalTime = taskData.speed
  local imgPath = getStatusIcon(status, lytType)
  if string.find(imgPath, "effect") then
    self.imgRemoveIcon:SetEffectName(imgPath)
  else
    self.imgRemoveIcon:SetImage(imgPath)
  end
  self.grdRemoveProgress:SetProgress(usedT / totalTime)
  table.insert(lyt.timer, World.LightTimer("ShowBroadcastStatusTimer", 20, function()
    usedT = usedT + 1
    self.grdRemoveProgress:SetProgress(usedT / totalTime)
    return usedT < totalTime
  end))
end

function showNormalLevelExpEffect(self, lytType)
  self.imgNormalExpEffect:SetVisible(false)
  local petId = Me:getCurCarryPetId()
  local petData = Me:getPetDataByPetId(petId)
  if not petData then
    return
  end
  self.txtNormalLevel:SetText(petData.level)
  local lyt = self.mainLytChild[lytType]
  local exp = PetConfig:getCurLevelExp(petData.cfgId, petData.level)
  local endProgress = exp == 0 and 1 or petData.exp / exp
  local startProgress = (getOldExpByPetId(petId) or petData.exp) / exp
  setOldExpByPetId(petId, petData.exp)
  local diffProgress = endProgress - startProgress
  local preProgress = diffProgress / 20
  
  local function showEndProgressDirectly()
    self.grdNormalExp:SetDrawColor(DrawColor.Normal)
    self.grdNormalExp:SetProgress(endProgress)
  end
  
  if diffProgress <= 0 then
    showEndProgressDirectly()
  else
    self.imgNormalExpEffect:SetVisible(true)
    self.imgNormalExpEffect:SetXPosition({endProgress, -30})
    self.imgNormalExpEffect:PlayEffect()
    local curTick = 1
    self.grdNormalExp:SetDrawColor(DrawColor.Gain)
    self.grdNormalExp:SetProgress(startProgress)
    table.insert(lyt.timer, World.LightTimer("ProgressGain", 1, function()
      if curTick == 20 then
        showEndProgressDirectly()
        self.imgNormalExpEffect:SetVisible(false)
        return false
      end
      self.grdNormalExp:SetProgress(startProgress + preProgress * curTick)
      curTick = curTick + 1
      return true
    end))
  end
end

function showAddGoldUI(self, count)
  self.lytPetHeadAddGold:SetVisible(true)
  self:setCountData(count)
  self.moveAnim = UIAnimationManager:play(self.imgBg, "petHeadAddGoldMove", function()
    if self.moveAnim then
      UIAnimationManager:stop(self.moveAnim)
      self.moveAnim = nil
    end
    self._timer[#self._timer + 1] = Me:lightTimer("hidePetHeadAddGold", 60, function()
      self.lytPetHeadAddGold:SetVisible(false)
    end)
  end)
  local objID = Me:owner():getCurCarryPetObjId()
  local petEntity = World.CurWorld:getEntity(objID)
  if petEntity and petEntity:isValid() then
    petEntity:addClientBuff("myplugin/pet_add_gold")
  end
  Me:setPetStatusAddGold(0)
end

function try2ShowNormalHadStatus(self, lytType, status)
  if not status then
    return
  end
  local lyt = self.mainLytChild[lytType]
  local st = os.time()
  table.insert(lyt.timer, World.LightTimer("tip_pet_had_status", 10, function()
    if os.time() - st > showStatusInterval then
      updateStatusBroadcastView(self, MainLyt.StatusBroadcast, status)
      return
    end
    return true
  end))
end

function updateNormalView(self, lytType, hideNormal)
  toggleLytVisible(self, lytType)
  local lyt = self.mainLytChild[lytType]
  lyt.root:SetVisible(not hideNormal)
  local status = Me:getCurStatus(Define.KeyWords.Status, Define.EntityType.Pet)
  try2ShowNormalHadStatus(self, lytType, status)
  if not hideNormal then
    self.imgNormalStatusIcon:SetImage(getStatusIcon(status, lytType))
    local addGold = Me:getPetStatusAddGold()
    if addGold and 0 < addGold then
      showAddGoldUI(self, addGold)
    end
    showNormalLevelExpEffect(self, lytType)
    local st = os.time()
    table.insert(lyt.timer, World.LightTimer("tip_pet_had_status", 100, function()
      if os.time() - st > 10 then
        lyt.root:SetVisible(false)
        return
      end
      return true
    end))
  end
end

function updateAddGoldView(self, lytType, count)
  toggleLytVisible(self, lytType)
  showAddGoldUI(self, count)
end

function WinPetHeadInfo:setCountData(count)
  self.numImgList = {}
  local text = "+" .. count
  for i = 1, #text do
    local str = text:sub(i, i)
    local img = GUIWindowManager.instance:CreateGUIWindow1("StaticImage", str)
    img:SetWidth({0, 20})
    img:SetHeight({0, 24})
    if str ~= "+" then
      img:SetImage("set:g2042_number.json image:img_0_" .. str)
    else
      img:SetImage("set:g2042_number.json image:img_0_add")
    end
    self.numberGrid:AddItem(img)
    table.insert(self.numImgList, img)
  end
end

function WinPetHeadInfo:updateView(operate, status, taskId, ...)
  self:releaseUI()
  if operate == Define.PetHeadInfo.StatusBroadcast then
    print("broadcast............")
    updateStatusBroadcastView(self, MainLyt.StatusBroadcast, status)
  elseif operate == Define.PetHeadInfo.StatusRelease then
    print("release.................")
    updateStatusReleaseView(self, MainLyt.StatusRelease, status, taskId, ...)
  elseif operate == Define.PetHeadInfo.AddGold then
    print("AddGold...............")
    updateAddGoldView(self, MainLyt.AddGold, Me:getPetStatusAddGold())
  else
    print("other...............")
    updateNormalView(self, MainLyt.Normal)
  end
end

function WinPetHeadInfo:onHide()
  UI:closeWnd("petHeadInfo")
end

function WinPetHeadInfo:onOpen(operate, status, taskId, ...)
  self._allEvent = {}
  self._timer = {}
  self.numImgList = {}
  self:subscribeEvent()
end

function WinPetHeadInfo:releaseUI()
  toggleLytVisible(self)
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  if self.moveAnim then
    UIAnimationManager:stop(self.moveAnim)
    self.moveAnim = nil
  end
  for _, img in pairs(self.numImgList) do
    self.numberGrid:RemoveItem(img)
    GUIWindowManager.instance:DestroyGUIWindow(img)
  end
  self.numImgList = {}
end

function WinPetHeadInfo:onClose()
  self:releaseUI()
end

return WinPetHeadInfo
