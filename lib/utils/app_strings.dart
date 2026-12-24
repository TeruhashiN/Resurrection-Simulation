import '../models/app_settings.dart';

/// Full bilingual localization helper (English <-> Simplified Chinese).
/// Provides both typed getters and a comprehensive `tr()` translator that
/// translates UI labels, sheets, items, roles, traits, powers, dialogs, and logs.
class AppStrings {
  const AppStrings(this.language);

  static AppLanguage current = AppLanguage.english;

  static String t(String input) => AppStrings(current).tr(input);

  final AppLanguage language;

  bool get isZh => language == AppLanguage.chinese;

  // Start Menu
  String get appTitle => isZh ? '重生模拟' : 'Resurrection Simulation';
  String get appSubtitle => isZh ? '异世新生' : 'Another Life';
  String get start => isZh ? '开始游戏' : 'Start';
  String get continueGame => isZh ? '继续游戏' : 'Continue';
  String get newGame => isZh ? '新游戏' : 'New Game';
  String get settings => isZh ? '设置' : 'Settings';
  String get exit => isZh ? '退出' : 'Exit';
  String get autoSaveFooter =>
      isZh ? 'v1.0.0 • 已开启自动存档' : 'v1.0.0 • Auto-Save Enabled';
  String get exitDialogTitle =>
      isZh ? '退出重生模拟' : 'Exit Resurrection Simulation';
  String get exitDialogBody => isZh
      ? '确定要退出《重生模拟：异世新生》吗？'
      : 'Are you sure you want to exit Resurrection Simulation : Another Life?';
  String get cancel => isZh ? '取消' : 'Cancel';
  String get stay => isZh ? '留在这里' : 'Stay';

  // Settings
  String get audioSection => isZh ? '音频' : 'Audio';
  String get soundEffects => isZh ? '音效' : 'Sound Effects';
  String get soundEffectsSub =>
      isZh ? '开启按钮与界面音效' : 'Enable ambient and UI audio';
  String get ambienceVolume => isZh ? '背景音量' : 'Ambience Volume';
  String get experienceSection => isZh ? '体验' : 'Experience';
  String get haptics => isZh ? '触觉反馈' : 'Haptic Feedback';
  String get hapticsSub =>
      isZh ? '点击按钮时提供轻微震动反馈' : 'Subtle tactile response on button taps';
  String get ambientParticles => isZh ? '氛围粒子' : 'Ambient Particles';
  String get ambientParticlesSub => isZh
      ? '背景中漂浮的星光微粒动画'
      : 'Animated floating light orbs in the background';
  String get languageSection => isZh ? '语言 / Language' : 'Language';
  String get languageSubtitle =>
      isZh ? '切换界面显示语言（英文 / 简体中文）' : 'Choose interface language (English / Chinese)';

  // Prologue
  String get prologue => isZh ? '序章' : 'Prologue';
  String get skip => isZh ? '跳过' : 'Skip';
  String get next => isZh ? '继续' : 'Continue';
  String get chooseNextLife => isZh ? '开启来生' : 'Choose Next Life';

  // Fate Roller
  String get rollYourFate => isZh ? '抽取命运' : 'Roll Your Fate';
  String get wheelOfRebirth => isZh ? '轮回之轮' : 'THE WHEEL OF REBIRTH';
  String get rollFateTitle =>
      isZh ? '抽取你的下一世人生' : 'Roll Fate for Your Next Life';
  String get rollFateDesc => isZh
      ? '点击抽取命运，系统将随机赋予你的来生身份、专属异能、稀有天赋与初始属性。'
      : 'Tap Roll Fate to let destiny assign your next life origin, connected unique trait, and starting life stats.';
  String get rollFate => isZh ? '抽取命运' : 'Roll Fate';
  String get rollingFate => isZh ? '命运流转中...' : 'Rolling Fate...';
  String get rollFateAgain => isZh ? '重新抽取' : 'Roll Fate Again';
  String get beginAnotherLife => isZh ? '开启新人生' : 'Begin Another Life';
  String get newIdentity => isZh ? '新身份' : 'NEW IDENTITY';
  String get firstName => isZh ? '名字' : 'First Name';
  String get surname => isZh ? '姓氏' : 'Surname';
  String get signaturePower => isZh ? '专属异能' : 'SIGNATURE POWER';
  String get connectedTrait => isZh ? '专属天赋' : 'CONNECTED UNIQUE TRAIT';
  String get startingStats => isZh ? '初始属性' : 'STARTING LIFE STATS';
  String get fatePoolOdds => isZh ? '命运池与稀有度概率' : 'FATE POOL & RARITY ODDS';

  // Stats
  String get statHealth => isZh ? '生命' : 'Health';
  String get statIntelligence => isZh ? '智力' : 'Intelligence';
  String get statWealth => isZh ? '财富' : 'Wealth';
  String get statSkills => isZh ? '技能' : 'Skills';
  String get statPowers => isZh ? '魔力' : 'Powers (Mana)';

  // Gameplay Dock & Header
  String ageLabel(int age) => isZh ? '$age 岁' : 'Age $age';
  String get dockSchool => isZh ? '学校' : 'School';
  String get dockBond => isZh ? '羁绊' : 'Bond';
  String get dockAge => isZh ? '年龄' : 'Age';
  String get dockPowers => isZh ? '异能' : 'Powers';
  String get dockActivities => isZh ? '活动' : 'Activities';
  String get dockJuvenile => isZh ? '少管所' : 'Juvenile';
  String get dockPrison => isZh ? '监狱' : 'Prison';
  String get inventoryTooltip => isZh ? '背包与地产' : 'Inventory';

