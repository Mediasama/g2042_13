local WinSynthetic = M
local FragmentConfig = T(Config, "FragmentConfig")
local SyntheticFur = T(Config, "SyntheticFur")
local FragmentImgName = {
  {
    On = "set:g2042_synthetic.json image:img_0_pieces_a",
    Off = "set:g2042_synthetic.json image:img_0_pieces_a_blank"
  },
  {
    On = "set:g2042_synthetic.json image:img_0_pieces_b",
    Off = "set:g2042_synthetic.json image:img_0_pieces_b_blank"
  },
  {
    On = "set:g2042_synthetic.json image:img_0_pieces_c",
    Off = "set:g2042_synthetic.json image:img_0_pieces_c_blank"
  },
  {
    On = "set:g2042_synthetic.json image:img_0_pieces_d",
    Off = "set:g2042_synthetic.json image:img_0_pieces_d_blank"
  }
}

function WinSynthetic:init()
  WinBase.init(self, "Synthetic.json")
  self:initUI()
  self:initEvent()
  self:initGridView()
  self:root():addMoneyWidget()
end

function WinSynthetic:initUI()
  self.imgBg = self:child("Synthetic-Bg")
  self.btnCloseBtn = self:child("Synthetic-Close-Btn")
  self.txtTitleText = self:child("Synthetic-Title-Text")
  self.imgRewardIcon = self:child("Synthetic-Reward-Icon")
  self.lytFragmentRoot = self:child("Synthetic-Fragment-Root")
  self.imgFragmentC = self:child("Synthetic-Fragment-C")
  self.imgFragmentB = self:child("Synthetic-Fragment-B")
  self.imgFragmentD = self:child("Synthetic-Fragment-D")
  self.imgFragmentA = self:child("Synthetic-Fragment-A")
  self.lytFragmentTipsRoot = self:child("Synthetic-Fragment-Tips-Root")
  self.txtFragmentACount = self:child("Synthetic-Fragment-A-Count")
  self.txtFragmentBCount = self:child("Synthetic-Fragment-B-Count")
  self.txtFragmentCCount = self:child("Synthetic-Fragment-C-Count")
  self.txtFragmentDCount = self:child("Synthetic-Fragment-D-Count")
  self.txtCount = self:child("Synthetic-Count")
  self.btnReduceBtn = self:child("Synthetic-Reduce-Btn")
  self.txtOptCount = self:child("Synthetic-Opt-Count")
  self.btnAddBtn = self:child("Synthetic-Add-Btn")
  self.btnMaxBtn = self:child("Synthetic-Max-Btn")
  self.btnOptSureBtn = self:child("Synthetic-Opt-Sure-Btn")
  self.lytFragmentContent = self:child("Synthetic-Fragment-Content")
  self.tFragmentUI = {
    [1] = {
      txtCount = self.txtFragmentACount,
      image = self.imgFragmentA
    },
    [2] = {
      txtCount = self.txtFragmentBCount,
      image = self.imgFragmentB
    },
    [3] = {
      txtCount = self.txtFragmentCCount,
      image = self.imgFragmentC
    },
    [4] = {
      txtCount = self.txtFragmentDCount,
      image = self.imgFragmentD
    }
  }
  self.txtTitleText:SetText(Lang:toText("gui_synthetic_title"))
  self.btnOptSureBtn:SetText(Lang:toText("gui_synthetic_btn_text"))
end

function WinSynthetic:initEvent()
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnReduceBtn, UIEvent.EventButtonClick, function()
    self:changeSyntheticCount(-1)
  end)
  self:subscribe(self.btnAddBtn, UIEvent.EventButtonClick, function()
    self:changeSyntheticCount(1)
  end)
  self:subscribe(self.btnMaxBtn, UIEvent.EventButtonClick, function()
    self:changeSyntheticCount(self.syntheticCount)
  end)
  self:subscribe(self.btnOptSureBtn, UIEvent.EventButtonClick, function()
    Shop.Buy(self.showData.furId, {
      csv = "SyntheticFur",
      fragmentIds = self.showData.fragmentIds,
      count = self.currSyntheticCount,
      furId = self.showData.furId
    })
  end)
end

function WinSynthetic:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SYNTHESIS_SELECTED, function(showData)
    self.showData = showData
    self:refreshFragmentContent()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if packet.name == self.showData.furId then
      self:refreshFragmentContent()
      local reward = self.showData.rewardParams.reward[1]
      UI:openWnd("syntheticReward", {
        icon = reward.icon,
        count = packet.count
      })
    end
  end)
end

function WinSynthetic:initView()
  self.syntheticCount = 0
  self.currSyntheticCount = 0
  self.showData = {}
  local furs = SyntheticFur:getAllCfgs()
  table.sort(furs, function(a, b)
    if a.canSyntheticState ~= b.canSyntheticState then
      return a.canSyntheticState > b.canSyntheticState
    else
      return a.sort > b.sort
    end
  end)
  self.itemsAdapter:setData(furs)
  Lib.emitEvent(Event.EVENT_SYNTHESIS_SELECT_ITEM, furs[1].furId)
end

function WinSynthetic:initGridView()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytFragmentContent)
  self.itemsGrid:InitConfig(30 * ratio, 10 * ratio, 3)
  self.itemsAdapter = UIMgr:new_adapter("syntheticFurItem", 149 * ratio, 195 * ratio)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
end

function WinSynthetic:refreshFragmentContent()
  local reward = self.showData.rewardParams.reward[1]
  self.imgRewardIcon:SetImage(reward.icon)
  local fragmentData = Me:getFragmentData()
  for _, fragmentId in pairs(self.showData.fragmentIds) do
    local count = fragmentData[fragmentId] or 0
    local fragmentConfig = FragmentConfig:getCfgById(fragmentId)
    local ui = self.tFragmentUI[fragmentConfig.number]
    local imageName = FragmentImgName[fragmentConfig.number]
    ui.txtCount:SetText(count)
    if 0 < count then
      ui.image:SetLevel(50 - fragmentConfig.number)
      ui.image:SetImage(imageName.On)
    else
      ui.image:SetLevel(50)
      ui.image:SetImage(imageName.Off)
    end
  end
  local syntheticCount = self:getSyntheticCount(self.showData.fragmentIds)
  self.syntheticCount = syntheticCount
  if 0 < syntheticCount then
    self.currSyntheticCount = 1
  else
    self.currSyntheticCount = syntheticCount
  end
  self.txtCount:SetText(Lang:toText({
    "gui_synthesized_number",
    syntheticCount
  }))
  self.txtOptCount:SetText(self.currSyntheticCount)
end

function WinSynthetic:getSyntheticCount(fragmentIds)
  local fragmentData = Me:getFragmentData()
  local minCount = -1
  for _, fragmentId in pairs(fragmentIds) do
    local count = fragmentData[fragmentId] or 0
    if count <= 0 then
      return 0
    elseif minCount == -1 then
      minCount = count
    elseif count < minCount then
      minCount = count
    end
  end
  return minCount
end

function WinSynthetic:changeSyntheticCount(offset)
  if offset < 0 then
    self.currSyntheticCount = math.max(0, self.currSyntheticCount + offset)
  else
    self.currSyntheticCount = math.min(self.syntheticCount, self.currSyntheticCount + offset)
  end
  self.txtOptCount:SetText(self.currSyntheticCount)
end

function WinSynthetic:onHide()
  UI:closeWnd("synthetic")
end

function WinSynthetic:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("synthetic")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinSynthetic:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinSynthetic:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self.itemsAdapter:clearItems()
  self.showData = {}
end

return WinSynthetic
