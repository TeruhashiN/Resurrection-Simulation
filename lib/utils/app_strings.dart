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

    // 2. Ordered dictionary replacements (longest/most specific first)
    for (final entry in _zhPhraseMap.entries) {
      if (out.contains(entry.key)) {
        out = out.replaceAll(entry.key, entry.value);
      }
    }

    return out;
  }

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
    'Corporate Executive Aide': '企业高管助理',
    'Royal Court Advisor': '皇室宫廷顾问',
    'Sanctuary & Charity Worker': '圣殿慈善专员',
    'Warehouse & Dock Worker': '仓库码头工人',
    'Night Courier & Street Broker': '夜间信使与街头掮客',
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
  };
}
