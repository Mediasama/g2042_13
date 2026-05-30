Define.ManorStatus = {Enable = 1, Edit = 2}
Define.EntityType = {
  Player = 1,
  Furniture = 2,
  House = 3,
  Pet = 4,
  Other = 5,
  GroundCollision = 6,
  OutSideHouse = 7,
  Palette = 8,
  BlackboardText = 9,
  Basketball = 10,
  BasketballHoopUp = 11,
  BasketballHoopDown = 12,
  BasketballStands = 13,
  PartyEggRandomRewardItem = 14,
  PartyEgg = 15
}
Define.BuiltinGameType = {
  None = 1,
  Meituan = 2,
  Fruit = 3,
  Parkour = 4
}
Define.FruitType = {
  Apple = 1,
  WaterMelon = 2,
  Pineapple = 3
}
Define.MeituanIcon = {
  "set:g2042_little_game.json image:img_0_pizzaicon"
}
Define.FruitIcon = {
  [Define.FruitType.Apple] = "set:g2042_little_game.json image:img_0_fruit_appleicon",
  [Define.FruitType.WaterMelon] = "set:g2042_little_game.json image:img_0_fruit_watermelonicon",
  [Define.FruitType.Pineapple] = "set:g2042_little_game.json image:img_0_fruit_grapesicon"
}
Define.BuiltinGameTypeIcon = {
  Big = {
    [Define.BuiltinGameType.Meituan] = "set:g2042_little_game.json image:img_0_pizzaicon_bigsize",
    [Define.BuiltinGameType.Fruit] = "set:g2042_little_game.json image:img_0_fruiticon_bigsize"
  },
  Normal = {
    [Define.BuiltinGameType.Meituan] = "set:g2042_little_game.json image:img_0_pizzaicon",
    [Define.BuiltinGameType.Fruit] = "set:g2042_little_game.json image:img_0_fruiticon"
  }
}
Define.BuiltinGameBase = {
  [Define.BuiltinGameType.Meituan] = require("script_client.builtin_game.builtin_game_meituan"),
  [Define.BuiltinGameType.Fruit] = require("script_client.builtin_game.builtin_game_fruit")
}
Define.Operate = {
  Add = 1,
  Remove = 2,
  Get = 3,
  Set = 4,
  Sync = 5
}
Define.PetHeadInfo = {
  Normal = 1,
  StatusBroadcast = 2,
  StatusRelease = 3,
  StatusSuspend = 4,
  StatusFinish = 5,
  ExperienceRise = 6,
  AddGold = 7
}
Define.StatusInteractIcon = {
  hungry = {
    "set:g2042_interactive_icon.json image:btn_0_feed_normal",
    "set:g2042_interactive_icon.json image:btn_0_feed_on"
  },
  thirsty = {
    "set:g2042_interactive_icon.json image:btn_0_feedwater_normal",
    "set:g2042_interactive_icon.json image:btn_0_feedwater_on"
  },
  dirty = {
    "set:g2042_interactive_icon.json image:btn_0_takeabath_normal",
    "set:g2042_interactive_icon.json image:btn_0_takeabath_on"
  },
  fatigue = {
    "set:g2042_interactive_icon.json image:btn_0_sleep_normal",
    "set:g2042_interactive_icon.json image:btn_0_sleep_on"
  },
  bored = {
    "set:g2042_interactive_icon.json image:btn_0_touchhead_normal",
    "set:g2042_interactive_icon.json image:btn_0_touchhead_on"
  },
  pizza = {
    "set:g2042_interactive_icon.json image:btn_0_feeding_normal",
    "set:g2042_interactive_icon.json image:btn_0_feeding_on"
  },
  fruit = {
    "set:g2042_interactive_icon.json image:btn_0_fruit_normal",
    "set:g2042_interactive_icon.json image:btn_0_fruit_on"
  },
  dance = {
    "set:g2042_interactive_icon.json image:btn_0_dance_normal",
    "set:g2042_interactive_icon.json image:btn_0_dance_on"
  },
  airplane = {
    "set:g2042_interactive_icon.json image:btn_0_airplane_normal",
    "set:g2042_interactive_icon.json image:btn_0_airplane_on"
  },
  swing = {
    "set:g2042_interactive_icon.json image:btn_0_swing_normal",
    "set:g2042_interactive_icon.json image:btn_0_swing_on"
  },
  seesaw = {
    "set:g2042_interactive_icon.json image:btn_0_seesaw_normal",
    "set:g2042_interactive_icon.json image:btn_0_seesaw_on"
  }
}
Define.StatusSwitch = {Normal = 1, On = 2}
Define.StatusIcon = {
  hungry = {
    "set:g2042_interactive_icon.json image:img_0_feed_color1",
    "set:g2042_interactive_icon.json image:img_0_feed_color2",
    "g2042_bq_chi.effect"
  },
  thirsty = {
    "set:g2042_interactive_icon.json image:img_0_feedwater_color1",
    "set:g2042_interactive_icon.json image:img_0_feedwater_color2",
    "g2042_Drink_water.effect"
  },
  dirty = {
    "set:g2042_interactive_icon.json image:img_0_takeabath_color1",
    "set:g2042_interactive_icon.json image:img_0_takeabath_color2",
    "g2042_bath.effect"
  },
  fatigue = {
    "set:g2042_interactive_icon.json image:img_0_sleep_color1",
    "set:g2042_interactive_icon.json image:img_0_sleep_color2",
    "g2042_sleep.effect"
  },
  bored = {
    "set:g2042_interactive_icon.json image:img_0_touchhead_color1",
    "set:g2042_interactive_icon.json image:img_0_touchhead_color2",
    "g2042_Stroking.effect"
  },
  pizza = {
    "set:g2042_interactive_icon.json image:img_0_feeding_color1",
    "set:g2042_interactive_icon.json image:img_0_feeding_color2",
    "g2042_eat_pizza.effect"
  },
  fruit = {
    "set:g2042_interactive_icon.json image:img_0_fruit_color1",
    "set:g2042_interactive_icon.json image:img_0_fruit_color2",
    "g2042_eat_watermelon.effect"
  },
  dance = {
    "set:g2042_interactive_icon.json image:img_0_dance_color1",
    "set:g2042_interactive_icon.json image:img_0_dance_color2",
    "g2042_happy.effect"
  },
  airplane = {
    "set:g2042_interactive_icon.json image:img_0_airplane_color1",
    "set:g2042_interactive_icon.json image:img_0_airplane_color2",
    "g2042_happy.effect"
  },
  swing = {
    "set:g2042_interactive_icon.json image:img_0_swing_color1",
    "set:g2042_interactive_icon.json image:img_0_swing_color2",
    "g2042_happy.effect"
  },
  seesaw = {
    "set:g2042_interactive_icon.json image:img_0_seesaw_color1",
    "set:g2042_interactive_icon.json image:img_0_seesaw_color2",
    "g2042_happy.effect"
  }
}
Define.KeyWords = {
  Status = "status",
  StartT = "startTime",
  UsedT = "usedTime",
  TaskId = "taskId",
  Finish = "finish"
}
Define.BoxType = {PetEgg = 1, DoorBox = 2}
Define.PetQualityIcon = {
  "set:g2042_pet_bag.json image:img_0_rarity_white",
  "set:g2042_pet_bag.json image:img_0_rarity_green",
  "set:g2042_pet_bag.json image:img_0_rarity_blue",
  "set:g2042_pet_bag.json image:img_0_rarity_purple",
  "set:g2042_pet_bag.json image:img_0_rarity_orange",
  "set:g2042_pet_bag.json image:img_0_rarity_red"
}
Define.PetItemBgIcon = {
  "set:g2042_pet_bag.json image:img_0_card_white",
  "set:g2042_pet_bag.json image:img_0_card_green",
  "set:g2042_pet_bag.json image:img_0_card_blue",
  "set:g2042_pet_bag.json image:img_0_card_purple",
  "set:g2042_pet_bag.json image:img_0_card_orange"
}
Define.transactionItemFrame = {
  "set:g2042_transaction.json image:img_9_white",
  "set:g2042_transaction.json image:img_9_green",
  "set:g2042_transaction.json image:img_9_blue",
  "set:g2042_transaction.json image:img_9_purple",
  "set:g2042_transaction.json image:img_9_orange"
}
Define.PetItemSelectedIcon = {
  "set:g2042_pet_bag.json image:img_9_white",
  "set:g2042_pet_bag.json image:img_9_green",
  "set:g2042_pet_bag.json image:img_9_blue",
  "set:g2042_pet_bag.json image:img_9_purple",
  "set:g2042_pet_bag.json image:img_9_orange"
}
Define.PetActorPlatform = {
  "set:g2042_pet_bag.json image:img_0_platform_white",
  "set:g2042_pet_bag.json image:img_0_platform_green",
  "set:g2042_pet_bag.json image:img_0_platform_blue",
  "set:g2042_pet_bag.json image:img_0_platform_purple",
  "set:g2042_pet_bag.json image:img_0_platform_orange"
}
Define.PetQualityLang = {
  "gui_pet_quality_white",
  "gui_pet_quality_green",
  "gui_pet_quality_blue",
  "gui_pet_quality_purple",
  "gui_pet_quality_orange",
  "gui_pet_quality_red"
}
Define.PetQualityItemBg = {
  "set:g2042_probability_card.json image:img_9_bottom_white",
  "set:g2042_probability_card.json image:img_9_bottom_green",
  "set:g2042_probability_card.json image:img_9_bottom_blue",
  "set:g2042_probability_card.json image:img_9_bottom_purple",
  "set:g2042_probability_card.json image:img_9_bottom_orange",
  "set:g2042_probability_card.json image:img_9_bottom_red"
}
Define.PetQualityColor = {
  {
    0.6,
    0.6,
    0.6,
    1
  },
  {
    0.09019607843137255,
    0.6784313725490196,
    0 / 255,
    1
  },
  {
    0 / 255,
    0.6980392156862745,
    1.0,
    1
  },
  {
    0.596078431372549,
    0.12156862745098039,
    1.0,
    1
  },
  {
    1.0,
    0.5176470588235295,
    0 / 255,
    1
  },
  {
    1.0,
    0.0784313725490196,
    0.0784313725490196,
    1
  }
}
Define.PetQuality = {
  no = 0,
  white = 1,
  green = 2,
  blue = 3,
  purple = 4,
  orange = 5
}
Define.InteractionProgress = 100
Define.ExpType = {Pet = 1, Game = 2}
Define.InteractType = {ForPlayer = 1, ForPet = 2}
Define.EntityMapIndex = {
  MainHouse = 1,
  InsideDoor = 2,
  Annex = 3,
  Ground = 4,
  Top = 5
}
Define.PetSkill = {Ride = 1, Flight = 2}
Define.DefaultSceneRatio = 1.7777777777777777
Define.GravitationalAcceleration = 0.08
Define.FriendTabType = {
  Friend = 1,
  Near = 2,
  Request = 3
}
Define.InviteTipType = {
  Normal = 1,
  Agree = 2,
  Refuse = 3
}
Define.InviteMsgType = {
  Friend = 1,
  Trade = 2,
  Transport = 3,
  OtherServerTransport = 4
}
Define.AreaStatus = {
  OtherHouse = 1,
  Business = 2,
  Living = 3,
  MyHouse = 4,
  PetShop = 5
}
Define.RD_KEY = {
  PhoneBtn = "rd_1",
  IncubateBtn = "rd_2",
  IncubateEnd = "rd_2_1",
  SignIn = "rd_1_3",
  Synthetic = "rd_1_4",
  GoldCoinTurntable = "rd_1_5",
  PetBag = "rd_3",
  Friend = "rd_4",
  FriendNew = "rd_4_1",
  FriendRequest = "rd_4_2",
  LimitTimeActivity = "rd_5",
  LimitTimeCombined = "rd_6",
  LimitTimeSignal = "rd_7",
  SubscribeVip = "rd_8"
}
Define.profile = {
  [Define.RD_KEY.PhoneBtn] = {
    Define.RD_KEY.SignIn,
    Define.RD_KEY.Synthetic,
    Define.RD_KEY.GoldCoinTurntable
  },
  [Define.RD_KEY.IncubateBtn] = {
    Define.RD_KEY.IncubateEnd
  },
  [Define.RD_KEY.PetBag] = {},
  [Define.RD_KEY.Friend] = {
    Define.RD_KEY.FriendNew,
    Define.RD_KEY.FriendRequest
  }
}
Define.ChatBubbleEffectType = {
  In = 1,
  Out = 2,
  SendMsg = 3
}
Define.Switch = {On = 1, Off = 2}
Define.dbHandlerDataKey = {manorData = 204200}
Define.newDesignEventKey = {
  Friend_Invite = "friend_invite",
  Friend_Teleport = "friend_teleport",
  Friend_Add = "friend_add",
  Friend_Respond = "friend_respond",
  Like = "like",
  Dance = "dance",
  Chat_Voice = "chat_voice",
  Chat_Text = "chat_text",
  Teleport = "teleport",
  Photo = "photo",
  Furniture_UiTitle = "furniture_uiTitle",
  Furniture_UiType = "furniture_uiType",
  Furniture_Choose = "furniture_choose",
  Furniture_Put = "furniture_put",
  Furniture_Buy = "furniture_buy",
  Furniture_Interactive = "furniture_interactive",
  PetEggBuy = "pet_eggbuy",
  PetBorn = "pet_born",
  PetUpgrade = "pet_upgrade",
  PetInteractive = "pet_interactive",
  PetHatchCoinClick = "pet_hatch_coinClick",
  PetHatchGcubeClick = "pet_hatch_gcubeClick",
  PetHatchCoinSuccess = "pet_hatch_coinSuccess",
  PetHatchGcubeSuccess = "pet_hatch_gcubeSuccess",
  UIOpen = "uiOpen",
  UIClose = "uiClose",
  PlayerIn = "player_in",
  PlayerOut = "player_out",
  FPS = "fps",
  GuideStepOver = "guide_over",
  SelectShopType = "shop_uiType",
  ShopBuy = "shop_buy",
  ShopClickToBuy = "shop_click",
  BuyTask = "buytask",
  TurntableGet = "turntable_get",
  TurntableClickVip = "turntable_clickVIP",
  TurntableGetClickVip = "turntable_getClickVIP",
  CoinUpdate = "coin_update",
  ShopReward = "shop_reward",
  AdvertOpen = "advert_open",
  AdvertClick = "advert_click",
  AdvertBuy = "advert_buy"
}
Define.InteractionType = {
  Eat = "eat",
  Drink = "drink",
  Shower = "shower",
  Sleep = "sleep",
  Stroke = "stroke",
  Hug = "hug",
  Ride = "ride",
  Special = "special"
}
Define.AreaTimeType = {
  MyHouseTime = "areaTime_myhouse",
  FriendHouseTime = "areaTime_firendshouse",
  OtherHouseTime = "areaTime_otherhouse",
  BusinessTime = "areaTime_business",
  ResidentTime = "areaTime_resident",
  PetShopTime = "areaTime_petshop"
}
Define.needDataReportUi = {
  g2042GoldExchange = "coinBuy",
  phone = "phone",
  dance = "dance",
  decorationHouse = "furniture",
  petEggBuyConfirm = "eggBuy",
  petHatching = "egg",
  petAtlas2D = "petBook",
  petBag = "pet",
  friend = "friend"
}
Define.Transaction = {
  Consent = 0,
  Change = 1,
  Lock = 2,
  unLock = 3
}
Define.TransactionRole = {Initiator = 1, Target = 2}
Define.TransactionEvent = {
  Finish = 0,
  Cancel = 1,
  Close = 2,
  ErrorTradingId = 3,
  Nonentity = 4,
  Update = 5,
  PlayerLeave = 6,
  Failed = 7,
  Timeout = 8
}
Define.stopTradeRequestType = {
  Cancel = 1,
  Refuse = 2,
  OverTime = 3
}
Define.ItemCountType = {Count = 1, Time = 2}
Define.RewardBoxActor = {
  Fruit = "g2042_fruitbox.actor",
  Pizza = "g2042_pizzabox.actor",
  Fragment = "g2042_furbox.actor"
}
Define.TurntableType = {DailyGoldCoin = 1}
Define.BulletScreenBtnImage = {
  off = "set:g2042_decoretion.json image:btn_0_bullet_screens_off",
  on = "set:g2042_decoretion.json image:btn_0_bullet_screens_on"
}
Define.RecommendType = {
  Hatch = "hatch",
  GoldPrivilege = "goldPrivilege",
  Pet = "pet"
}
Define.GoldChangeState = {Gain = 1, Consume = 2}
Define.WORLD_TIP_TYPE = {GOOD_PET = 1}
Define.RecommendTriggerType = {
  AccHatch = "accHatch",
  BuyEgg = "buyEgg",
  BuyPetHatch = "buyPetHatch",
  FirstTurntable = "firstTurntable",
  TurntableBigReward = "turntableBigReward",
  ConsumeGold = "consumeGold",
  GainGold = "gainGold",
  GetPet = "getPet"
}
Define.RecommendShopName = {
  [Define.RecommendType.Hatch] = "myplugin/recommend_hatch",
  [Define.RecommendType.GoldPrivilege] = "myplugin/recommend_vip",
  [Define.RecommendType.Pet] = "myplugin/recommend_pet"
}
Define.ShopType = {Incubator = 1}
Define.FinishGuide = "FINISH"
Define.GuideTip = {
  InnerDec = 1,
  OutDec = 2,
  EditConfirm = 3,
  HouseOtherPart = 4,
  DragFur = 5,
  PutFur = 6
}
Define.OvenStatus = {
  Free = 0,
  Working = 1,
  Finish = 2
}
Define.DBCardDataKey = "g2042CardData"
Define.PlayerRelationship = {
  None = 1,
  Friend = 2,
  CP = 3,
  Me = 4
}
Define.PartyManorId = 999
Define.GAME_ACTION_SAVE_PHOTO = 20
Define.CardPhotoWndType = {See = 1, Delete = 2}
Define.ReleaseVersionTime = 1620824160
Define.GameCashCouponIcon = "set:g2042_cash_coupon_icon.json image:icon_token_g2042_2"