  /// Translates any dynamic English game UI string, log, dialog, or item text
  /// into Simplified Chinese when Chinese is active.
  String tr(String input) {
    if (!isZh || input.isEmpty) return input;
    String out = input;

    // 1. Regex templates with numbers/names
    out = out.replaceAllMapped(
      RegExp(r'\bTurned Age (\d+) in (.+)'),
      (m) => '在${m[2]}度过了 ${m[1]} 岁',
    );
    out = out.replaceAllMapped(
      RegExp(r'\bTurned Age (\d+)'),
      (m) => '步入 ${m[1]} 岁',
    );
    out = out.replaceAllMapped(
      RegExp(r'\bAGE (\d+)'),
      (m) => '${m[1]} 岁',
    );
    out = out.replaceAllMapped(
      RegExp(r'\bAge (\d+)\+'),
      (m) => '${m[1]}岁+',
    );
    out = out.replaceAllMapped(
      RegExp(r'\bChild (\d+)\+'),
      (m) => '子女${m[1]}岁+',
    );
    out = out.replaceAllMapped(
      RegExp(r'\bAge (\d+)'),
      (m) => '${m[1]}岁',
    );
    out = out.replaceAllMapped(
      RegExp(r'Unlocks at (\d+)岁'),
      (m) => '${m[1]}岁解锁',
    );
    out = out.replaceAllMapped(
      RegExp(r'Actions left(?: this year)?: (\d+)/(\d+)'),
      (m) => '本年剩余行动: ${m[1]}/${m[2]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Actions: (\d+)/(\d+)'),
      (m) => '行动: ${m[1]}/${m[2]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Bond:? (\d+)%'),
      (m) => '羁绊 ${m[1]}%',
    );
    out = out.replaceAllMapped(
      RegExp(r'Approval:? (\d+)%'),
      (m) => '民心 ${m[1]}%',
    );
    out = out.replaceAllMapped(
      RegExp(r'Stability:? (\d+)%'),
      (m) => '稳定度 ${m[1]}%',
    );
    out = out.replaceAllMapped(
      RegExp(r'Balance: (\$[\d,]+)'),
      (m) => '余额: ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Entry (\$[\d,]+)'),
      (m) => '入场费 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Sell(?: for)?:? (\$[\d,]+)'),
      (m) => '出售 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Value: (\$[\d,]+)'),
      (m) => '估值: ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Costs (\$[\d,]+)'),
      (m) => '花费 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Need (\$[\d,]+)'),
      (m) => '需要 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Need (\d+) Mana'),
      (m) => '需要 ${m[1]} 魔力',
    );
    out = out.replaceAllMapped(
      RegExp(r'You have (\d+)'),
      (m) => '当前拥有 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Stage (\d+)/(\d+)'),
      (m) => '第 ${m[1]}/${m[2]} 关',
    );
    out = out.replaceAllMapped(
      RegExp(r'Slot (\d+):'),
      (m) => '槽位 ${m[1]}:',
    );
    out = out.replaceAllMapped(
      RegExp(r'Edit Skill Slot (\d+)'),
      (m) => '编辑技能槽位 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Remove Skill from Slot (\d+)'),
      (m) => '移除槽位 ${m[1]} 的技能',
    );
    out = out.replaceAllMapped(
      RegExp(r'PWR (\d+)'),
      (m) => '威力 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'([FEDCBA]|SS|SSS|S)-Rank Monster Fang'),
      (m) => '${m[1]}级 魔兽尖牙',
    );
    out = out.replaceAllMapped(
      RegExp(r'([FEDCBA]|SS|SSS|S)-Rank (?:Core|Relic|Essence|Crystal|Scale|Shard|Crown|Fragment)'),
      (m) => '${m[1]}级 地下城魔核',
    );
    out = out.replaceAllMapped(
      RegExp(r'([FEDCBA]|SS|SSS|S)-Rank'),
      (m) => '${m[1]}级',
    );
    out = out.replaceAllMapped(
      RegExp(r'Elem (\d+)/(\d+)'),
      (m) => '小学 ${m[1]}/${m[2]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'HS (\d+)/(\d+)'),
      (m) => '高中 ${m[1]}/${m[2]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'Chemistry:? (\d+)%'),
      (m) => '契合度 ${m[1]}%',
    );
    out = out.replaceAllMapped(
      RegExp(r'Stability:? (\d+)%'),
      (m) => '稳定度 ${m[1]}%',
    );
    out = out.replaceAllMapped(
      RegExp(r'Tribute:? (\$[\d,]+)/yr'),
      (m) => '岁贡 ${m[1]}/年',
    );
    out = out.replaceAllMapped(
      RegExp(r'Entry (\$[\d,]+)'),
      (m) => '入场费 ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'(\d+)% appeal chance'),
      (m) => '${m[1]}% 上诉成功率',
    );
    out = out.replaceAllMapped(
      RegExp(r'Auto-defend: (\d+)%'),
      (m) => '自动防御成功率: ${m[1]}%',
    );
    out = out.replaceAllMapped(
      RegExp(r'Conquered: (\d+)'),
      (m) => '已征服王国: ${m[1]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'OVERDRIVE (\d+)%'),
      (m) => '爆发槽 ${m[1]}%',
    );

    // 2. Ordered dictionary replacements (guaranteed longest-key-first)
    for (final entry in _sortedZhEntries) {
      if (out.contains(entry.key)) {
        out = out.replaceAll(entry.key, entry.value);
      }
    }

    return out;
  }

  static final List<MapEntry<String, String>> _sortedZhEntries =
      _zhPhraseMap.entries.toList()
        ..sort((a, b) => b.key.length.compareTo(a.key.length));

  static const Map<String, String> _zhPhraseMap = {
    // Long sentences & descriptions
    'Another year passes in your new life.': '新的人生又过去了一年。',
    'Issue decrees that sway nobles, guards, and institutions through undeniable authority.':
        '以无可置疑的皇权威严发布政令，号令贵族、卫队与各大机构。',
    'Bend human thoughts, erase memories, or command targets without raising suspicion.':
        '操控凡人思绪、抹除记忆或暗中下令，而不引起任何怀疑。',
    'Breach secure networks, rewrite digital identities, drain vaults, and control connected systems.':
        '入侵加密网络、篡改数字身份、窃取金库资金并接管互联系统。',
    'Heal wounds, banish dark forces, and inspire unwavering loyalty through sacred power.':
        '以神圣之力治愈伤痛、驱逐黑暗并赢得坚定不移的信仰与忠诚。',
    'Sense hidden danger early, spot rare street opportunities, and turn desperate odds into comebacks.':
        '提前感知暗藏危机、捕捉街头机遇，在绝境中实现惊天逆转。',
    'No actions left this year — tap + Age': '本年行动已用完 — 点击 + 年龄进入下一年',
    'Already interacted this year — tap + Age': '今年已互动过 — 点击 + 年龄',
    'Already spent time together this year — tap + Age': '今年已共度时光 — 点击 + 年龄',
    'Already rested this year — tap + Age': '今年已休息过 — 点击 + 年龄',
    'Already visited this year — tap + Age': '今年已祭奠过 — 点击 + 年龄',
    'Already taxed this year — tap + Age': '今年已征税 — 点击 + 年龄',
    'Power recharging — tap + Age to use again next year.':
        '异能充能中 — 点击 + 年龄后明年可再次使用。',
    'Your power awakens at 8岁 — Mana grows as you age up!':
        '你的专属异能将在 8 岁觉醒 — 魔力会随年龄增长！',
    'Connect with your Family, School, and Dungeon Party.':
        '与家人、学校师生以及地下城小队建立羁绊。',
    'View your Land & Castles, Store gear, Stolen goods, and Dungeon drops.':
        '查看你的地产城堡、商店装备、赃物以及地下城战利品。',
    'Tap any item to Use it or Sell it for cash.': '点击任意物品以使用或出售换取现金。',
    'Apply to the Adventurers Guild at 10岁 to recruit party allies':
        '10岁起可加入冒险者公会并招募小队队友',
    'Recruit up to 2 allies to fight beside you in Dungeons!':
        '最多招募 2 名队友与你并肩攻略地下城！',
    'Not enrolled in school yet (starts at 5岁).': '尚未入学（5岁开始就读小学）。',
    'Principal, Teachers & Classmates — tap to view & interact':
        '校长、老师与同学们 — 点击查看并互动',
    'No deceased family or acquaintances yet': '暂无已故的亲友',
    'View departed family members & pay respects': '探望已故亲友并献花悼念',
    'Royal family members rule via Royal Government — unlocks only if Dethroned':
        '皇室成员通过皇室政府执政 — 仅在被废黜后解锁普通职业',
    'Royal Captain & Court Mage automatically fight beside you in Dungeons!':
        '皇家队长与宫廷法师将在地下城中自动为你护航！',
    'Fight monsters with Normal Attack, ': '使用普通攻击与',
    ' & your Team!': '以及你的小队迎战魔物！',
    'Buy elixirs, grimoires & power cores': '购买药剂、魔导书与魔力核心',
    'Use or sell your bought, stolen, and looted items': '使用或出售购买、窃取与掉落的物品',
    'Visit departed family members & pay respects': '探望已故亲友并表达哀思',
    'A royal family cannot sell their own home castle — conquer enemy kingdoms in Chess War to sell theirs!':
        '皇室无法出售自己的本国城堡 — 在国际象棋国战中征服敌国后可出售其领地！',
    'Must be 18岁+ to sell real estate & land': '需年满 18 岁才能出售房产与领地',
    'Convert 1x ': '出售 1 个 ',
    ' into cash': ' 换取现金',
    'Apply effect: ': '使用效果: ',
    'Spent ': '花费 ',
    'Bought ': '购买了 ',
    ' and stored it in your Inventory!': ' 并存入了背包！',
    ' on herbal remedies and meditation to recover health and Mana.':
        ' 购买草药并冥想休息，恢复了生命与魔力。',
    'yearly income': '年收入',
    'income (incl. ': '总收入（含 ',
    ' salary)': ' 薪水）',
    'Weaving your next life...': '正在编织你的来生命运...',
    'Choose Your Character': '选择你的角色',
    'CHOOSE GENDER': '选择性别',
    'AVAILABLE ROLES': '可选角色',
    'LOCKED ROLES (COMING SOON)': '未开放角色（敬请期待）',
    'LOCKED': '已锁定',

    // Origins & Subtitles
    'Ex-Royalty': '前皇室成员',
    'Royalty': '皇室',
    'Alien': '外星人',
    'Hacker': '黑客',
    'Priest': '牧师',
    'Poor': '寒门',
    'Starborn Visitor': '星海来客',
    'Ghost in the Grid': '网络幽灵',
    'Keeper of Faith': '信仰守护者',
    'Heir to the Crown': '王冠继承者',
    'Forged in Struggle': '逆境行者',

    // Rarities & Genders
    'MYTHIC': '神话',
    'EPIC': '史诗',
    'RARE': '稀有',
    'COMMON': '普通',
    'Boy': '男',
    'Girl': '女',

    // Signature Powers
    'Mind Control': '精神控制',
    'Hacking': '黑客入侵',
    'Divine Blessing': '神圣祝福',
    'Royal Command': '皇室威令',
    'Survival Instinct': '求生本能',

    // Unique Traits
    'Glitch in Reality': '现实漏洞',
    'Cosmic Telepathy': '星际心灵感应',
    'Zero-Day Prodigy': '零日奇才',
    'Time Echo': '时间回响',
    'Soul Sight': '灵魂视界',
    'Sacred Aura': '神圣光环',
    'Silver Tongue': '巧舌如簧',
    'Phantom Luck': '幻影幸运',
    'Memory of Past Life': '前世记忆',
    'Iron Will': '钢铁意志',

    // Power Abilities
    'Read Minds': '读取心声',
    'Erase Suspicion': '抹除疑虑',
    'Influence a Tycoon': '操控富豪',
    'Write Zero-Day Exploit': '编写零日漏洞',
    'Infiltrate Research Lab': '潜入研究所',
    'Siphon Crypto Vault': '盗取加密金库',
    'Sacred Healing': '神圣治愈',
    'Sermon of Wisdom': '智慧布道',
    'Perform Exorcism': '驱魔仪式',
    'Summon Grand Tutors': '召见御前导师',
    'Decree of Authority': '颁布威权政令',
    'Collect Royal Tribute': '征收皇家贡赋',
    'Endure & Adapt': '坚韧适应',
    'Street Hustle': '街头谋生',
    'Scavenge Hidden Cache': '搜寻秘藏',

    // Main Sections & Menus
    'Royal Government': '皇室政府',
    'Kingdom Defense System': '王国防御系统',
    'Cities & Economy': '城市与经济治理',
    'Change Tax Policy': '调整税率政策',
    'Tax Bracket': '税率档位',
    'Invest in City Bloom': '投资城市繁荣发展',
    'Found New Royal City': '建立新皇家城市',
    'Drain City Coffers (Make Cities Suffer)': '搜刮城市金库（民不聊生）',
    'Volunteer Citizens\' Militia (Good Morality)': '义勇民兵团（仁君专属）',
    'Iron Conscription & Dread Walls (Tyrant)': '铁血征兵与暴政高墙（暴君专属）',
    'Imperial War Fortifications': '帝国征服要塞',
    'Fortify Castle Walls': '加固城堡城墙',
    'Train Royal Garrison': '训练皇家守备军',
    'Arcane Defense Barrier': '奥术防御结界',
    'ROYALTY': '皇室政务',
    'RECENT': '最近访问',
    'Return to ': '返回 ',
    'GEAR & MARKET': '背包与市场',
    'Gear & Market': '背包与市场',
    'ADVENTURE & COMBAT': '冒险与讨伐',
    'Adventure & Combat': '冒险与讨伐',
    'CAREER & LIFESTYLE': '职业与日常',
    'Career & Lifestyle': '职业与日常',
    'EDUCATION & CAMPUS': '学业与校园',
    'Education & Campus': '学业与校园',
    'CLASSES & TRAINING': '课程与训练',
    'Classes & Training': '课程与训练',
    'Family & Friends': '家人与朋友',
    'Powers & Grimoires': '异能与魔导书',
    'Royal Marriage & Concubines': '皇室联姻与后宫',
    'Royal Marriage & Court': '皇室联姻与宫廷',
    'Conquered Kingdoms': '已征服王国',
    'Steal from Royal Treasury': '私吞国库资金',
    'Raise Kingdom Taxes': '提高王国税收',
    'Punish Rival / Rebel Noble': '惩处政敌 / 叛乱贵族',
    'Battle Another Country (Chess War!)': '出兵攻打他国（象棋国战！）',
    'Choose War Difficulty': '选择国战难度',
    'Easy • Border Skirmish': '简单 • 边境冲突',
    'Hard • Royal Campaign': '困难 • 皇室远征',
    'Insane • Grand Siege (6×6)': '疯狂 • 史诗攻城 (6×6)',
    'Imperial • World Conquest (6×6)': '帝皇 • 世界征服 (6×6)',
    'Normal Store': '普通商店',
    'Black Market': '黑市',
    'Real Estate & Houses': '房产与豪宅',
    'Dealership & Transport': '车行与交通工具',
    'VEHICLES & TRANSPORT': '载具与交通工具',
    'Black Market & Store': '黑市与商店',
    'Tap for Bulk Buy': '点击批量购买',
    'Quantity': '购买数量',
    'Total Cost': '总费用',
    'Buy ×': '购买 ×',
    'Max (×': '最大 (×',
    'Activities & Life': '活动与人生',
    'School & Academy': '学校与学院',
    'School Bonds': '校园羁绊',
    'Principal & Faculty': '校长与教师',
    'Students & Classmates': '学生与同学',
    'Choose Final Academy (Skills & Future Work)': '选择终极学院（技能与未来职业）',
    'Choose Your Final Academy': '选择你的终极学院',
    'Study Hard': '刻苦学习',
    'Join Tactics & Debate Club': '加入谋略与辩论社',
    'Secret Mana Training': '秘密魔力修炼',
    'Rest & Mana Recovery': '休息与魔力恢复',
    'Train Skills & Reflexes': '体能与技能训练',
    'High-Stakes Contract': '高风险合约',
    'Royal Vanguard Squad (Auto-Assigned)': '皇家先锋队（自动护卫）',
    'Royal Vanguard Squad': '皇家先锋队',
    'Royal Vanguard': '皇家先锋队',
    'Adventurers Guild Hall': '冒险者公会大厅',
    'Adventurers Guild': '冒险者公会',
    'Apply to Adventurers Guild': '申请加入冒险者公会',
    'Enter Dungeon (Multi-Stage Raid)': '进入地下城（多关卡讨伐）',
    'Grimoire & Armory Store': '魔导书与武器装备店',
    'Skill Set & Equipment Loadout': '技能配置与装备栏',
    'GRIMOIRE FIGHTING SKILLS': '魔导书战斗技能',
    'ARMORY: WEAPONS, ARMOR & RELICS': '武器库：武器、防具与圣遗物',
    'EQUIPPED GEAR (TAP TO CHANGE)': '当前装备（点击更换）',
    'ACTIVE DUNGEON SKILL SET': '地下城出战技能组',
    'Dungeons (Your Rank:': '地下城（当前段位:',
    'Careers & Jobs (Locked for Royalty)': '职业与工作（皇室锁定）',
    'Careers & Jobs': '职业与工作',
    'Morgue & Memorial': '停尸房与纪念馆',
    'Starlight Casino': '星光赌场',
    'Neon Club & Lounge': '霓虹夜店与社交酒廊',
    'Dress Up & Hair Salon': '换装与美发沙龙',
    'HAIR STYLE': '发型',
    'HAIR COLOR': '发色',
    'OUTFIT & DRESS': '服装与礼服',
    'ACCESSORIES': '配饰',
    'Royal Approval': '皇室支持率',
    'Approval': '支持率',
    'Look Around for New People': '环顾四周结识新朋友',
    'Buy a Drink & Flirt': '请喝一杯并调情',
    'Become Friends': '成为朋友',
    'Ask Out on a Date': '邀请约会',
    'Hook Up / Wild Night': '激情一夜（有怀孕几率）',
    'Propose Marriage': '求婚',
    'Girlfriend': '女友',
    'Boyfriend': '男友',
    'Wife': '妻子',
    'Husband': '丈夫',
    'Friend': '朋友',
    'Starlight Slot Machine': '星光老虎机',
    'Blackjack 21': '二十一点 (Blackjack)',
    'Neon Roulette': '霓虹轮盘赌',
    'High-Low Dice': '大小骰子',
    'Leave Table': '离开赌桌',
    'Bet:': '下注:',
    'Balance:': '余额:',
    'LAND & PROPERTIES': '地产与城堡',
    'ITEMS & LOOT': '物品与战利品',
    'ROYAL VANGUARD PARTY': '皇家先锋小队',
    'GUILD PARTY': '公会小队',
    'FAMILY': '家庭成员',
    'SCHOOL': '学校关系',
    'DEPARTED FAMILY': '已故亲人',
    'DEPARTED ACQUAINTANCES': '已故熟人',
    'Inventory': '背包',

    // Academies & School Roles
    'Starlight Elementary': '星光小学',
    'City High School': '市立高中',
    'Arcane Magician Academy': '奥术魔法学院',
    'Cyber Tech Institute': '赛博科技学院',
    'Vanguard Combat Academy': '先锋战斗学院',
    'Royal Governance Academy': '皇家治理学院',
    'Archmage Principal': '大法师校长',
    'Spellcraft Master': '咒术大师',
    'Apprentice Mage': '见习法师',
    'Tech Dean': '科技院长',
    'Cyber Professor': '赛博教授',
    'Tech Prodigy': '科技天才',
    'Grandmaster': '大宗师',
    'Combat Instructor': '格斗教官',
    'Combat Cadet': '战斗学员',
    'Chancellor': '大宰相',
    'Court Mentor': '宫廷导师',
    'Noble Scholar': '贵族学者',
    'HS Principal': '高中校长',
    'Senior Teacher': '高级教师',
    'Principal': '校长',
    'Teacher': '老师',
    'Classmate': '同学',
    'Student': '学生',

    // Family & Bond Relations
    'Bonds • Family': '羁绊 • 家庭',
    'Royal Wife': '王后',
    'Royal Husband': '亲王',
    'Concubine': '妃嫔',
    'Princess': '公主',
    'Prince': '王子',
    'Father': '父亲',
    'Mother': '母亲',
    'Brother': '兄弟',
    'Sister': '姐妹',
    'Uncle': '叔叔',
    'Auntie': '阿姨',
    'Grandma': '奶奶',
    'Grandpa': '爷爷',
    'Son': '儿子',
    'Daughter': '女儿',
    'Try for a Baby': '生育子嗣',
    'Pass the Throne to': '传位于',
    'Talk & Spend Time': '聊天陪伴',
    'Hug ': '拥抱 ',
    'Go on a Romantic Date': '浪漫约会',
    'Divorce ': '离婚: ',
    'Break Up with ': '分手: ',
    'Insult / Argue': '辱骂 / 争吵',
    'Give a Gift': '赠送礼物',
    'Ask for Allowance / Money': '索要零花钱',
    'Attack / Fight': '攻击 / 挑衅',
    'Leave Flowers & Pay Respects': '献花悼念',
    'Hold Memorial Service': '举办追思会',

    // Jobs
    'Computer Systems Analyst': '计算机系统分析师',
    'Cybersecurity Engineer': '网络安全工程师',
    'AI & Robotics Architect': '人工智能与机器人架构师',
    'Arcane Alchemist': '奥术炼金术师',
    'Rune Enchantment Researcher': '符文附魔研究员',
    'Arcane Guild Archmage Aide': '魔法公会大法师助理',
    'Elite Security Specialist': '精英安保专家',
    'Dungeon Expedition Captain': '地下城远征队长',
    'Tactical Defense Contractor': '战术防御承包商',
    'Corporate Executive Aide': '企业高管助理',
    'Royal Court Advisor': '皇室宫廷顾问',
    'Diplomatic Trade Minister': '外交贸易大臣',
    'Cafe Barista & Server': '咖啡师与服务员',
    'Retail Store Associate': '零售店员',
    'Express Delivery Driver': '快递配送员',
    'Sanctuary & Charity Worker': '圣殿慈善专员',
    'Warehouse & Dock Worker': '仓库码头工人',
    'Night Courier & Street Broker': '夜间信使与街头掮客',
    'Academy Degree Careers': '学院学位专属职业',
    'Non-Degree Jobs': '无学历要求工作',
    'Workplace Bonds': '职场人脉',
    'Supervisor & Management': '主管与管理层',
    'Supervisor': '主管',
    'SUPERVISOR': '主管',
    'Senior Director': '高级总监',
    'Colleagues': '同事',
    'Colleague': '同事',
    'COLLEAGUE': '同事',
    'Apply for Promotion': '申请晋升',
    'Lead Team & Supervise Staff': '带领团队与督导下属',
    'Chat & Network': '聊天社交',
    'Buy Coffee / Gift': '请喝咖啡 / 送礼',
    'No Degree Required': '无需学位',
    'Promotable to Supervisor!': '可晋升为主管与总监！',
    'Work Shift': '正常工作',
    'Resign from': '辞职离开',

    // Store & Inventory Items
    'Royal Family Castle': '皇室家族城堡',
    'Neon Loft Apartment': '霓虹阁楼公寓',
    'Secluded Starlight Cabin': '隐秘星光小屋',
    'Quiet Parish Cottage': '宁静教区小屋',
    'Worn Family House': '简陋老宅',
    'Studio Apartment': '单身公寓',
    'Suburban Family House': '郊区独栋别墅',
    'City Penthouse Loft': '城市顶层复式',
    'Beachfront Villa': '海滨度假别墅',
    'Grand Noble Mansion': '贵族大庄园',
    'Private Island Fortress': '私人海岛堡垒',
    'Street Motorcycle': '街头摩托车',
    'City Sedan Car': '城市轿车',
    'Luxury Sports Car': '豪华跑车',
    'Ocean Speedboat': '海洋快艇',
    'Private Helicopter': '私人直升机',
    'Mega Luxury Yacht': '超级豪华游艇',
    'Private Jet Plane': '私人喷气式飞机',
    'Fresh Herbal Tea': '鲜萃草本茶',
    'Bandage & Herb Kit': '绷带草药包',
    'Vitamin & Tonic Pack': '维生素滋补包',
    'Vitality Elixir': '生命灵药',
    'Royal Apothecary Salve': '皇家药剂膏',
    'Phoenix Tear Vial': '凤凰之泪',
    'Immortal Nectar': '不朽仙露',
    'Mana Dust Pouch': '魔力尘袋',
    'Runic Mana Crystal': '符文魔力水晶',
    'Aether Power Core': '以太魔力核心',
    'Crystal Staff Fragment': '水晶法杖碎片',
    'Void Resonator Orb': '虚空共鸣球',
    'Archmage\'s Grimoire': '大法师魔导书',
    'Pocket Study Guide': '袖珍学习指南',
    'Street Survival Manual': '街头生存手册',
    'Weighted Training Bracers': '负重训练护腕',
    'Scholar\'s Encyclopedia': '学者百科全书',
    'Ancient Grimoire': '远古魔导书',
    'Shadow Dagger Set': '暗影匕首套装',
    'Quantum Neural Chip': '量子神经芯片',
    'Master Tactician\'s Codex': '战术大师典籍',
    'Silver Pocket Watch': '银质怀表',
    'Tailored Designer Suit': '定制名牌西装',
    'Encrypted Crypto Ledger': '加密数字账本',
    'Rare Investment Deed': '稀有投资契约',
    'Royal Blood Ruby': '皇家血红宝石',
    'Phantom Assassin\'s Cloak': '幽影刺客斗篷',
    'Forbidden Black Market Crown': '黑市禁忌王冠',
    'Luxury Watch': '奢华名表',
    'Sovereign Arcane Wand': '君主奥术魔杖',
    'Forbidden Imperial Grimoire': '帝国禁忌魔导书',
    'Crown of the Fallen King': '陨落君王之冠',
    'Aegis Warblade': '神盾战刃',
    '[Black Market]': '[黑市]',
    '[Store]': '[商店]',
    '[Stolen]': '[赃物]',
    '[Dungeon]': '[地下城]',
    '[Treasure]': '[宝藏]',
    'Purchased ': '购买了 ',
    'Used ': '使用了 ',
    'Sold ': '出售了 ',

    // Jail & Escape
    'Foreign Labor Prison': '敌国苦役监狱',
    'Juvenile Detention': '少年管教所',
    'State Prison': '州立监狱',
    'Locked in ': '被关押在 ',
    'Hire Defense Lawyer': '聘请辩护律师',
    'Public Defender': '免费公派律师',
    'Mid-Tier Attorney': '中级私人律师',
    'Luxury Elite Law Firm': '顶级豪华律所',
    'Mana Breakout:': '魔力越狱:',
    'Play Lock-Breach Escape Game': '开始破锁越狱小游戏',
    'Yard Workout': '监区锻炼',
    'Normal Attack (0 Mana)': '普通攻击 (0 魔力)',
    'Retreat': '撤退',
    'FIGHT': '战斗',
    'PARTY (': '队伍 (',
    'GUARD / FOCUS': '防御 / 聚气',
    'RUN': '逃跑',
    'Back': '返回',
    'Cosmic Strike': '星际打击',
    'Gravity Crush': '重力碾压',
    'Starlight Mend': '星光治愈',
    'Pulse Slash': '脉冲斩击',
    'System Lockdown': '系统封锁',
    'Firewall Patch': '防火墙修补',
    'Sacred Smite': '神圣惩击',
    'Divine Judgment': '神圣裁决',
    'Sanctuary Heal': '圣域治愈',
    'Purifying Seal': '净化封印',
    'Sovereign Slash': '君王斩击',
    'Imperial Decree': '帝国敕令',
    'Noble Rally': '贵族鼓舞',
    'Street Combo': '街头连击',
    'Desperate Finisher': '绝境终结',
    'Second Wind': '重振旗鼓',
    'Mana Bolt': '魔力弹',
    'Arcane Nova': '奥术新星',
    'Frost Bind': '冰霜束缚',
    'Aether Mend': '以太治愈',
    'Shield Bash': '盾牌猛击',
    'Valor Cleave': '英勇劈斩',
    'Iron Taunt': '钢铁嘲讽',
    'Aegis Guard': '神盾守护',
    'Shadow Strike': '暗影突袭',
    'Venom Fang': '毒牙',
    'Smoke Veil': '烟幕隐匿',
    'Assassinate': '暗杀',

    // Dungeons
    'F-Rank Slime Cellar': 'F级 史莱姆地窖',
    'E-Rank Shadow Crypt': 'E级 暗影墓穴',
    'D-Rank Goblin Fortress': 'D级 哥布林要塞',
    'C-Rank Cursed Abyss': 'C级 诅咒深渊',
    'B-Rank Crimson Spire': 'B级 绯红尖塔',
    'A-Rank Obsidian Sanctum': 'A级 黑曜圣殿',
    'S-Rank Void Rift': 'S级 虚空裂隙',
    'SS-Rank Astral Cataclysm': 'SS级 星陨灾变',
    'SSS-Rank Monarch\'s Throne': 'SSS级 君王王座',

    // Stat words & misc
    'Powers (Mana)': '魔力',
    'Health': '生命',
    'Intelligence': '智力',
    'Wealth': '财富',
    'Skills': '技能',
    'Powers': '魔力',
    'Power:': '异能:',
    'Cost:': '消耗:',
    'Effect:': '效果:',
    'Mana': '魔力',
    'Not enough cash': '现金不足',
    'Unsellable': '不可出售',
    'Royal Seat': '皇室祖产',
    'Barred': '已禁止',
    'Graduate HS': '需高中毕业',
    'Enrolled': '已入学',
    'In Your Party': '已在队中',
    'End of This Life': '此生终结',
    'Surrender?': '确定放弃此生？',
    'Surrender': '放弃此生 / 重开',
    'Yes, Surrender': '确认放弃',
    'Sudden Illness!': '突发重病！',
    'Unexpected Accident!': '意外事故！',
    'Pickpocketed!': '遭遇扒手！',
    'Lucky Windfall!': '意外之财！',
    'Main Menu': '返回主菜单',
    'New Life': '开启新人生',
    'Continue as Child': '以子女身份继续',
    'Cancel': '取消',
    'How to Play': '游戏玩法说明',
    'DUNGEON CLEARED!': '地下城通关！',
    'BOSS CHEST OPENED!': '首领宝箱已开启！',
    'OPEN TREASURE CHEST': '开启首领宝箱',
    'CLAIM REWARDS': '领取战利品',

    // Royal Government, Cities & Defense Subtitles
    'Kingdom Approval:': '王国支持率:',
    '(≤15% triggers Dethronement!)': '(≤15% 将触发废黜！)',
    'Blooming': '繁荣昌盛',
    'Stable': '平稳发展',
    'Suffering': '民不聊生',
    'Tax:': '税率:',
    'Low (10%)': '低税 (10%)',
    'Normal (20%)': '正常 (20%)',
    'Heavy (35%)': '重税 (35%)',
    'Ruthless (50%)': '苛税 (50%)',
    'Yearly Tax:': '年税收:',
    'Est. Yearly Tax:': '预计年税收:',
    'Make cities bloom, suffer, or add new cities!': '发展繁荣城市、压榨税收或建立新城市！',
    'Balanced upgrades scaled by Morality': '根据仁德/暴政与征服领土动态调整防御升级',
    'Benevolent -20% cost': '仁君减免20%费用',
    'Tyrant Conscription': '暴君铁血征兵',
    'Neutral': '中立',
    'Conquered Realms!': '已征服领土！',
    'Marry royalty from another kingdom, take concubines & have royal heirs!':
        '与他国王室联姻、纳妃并诞下皇室继承人！',
    'Govern realms, appoint/replace Kings, collect taxes & upgrade kingdoms':
        '治理征服领地、任免国王、征收贡赋并升级王国',
    'Scandal Risk (-16% Approval if caught)': '丑闻风险（被发现则支持率 -16%）',
    'No Approval loss if undetected': '未被发现则不扣支持率',
    'Defense': '防御',
    'Cities': '城市',
    'City': '城市',
    'Prosperity:': '繁荣度:',
    'Kingdom Defense': '王国防御',

    // Hub Subtitles & Common Labels
    'Jump straight back to your last visited activity': '一键返回你上次访问的活动',
    'Choose a group to view & interact with people in your life.':
        '选择一个分类来查看并与身边的人互动。',
    'Spouse, Children, Parents, Siblings, Partners & Friends':
        '配偶、子女、父母、兄弟姐妹、恋人及朋友',
    'Principal, Teachers & Classmates': '校长、老师与同学们',
    'Dungeon combat allies': '地下城并肩作战的伙伴',
    'Unlocks at Age': '解锁年龄:',
    'Free': '免费',
    'Select Royalty or Poor above to begin your next life.':
        '请在上方选择「皇室」或「寒门」来开启你的下一段人生。',
    'Customize your look — updates your portrait live!':
        '自由搭配你的造型——头像实时更新！',
    'Equip in Skill Set & Equipment Loadout': '请在「技能配置与装备栏」中装备',
    'Tap to swap or unequip': '点击更换或卸下',
    'Tap to replace or remove': '点击替换或移除',
    'Tap to equip a learned Grimoire skill': '点击装备已学习的魔导书技能',
    'Everyday supplies, potions, books & gear (Bulk Buy)':
        '日常补给、药水、书籍与装备（支持批量购买）',
    'Rare, unique & forbidden contraband (Bulk Buy)':
        '稀有、独特与禁忌黑市珍品（支持批量购买）',
    'Buy houses, penthouses, villas & fortresses': '购置公寓、豪宅、海滨别墅与私人堡垒',
    'Buy Cars, Motorcycles, Boats, Helicopters & Jets':
        '购买跑车、摩托、游艇、直升机与私人飞机',
    'Play Slot Machine, Blackjack 21, Neon Roulette & High-Low Dice':
        '畅玩老虎机、二十一点、霓虹轮盘与大小骰子',
    'Meet a lively crowd, make Friends, Date, Hook Up (Pregnancy chance) & Party!':
        '结识夜店宾客、交友、约会、激情一夜（有怀孕几率）与狂欢！',
    'End this life early and start anew (or continue as your heir)':
        '提前结束此生并重新开始（或以子女身份继续）',

    // All 16 Yearly World News Events
    'A massive typhoon swept across the coastal provinces this year.':
        '今年一场强台风席卷了沿海各省。',
    'Word spread that a distant rival kingdom was destroyed in a civil war.':
        '消息传来，远方一个敌对王国在内战中覆灭了。',
    'A notorious phantom thief stole a priceless heirloom from the Grand Vault.':
        '一名臭名昭著的怪盗从大金库偷走了价值连城的传世珍宝。',
    'A dazzling meteor shower lit up the night sky, inspiring scholars and mages.':
        '璀璨的流星雨照亮了夜空，令学者与法师们灵感迸发。',
    'A booming merchant guild sent market prices soaring across the capital.':
        '繁荣的商业公会令首都市场物价一路飙升。',
    'A mysterious dungeon rift briefly opened near the border before sealing shut.':
        '边境附近短暂开启了一道神秘的地下城裂隙，随后自行闭合。',
    'A grand lantern festival filled the city streets with music and celebration.':
        '盛大的花灯节让城市街道洋溢着音乐与欢庆。',
    'A harsh summer drought drove food prices up across nearby towns.':
        '酷暑大旱导致周边城镇粮价上涨。',
    'A legendary S-Rank adventurer retired after clearing an Abyssal Spire.':
        '一位传奇S级冒险者在通关深渊尖塔后宣布退役。',
    'Rumors whispered of a secret Black Market auction held at the midnight docks.':
        '坊间流传着午夜码头举行秘密黑市拍卖会的传闻。',
    'Two neighboring empires signed a fragile peace treaty after years of skirmishes.':
        '两个邻国在多年摩擦后签署了一纸脆弱的和平条约。',
    'A rare solar eclipse darkened the sky at noon, startling travelers everywhere.':
        '罕见的日全食在正午笼罩天际，令各地旅人惊叹不已。',
    'Town guards launched a citywide crackdown on underground smuggling rings.':
        '城防卫队对地下走私团伙展开了全城严打。',
    'A famous alchemist unveiled a new mana-refining technique at the Academy.':
        '一位著名炼金术士在学院公布了全新的魔力提纯技术。',
    'An ancient sunken ruin was discovered off the southern cliffs.':
        '南方悬崖海域发现了一处远古沉没遗迹。',
    'Heavy winter blizzards snowed in the northern trade routes for weeks.':
        '寒冬暴风雪封锁了北方商道长达数周。',

    // Yearly Mishaps & Fate Encounters
    'Defied Fate with ': '逆天改命：',
    'kicked in at the last millisecond — not even fate can claim you twice!':
        '在千钧一发之际发动——连命运也无法再次夺走你！',
    'Someone stole ': '有人在熙攘的广场偷走了你的 ',
    ' from you in a crowded square before vanishing!': ' 并瞬间消失无踪！',
    'You caught a severe fever and had to visit the clinic.':
        '你突发高烧，不得不前往诊所治疗。',
    'You caught a severe fever this year and struggled to recover.':
        '今年你突染重病高烧不退，元气大伤。',
    'You were caught in a sudden street accident and suffered injuries.':
        '你在街头遭遇突发意外事故并受了伤。',
    'You stumbled upon a lost pouch of silver coins with no owner in sight!':
        '你在路边意外捡到一个无人认领的银币袋！',

    // Activities, Bond, School & Powers Hub Subtitles
    'Real Estate & Transport': '房产与载具',
    'Grimoire & Armory, Skill Loadout, Guild': '魔导书与武器库、技能配置、公会',
    '& Isekai Dungeons': '与异世界地下城',
    'Jobs, Training, Rest, Dress Up Salon, Neon Club, Casino, Morgue &':
        '职业、训练、休息、换装沙龙、霓虹夜店、赌场、停尸房与',
    'Spar & coordinate tactics with': '切磋并磨合战术：',
    'Royal Vanguard Party': '皇家先锋小队',
    'Royal Captain': '皇家卫队长',
    'Court Battle Mage': '宫廷战斗法师',
    'Court Mage': '宫廷法师',
    'Study Hard, Tactics & Debate Club, and Secret Mana Training':
        '刻苦学习、谋略辩论社与秘密魔力修炼',
    'School Bonds & Final Academy selection': '校园羁绊与终极学院选择',
    '& Choose Final Academy': '与选择终极学院',
    'Choose a group to interact with your': '选择一个分组进行互动：',
    'Learn Isekai fighting skills & forge swords, armor & relics':
        '学习异世界战斗技能，锻造宝剑、防具与圣遗物',
    'Equip your 4 Dungeon Skills & Sword/Armor/Relic':
        '配置你的 4 个地下城技能与武器/防具/圣遗物',
    'Learn new Isekai Grimoire fighting skills & gear':
        '学习全新的异世界魔导书战斗技能与装备',
    'Buy new Grimoire spells, swords, armor & relics':
        '购买新魔导书法术、宝剑、防具与圣遗物',
    'Cast your signature ': '释放你的专属异能（',
    ' powers using Mana': '）',

    // Grimoire Skills & Armory Equipment
    'Crimson Fireball': '绯红火球术',
    'Thunder Fang Slash': '雷牙斩',
    'Glacial Prison': '极冰囚笼',
    'Grand Sanctuary': '大圣域治愈',
    'Phantom Shadow Step': '幽影瞬步',
    'Dragon Emperor Roar': '龙皇咆哮',
    'Aegis Counter': '神盾反击',
    'Void Annihilation': '虚空湮灭',
    'Crimson Berserker': '猩红狂战',
    'Celestial Spear': '天界圣枪',
    'Chrono Time Stop': '时停秘刃',
    'Monarch\'s Starfall': '君王星陨',
    'Iron Broadsword': '精铁阔剑',
    'Silver Knight Blade': '白银骑士剑',
    'Dragonbone Greatsword': '龙骨大剑',
    'Excalibur of Dawn': '破晓誓约胜利之剑',
    'Leather Scout Tunic': '轻皮斥候甲',
    'Steel Plate Armor': '精钢板甲',
    'Mithril Royal Mail': '秘银皇家锁子甲',
    'Aegis Sovereign Plate': '神盾君王战甲',
    'Apprentice Mana Ring': '学徒魔力戒',
    'Phoenix Feather Amulet': '凤凰之羽护符',
    'Archmage Crown Seal': '大法师冠印',
    'Monarch\'s Astral Core': '君王星辰核心',
    'Learned': '已习得',
    'Owned': '已拥有',
    'Equipped': '已装备',
    'Empty': '空槽位',
    'Weapon': '武器',
    'Armor': '防具',
    'Relic': '圣遗物',

    // Dress Up Salon Options
    'Classic Short': '经典短发',
    'Spiky Anime': '热血刺猬头',
    'Side Sweep': '斜刘海',
    'Long Flowing': '飘逸长发',
    'Cute Twin-Tails': '可爱双马尾',
    'Sleek Bob': '利落波波头',
    'Jet Black': '曜石黑',
    'Chestnut': '栗棕色',
    'Golden': '璀璨金',
    'Crimson': '绯红色',
    'Silver': '星银白',
    'Ocean Blue': '深海蓝',
    'Violet': '神秘紫',
    'Sakura': '樱花粉',
    'Casual Tee': '休闲T恤',
    'Royal Robe': '皇室礼袍',
    'Formal Suit': '正式西装',
    'Evening Dress': '晚礼服',
    'Cyber Hoodie': '赛博卫衣',
    'Mystic Cloak': '秘法斗篷',
    'None': '无配饰',
    'Glasses': '眼镜',
    'Cool Shades': '酷炫墨镜',
    'Headband': '发带',
    'Cozy Scarf': '暖心围巾',

    // Inventory, Loadout & Gear Phrases
    'View your Land & Houses, Vehicles, Store gear, Stolen goods, and Dungeon drops.':
        '查看你的房产城堡、载具、商店物品、赃物与地下城掉落。',
    'Ancestral Kingdom Seat • Cannot be sold by the Royal Family':
        '皇室祖传领地 • 皇室家族不可出售',
    'Your family home in the tech district': '位于科技区的温馨家宅',
    'Hidden home far from curious eyes': '远离尘嚣的隐秘居所',
    'Peaceful home beside the sanctuary': '圣殿旁的宁静小屋',
    'Humble roof over your family\'s head': '遮风挡雨的简陋老宅',
    'No land owned.': '暂无房产地产。',
    'No vehicles owned yet — visit Dealership & Transport in Activities!':
        '暂无载具 — 前往活动中的「车行与交通工具」购买！',
    'No items yet — buy from Store, clear a Dungeon, or steal to fill your bag!':
        '背包空空如也 — 去商店购买、通关地下城或搜刮战利品吧！',
    'Vehicle • ': '载具 • ',
    'Property • ': '房产 • ',
    'Gear Bonus:': '装备加成:',
    'Tap to equip owned ': '点击装备已拥有的',
    ' (Buy in ': '（可在',
    'Select Weapon': '选择武器',
    'Select Armor': '选择防具',
    'Select Relic': '选择圣遗物',
    'Unequip Weapon': '卸下武器',
    'Unequip Armor': '卸下防具',
    'Unequip Relic': '卸下圣遗物',
    'Leave this gear slot empty': '将此装备槽位留空',
    'Replace with any learned skill or remove from this slot':
        '替换为任意已学技能，或从该槽位移除',
    'Free up this slot (must keep at least 1 skill equipped)':
        '清空此技能槽位（至少保留 1 个技能）',
    'Max HP': '最大生命',
    'Max MP': '最大魔力',
    'ATK': '攻击',
    'DEF': '防御',
    'CRIT': '暴击',
    'Crit': '暴击',

    // Isekai Grimoire Skill Descriptions & Dungeon UI
    'Explosive fire spell • Armor Pierce': '爆裂火球术 • 无视防御',
    'High-speed lightning sword art': '高速雷电剑技',
    'Freezes enemy (65% Stun)': '冰封敌人（65% 眩晕）',
    'Heals entire party +34 HP': '全体小队恢复 +34 生命',
    'Strike from darkness • Evade next hit': '暗影突袭 • 闪避下次攻击',
    'Crushing aura • Weakens enemy ATK': '龙威压制 • 削弱敌方攻击',
    'Heavy slash • +10 HP & Shield': '重斩反击 • +10 生命与护盾',
    'Rift beam • Armor Pierce': '裂隙射线 • 破甲穿透',
    '1.5× DMG when HP < 50%': '生命低于50%时造成 1.5倍伤害',
    '1.5× DMG when HP<50%': '生命低于50%时造成 1.5倍伤害',
    'Divine lance • Super vs Undead/Void': '天界圣枪 • 克制亡灵/虚空',
    'Halts time • 65% Stun': '时间静止 • 65% 眩晕',
    'Ultimate Isekai meteor cataclysm': '异世界终极星陨天灾',
    'Basic royal blade': '基础皇室剑技',
    'Basic cyber strike': '基础赛博斩击',
    'Basic holy strike': '基础神圣惩击',
    'Basic psychic strike': '基础念力打击',
    'Fast basic strike': '快速基础连击',
    'Weakens foe': '削弱敌方攻击',
    'Heavy + Shield': '重击 + 护盾',
    'Party Heal': '全队治疗',
    'Heal + Shield': '治疗 + 护盾',
    'Stuns foe': '眩晕敌人',
    '65% Stun': '65% 眩晕',
    'Evade next hit': '闪避下次攻击',
    'Evade next': '闪避下次攻击',
    'Armor Pierce': '破甲穿透',
    'Super vs Evil': '克制邪恶属性',
    '⚡ UNLEASH OVERDRIVE BURST (FREE!)': '⚡ 释放异世界爆发技（免费！）',
    'Bounty Reward:': '赏金奖励:',
    'Dungeon Monster Relic (Inventory)': '地下城魔物遗物（已存入背包）',
    'Stored in Land & Properties (Resale 80%)': '存入地产与城堡（转售可得 80%）',
    'Stored in Vehicles & Transport (Resale 72%)': '存入载具与交通工具（转售可得 72%）',

    // Casino & Mini-Games
    '\$100 – \$10,000 per spin': '每次旋转 \$100 – \$10,000',
    '\$100 – \$10,000 per hand': '每局下注 \$100 – \$10,000',
    '\$100 – \$10,000 per roll': '每次掷骰 \$100 – \$10,000',
    'Up to 20× Royal Crown Jackpot (👑×3)': '最高 20倍 皇冠大奖 (👑×3)',
    'Hit, Stand & Double Down • 2.5× Natural Blackjack':
        '要牌、停牌与加倍 • 天牌黑杰克 2.5倍赔付',
    'Red/Black/Even/Odd (2×) • Green 0 Jackpot (14×)':
        '红/黑/单/双 (2倍) • 绿色 0 号大奖 (14倍)',
    'Low 2–6 (2×) • High 8–12 (2×) • Lucky 7 (5×)':
        '小 2–6 (2倍) • 大 8–12 (2倍) • 幸运 7 (5倍)',
    'Lock-Breach:': '破锁越狱:',
    'STRIKE LOCK': '撬动锁芯',
    'War vs ': '国战对手: ',

    // Character Creation, School, Bonds, Club & Royal Events
    'NEW IDENTITY': '全新身份',
    'SIGNATURE POWER': '专属异能',
    'CONNECTED UNIQUE TRAIT': '关联天赋特质',
    'STARTING LIFE STATS': '初始人生属性',
    'Academy': '学院',
    'Rank:': '段位:',
    'Ruler:': '统治者:',
    'Choose Your Heir': '选择继承人',
    'Welcome Baby': '喜迎新生儿',
    'Your Surname': '随你的姓氏',
    'Pass Throne to ': '传位于 ',
    'Abdicate Your Own Kingdom Throne': '退位让贤（移交本国王位）',
    'INVASION! ': '敌国入侵！',
    'Hold Defenses': '坚守防线',
    'Fight Chess War': '亲征象棋国战',
    'Pay \$3,500 Tribute': '缴纳 \$3,500 岁币求和',
    'Punch': '出拳',
    'Kick': '飞踢',
    'Power Strike:': '异能重击:',
    'Moderate hit • 8% lethal risk • Chance of Juvenile/Prison':
        '中等伤害 • 8% 致死风险 • 有入狱风险',
    'Heavy hit • 15% lethal risk • Higher arrest risk':
        '重击 • 15% 致死风险 • 更高被捕风险',
    'Devastating strike • 32% lethal risk!': '毁灭一击 • 32% 致死风险！',
    'High Crime Risk': '高犯罪风险',
    'Punch, Kick, or ': '出拳、飞踢或发动 ',
    '(Risk of Killing & Jail!)': '（有致死与入狱风险！）',
    'Start a heated argument (May cause retaliation)': '引发激烈争吵（可能遭到反击）',
    'End marriage and remove ': '解除婚姻关系并移除 ',
    ' as spouse': '',
    'End your relationship cleanly': '干脆利落地结束这段感情',
    'Refresh the club crowd to meet someone new': '刷新夜店宾客，结识新朋友',
    'people on the dance floor • Tap anyone to chat, befriend, date, or hook up!':
        '位宾客在舞池中 • 点击任意人聊天、交友、约会或共度良宵！',
    'Add ': '添加 ',
    ' as a Friend in Bonds': ' 为羁绊好友',
    'Start dating ': '开始与 ',
    '(Unlocks Marriage & Baby in Bonds!)': ' 交往（在羁绊中解锁求婚与生子！）',
    '35% Pregnancy Chance!': '35% 怀孕几率！',
    'Tap anyone to hug, talk, date, gift, propose, or fight.':
        '点击任意人即可拥抱、聊天、约会、送礼、求婚或冲突。',
    'Visit Adventurers Guild': '前往冒险者公会',
    'Disband Party': '解散小队',
    'Clear current party slots to recruit different allies':
        '清空当前小队成员以便重新招募',
    'Benevolent Ruler (-20% Cost)': '仁德君主（费用 -20%）',
    'Ruthless Tyrant': '铁血暴君',
    'Balanced Ruler': '中庸君主',
    'Higher Yearly Tax': '大幅提升年税收',
    'Major Yearly Tax Boost': '年税收显著飙升',
    'immediately': '立即获得',
    'City Prosperity': '城市繁荣度',
    'Prosperity': '繁荣度',
    'Settlement': '离婚赡养费',
    'Once/year': '每年一次',
    'Not enrolled in school yet (starts at Age 5)': '尚未入学（5岁开始就读小学）',
    'Your chosen academy boosts specialized Skills & unlocks +25% salary and scheme bonuses for matching future jobs!':
        '所选学院将强化专项技能，并为对应职业提供 +25% 薪水与暗箱操作加成！',
    'Higher tiers bring 6×6 boards, Queens & smarter enemy generals — and harsher punishments if you lose!':
        '更高难度包含 6×6 棋盘、皇后与更强敌将——战败惩罚也更残酷！',
    'Pick a job — matching your ': '选择职业 — 匹配你的',
    ' power gives a huge success boost!': '异能可大幅提高成功率！',
    'You must resign before applying for any other job': '切换工作前必须先辞职',
    'Legal appeals never add extra years if denied.': '律师上诉失败不会增加刑期。',
    'Overworked court lawyer': '案件繁多的公派律师',
    'Experienced private defense': '经验丰富的私人辩护律师',
    'Top celebrity & corporate attorneys': '顶级名流与豪门御用律所',
    'FREE (\$0)': '免费 (\$0)',
    'Return to Menu': '返回主菜单',
    'YEAR 0 • NEW LIFE BEGINS': '0岁 • 新生启程',

    // Common Journal Log Titles
    'Embezzled Royal Treasury (Undetected!)': '私吞国库资金（未被察觉！）',
    'Embezzlement Scandal Exposed!': '私吞国库丑闻败露！',
    'Fortified Castle Walls': '加固了城堡城墙',
    'Trained Royal Garrison': '训练了皇家守备军',
    'Raised Arcane Defense Barrier': '建起了奥术防御结界',
    'Rallied Volunteer Militia': '召集了义勇民兵团',
    'Forced Iron Conscription': '实施了铁血强征兵役',
    'Built Imperial War Fortifications': '建造了帝国征服要塞',
    'Cities Flourish & Bloom!': '城市繁荣昌盛！',
    'Founded City #': '建立了第 #',
    'Drained City Coffers': '搜刮了城市金库',
    'Raised Kingdom Taxes': '提高了王国税收',
    'Punished a Rival Noble': '惩处了敌对贵族',
    'Completed High-Stakes Contract': '完成了高风险合约',
    'Intense Training': '高强度体能训练',
    'Joined Tactics Club': '参加了谋略辩论社',
    'Studied at ': '刻苦学习于 ',
    'Worked as ': '完成工作班次：',
    'Hired as ': '入职成为 ',
    'Resigned from ': '辞去了 ',
    'Hugged ': '拥抱了 ',
    'Talked with ': '陪伴聊天：',
    'Gifted ': '赠送礼物给 ',
    'Argued with ': '发生争吵：',
    'Divorced ': '正式离婚：',
    'Broke Up with ': '分手：',
    'Married ': '喜结连理：',
    'Romantic Date with ': '浪漫约会：',
    'Now Dating ': '开始交往：',
    'Started Dating ': '开始交往：',
    'Made a New Friend: ': '结交新朋友：',
    'Shared Drinks with ': '共饮小酌：',
    'Learned Grimoire: ': '习得魔导书技能：',
    'Forged ': '锻造获得装备：',
    'Trained with ': '战术切磋：',
    'Attacked ': '攻击了 ',
    'Killed ': '杀害了 ',
    'Cleared ': '通关地下城：',
    'Retreated from ': '撤退离开：',
    'Defeated in ': '战败于：',
    'Void Backlash!': '虚空反噬！',
    'Touched the Void Rift': '触碰虚空裂隙',
    'You were immediately fired!': '你被公司当场开除！',
    'HR immediately fired you!': '人事部门当场将你开除！',
    'Workplace security called the police after your attack on ':
        '公司安保在你袭击以下人员后报了警：',
    'Workplace Bonds (Unemployed)': '职场羁绊（待业）',
    'Workplace Bonds (Royalty)': '职场羁绊（皇室）',
    'Apply for a job in Activities to meet your Supervisor & Colleagues':
        '前往活动申请工作以结识你的主管与同事',
    'Supervisor & Colleagues': '主管与同事',
    'No Job': '待业',
    'annual taxes & living costs (No job!)': '年度税费与生活开销（暂无工作！）',
    'yearly allowance': '年度零花钱',
    ' taxes (Net ': ' 税费（净收支 ',
    ' revenue': ' 收益',
    'You are now an adult (Age 18)! Yearly allowance has ended and annual taxes now apply — get a job, raid dungeons, or manage your finances! Open School to choose your Final Academy for career degrees.':
        '你已成年（18岁）！年度零花钱已停止，年度税费正式生效——请找工作、刷地下城或打理财政！打开学校选择终极学院以获取职业学位。',
    'Stress': '压力',
    'Severe Stress Burnout!': '严重压力过载！',
    'Rest & Stress Relief': '休息与减压恢复',
    'Therapy & Spa Retreat': '心理疗愈与水疗度假',
    'Deep wellness cure for severe stress & burnout':
        '深度疗愈严重压力与身心过载',
    'from gambling stress!': '（赌博亏损压力！）',
    'Poor Health (+8 Stress)': '健康不佳（+8 压力）',
    'Kingdom Unrest (+8 Stress)': '王国民心不稳（+8 压力）',
    'Debt (+12 Stress)': '负债压力（+12 压力）',
    'Debt (+18 Stress)': '重度负债压力（+18 压力）',
    'Neighbors': '邻居',
    'Neighbor': '邻居',
    'NEIGHBOR': '邻居',
    'Wealthy Neighbor': '富豪邻居',
    'WEALTHY NEIGHBOR': '富豪邻居',
    'Antique Collector': '古董收藏家',
    'ANTIQUE COLLECTOR': '古董收藏家',
    'Car Enthusiast Neighbor': '超跑收藏家邻居',
    'CAR ENTHUSIAST NEIGHBOR': '超跑收藏家邻居',
    'Tech Tycoon Neighbor': '科技大亨邻居',
    'TECH TYCOON NEIGHBOR': '科技大亨邻居',
    'Befriend neighbors, steal valuables (up to \$100k), or raid Garages for cars!':
        '结交邻居、潜入偷窃珍宝（最高\$10万），或闯入车库盗车！',
    'Tap a neighbor to chat, gift, sneak inside to steal valuables, or break into their Garage!':
        '点击邻居聊天、送礼、潜入屋内偷窃或闯入车库偷车！',
    'Chat & Be Friendly': '聊天拉近关系',
    'Give Neighborly Gift': '赠送邻里礼物',
    'Sneak Inside: Steal Items (Heist Game)': '潜入屋内：偷窃财物（窃贼小游戏）',
    'Break Into Garage: Steal Cars (Heist Game)': '潜入车库：盗窃车辆（热接小游戏）',
    '1 Action • Risk: Kicked Out or Jailed!': '1 行动 • 风险：被痛打赶出或坐牢！',
    'Steal valuables worth \$350 up to \$100,000!': '偷窃价值 \$350 至 \$100,000 的珍贵财物！',
    '1 Action • Risk: Kicked Out or Grand Theft Auto Jail!':
        '1 行动 • 风险：被赶出或因盗车罪坐牢！',
    'Hotwire vehicles worth \$1,800 up to \$100,000!':
        '盗窃价值 \$1,800 至 \$100,000 的各式车辆！',
    'Cheaper items are EASY • \$100,000 jewels are INSANE!':
        '便宜物品简单 • \$100,000 珍宝地狱难度！',
    'Cheaper rides are EASY • \$100,000 Supercars are INSANE!':
        '平价车简单 • \$100,000 顶级超跑地狱难度！',
    'Already visited this neighbor this year — tap + Age':
        '今年已拜访过该邻居 — 请点击 + 年龄',
    'Garage Ignition Hack': '车库点火破解',
    'Stealth Security Bypass': '潜行安保破解',
    'Memorize the glowing bypass sequence...': '记住闪烁的破解顺序...',
    'Layer bypassed! Next security layer...': '安保层已破解！进入下一层...',
    'ENGINE STARTED! Vehicle stolen cleanly!': '引擎已启动！成功盗走车辆！',
    'SAFE CRACKED! Loot secured!': '保险箱已开启！财物到手！',
    'Time expired! The silent alarm went off!': '超时！静音警报已触发！',
    'Abort Heist (Walk Away)': '放弃行动（悄悄离开）',
    'Committed to heist — finish cracking or trigger the alarm!':
        '已开始破解 — 必须完成破解或触发警报！',
    'Caught = Kicked Out (-Health) or Jailed!': '被抓 = 被痛打赶出（扣生命）或坐牢！',
    'Vintage Silver Watch': '复古银质怀表',
    'Gaming Console & Cash Box': '游戏主机与现金盒',
    'Designer Handbag & Jewelry': '名牌手袋与珠宝',
    'Rare Antique Painting': '珍稀古董名画',
    'Encrypted Cold-Storage Ledger': '加密冷钱包账本',
    'Royal Diamond Crown Jewel': '皇家钻石皇冠珍宝',
    'Used Moped Scooter': '二手轻便踏板车',
    'Commuter Sedan': '家用通勤轿车',
    'Custom Street Motorcycle': '改装街头重机车',
    'Luxury Executive SUV': '豪华行政级SUV',
    'Twin-Turbo Sports Coupe': '双涡轮增压跑车',
    'Hyperion V12 Supercar': '海伯利安 V12 顶级超跑',
    'Grand Theft Auto': '盗窃机动车罪',
    'Burglary': '入室盗窃罪',
    'EASY': '简单',
    'NORMAL': '普通',
    'MEDIUM': '中等',
    'HARD': '困难',
    'VERY HARD': '极难',
    'INSANE': '地狱',
    'Crown Prince': '王储殿下',
    'Crown Princess': '皇储公主',
    'Empress': '女皇',
    'Emperor': '皇帝',
    'Exiled Royal': '流亡皇室',
    'Cyber Tech Student': '赛博科技学院学生',
    'Arcane Academy Apprentice': '奥术学院见习法师',
    'Vanguard Combat Cadet': '先锋战斗学院学员',
    'Royal Governance Scholar': '皇家治理学院学者',
    'High School Student': '高中生',
    'Elementary Student': '小学生',
    'Freelancer': '自由职业者',
    'Rank F Adventurer': 'F级冒险者',
    'Rank E Adventurer': 'E级冒险者',
    'Rank D Adventurer': 'D级冒险者',
    'Rank C Adventurer': 'C级冒险者',
    'Rank B Adventurer': 'B级冒险者',
    'Rank A Adventurer': 'A级冒险者',
    'Rank S Adventurer': 'S级冒险者',
    'Rank SS Adventurer': 'SS级冒险者',
    'Rank SSS Adventurer': 'SSS级冒险者',
    'Retire as Adventurer': '从冒险者公会退役',
    'Open Adventurers Guild (Retire First)': '打开冒险者公会（先办理退役）',
    'Careers & Jobs (Retire Adventurer First)': '职业与工作（需先从冒险者退役）',
    'Careers & Jobs (Locked)': '职业与工作（已锁定）',
    'Adventurers Guild (Resign Job First)': '冒险者公会（需先辞去工作）',
    'Has Job': '在职中',
    'Join Guild': '需入会',
    'Adventurer': '冒险者',
    'You can only choose ONE path: Adventurer OR Job! Retire from the Adventurers Guild first to apply for a regular Job.':
        '你只能选择一条道路：冒险者 或 普通职业！请先从冒险者公会退役后再申请工作。',
    'DEFEND / GUARD': '防御 / 聚气',
    'DEFEND! (-70%)': '快防御！（减伤70%）',
    'INTENT: STUNNED (SKIP)': '意图：眩晕（跳过回合）',
    'NEXT: ATTACK ': '下回合：攻击 ',
    'NEXT: HEAVY ': '下回合：重击 ',
    'NEXT: DEFEND +': '下回合：防御 +',
    'NEXT: CHARGE +': '下回合：蓄力 +',
    ' BLOCK': ' 护盾',
    'Dungeon Medical Center': '地下城医疗中心',
    'Dungeon Medical Center (Party Allies ONLY)': '地下城医疗中心（仅限队友）',
    'Full Party Treatment (All Allies)': '全队治疗（仅限队友）',
    'No Treatment Needed': '无需治疗',
    'GRIMOIRE SKILL BOOK DROP!': '魔导书技能掉落！',
    'Heals wounded Party Allies ONLY (NOT you!) • Heavy Arcane Triage fees • Balance: ':
        '仅治疗受伤队友（不治疗主角！）• 高额奥术急救费 • 余额：',
    'Heal/Revive wounded party allies for heavy fees (Does NOT heal YOU)':
        '高价治疗/复活受伤队友（不治疗主角本人）',
    'Love & Dating (Find Your Soulmate)': '恋爱与相亲（寻找灵魂伴侣）',
    'Love & Dating': '恋爱与相亲',
    'Browse New Matches': '刷新约会对象',
    '✨ SOULMATE': '✨ 灵魂伴侣',
    'FINANCIAL & ASSET PROFILE': '个人资产与财务状况',
    'Adultery': '通奸罪',
    'Adultery Risk': '通奸风险',
    'CAUGHT COMMITTING ADULTERY!': '婚内出轨被当场抓获！',
    'Luxury Penthouse': '豪华顶层公寓',
    'Lakefront Villa': '湖畔豪宅别墅',
    'Suburban House': '郊区独栋别墅',
    'Townhouse': '联排别墅',
    'City Studio': '都市精装公寓',
    'Renting': '租房居住',
    'None (Renting)': '无房产（租房）',
    'Married': '已婚',
    'Go to Grimoire & Armory Store (Buy Weapon)': '前往魔导书与装备店（购买武器）',
    'Go to Grimoire & Armory Store (Buy Armor)': '前往魔导书与装备店（购买防具）',
    'Go to Grimoire & Armory Store (Buy Relic)': '前往魔导书与装备店（购买圣遗物）',
    'Buy More Weapon at Grimoire & Armory Store': '在魔导书与装备店购买更多武器',
    'Buy More Armor at Grimoire & Armory Store': '在魔导书与装备店购买更多防具',
    'Buy More Relic at Grimoire & Armory Store': '在魔导书与装备店购买更多圣遗物',
    'Buy More Skills at Grimoire & Armory Store': '在魔导书与装备店购买更多技能',
    'No Vehicles Owned — Visit Dealership & Transport': '暂无载具 — 前往车行与交通工具',
    'Bag is Empty — Visit Normal Store': '背包为空 — 前往普通商店',
    'Grand Prix Racing League': '大奖赛竞速联盟',
    'Grand Prix Racing (Land • Water • Air)': '大奖赛竞速（陆地•水上•空中）',
    '🏁 Grand Prix Racing League (Land • Water • Air)':
        '🏁 大奖赛竞速联盟（陆地•水上•空中）',
    'Neon Street Grand Prix': '霓虹街头大奖赛',
    'Azure Wave Regatta': '蔚蓝海浪帆艇赛',
    'Stratosphere Sky Rally': '平流层空中拉力赛',
    'NITRO!': '氮气加速！',
    'BOOSTING!': '极速冲刺！',
    'CRASHED!': '撞毁退赛！',
    'LAND': '陆地',
    'WATER': '水上',
    'AIR': '空中',
    'Moto Street Championship': '街头摩托车锦标赛',
    'Car Showroom (5 Models)': '汽车展厅（5款车型）',
    'Motorcycle Showroom (4 Models)': '摩托车展厅（4款车型）',
    'Boats & Yachts Marina (4 Models)': '游艇与快艇码头（4款船只）',
    'Aviation Hangar: Helicopters & Jets (3 Models)': '航空机库：直升机与喷气机（3款）',
    'Car Showroom': '汽车展厅',
    'Motorcycle Showroom': '摩托车展厅',
    'Boats & Yachts Marina': '游艇与快艇码头',
    'Aviation Hangar (Air)': '航空机库（空中）',
    'Urban Commuter Bike': '城市通勤摩托',
    'Carbon Superbike R1': '碳纤维超级跑摩 R1',
    'Phantom Hyper-Moto X': '幻影极速重机 X',
    'Turbo Drift Coupe': '涡轮漂移双门跑车',
    'Apex GT Supercar': '顶点 GT 超级跑车',
    'Valkyrie Hypercar V12': '女武神 V12 顶级超跑',
    'Coastal Jet Ski': '海岸水上摩托艇',
    'Hydrofoil Racing Boat': '水翼极速赛艇',
    'Supersonic Business Jet': '超音速公务喷气机',
    'Private Jet Plane (Mach-2)': '马赫-2 私人喷气机',
    'MOTO': '摩托',
    'CAR': '汽车',
    'FATAL CRASH in ': '致命车祸：',
    'School Bonds (Graduated — Empty)': '校园羁绊（已毕业 — 空）',
    'Finished High School — enroll in a Final Academy in School to meet new Academy Bonds':
        '已从高中毕业 — 在学校报名终极学院后可结识新同学与导师',
    'Graduated High School • Choose your Final Academy!':
        '已从高中毕业 • 前往选择你的终极学院！',
    'Graduated': '已毕业',
    'WEAPONS, ARMOR & GRIMOIRES': '武器、防具与魔导书',
    'No Weapons, Armor or Grimoires — Visit Armory Store':
        '暂无武器、防具或魔导书 — 前往装备店',
    'Manage in Skill Set Loadout (Equipped)': '在技能配置中管理（已装备）',
    'Equip in Skill Set Loadout': '前往技能配置装备',
    'Sold Grimoire: ': '出售了魔导书：',
    'Land & Properties': '房产与土地',
    'Vehicles & Transport': '载具与交通工具',
    'Weapons, Armor & Relics': '武器、防具与圣遗物',
    'Grimoire Skill Books': '魔导书技能书',
    'Items & Loot': '物品与战利品',
    'Choose a category to view, equip, race, or sell your assets.':
        '选择一个分类来查看、装备、参赛或出售你的资产。',
    'No Land Owned — Visit Real Estate & Houses': '暂无房产 — 前往房产市场',
    'No Weapons, Armor or Relics — Visit Armory Store':
        '暂无武器防具 — 前往装备店',
    'No Grimoires Owned — Visit Grimoire & Armory Store':
        '暂无魔导书 — 前往魔导书商店',
    'Career': '职业发展',
    'Lifestyle': '生活社交',
    'Bet & Games': '博彩与竞速',
    'Jobs & High-Stakes Contracts': '职业工作与高风险合约',
    'Train Skills, Rest, Spa Therapy, Dress Up, Love & Dating, Neon Club & Morgue':
        '体能训练、休息、水疗疗愈、换装、恋爱约会、霓虹夜店与纪念馆',
    'Starlight Casino (Slots, Blackjack, Roulette, Dice) & Grand Prix Racing':
        '星光赌场（老虎机、黑杰克、轮盘、骰子）与大奖赛竞速',
    'Grand Prix Racing (Car • Moto • Water • Air)':
        '大奖赛竞速（汽车 • 摩托 • 水上 • 空中）',
    'Stake entry fees & race Car, Moto, Water & Air circuits for up to \$260,000!':
        '缴纳报名费，驾驶汽车、摩托、船艇与飞行器参赛，最高赢取 \$260,000！',
    'Resumed Life': '继续人生',
    'Born as ': '诞生：',
    "PARENTS' GENES (MOM & DAD)": '父母基因（母亲与父亲）',
    'Reroll Genes': '重掷基因',
    'GENETIC PROFILE': '基因档案',
    'INHERITED GENES & STATS': '遗传基因与属性',
    'INHERITED STATS (MOM & DAD GENES)': '遗传属性（来自父母基因）',
    'Mom': '母亲',
    'Dad': '父亲',
    "CHILD'S OWN DREAM & PATH": '孩子的梦想与自主人生道路',
    'Dream': '梦想',
    'Current': '当前状态',
    'Personal Savings': '个人积蓄',
    'Dungeon Adventurer': '地下城冒险者',
    'Career & Work': '职场精英',
    'Academy Scholar': '学院学者',
    'Royal Statecraft': '皇室治国',
    'Finding Their Path': '探索人生方向中',
    'Reborn as Child': '转生为孩子继续',
    'Choose Your Heir (Reborn as Child)': '选择继承人（转生为孩子）',
    'Makes their own life choices as they grow — you can be reborn as them when you die!':
        '孩子成长过程中会自主决定人生道路——你离世后可转生为他们继续人生！',
    'Gale Ranger': '疾风游侠',
    'Flame Battlemage': '烈焰战斗法师',
    'Paladin Templar': '圣殿圣骑士',
    'Frost Enchanter': '寒冰附魔师',
    'Saintess Oracle': '神谕圣女',
    'Phantom Blademaster': '幻影剑圣',
    'Abyssal Valkyrie': '深渊女武神',
    'Sovereign Sword Saint': '君王剑圣',
    'DEAD': '已阵亡',
    'Fallen teammates cannot be resurrected — recruit replacements in the Guild!':
        '阵亡队友无法复活——请前往冒险者公会重新招募！',
    'SELECT PARTY MEMBER TO EQUIP': '选择要装备的队伍成员',
    'You': '你',
    'Recruit teammates in the Adventurers Guild to equip them with weapons, armor, relics & skills!':
        '在冒险者公会招募队友后，可为每位队友自由装备武器、防具、圣遗物与魔导书技能！',
    'Grimoire Fighting Skills': '魔导书战斗技能',
    'Weapons Armory': '武器军械库',
    'Armor Forge': '防具锻造坊',
    'Relics Sanctum': '圣遗物秘阁',
    'Buy elemental spells, heals, stuns & ultimate skills for you and your party':
        '为你和队友购买元素法术、治疗、控制与终极技能',
    'Forge swords & blades that boost ATK, Max MP & Crit chance':
        '锻造提升攻击力、最大魔力与暴击率的宝剑武器',
    'Forge tunics & royal plates that boost DEF & Max HP cap':
        '锻造提升防御力与最大生命上限的轻甲与战甲',
    'Acquire rings, amulets & mythic cores for ATK, HP, MP & Crit bonuses':
        '收集提供攻击、生命、魔力与暴击加成的戒指、护符与圣核',
    'Venomous Fang Strike': '剧毒獠牙斩',
    'Blood Pact Siphon': '血契虹吸',
    'Cyber Overclock Beam': '赛博超频射线',
    'Radiant Revive Pulse': '光辉复苏脉冲',
    'Soul Harvest Scythe': '噬魂镰斩',
    'Tempest Blade Dance': '疾风剑舞',
    'Imperial Sovereign Decree': '帝国君王敕令',
    'Seraphim Benediction': '炽天使祝福',
    'Crimson Eclipse Drain': '猩红蚀日吸取',
    'Genesis Astral Nova': '创世星辰新星',
    'Slime King Acid Burst': '史莱姆王酸液爆裂',
    'Lich Lord Soul Drain': '巫妖王灵魂汲取',
    'Abyssal Leviathan Crush': '深渊利维坦碾压',
    'Monarch\'s World Sever': '君王断界斩',
    'Hunter\'s Twin Daggers': '猎人双匕',
    'Runed Steel Halberd': '符文精钢戟',
    'Stormcaller Katana': '唤雷太刀',
    'Arcane Astral Staff': '奥术星辰法杖',
    'Valkyrie Sunlance': '女武神烈阳枪',
    'Voidbreaker Scythe': '破虚死神镰',
    'Goblin King Cleaver': '哥布林王斩肉斧',
    'Crimson Wyrm Fangblade': '绯红龙牙刃',
    'Sovereign Eclipse Katana': '君王蚀月太刀',
    'Shadow Stalker Cloak': '暗影潜行披风',
    'Arcane Mage Robes': '奥术大法师长袍',
    'Crimson Berserker Mail': '猩红狂战锁甲',
    'Dragonscale Cuirass': '龙鳞胸甲',
    'Celestial Seraph Vestments': '天界炽天使圣袍',
    'Crypt Lord Boneplate': '地穴领主骨甲',
    'Abyssal Obsidian Aegis': '深渊黑曜神盾甲',
    'Monarch\'s Immortal Mantle': '君王不朽战袍',
    'Lucky Jade Charm': '幸运翡翠护符',
    'Vanguard Iron Signet': '先锋精铁印戒',
    'Bloodstone Fang Pendant': '血石獠牙吊坠',
    'Chrono Pocket Hourglass': '时停怀表沙漏',
    'Dragon Heart Talisman': '龙心护身符',
    'Cursed Phantom Lantern': '诅咒幽灵提灯',
    'Void Dragon Eye': '虚空龙之瞳',
    'Crown of the Eternal Monarch': '永恒君王之冠',
    'ROOKIE': '新秀',
    'PRO': '专业',
    'MASTER': '大师',
    'EXTREME': '极限',
    'Neon Street Sprint': '霓虹街头冲刺赛',
    'Apex Circuit Grand Prix': '顶点赛道大奖赛',
    'Midnight Highway Run': '午夜高速狂飙',
    'Isle of Thunder TT': '雷霆曼岛 TT 赛',
    'Deep Sea Offshore Cup': '深海离岸耐力杯',
    'Canyon Air Slalom': '峡谷空中障碍赛',
    'Stratosphere Mach-2 Rally': '平流层马赫-2 拉力赛',
    'Mechanic Overhaul & Repair': '机械师大修与保养',
    'Lifespan': '使用寿命',
    'Select Race Difficulty': '选择赛事难度',
    'Choose Race Circuit': '选择竞速赛事',
    'Too young to talk yet — unlocks at Age 5': '年纪太小还不会说话 — 5岁解锁',
    'Too young to argue — unlocks at Age 5': '年纪太小 — 5岁解锁',
    'Propose Marriage (Choose Ring & Venue)': '求婚（选择戒指与求婚场地）',
    'Simple Street Proposal': '街头简约求婚',
    'Candlelight Dinner Proposal': '烛光晚餐求婚',
    'Sunset Beach Fireworks': '日落海滩烟花求婚',
    'Grand Palace / Private Yacht': '奢华游艇星光求婚',
    'Bond 65%+': '亲密度 65%+',
    'Bond 50%+': '亲密度 50%+',
    'Too Young': '年龄太小',
    'LIFE EVENT': '人生大事件',
    'LIFE EVENTS': '人生大事件',
    '🎓 Graduated from Elementary School!': '🎓 小学毕业！',
    '🎓 Graduated from High School!': '🎓 高中毕业！',
    '🎒 Started Elementary School!': '🎒 升入小学！',
    '🛒 Store & Training Unlocked!': '🛒 商店与训练解锁！',
    '✨ Signature Power Awakened!': '✨ 专属异能觉醒！',
    '⚔️ Dungeons & Guild Unlocked!': '⚔️ 地下城与冒险者公会解锁！',
    '🏫 Entered City High School!': '🏫 升入城市高中！',
    '⚡ Tier 2 Power & Royal Affairs Unlocked!': '⚡ 二阶异能与皇室政务解锁！',
    '💼 Careers, Racing & Dating Unlocked!': '💼 职业、竞速与恋爱解锁！',
    '🎉 Welcome to Adulthood (Age 18)!': '🎉 步入成年（18岁）！',
    'Released from Custody!': '刑满释放！',
    'Transferred to State Prison (Age 18)': '18岁转入州立监狱',
    'Background & Eye Comfort': '背景主题与护眼模式',
    'Choose a soothing background theme that feels comfortable for your eyes.':
        '选择适合你眼睛舒适度的柔和护眼背景主题。',
    'Cosmic Indigo': '星夜靛蓝',
    'OLED Pitch Dark': '极夜护眼黑',
    'Warm Eye-Care': '暖色护眼模式',
    'Deep Forest Calm': '静谧森林绿',
    'Soft Ocean Slate': '柔和深海灰',
    'Velvet Twilight': '丝绒暮紫',
    'Classic starry indigo': '经典星空靛蓝',
    'Ultra low glare': '极低眩光省电',
    'Low blue-light warm': '低蓝光暖色调',
    'Relaxing pine green': '舒缓护眼松绿',
    'Balanced matte slate': '柔和哑光深海蓝',
    'Gentle warm plum': '温和柔紫暮色',
    'Achievements & Records': '成就与生涯记录',
    'Overall Achievements': '全生涯总成就',
    'View all-time milestones & lifetime records across every life.':
        '查看跨越每一世人生的全局里程碑与历史记录。',
    'All-Time Milestones': '全生涯里程碑',
    'Best Age': '最高寿命',
    'Peak Cash': '最高资产',
    'Dungeons': '通关副本',
    'Races': '竞速夺冠',
    'All': '全部',
    'Life': '人生',
    'Family': '家庭',
    'Dungeon': '地下城',
    'Risk': '冒险',
    'Bronze': '青铜',
    'Gold': '黄金',
    'Mythic': '神话',
    'Unlocked': '已解锁',
    'Achievement Unlocked!': '成就解锁！',
    'more': '个更多',
    'Reset Achievements?': '重置全部成就？',
    'This will clear all overall achievements and lifetime records across every playthrough. This cannot be undone.':
        '这将清除所有跨周目累计的全局成就与历史记录，且无法撤销。',
    'Reset All': '全部重置',
    'Another Beginning': '异世新生',
    'Begin your first reincarnated life in Another Life.':
        '开启你在异世界重生的第一段人生。',
    'Coming of Age': '步入成年',
    'Grow up and reach Age 18.': '平安成长至 18 岁。',
    'Half a Century': '半百人生',
    'Live a long journey and reach Age 50.': '历经风雨活到 50 岁。',
    'Elder Sage': '长寿贤者',
    'Survive through the decades to reach Age 80.': '历经数十载岁月活到 80 岁。',
    'Bloodline Legacy': '血脉传承',
    'Be reborn and continue your bloodline as your own child.':
        '以子女身份转生并延续家族血脉。',
    'Limit Breaker': '突破极限',
    'Push any character stat beyond 100 using gear or mastery.':
        '借助装备或修炼将任意属性突破 100 上限。',
    'Rising Fortune': '小有积蓄',
    'Hold at least \$10,000 in personal cash.': '个人持有现金达到 \$10,000。',
    'Six-Figure Mogul': '十万富翁',
    'Accumulate at least \$100,000 in personal cash.':
        '个人持有现金累积达到 \$100,000。',
    'Millionaire Tycoon': '百万大亨',
    'Amass a fortune of \$1,000,000 or more.': '个人现金财富达到 \$1,000,000 及以上。',
    'Homeowner': '置业安家',
    'Purchase your first house or real estate property.':
        '购置你的第一套房产或地产。',
    'Keys to Freedom': '车钥匙到手',
    'Own your first vehicle in your garage.': '在车库中拥有你的第一辆座驾。',
    'High School Graduate': '高中毕业生',
    'Complete and graduate from High School.': '顺利完成高中学业并毕业。',
    'Enroll in a Final Academy degree program at Age 18+.':
        '18岁以上入读终极学院专业课程。',
    'First Paycheck': '职场首薪',
    'Land your first career job.': '成功获得你的第一份正式工作。',
    'Climbing the Ladder': '步步高升',
    'Earn a workplace promotion to Supervisor or higher.':
        '在职场中晋升至主管或更高职位。',
    'Crown Sovereign': '王国君主',
    'Come of age and rule a kingdom as Royalty.': '成年并以皇室身份执掌王国。',
    'True Romance': '浪漫恋情',
    'Win someone\'s heart and begin a romantic relationship.':
        '赢得心上人的芳心，开启一段恋情。',
    'Happily Ever After': '百年好合',
    'Propose and get married to your soulmate.': '成功求婚并与灵魂伴侣喜结连理。',
    'New Generation': '喜得贵子',
    'Welcome your own child into the world.': '迎来属于自己的下一代孩子。',
    'Registered Adventurer': '注册冒险者',
    'Join the Adventurers Guild.': '正式加入冒险者公会。',
    'Dungeon Delver': '副本探险家',
    'Clear your very first Isekai Dungeon.': '成功通关你的第一个异世界地下城。',
    'Rift Conqueror': '裂隙征服者',
    'Clear 5 Isekai Dungeons across all lives.': '累计跨周目通关 5 次异世界地下城。',
    'S-Rank Legend': 'S级传说',
    'Reach S-Rank or higher in the Adventurers Guild.':
        '在冒险者公会晋升至 S 级或更高段位。',
    'Treasure Hunter': '珍宝猎人',
    'Obtain an Epic, Legendary, or Mythic gear or grimoire.':
        '获得一件史诗、传说或神话级装备或魔导书。',
    'Grand Prix Champion': '大奖赛冠军',
    'Win a Grand Prix racing event.': '在大奖赛竞速赛事中夺得第一名。',
    'High Roller': '赌场豪客',
    'Score a big win at the Starlight Casino.': '在星光赌场赢得一笔丰厚奖金。',
    'Shadow Phantom': '暗影怪盗',
    'Pull off a successful neighborhood or garage heist.':
        '成功完成一次邻里或车库潜行盗窃。',
    'Behind Bars': '铁窗生涯',
    'Experience life inside the city prison.': '亲身经历一次监狱服刑生活。',
    'Active Passive Power Scale': '当前激活的被动力量阶位',
    '0 MANA • PASSIVE': '0 魔力 • 永久被动',
    'Your Role power scales automatically as you age, permanently raising your Stat Max Caps and Dungeon ATK/DEF without consuming Mana.':
        '你的角色力量会随年龄自动成长，永久提升各项属性上限与地下城攻防，且不消耗魔力。',
    'Max Skills': '技能上限',
    'Max INT': '智力上限',
    'Max Wealth': '财富上限',
    'Max Mana': '魔力上限',
    'Dungeon ATK': '地下城攻击',
    'Dungeon DEF': '地下城防御',
    'STAGE': '阶位',
    'ACTIVE': '已激活',
    'Age': '年龄',
    'Street Instinct': '街头直觉',
    'Iron Grit': '钢铁毅力',
    'Unbreakable Will': '不屈意志',
    'Underdog Awakening': '逆境觉醒',
    'Apex Survivor': '巅峰求生者',
    'Undying Legend': '不朽传奇',
    'Noble Bloodline': '王族血脉',
    'Crown Vitality': '王冠体魄',
    'Sovereign Command': '君主统御',
    'Imperial Majesty': '帝王威仪',
    'Monarch\'s Dominion': '王者领域',
    'Eternal Emperor\'s Aura': '永恒帝皇光环',
    'Neural Spark': '神经火花',
    'Subdermal Plating': '皮下装甲',
    'Overclocked Synapses': '超频突触',
    'Chrome Vanguard': '铬合金先锋',
    'Quantum Core': '量子核心',
    'Singularity Ascendant': '奇点飞升',
    'Astral Awakening': '星灵觉醒',
    'Starborn Vessel': '星裔之躯',
    'Psychic Resonance': '灵能共鸣',
    'Void Barrier': '虚空屏障',
    'Nebula Convergence': '星云汇聚',
    'Celestial Overlord': '天界主宰',
    'Blessing of Light': '圣光赐福',
    'Sanctuary Body': '圣殿之躯',
    'Radiant Ward': '辉光守护',
    'Archon\'s Grace': '执政官恩典',
    'Seraphic Aegis': '炽天使庇护',
    'Saint of Immortality': '不朽圣者',
    'Armed Street Holdup!': '街头持枪抢劫！',
    'Midnight Home Robbery!': '午夜入室盗窃！',
    'Syndicate Kidnapping & Ransom!': '黑帮绑架勒索！',
    'Hired Assassin Contract!': '职业刺客暗杀！',
    'Street Gang Shakedown!': '街头帮派勒索！',
    'Pay': '交钱',
    'Hand Over': '交出',
    'Run Away': '转身逃跑',
    'Run for Cover': '寻找掩体逃跑',
    'Fight to Kill': '生死反击',
    'Fight Back': '正面反击',
    'Hide & Let Them Rob': '躲藏保命',
    'Run Out Back': '从后门逃跑',
    'Fight Intruder': '反击闯入者',
    'Give Ransom': '支付赎金',
    'Try to Escape': '尝试越狱逃脱',
    'Pay Bounty': '花钱买命',
    'Run to Crowd': '冲进人群逃生',
    'Prison Canteen & Commissary': '监狱食堂与小卖部',
    'Warden & Prison Staff': '典狱长与狱警员工',
    'Prison Gangs': '监狱帮派',
    'Prison Gangs (Join for Protection)': '监狱帮派（加入寻求庇护）',
    'Warden': '典狱长',
    'Head Guard': '狱警队长',
    'Prison Medic': '狱医',
    'Prison Counselor': '狱内心理辅导员',
    'Cellmate': '狱友室友',
    'Yard Tough': '放风场狠人',
    'Veteran Inmate': '老资历囚犯',
    'Smuggler Inmate': '走私犯',
    'Gang Enforcer': '帮派打手',
    'Work Canteen Kitchen Shift': '食堂后厨打工',
    'Cafeteria Hot Meal': '食堂热餐',
    'Energy Noodles & Coffee': '能量泡面与咖啡',
    'Prison Library Textbook': '监狱图书馆教材',
    'Protein Shake & Weights Pass': '蛋白粉与器械通行证',
    'Infirmary First-Aid Kit': '医务室急救包',
    'Smuggled Contraband Tonic': '走私违禁强化药剂',
    'Show Good Behavior & Respect': '表现良好并示好',
    'Chat & Cooperate': '交流配合',
    'Petition Warden for Early Parole': '向典狱长申请假释减刑',
    'Bribe Guard for Smuggled Goods (\$400)': '贿赂狱警获取走私物资 (\$400)',
    'Fight Head Guard': '挑衅殴打狱警队长',
    'Request Infirmary Checkup (Free)': '申请医务室免费诊治',
    'Rehabilitation Counseling Session': '参加心理矫治辅导',
    'Talk & Hang Out in the Yard': '在放风场闲聊结交',
    'Share Canteen Snacks (\$40)': '分享食堂零食 (\$40)',
    'Trade Street & Prison Skills': '切磋街头与狱内技巧',
    'Iron Fist Brotherhood': '铁拳兄弟会',
    'Shadow Vipers': '暗影毒蛇帮',
    'Crimson Kings': '猩红之王',
    'Neon Syndicate': '霓虹辛迪加',
    'Run Contraband Hustle': '运作违禁品走私生意',
    'Raid Rival Prison Gang': '突袭敌对监狱帮派',
    'Bond 60%+': '亲密度 60%+',
    'Bond 40%+': '亲密度 40%+',
  };
}
